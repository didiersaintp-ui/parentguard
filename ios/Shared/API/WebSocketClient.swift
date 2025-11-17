//
//  WebSocketClient.swift
//  ParentGuard Shared
//
//  Created by ParentGuard Team
//  Copyright © 2025 ParentGuard. All rights reserved.
//

import Foundation
import Combine

/// WebSocket client for real-time updates
public actor WebSocketClient {
    public static let shared = WebSocketClient()

    private var webSocketTask: URLSessionWebSocketTask?
    private var isConnected = false
    private let messageSubject = PassthroughSubject<WebSocketMessage, Never>()

    public var messages: AnyPublisher<WebSocketMessage, Never> {
        messageSubject.eraseToAnyPublisher()
    }

    private init() {}

    public func connect(authToken: String) async {
        guard !isConnected else { return }

        #if DEBUG
        let url = URL(string: "wss://api-dev.parentguard.app/ws")!
        #else
        let url = URL(string: "wss://api.parentguard.app/ws")!
        #endif

        var request = URLRequest(url: url)
        request.setValue("Bearer \(authToken)", forHTTPHeaderField: "Authorization")

        let session = URLSession(configuration: .default)
        webSocketTask = session.webSocketTask(with: request)
        webSocketTask?.resume()
        isConnected = true

        await startReceiving()
    }

    public func disconnect() {
        webSocketTask?.cancel(with: .goingAway, reason: nil)
        webSocketTask = nil
        isConnected = false
    }

    public func send(_ message: WebSocketMessage) async throws {
        guard let task = webSocketTask else {
            throw WebSocketError.notConnected
        }

        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        let data = try encoder.encode(message)
        let string = String(data: data, encoding: .utf8)!

        try await task.send(.string(string))
    }

    private func startReceiving() async {
        guard let task = webSocketTask else { return }

        do {
            while isConnected {
                let message = try await task.receive()

                switch message {
                case .string(let text):
                    await handleMessage(text)
                case .data(let data):
                    if let text = String(data: data, encoding: .utf8) {
                        await handleMessage(text)
                    }
                @unknown default:
                    break
                }
            }
        } catch {
            isConnected = false
            // Attempt reconnection after delay
            try? await Task.sleep(nanoseconds: 5_000_000_000) // 5 seconds
            if let token = await APIClient.shared.getAuthToken() {
                await connect(authToken: token)
            }
        }
    }

    private func handleMessage(_ text: String) async {
        guard let data = text.data(using: .utf8) else { return }

        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601

        do {
            let message = try decoder.decode(WebSocketMessage.self, from: data)
            messageSubject.send(message)
        } catch {
            print("Failed to decode WebSocket message: \(error)")
        }
    }
}

public enum WebSocketError: LocalizedError {
    case notConnected
    case sendFailed(Error)

    public var errorDescription: String? {
        switch self {
        case .notConnected:
            return "WebSocket not connected"
        case .sendFailed(let error):
            return "Failed to send message: \(error.localizedDescription)"
        }
    }
}

// MARK: - WebSocket Messages

public struct WebSocketMessage: Codable {
    public let type: MessageType
    public let payload: MessagePayload
    public let timestamp: Date

    public init(type: MessageType, payload: MessagePayload, timestamp: Date = Date()) {
        self.type = type
        self.payload = payload
        self.timestamp = timestamp
    }
}

public enum MessageType: String, Codable {
    case deviceStatusUpdate = "device_status_update"
    case newRequest = "new_request"
    case requestResponse = "request_response"
    case newAlert = "new_alert"
    case screenTimeUpdate = "screen_time_update"
    case locationUpdate = "location_update"
    case policyUpdate = "policy_update"
}

public enum MessagePayload: Codable {
    case deviceStatus(DeviceStatusPayload)
    case request(ChildRequest)
    case alert(Alert)
    case screenTime(ScreenTimeUsage)
    case location(LocationData)
    case policy(PolicyUpdate)

    enum CodingKeys: String, CodingKey {
        case type
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()

        if let device = try? container.decode(DeviceStatusPayload.self) {
            self = .deviceStatus(device)
        } else if let request = try? container.decode(ChildRequest.self) {
            self = .request(request)
        } else if let alert = try? container.decode(Alert.self) {
            self = .alert(alert)
        } else if let screenTime = try? container.decode(ScreenTimeUsage.self) {
            self = .screenTime(screenTime)
        } else if let location = try? container.decode(LocationData.self) {
            self = .location(location)
        } else if let policy = try? container.decode(PolicyUpdate.self) {
            self = .policy(policy)
        } else {
            throw DecodingError.dataCorruptedError(
                in: container,
                debugDescription: "Unable to decode MessagePayload"
            )
        }
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()

        switch self {
        case .deviceStatus(let payload):
            try container.encode(payload)
        case .request(let request):
            try container.encode(request)
        case .alert(let alert):
            try container.encode(alert)
        case .screenTime(let usage):
            try container.encode(usage)
        case .location(let location):
            try container.encode(location)
        case .policy(let update):
            try container.encode(update)
        }
    }
}

public struct DeviceStatusPayload: Codable {
    public let childId: String
    public let deviceId: String
    public let isOnline: Bool
    public let batteryLevel: Double?
    public let lastSeen: Date

    public init(childId: String, deviceId: String, isOnline: Bool, batteryLevel: Double? = nil, lastSeen: Date = Date()) {
        self.childId = childId
        self.deviceId = deviceId
        self.isOnline = isOnline
        self.batteryLevel = batteryLevel
        self.lastSeen = lastSeen
    }
}

public struct PolicyUpdate: Codable {
    public let childId: String
    public let updateType: String
    public let timestamp: Date

    public init(childId: String, updateType: String, timestamp: Date = Date()) {
        self.childId = childId
        self.updateType = updateType
        self.timestamp = timestamp
    }
}
