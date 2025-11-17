//
//  TamperDetectionManager.swift
//  ParentGuard Child
//
//  Created by ParentGuard Team
//  Copyright © 2025 ParentGuard. All rights reserved.
//

import Foundation
import UIKit

@MainActor
class TamperDetectionManager: ObservableObject {
    static let shared = TamperDetectionManager()

    @Published var jailbreakDetected = false
    @Published var vpnDetected = false
    @Published var timeManipulationDetected = false

    private let apiClient = APIClient.shared
    private var checkTimer: Timer?

    private init() {
        startMonitoring()
    }

    func startMonitoring() {
        // Check immediately
        performChecks()

        // Check periodically
        checkTimer = Timer.scheduledTimer(withTimeInterval: 300, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.performChecks()
            }
        }
    }

    func stopMonitoring() {
        checkTimer?.invalidate()
        checkTimer = nil
    }

    private func performChecks() {
        checkJailbreak()
        checkVPN()
        checkTimeManipulation()
    }

    // MARK: - Jailbreak Detection

    private func checkJailbreak() {
        let isJailbroken = isDeviceJailbroken()

        if isJailbroken != jailbreakDetected {
            jailbreakDetected = isJailbroken

            if isJailbroken {
                reportTampering(type: "jailbreak")
            }
        }
    }

    private func isDeviceJailbroken() -> Bool {
        // Check for common jailbreak files
        let suspiciousPaths = [
            "/Applications/Cydia.app",
            "/Library/MobileSubstrate/MobileSubstrate.dylib",
            "/bin/bash",
            "/usr/sbin/sshd",
            "/etc/apt",
            "/private/var/lib/apt/",
            "/private/var/lib/cydia",
            "/private/var/mobile/Library/SBSettings/Themes",
            "/System/Library/LaunchDaemons/com.ikey.bbot.plist",
            "/System/Library/LaunchDaemons/com.saurik.Cydia.Startup.plist",
            "/private/var/tmp/cydia.log",
            "/private/var/stash"
        ]

        for path in suspiciousPaths {
            if FileManager.default.fileExists(atPath: path) {
                return true
            }
        }

        // Check if app can write outside sandbox
        let testPath = "/private/jailbreak_test.txt"
        do {
            try "test".write(toFile: testPath, atomically: true, encoding: .utf8)
            try? FileManager.default.removeItem(atPath: testPath)
            return true
        } catch {
            // Normal behavior - cannot write outside sandbox
        }

        // Check for fork() availability (jailbroken devices can fork)
        #if !targetEnvironment(simulator)
        let result = fork()
        if result >= 0 {
            if result > 0 {
                // Parent process
                kill(result, SIGTERM)
            }
            return true
        }
        #endif

        return false
    }

    // MARK: - VPN Detection

    private func checkVPN() {
        let isVPNActive = isVPNConnected()

        if isVPNActive != vpnDetected {
            vpnDetected = isVPNActive

            if isVPNActive {
                reportTampering(type: "vpn")
            }
        }
    }

    private func isVPNConnected() -> Bool {
        guard let cfDict = CFNetworkCopySystemProxySettings()?.takeRetainedValue() as? [String: Any] else {
            return false
        }

        let keys = ["__SCOPED__", "scoped"]
        for key in keys {
            if let scopedDict = cfDict[key] as? [String: Any] {
                for (_, value) in scopedDict {
                    if let proxyDict = value as? [String: Any],
                       let proxyType = proxyDict["ProxyType"] as? String {
                        if proxyType == "Auto" || proxyType == "Manual" {
                            return true
                        }
                    }
                }
            }
        }

        return false
    }

    // MARK: - Time Manipulation Detection

    private func checkTimeManipulation() {
        let isManipulated = isTimeManipulated()

        if isManipulated != timeManipulationDetected {
            timeManipulationDetected = isManipulated

            if isManipulated {
                reportTampering(type: "time_manipulation")
            }
        }
    }

    private func isTimeManipulated() -> Bool {
        // Compare device time with server time
        // This would require a server endpoint that returns current time

        // For now, check if automatic time is disabled
        if let timeZone = TimeZone.current.identifier as? String {
            // More sophisticated check would be needed
            return false
        }

        return false
    }

    // MARK: - Reporting

    private func reportTampering(type: String) {
        guard let childId = DeviceManager.shared.childId else { return }

        Task {
            let alert = Alert(
                childId: childId,
                type: .tamperDetected,
                severity: .critical,
                title: "Tamper Attempt Detected",
                message: "Detected: \(type)",
                metadata: ["tamper_type": type]
            )

            // Report to backend
            // This would need an alert submission endpoint
            print("Tamper detected: \(type)")
        }
    }

    deinit {
        stopMonitoring()
    }
}

private func fork() -> Int32 {
    #if !targetEnvironment(simulator)
    return Darwin.fork()
    #else
    return -1
    #endif
}
