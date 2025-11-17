//
//  APIClient.swift
//  ParentGuard Shared
//
//  Created by ParentGuard Team
//  Copyright © 2025 ParentGuard. All rights reserved.
//

import Foundation

/// Main API client for ParentGuard backend
public actor APIClient {
    public static let shared = APIClient()

    private let baseURL: URL
    private let session: URLSession
    private var authToken: String?

    private init() {
        // Configuration based on environment
        #if DEBUG
        self.baseURL = URL(string: "https://api-dev.parentguard.app")!
        #else
        self.baseURL = URL(string: "https://api.parentguard.app")!
        #endif

        let configuration = URLSessionConfiguration.default
        configuration.timeoutIntervalForRequest = 30
        configuration.timeoutIntervalForResource = 300
        configuration.waitsForConnectivity = true
        self.session = URLSession(configuration: configuration)
    }

    // MARK: - Authentication

    public func setAuthToken(_ token: String?) {
        self.authToken = token
    }

    public func getAuthToken() -> String? {
        return authToken
    }

    // MARK: - Request Building

    private func buildRequest(
        endpoint: String,
        method: HTTPMethod = .get,
        body: Data? = nil,
        requiresAuth: Bool = true
    ) throws -> URLRequest {
        let url = baseURL.appendingPathComponent(endpoint)
        var request = URLRequest(url: url)
        request.httpMethod = method.rawValue
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("application/json", forHTTPHeaderField: "Accept")

        if requiresAuth {
            guard let token = authToken else {
                throw APIError.unauthorized
            }
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }

        if let body = body {
            request.httpBody = body
        }

        return request
    }

    // MARK: - Generic Request

    public func request<T: Decodable>(
        endpoint: String,
        method: HTTPMethod = .get,
        body: Encodable? = nil,
        requiresAuth: Bool = true
    ) async throws -> T {
        let bodyData = try body.map { try JSONEncoder().encode($0) }
        let request = try buildRequest(
            endpoint: endpoint,
            method: method,
            body: bodyData,
            requiresAuth: requiresAuth
        )

        let (data, response) = try await session.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.invalidResponse
        }

        guard (200...299).contains(httpResponse.statusCode) else {
            throw APIError.httpError(statusCode: httpResponse.statusCode, data: data)
        }

        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        decoder.keyDecodingStrategy = .convertFromSnakeCase

        do {
            return try decoder.decode(T.self, from: data)
        } catch {
            throw APIError.decodingError(error)
        }
    }

    // MARK: - Authentication Endpoints

    public func login(email: String, password: String) async throws -> AuthResponse {
        let body = LoginRequest(email: email, password: password)
        let response: AuthResponse = try await request(
            endpoint: "/v1/auth/login",
            method: .post,
            body: body,
            requiresAuth: false
        )
        await setAuthToken(response.accessToken)
        return response
    }

    public func register(email: String, password: String, name: String) async throws -> AuthResponse {
        let body = RegisterRequest(email: email, password: password, name: name)
        let response: AuthResponse = try await request(
            endpoint: "/v1/auth/register",
            method: .post,
            body: body,
            requiresAuth: false
        )
        await setAuthToken(response.accessToken)
        return response
    }

    public func refreshToken(_ refreshToken: String) async throws -> AuthResponse {
        let body = RefreshTokenRequest(refreshToken: refreshToken)
        let response: AuthResponse = try await request(
            endpoint: "/v1/auth/refresh",
            method: .post,
            body: body,
            requiresAuth: false
        )
        await setAuthToken(response.accessToken)
        return response
    }

    public func logout() async throws {
        let _: EmptyResponse = try await request(
            endpoint: "/v1/auth/logout",
            method: .post
        )
        await setAuthToken(nil)
    }

    // MARK: - User Endpoints

    public func getCurrentUser() async throws -> User {
        return try await request(endpoint: "/v1/users/me")
    }

    public func updateUser(_ user: User) async throws -> User {
        return try await request(
            endpoint: "/v1/users/me",
            method: .put,
            body: user
        )
    }

    // MARK: - Child Endpoints

    public func getChildren() async throws -> [Child] {
        let response: ChildrenResponse = try await request(endpoint: "/v1/children")
        return response.children
    }

    public func getChild(id: String) async throws -> Child {
        return try await request(endpoint: "/v1/children/\(id)")
    }

    public func createChild(_ child: Child) async throws -> Child {
        return try await request(
            endpoint: "/v1/children",
            method: .post,
            body: child
        )
    }

    public func updateChild(_ child: Child) async throws -> Child {
        return try await request(
            endpoint: "/v1/children/\(child.id)",
            method: .put,
            body: child
        )
    }

    public func deleteChild(id: String) async throws {
        let _: EmptyResponse = try await request(
            endpoint: "/v1/children/\(id)",
            method: .delete
        )
    }

    // MARK: - Screen Time Endpoints

    public func getScreenTimeUsage(childId: String, startDate: Date, endDate: Date) async throws -> [ScreenTimeUsage] {
        let start = ISO8601DateFormatter().string(from: startDate)
        let end = ISO8601DateFormatter().string(from: endDate)
        let response: ScreenTimeResponse = try await request(
            endpoint: "/v1/screen-time/\(childId)?start=\(start)&end=\(end)"
        )
        return response.usage
    }

    public func submitScreenTimeUsage(_ usage: ScreenTimeUsage) async throws {
        let _: EmptyResponse = try await request(
            endpoint: "/v1/screen-time",
            method: .post,
            body: usage
        )
    }

    // MARK: - App Limits Endpoints

    public func getAppLimits(childId: String) async throws -> [AppTimeLimit] {
        let response: AppLimitsResponse = try await request(
            endpoint: "/v1/app-limits/\(childId)"
        )
        return response.limits
    }

    public func createAppLimit(_ limit: AppTimeLimit) async throws -> AppTimeLimit {
        return try await request(
            endpoint: "/v1/app-limits",
            method: .post,
            body: limit
        )
    }

    public func updateAppLimit(_ limit: AppTimeLimit) async throws -> AppTimeLimit {
        return try await request(
            endpoint: "/v1/app-limits/\(limit.id)",
            method: .put,
            body: limit
        )
    }

    public func deleteAppLimit(id: String) async throws {
        let _: EmptyResponse = try await request(
            endpoint: "/v1/app-limits/\(id)",
            method: .delete
        )
    }

    // MARK: - Request Endpoints

    public func getRequests(childId: String? = nil, status: RequestStatus? = nil) async throws -> [ChildRequest] {
        var endpoint = "/v1/requests"
        var queryItems: [String] = []
        if let childId = childId {
            queryItems.append("childId=\(childId)")
        }
        if let status = status {
            queryItems.append("status=\(status.rawValue)")
        }
        if !queryItems.isEmpty {
            endpoint += "?" + queryItems.joined(separator: "&")
        }

        let response: RequestsResponse = try await request(endpoint: endpoint)
        return response.requests
    }

    public func createRequest(_ request: ChildRequest) async throws -> ChildRequest {
        return try await self.request(
            endpoint: "/v1/requests",
            method: .post,
            body: request
        )
    }

    public func respondToRequest(id: String, response: ParentResponse) async throws -> ChildRequest {
        return try await self.request(
            endpoint: "/v1/requests/\(id)/respond",
            method: .post,
            body: response
        )
    }

    // MARK: - Location Endpoints

    public func submitLocation(_ location: LocationData) async throws {
        let _: EmptyResponse = try await request(
            endpoint: "/v1/locations",
            method: .post,
            body: location
        )
    }

    public func getLocationHistory(childId: String, startDate: Date, endDate: Date) async throws -> [LocationData] {
        let start = ISO8601DateFormatter().string(from: startDate)
        let end = ISO8601DateFormatter().string(from: endDate)
        let response: LocationHistoryResponse = try await request(
            endpoint: "/v1/locations/\(childId)?start=\(start)&end=\(end)"
        )
        return response.locations
    }

    public func getGeofences(childId: String) async throws -> [Geofence] {
        let response: GeofencesResponse = try await request(
            endpoint: "/v1/geofences/\(childId)"
        )
        return response.geofences
    }

    public func createGeofence(_ geofence: Geofence) async throws -> Geofence {
        return try await request(
            endpoint: "/v1/geofences",
            method: .post,
            body: geofence
        )
    }

    public func updateGeofence(_ geofence: Geofence) async throws -> Geofence {
        return try await request(
            endpoint: "/v1/geofences/\(geofence.id)",
            method: .put,
            body: geofence
        )
    }

    public func deleteGeofence(id: String) async throws {
        let _: EmptyResponse = try await request(
            endpoint: "/v1/geofences/\(id)",
            method: .delete
        )
    }

    public func submitSOSAlert(_ alert: SOSAlert) async throws {
        let _: EmptyResponse = try await request(
            endpoint: "/v1/sos",
            method: .post,
            body: alert
        )
    }

    // MARK: - Content Filter Endpoints

    public func getContentFilter(childId: String) async throws -> ContentFilterConfig {
        return try await request(endpoint: "/v1/content-filters/\(childId)")
    }

    public func updateContentFilter(_ config: ContentFilterConfig) async throws -> ContentFilterConfig {
        return try await request(
            endpoint: "/v1/content-filters/\(config.childId)",
            method: .put,
            body: config
        )
    }

    public func submitBlockedAttempt(_ attempt: BlockedAttempt) async throws {
        let _: EmptyResponse = try await request(
            endpoint: "/v1/blocked-attempts",
            method: .post,
            body: attempt
        )
    }

    public func getBlockedAttempts(childId: String) async throws -> [BlockedAttempt] {
        let response: BlockedAttemptsResponse = try await request(
            endpoint: "/v1/blocked-attempts/\(childId)"
        )
        return response.attempts
    }

    // MARK: - Alert Endpoints

    public func getAlerts(childId: String? = nil, isRead: Bool? = nil) async throws -> [Alert] {
        var endpoint = "/v1/alerts"
        var queryItems: [String] = []
        if let childId = childId {
            queryItems.append("childId=\(childId)")
        }
        if let isRead = isRead {
            queryItems.append("isRead=\(isRead)")
        }
        if !queryItems.isEmpty {
            endpoint += "?" + queryItems.joined(separator: "&")
        }

        let response: AlertsResponse = try await request(endpoint: endpoint)
        return response.alerts
    }

    public func markAlertAsRead(id: String) async throws {
        let _: EmptyResponse = try await request(
            endpoint: "/v1/alerts/\(id)/read",
            method: .post
        )
    }

    // MARK: - Report Endpoints

    public func generateReport(childId: String, type: ReportType, startDate: Date, endDate: Date) async throws -> ActivityReport {
        let body = GenerateReportRequest(
            childId: childId,
            reportType: type,
            startDate: startDate,
            endDate: endDate
        )
        return try await request(
            endpoint: "/v1/reports",
            method: .post,
            body: body
        )
    }

    public func getReports(childId: String) async throws -> [ActivityReport] {
        let response: ReportsResponse = try await request(
            endpoint: "/v1/reports/\(childId)"
        )
        return response.reports
    }
}

