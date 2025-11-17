//
//  DeviceManager.swift
//  ParentGuard Child
//
//  Created by ParentGuard Team
//  Copyright © 2025 ParentGuard. All rights reserved.
//

import Foundation
import UIKit

@MainActor
class DeviceManager: ObservableObject {
    static let shared = DeviceManager()

    @Published var isPaired = false
    @Published var childId: String?
    @Published var childName: String?
    @Published var deviceId: String?

    private let apiClient = APIClient.shared
    private let keychainManager = KeychainManager.shared
    private let userDefaults = UserDefaults.standard

    private init() {}

    func checkPairingStatus() async {
        // Check if device is paired
        if let storedChildId = userDefaults.string(forKey: "child_id"),
           let storedDeviceId = userDefaults.string(forKey: "device_id") {

            do {
                // Verify pairing with backend
                let token = try keychainManager.getAuthToken()
                await apiClient.setAuthToken(token)

                self.childId = storedChildId
                self.deviceId = storedDeviceId
                self.childName = userDefaults.string(forKey: "child_name")
                self.isPaired = true
            } catch {
                // Token invalid, need to re-pair
                clearPairing()
            }
        }
    }

    func pair(code: String, childName: String) async {
        do {
            // Register device with backend using pairing code
            let deviceInfo = getDeviceInfo()

            // In a real implementation, this would call the pairing API
            // For now, we'll simulate the pairing
            let response = try await pairDevice(code: code, childName: childName, deviceInfo: deviceInfo)

            // Save pairing information
            try keychainManager.saveAuthToken(response.token)
            await apiClient.setAuthToken(response.token)

            userDefaults.set(response.childId, forKey: "child_id")
            userDefaults.set(response.deviceId, forKey: "device_id")
            userDefaults.set(childName, forKey: "child_name")

            self.childId = response.childId
            self.deviceId = response.deviceId
            self.childName = childName
            self.isPaired = true
        } catch {
            throw error
        }
    }

    func unpair() async {
        clearPairing()
        try? await apiClient.logout()
    }

    private func clearPairing() {
        userDefaults.removeObject(forKey: "child_id")
        userDefaults.removeObject(forKey: "device_id")
        userDefaults.removeObject(forKey: "child_name")
        try? keychainManager.deleteAuthToken()

        childId = nil
        deviceId = nil
        childName = nil
        isPaired = false
    }

    private func getDeviceInfo() -> DeviceInfo {
        let device = UIDevice.current

        return DeviceInfo(
            name: device.name,
            model: device.model,
            systemVersion: device.systemVersion,
            identifierForVendor: device.identifierForVendor?.uuidString ?? UUID().uuidString
        )
    }

    private func pairDevice(code: String, childName: String, deviceInfo: DeviceInfo) async throws -> PairingResponse {
        // This would make an actual API call
        // For demonstration, we'll simulate a response
        struct PairingRequest: Codable {
            let code: String
            let childName: String
            let deviceName: String
            let deviceModel: String
            let osVersion: String
            let deviceIdentifier: String
        }

        let request = PairingRequest(
            code: code,
            childName: childName,
            deviceName: deviceInfo.name,
            deviceModel: deviceInfo.model,
            osVersion: deviceInfo.systemVersion,
            deviceIdentifier: deviceInfo.identifierForVendor
        )

        let response: PairingResponse = try await apiClient.request(
            endpoint: "/v1/devices/pair",
            method: .post,
            body: request,
            requiresAuth: false
        )

        return response
    }
}

struct DeviceInfo {
    let name: String
    let model: String
    let systemVersion: String
    let identifierForVendor: String
}

struct PairingResponse: Codable {
    let childId: String
    let deviceId: String
    let token: String
}
