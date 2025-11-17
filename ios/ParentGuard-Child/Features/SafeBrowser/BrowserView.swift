//
//  BrowserView.swift
//  ParentGuard Child
//
//  Created by ParentGuard Team
//  Copyright © 2025 ParentGuard. All rights reserved.
//

import SwiftUI
import WebKit

struct BrowserView: View {
    @StateObject private var viewModel = BrowserViewModel()
    @State private var urlText = ""
    @State private var showingBlockedAlert = false
    @State private var blockedURL: String?

    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // URL Bar
                urlBar

                // Web View
                SafeWebView(
                    url: $viewModel.currentURL,
                    onNavigationBlocked: { url in
                        blockedURL = url
                        showingBlockedAlert = true
                        Task {
                            await viewModel.logBlockedAttempt(url)
                        }
                    }
                )
                .environmentObject(viewModel)

                // Navigation Bar
                navigationBar
            }
            .navigationTitle("Safe Browser")
            .navigationBarTitleDisplayMode(.inline)
            .alert("Website Blocked", isPresented: $showingBlockedAlert) {
                Button("OK", role: .cancel) {}
                Button("Request Access") {
                    if let url = blockedURL {
                        Task {
                            await viewModel.requestURLAccess(url)
                        }
                    }
                }
            } message: {
                Text("This website is blocked by your content filter. You can request access from your parent.")
            }
        }
    }

    private var urlBar: some View {
        HStack {
            Image(systemName: viewModel.isSecure ? "lock.fill" : "exclamationmark.triangle.fill")
                .foregroundColor(viewModel.isSecure ? .green : .orange)
                .font(.caption)

            TextField("Search or enter website", text: $urlText)
                .textFieldStyle(.roundedBorder)
                .textContentType(.URL)
                .autocapitalization(.none)
                .keyboardType(.URL)
                .onSubmit {
                    viewModel.navigate(to: urlText)
                }

            Button {
                viewModel.refresh()
            } label: {
                Image(systemName: "arrow.clockwise")
            }
        }
        .padding()
        .background(Color(.systemBackground))
    }

    private var navigationBar: some View {
        HStack(spacing: 32) {
            Button {
                viewModel.goBack()
            } label: {
                Image(systemName: "chevron.left")
                    .font(.title3)
            }
            .disabled(!viewModel.canGoBack)

            Button {
                viewModel.goForward()
            } label: {
                Image(systemName: "chevron.right")
                    .font(.title3)
            }
            .disabled(!viewModel.canGoForward)

            Spacer()

            Menu {
                Button {
                    viewModel.clearHistory()
                } label: {
                    Label("Clear History", systemImage: "trash")
                }
            } label: {
                Image(systemName: "ellipsis.circle")
                    .font(.title3)
            }
        }
        .padding()
        .background(Color(.systemBackground))
    }
}

struct SafeWebView: UIViewRepresentable {
    @Binding var url: URL?
    let onNavigationBlocked: (String) -> Void
    @EnvironmentObject var viewModel: BrowserViewModel

    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()

        // Enable content blocking
        if let filterURL = Bundle.main.url(forResource: "contentBlocker", withExtension: "json") {
            do {
                let jsonString = try String(contentsOf: filterURL)
                WKContentRuleListStore.default().compileContentRuleList(
                    forIdentifier: "ContentBlockingRules",
                    encodedContentRuleList: jsonString
                ) { ruleList, error in
                    if let ruleList = ruleList {
                        config.userContentController.add(ruleList)
                    }
                }
            } catch {
                print("Failed to load content blocker: \(error)")
            }
        }

        let webView = WKWebView(frame: .zero, configuration: config)
        webView.navigationDelegate = context.coordinator
        webView.allowsBackForwardNavigationGestures = true

