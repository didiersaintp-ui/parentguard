//
//  LocationManager.swift
//  ParentGuard Child
//
//  Created by ParentGuard Team
//  Copyright © 2025 ParentGuard. All rights reserved.
//

import Foundation
import CoreLocation

@MainActor
class LocationManager: NSObject, ObservableObject {
    static let shared = LocationManager()

    @Published var isAuthorized = false
    @Published var currentLocation: CLLocation?
    @Published var isTracking = false

    private let locationManager = CLLocationManager()
    private let apiClient = APIClient.shared
    private var updateTimer: Timer?

    private override init() {
        super.init()
        locationManager.delegate = self
        locationManager.desiredAccuracy = kCLLocationAccuracyHundredMeters
        locationManager.allowsBackgroundLocationUpdates = true
        locationManager.pausesLocationUpdatesAutomatically = false

        checkAuthorization()
    }

    func checkAuthorization() {
        let status = locationManager.authorizationStatus

        switch status {
        case .authorizedAlways, .authorizedWhenInUse:
            isAuthorized = true
        case .notDetermined:
            isAuthorized = false
        case .denied, .restricted:
            isAuthorized = false
        @unknown default:
            isAuthorized = false
        }
    }

    func requestAuthorization() {
        locationManager.requestAlwaysAuthorization()
    }

    func startTracking() {
        guard isAuthorized else { return }

        locationManager.startUpdatingLocation()
        isTracking = true

        // Report location periodically
        updateTimer = Timer.scheduledTimer(withTimeInterval: 300, repeats: true) { [weak self] _ in
            Task { @MainActor in
                await self?.reportLocation()
            }
        }
    }

    func stopTracking() {
        locationManager.stopUpdatingLocation()
        isTracking = false

        updateTimer?.invalidate()
        updateTimer = nil
    }

    func reportLocation() async {
        guard let location = currentLocation,
              let childId = DeviceManager.shared.childId,
              let deviceId = DeviceManager.shared.deviceId else {
            return
        }

        let batteryLevel = UIDevice.current.batteryLevel
        let battery = batteryLevel >= 0 ? Double(batteryLevel) : nil

        let locationData = LocationData(
            childId: childId,
            deviceId: deviceId,
            latitude: location.coordinate.latitude,
            longitude: location.coordinate.longitude,
            accuracy: location.horizontalAccuracy,
            altitude: location.altitude,
            speed: location.speed >= 0 ? location.speed : nil,
            batteryLevel: battery
        )

        do {
            try await apiClient.submitLocation(locationData)
        } catch {
            print("Failed to report location: \(error)")
        }
    }

    deinit {
        stopTracking()
    }
}

extension LocationManager: CLLocationManagerDelegate {
    nonisolated func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        Task { @MainActor in
            checkAuthorization()
        }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        Task { @MainActor in
            if let location = locations.last {
                currentLocation = location
            }
        }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        print("Location error: \(error.localizedDescription)")
    }
}
