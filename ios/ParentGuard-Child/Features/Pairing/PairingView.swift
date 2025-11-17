//
//  PairingView.swift
//  ParentGuard Child
//
//  Created by ParentGuard Team
//  Copyright © 2025 ParentGuard. All rights reserved.
//

import SwiftUI
import FamilyControls

struct PairingView: View {
    @EnvironmentObject var deviceManager: DeviceManager
    @State private var pairingCode = ""
    @State private var childName = ""
    @State private var isPairing = false
    @State private var error: String?
    @State private var currentStep = 0

    var body: some View {
        VStack(spacing: 24) {
            // Progress Indicator
            ProgressBar(currentStep: currentStep, totalSteps: 3)
                .padding(.horizontal)

            Spacer()

            // Step Content
            Group {
                switch currentStep {
                case 0:
                    welcomeStep
                case 1:
                    codeEntryStep
                case 2:
                    permissionsStep
                default:
                    EmptyView()
                }
            }

            Spacer()

            // Navigation Buttons
            navigationButtons
        }
        .padding()
        .alert("Error", isPresented: .constant(error != nil)) {
            Button("OK") {
                error = nil
            }
        } message: {
            Text(error ?? "")
        }
    }

    private var welcomeStep: some View {
        VStack(spacing: 20) {
            Image(systemName: "shield.checkered")
                .font(.system(size: 80))
                .foregroundColor(.blue)

            Text("Welcome to ParentGuard")
                .font(.title)
                .fontWeight(.bold)

            Text("This app helps keep you safe online by working with your parent or guardian")
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)

            VStack(alignment: .leading, spacing: 12) {
                FeatureItem(icon: "clock.fill", text: "Manage screen time")
                FeatureItem(icon: "shield.fill", text: "Safe browsing")
                FeatureItem(icon: "location.fill", text: "Location safety (optional)")
            }
            .padding()
        }
    }

    private var codeEntryStep: some View {
        VStack(spacing: 20) {
            Image(systemName: "qrcode")
                .font(.system(size: 60))
                .foregroundColor(.blue)

            Text("Enter Pairing Code")
                .font(.title2)
                .fontWeight(.bold)

            Text("Your parent will give you a 6-digit code")
                .font(.subheadline)
                .foregroundColor(.secondary)

            TextField("Pairing Code", text: $pairingCode)
                .textFieldStyle(.roundedBorder)
                .keyboardType(.numberPad)
                .font(.title3)
                .multilineTextAlignment(.center)
                .frame(maxWidth: 200)

            TextField("Your Name", text: $childName)
                .textFieldStyle(.roundedBorder)
                .textContentType(.name)
        }
    }

    private var permissionsStep: some View {
        VStack(spacing: 20) {
            Image(systemName: "checkmark.shield.fill")
                .font(.system(size: 60))
                .foregroundColor(.green)

            Text("Grant Permissions")
                .font(.title2)
                .fontWeight(.bold)

            Text("ParentGuard needs these permissions to work")
                .font(.subheadline)
                .foregroundColor(.secondary)

            VStack(alignment: .leading, spacing: 16) {
                PermissionRow(
                    icon: "hourglass",
                    title: "Screen Time",
                    description: "Monitor and limit app usage",
                    isRequired: true
                )

                PermissionRow(
                    icon: "bell.fill",
                    title: "Notifications",
                    description: "Receive messages from parent",
                    isRequired: true
                )

                PermissionRow(
                    icon: "location.fill",
                    title: "Location",
                    description: "Share your location (optional)",
                    isRequired: false
                )
            }
            .padding()
            .background(Color(.systemGray6))
            .cornerRadius(12)
        }
    }

    private var navigationButtons: some View {
        HStack(spacing: 16) {
            if currentStep > 0 {
                Button {
                    withAnimation {
                        currentStep -= 1
                    }
                } label: {
                    Text("Back")
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color(.systemGray5))
                        .foregroundColor(.primary)
                        .cornerRadius(12)
                }
            }

            Button {
                handleNextButton()
            } label: {
                HStack {
                    if isPairing {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                    } else {
                        Text(currentStep == 2 ? "Complete Setup" : "Next")
                    }
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(isNextEnabled ? Color.blue : Color.gray)
                .foregroundColor(.white)
                .cornerRadius(12)
            }
            .disabled(!isNextEnabled || isPairing)
        }
    }

    private var isNextEnabled: Bool {
        switch currentStep {
        case 0:
            return true
        case 1:
            return pairingCode.count == 6 && !childName.isEmpty
        case 2:
            return true
        default:
            return false
        }
    }

    private func handleNextButton() {
        if currentStep < 2 {
            withAnimation {
                currentStep += 1
            }
        } else {
            completePairing()
        }
    }

    private func completePairing() {
        isPairing = true

        Task {
            do {
                // Request Screen Time authorization
                try await AuthorizationCenter.shared.requestAuthorization(for: .individual)

                // Register device with pairing code
                await deviceManager.pair(code: pairingCode, childName: childName)

                isPairing = false
            } catch {
                self.error = error.localizedDescription
                isPairing = false
            }
        }
    }
}

struct ProgressBar: View {
    let currentStep: Int
    let totalSteps: Int

    var body: some View {
        HStack(spacing: 8) {
            ForEach(0..<totalSteps, id: \.self) { step in
                Capsule()
                    .fill(step <= currentStep ? Color.blue : Color.gray.opacity(0.3))
                    .frame(height: 4)
            }
        }
    }
}

struct FeatureItem: View {
    let icon: String
    let text: String

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundColor(.blue)
                .frame(width: 30)

            Text(text)
                .font(.subheadline)

            Spacer()
        }
    }
}

struct PermissionRow: View {
    let icon: String
    let title: String
    let description: String
    let isRequired: Bool

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(.blue)
                .frame(width: 30)

            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(title)
                        .font(.subheadline)
                        .fontWeight(.semibold)

                    if isRequired {
                        Text("Required")
                            .font(.caption2)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Color.blue.opacity(0.2))
                            .foregroundColor(.blue)
                            .cornerRadius(4)
                    }
                }

                Text(description)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            Spacer()
        }
    }
}

#Preview {
    PairingView()
        .environmentObject(DeviceManager.shared)
}