        return webView
    }

    func updateUIView(_ webView: WKWebView, context: Context) {
        if let url = url, webView.url != url {
            let request = URLRequest(url: url)
            webView.load(request)
        }
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    class Coordinator: NSObject, WKNavigationDelegate {
        let parent: SafeWebView

        init(_ parent: SafeWebView) {
            self.parent = parent
        }

        func webView(_ webView: WKWebView, decidePolicyFor navigationAction: WKNavigationAction) async -> WKNavigationActionPolicy {
            guard let url = navigationAction.request.url else {
                return .cancel
            }

            // Check if URL should be blocked
            let shouldBlock = await parent.viewModel.shouldBlockURL(url.absoluteString)

            if shouldBlock {
                await MainActor.run {
                    parent.onNavigationBlocked(url.absoluteString)
                }
                return .cancel
            }

            return .allow
        }

        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            Task { @MainActor in
                parent.viewModel.canGoBack = webView.canGoBack
                parent.viewModel.canGoForward = webView.canGoForward
                parent.viewModel.isSecure = webView.url?.scheme == "https"
            }
        }
    }
}

@MainActor
class BrowserViewModel: ObservableObject {
    @Published var currentURL: URL?
    @Published var canGoBack = false
    @Published var canGoForward = false
    @Published var isSecure = false
    @Published var contentFilter: ContentFilterConfig?

    private let apiClient = APIClient.shared
    private var webView: WKWebView?

    init() {
        loadContentFilter()
    }

    func navigate(to urlString: String) {
        var urlStr = urlString.trimmingCharacters(in: .whitespaces)

        // Add https:// if no scheme
        if !urlStr.contains("://") {
            urlStr = "https://" + urlStr
        }

        guard let url = URL(string: urlStr) else { return }

        Task {
            let shouldBlock = await shouldBlockURL(url.absoluteString)
            if !shouldBlock {
                self.currentURL = url
            }
        }
    }

    func shouldBlockURL(_ url: String) async -> Bool {
        guard let filter = contentFilter, filter.isEnabled else {
            return false
        }

        // Check whitelist
        if filter.whitelist.contains(where: { url.contains($0) }) {
            return false
        }

        // Check blacklist
        if filter.blacklist.contains(where: { url.contains($0) }) {
            return true
        }

        // Check against blocked categories
        // This would use a more sophisticated categorization service
        let urlLower = url.lowercased()

        if filter.blockedCategories.contains(.adult) {
            let adultKeywords = ["adult", "porn", "xxx", "sex"]
            if adultKeywords.contains(where: { urlLower.contains($0) }) {
                return true
            }
        }

        if filter.blockedCategories.contains(.gambling) {
            let gamblingKeywords = ["casino", "poker", "betting", "gambling"]
            if gamblingKeywords.contains(where: { urlLower.contains($0) }) {
                return true
            }
        }

        // Add more category checks...

        return false
    }

    func goBack() {
        // This would be called on the actual WKWebView
    }

    func goForward() {
        // This would be called on the actual WKWebView
    }

    func refresh() {
        // Trigger refresh
        if let url = currentURL {
            currentURL = nil
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                self.currentURL = url
            }
        }
    }

    func clearHistory() {
        WKWebsiteDataStore.default().removeData(
            ofTypes: [WKWebsiteDataTypeDiskCache, WKWebsiteDataTypeMemoryCache],
            modifiedSince: .distantPast
        ) {}
    }

    func logBlockedAttempt(_ url: String) async {
        guard let childId = DeviceManager.shared.childId,
              let deviceId = DeviceManager.shared.deviceId else {
            return
        }

        let attempt = BlockedAttempt(
            childId: childId,
            deviceId: deviceId,
            url: url,
            category: .adult // Would determine actual category
        )

        try? await apiClient.submitBlockedAttempt(attempt)
    }

    func requestURLAccess(_ url: String) async {
        guard let childId = DeviceManager.shared.childId,
              let childName = DeviceManager.shared.childName else {
            return
        }

        let request = ChildRequest(
            childId: childId,
            childName: childName,
            requestType: .urlAccess,
            metadata: RequestMetadata(url: url)
        )

        try? await apiClient.createRequest(request)
    }

    private func loadContentFilter() {
        Task {
            guard let childId = DeviceManager.shared.childId else { return }

            do {
                contentFilter = try await apiClient.getContentFilter(childId: childId)
            } catch {
                print("Failed to load content filter: \(error)")
            }
        }
    }
}

#Preview {
    BrowserView()
}
