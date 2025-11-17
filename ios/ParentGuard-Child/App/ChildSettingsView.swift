//
//  ChildSettingsView.swift
//  ParentGuard Child
//
//  Created by ParentGuard Team
//  Copyright © 2025 ParentGuard. All rights reserved.
//

import SwiftUI

struct ChildSettingsView: View {
    @EnvironmentObject var deviceManager: DeviceManager
    @StateObject private var locationManager = LocationManager.shared
    @StateObject private var tamperDetection = TamperDetectionManager.shared
    @State private var showingUnpairAlert = false

    var body: some View {
        NavigationView {
            List {
                // Device Info
                Section("Device") {
                    if let name = deviceManager.childName {
                        LabeledContent("Name", value: name)
                    }

                    if let deviceId = deviceManager.deviceId {
                        LabeledContent("Device ID", value: String(deviceId.prefix(8)))
                    }
                }

                // Permissions
                Section("Permissions") {
                    HStack {
                        Label("Location Services", systemImage: "location.fill")

                        Spacer()

                        if locationManager.isAuthorized {
                            Toggle("", isOn: $locationManager.isTracking)
                                .onChange(of: locationManager.isTracking) { newValue in
                                    if newValue {
                                        locationManager.startTracking()
                                    } else {
                                        locationManager.stopTracking()
                                    }
                                }
                        } else {
                            Button("Enable") {
                                locationManager.requestAuthorization()
                            }
                        }
                    }
                }

                // Security Status
                Section("Security") {
                    if tamperDetection.jailbreakDetected {
                        Label("Jailbreak Detected", systemImage: "exclamationmark.triangle.fill")
                            .foregroundColor(.red)
                    }

                    if tamperDetection.vpnDetected {
                        Label("VPN Detected", systemImage: "shield.slash.fill")
                            .foregroundColor(.orange)
                    }

                    if !tamperDetection.jailbreakDetected && !tamperDetection.vpnDetected {
                        Label("Device Secure", systemImage: "checkmark.shield.fill")
                            .foregroundColor(.green)
                    }
                }

                // Support
                Section("Support") {
                    Link(destination: URL(string: "https://parentguard.app/child-help")!) {
                        Label("Help", systemImage: "questionmark.circle.fill")
                    }

                    Link(destination: URL(string: "https://parentguard.app/child-privacy")!) {
                        Label("Privacy", systemImage: "hand.raised.fill")
                    }
                }

                // Unpair
                Section {
                    Button(role: .destructive) {
                        showingUnpairAlert = true
                    } label: {
                        Label("Unpair Device", systemImage: "xmark.circle")
                    }
                } footer: {
                    Text("Unpairing will remove parental controls. You'll need a new code to pair again.")
                }
            }
            .navigationTitle("Settings")
        }
        .alert("Unpair Device?", isPresented: $showingUnpairAlert) {
            Button("Cancel", role: .cancel) {}
            Button("Unpair", role: .destructive) {
                Task {
                    await deviceManager.unpair()
                }
            }
        } message: {
            Text("This will remove all parental controls. Are you sure?")
        }
    }
}

#Preview {
    ChildSettingsView()
        .environmentObject(DeviceManager.shared)
}
