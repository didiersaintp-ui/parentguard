//
//  AuthenticationManager.swift
//  ParentGuard Parent
//
//  Created by ParentGuard Team
//  Copyright © 2025 ParentGuard. All rights reserved.
//

import Foundation
import LocalAuthentication
import Combine

@MainActor
class AuthenticationManager: ObservableObject {
    static let shared = AuthenticationManager()

    @Published var isAuthenticated = false
    @Published var currentUser: User?
    @Published var isLoading = false
    @Published var error: String?

    private let apiClient = APIClient.shared
    private let keychainManager = KeychainManager.shared
    private let webSocketClient = WebSocketClient.shared

    private init() {}

    // MARK: - Authentication Check

    func checkAuthentication() async {
        do {
            let token = try keychainManager.getAuthToken()
            await apiClient.setAuthToken(token)

            // Verify token by fetching current user
            let user = try await apiClient.getCurrentUser()
            self.currentUser = user
            self.isAuthenticated = true

            // Connect to WebSocket
            await webSocketClient.connect(authToken: token)
        } catch {
            // Token invalid or not found
            self.isAuthenticated = false
            self.currentUser = nil
        }
    }

    // MARK: - Login

    func login(email: String, password: String) async {
        isLoading = true
        error = nil

        do {
            let response = try await apiClient.login(email: email, password: password)

            // Save tokens
            try keychainManager.saveAuthToken(response.accessToken)
            try keychainManager.saveRefreshToken(response.refreshToken)

            self.currentUser = response.user
            self.isAuthenticated = true

            // Connect to WebSocket
            await webSocketClient.connect(authToken: response.accessToken)

            isLoading = false
        } catch {
            self.error = error.localizedDescription
            isLoading = false
        }
    }

    // MARK: - Register

    func register(email: String, password: String, name: String) async {
        isLoading = true
        error = nil

        do {
            let response = try await apiClient.register(email: email, password: password, name: name)

            // Save tokens
            try keychainManager.saveAuthToken(response.accessToken)
            try keychainManager.saveRefreshToken(response.refreshToken)

            self.currentUser = response.user
            self.isAuthenticated = true

            // Connect to WebSocket
            await webSocketClient.connect(authToken: response.accessToken)

            isLoading = false
        } catch {
            self.error = error.localizedDescription
            isLoading = false
        }
    }

    // MARK: - Logout

    func logout() async {
        do {
            try await apiClient.logout()
        } catch {
            // Continue with logout even if API call fails
        }

        // Clear local data
        try? keychainManager.deleteAuthToken()
        try? keychainManager.deleteRefreshToken()
        await apiClient.setAuthToken(nil)
        await webSocketClient.disconnect()

        self.currentUser = nil
        self.isAuthenticated = false
        AppState.shared.reset()
    }

    // MARK: - Biometric Authentication

    func authenticateWithBiometrics() async -> Bool {
        let context = LAContext()
        var error: NSError?

        guard context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) else {
            return false
        }

        do {
            let success = try await context.evaluatePolicy(
                .deviceOwnerAuthenticationWithBiometrics,
                localizedReason: "Authenticate to access ParentGuard"
            )
            return success
        } catch {
            return false
        }
    }

    // MARK: - Token Refresh

    func refreshTokenIfNeeded() async {
        do {
            let refreshToken = try keychainManager.getRefreshToken()
            let response = try await apiClient.refreshToken(refreshToken)

            // Save new tokens
            try keychainManager.saveAuthToken(response.accessToken)
            try keychainManager.saveRefreshToken(response.refreshToken)

            await apiClient.setAuthToken(response.accessToken)
        } catch {
            // If refresh fails, logout
            await logout()
        }
    }
}
