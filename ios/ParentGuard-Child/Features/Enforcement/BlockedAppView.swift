//
//  BlockedAppView.swift
//  ParentGuard Child
//
//  Created by ParentGuard Team
//  Copyright © 2025 ParentGuard. All rights reserved.
//

import SwiftUI

/// View shown when an app is blocked
struct BlockedAppView: View {
    let appName: String
    let reason: String
    let remainingTime: TimeInterval?

    @State private var showingRequest = false

    var body: some View {
        VStack(spacing: 32) {
            Spacer()

            // Icon
            Image(systemName: "hourglass.circle.fill")
                .font(.system(size: 80))
                .foregroundColor(.orange)

            // Message
            VStack(spacing: 12) {
                Text("Time Limit Reached")
                    .font(.title)
                    .fontWeight(.bold)

                Text("You've reached your limit for \(appName)")
                    .font(.body)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)

                if let remaining = remainingTime {
                    Text("Available again in \(remaining.formattedDuration)")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .padding()
                        .background(Color(.systemGray6))
                        .cornerRadius(12)
                }
            }

            // Actions
            VStack(spacing: 16) {
                Button {
                    showingRequest = true
                } label: {
                    Label("Request More Time", systemImage: "hand.raised.fill")
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(12)
                }

                Button {
                    // Contact parent
                } label: {
                    Label("Contact Parent", systemImage: "message.fill")
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color(.systemGray6))
                        .foregroundColor(.primary)
                        .cornerRadius(12)
                }
            }
            .padding(.horizontal)

            Spacer()

            // Motivational Message
            VStack(spacing: 8) {
                Image(systemName: "sparkles")
                    .foregroundColor(.yellow)

                Text("Why not try something else?")
                    .font(.headline)

                Text("Read a book, play outside, or spend time with family")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
            .padding()
            .background(Color(.systemGray6))
            .cornerRadius(12)
            .padding(.horizontal)

            Spacer()
        }
        .sheet(isPresented: $showingRequest) {
            NewRequestView()
        }
    }
}

/// Countdown timer shown before blocking
struct TimerWarningView: View {
    let appName: String
    let remainingTime: TimeInterval

    var body: some View {
        VStack(spacing: 16) {
            HStack {
                Image(systemName: "clock.fill")
                    .font(.title3)
                    .foregroundColor(.orange)

                VStack(alignment: .leading, spacing: 4) {
                    Text("Time Warning")
                        .font(.headline)

                    Text("\(Int(remainingTime / 60)) minutes remaining in \(appName)")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }

                Spacer()
            }
            .padding()
            .background(Color.orange.opacity(0.1))
            .cornerRadius(12)
        }
        .padding()
    }
}

#Preview {
    BlockedAppView(
        appName: "Instagram",
        reason: "Daily limit reached",
        remainingTime: 3600
    )
}