// MARK: - Supporting Types

public enum HTTPMethod: String {
    case get = "GET"
    case post = "POST"
    case put = "PUT"
    case patch = "PATCH"
    case delete = "DELETE"
}

public enum APIError: LocalizedError {
    case unauthorized
    case invalidResponse
    case httpError(statusCode: Int, data: Data)
    case decodingError(Error)
    case networkError(Error)

    public var errorDescription: String? {
        switch self {
        case .unauthorized:
            return "Authentication required"
        case .invalidResponse:
            return "Invalid server response"
        case .httpError(let code, _):
            return "Server error (\(code))"
        case .decodingError:
            return "Failed to process server response"
        case .networkError(let error):
            return "Network error: \(error.localizedDescription)"
        }
    }
}

// MARK: - Request/Response Models

private struct LoginRequest: Codable {
    let email: String
    let password: String
}

private struct RegisterRequest: Codable {
    let email: String
    let password: String
    let name: String
}

private struct RefreshTokenRequest: Codable {
    let refreshToken: String
}

public struct AuthResponse: Codable {
    public let accessToken: String
    public let refreshToken: String
    public let expiresIn: Int
    public let user: User
}

private struct EmptyResponse: Codable {}

private struct ChildrenResponse: Codable {
    let children: [Child]
}

private struct ScreenTimeResponse: Codable {
    let usage: [ScreenTimeUsage]
}

private struct AppLimitsResponse: Codable {
    let limits: [AppTimeLimit]
}

private struct RequestsResponse: Codable {
    let requests: [ChildRequest]
}

private struct LocationHistoryResponse: Codable {
    let locations: [LocationData]
}

private struct GeofencesResponse: Codable {
    let geofences: [Geofence]
}

private struct BlockedAttemptsResponse: Codable {
    let attempts: [BlockedAttempt]
}

private struct AlertsResponse: Codable {
    let alerts: [Alert]
}

private struct ReportsResponse: Codable {
    let reports: [ActivityReport]
}

private struct GenerateReportRequest: Codable {
    let childId: String
    let reportType: ReportType
    let startDate: Date
    let endDate: Date
}
