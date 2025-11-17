//
//  LocationView.swift
//  ParentGuard Parent
//
//  Created by ParentGuard Team
//  Copyright © 2025 ParentGuard. All rights reserved.
//

import SwiftUI
import MapKit

struct LocationView: View {
    @StateObject private var viewModel = LocationViewModel()
    @State private var showingAddGeofence = false

    var body: some View {
        NavigationView {
            ZStack {
                // Map
                Map(coordinateRegion: $viewModel.region, annotationItems: viewModel.childLocations) { location in
                    MapAnnotation(coordinate: location.location.coordinate) {
                        ChildLocationPin(
                            name: location.childName,
                            color: location.color
                        )
                    }
                }
                .ignoresSafeArea()

                // Overlay
                VStack {
                    Spacer()

                    // Child List Card
                    if !viewModel.childLocations.isEmpty {
                        childrenCard
                    }

                    // Geofences Card
                    if !viewModel.geofences.isEmpty {
                        geofencesCard
                    }
                }
            }
            .navigationTitle("Location")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Menu {
                        Button {
                            showingAddGeofence = true
                        } label: {
                            Label("Add Geofence", systemImage: "mappin.circle")
                        }

                        Button {
                            Task {
                                await viewModel.refreshLocations()
                            }
                        } label: {
                            Label("Refresh", systemImage: "arrow.clockwise")
                        }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                    }
                }
            }
            .task {
                await viewModel.loadData()
            }
            .sheet(isPresented: $showingAddGeofence) {
                AddGeofenceView(viewModel: viewModel)
            }
        }
    }

    private var childrenCard: some View {
        VStack(spacing: 0) {
            ForEach(viewModel.childLocations) { item in
                HStack {
                    Circle()
                        .fill(item.color)
                        .frame(width: 12, height: 12)

                    VStack(alignment: .leading, spacing: 2) {
                        Text(item.childName)
                            .font(.subheadline)
                            .fontWeight(.medium)

                        Text(item.location.timestamp.relativeTimeString)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }

                    Spacer()

                    if let battery = item.location.batteryLevel {
                        HStack(spacing: 4) {
                            Image(systemName: "battery.100")
                                .font(.caption)
                            Text("\(Int(battery * 100))%")
                                .font(.caption)
                        }
                        .foregroundColor(.secondary)
                    }
                }
                .padding()
                .background(Color(.systemBackground))

                if item.id != viewModel.childLocations.last?.id {
                    Divider()
                }
            }
        }
        .cornerRadius(12)
        .shadow(radius: 5)
        .padding()
    }

    private var geofencesCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Geofences")
                .font(.headline)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(viewModel.geofences) { geofence in
                        GeofenceChip(geofence: geofence) {
                            viewModel.centerOnGeofence(geofence)
                        }
                    }
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(radius: 5)
        .padding()
    }
}

struct ChildLocationPin: View {
    let name: String
    let color: Color

    var body: some View {
        VStack(spacing: 4) {
            ZStack {
                Circle()
                    .fill(color)
                    .frame(width: 40, height: 40)
                    .shadow(radius: 3)

                Text(name.prefix(1))
                    .font(.headline)
                    .foregroundColor(.white)
            }

            Text(name)
                .font(.caption)
                .fontWeight(.medium)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(Color(.systemBackground))
                .cornerRadius(8)
                .shadow(radius: 2)
        }
    }
}

struct GeofenceChip: View {
    let geofence: Geofence
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 8) {
                Image(systemName: "mappin.circle.fill")
                    .foregroundColor(geofence.isActive ? .blue : .gray)

                VStack(alignment: .leading, spacing: 2) {
                    Text(geofence.name)
                        .font(.subheadline)
                        .fontWeight(.medium)

                    Text("\(Int(geofence.radius))m radius")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(Color(.systemGray6))
            .cornerRadius(20)
        }
        .buttonStyle(.plain)
    }
}

struct AddGeofenceView: View {
    @ObservedObject var viewModel: LocationViewModel
    @Environment(\.dismiss) var dismiss

    @State private var name = ""
    @State private var radius: Double = 100
    @State private var selectedChild: Child?
    @State private var region = MKCoordinateRegion()

    var body: some View {
        NavigationView {
            VStack {
                Map(coordinateRegion: $region, interactionModes: .all)
                    .frame(height: 300)
                    .cornerRadius(12)
                    .padding()

                Form {
                    Section("Geofence Details") {
                        TextField("Name", text: $name)

                        Picker("Child", selection: $selectedChild) {
                            ForEach(viewModel.childLocations) { item in
                                Text(item.childName).tag(item.child as Child?)
                            }
                        }

                        VStack(alignment: .leading) {
                            Text("Radius: \(Int(radius))m")
                                .font(.subheadline)

                            Slider(value: $radius, in: 50...1000, step: 50)
                        }
                    }
                }
            }
            .navigationTitle("Add Geofence")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") {
                        addGeofence()
                    }
                    .disabled(name.isEmpty || selectedChild == nil)
                }
            }
        }
    }

    private func addGeofence() {
        guard let child = selectedChild else { return }

        let geofence = Geofence(
            childId: child.id,
            name: name,
            latitude: region.center.latitude,
            longitude: region.center.longitude,
            radius: radius
        )

        Task {
            await viewModel.addGeofence(geofence)
            dismiss()
        }
    }
}

struct ChildLocationItem: Identifiable {
    let id: String
    let child: Child
    let childName: String
    let location: LocationData
    let color: Color

    init(child: Child, location: LocationData) {
        self.id = child.id
        self.child = child
        self.childName = child.name
        self.location = location
        self.color = Self.colorForChild(child.id)
    }

    private static func colorForChild(_ id: String) -> Color {
        let colors: [Color] = [.blue, .purple, .pink, .orange, .green, .red]
        let hash = abs(id.hashValue)
        return colors[hash % colors.count]
    }
}

@MainActor
class LocationViewModel: ObservableObject {
    @Published var childLocations: [ChildLocationItem] = []
    @Published var geofences: [Geofence] = []
    @Published var region = MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: 37.7749, longitude: -122.4194),
        span: MKCoordinateSpan(latitudeDelta: 0.1, longitudeDelta: 0.1)
    )

    private let apiClient = APIClient.shared
    private var children: [Child] = []

    func loadData() async {
        do {
            children = try await apiClient.getChildren()

            var locations: [ChildLocationItem] = []
            var allGeofences: [Geofence] = []

            for child in children {
                // Get latest location
                if let locationHistory = try? await apiClient.getLocationHistory(
                    childId: child.id,
                    startDate: Date().addingTimeInterval(-3600), // Last hour
                    endDate: Date()
                ), let latestLocation = locationHistory.last {
                    locations.append(ChildLocationItem(child: child, location: latestLocation))
                }

                // Get geofences
                if let childGeofences = try? await apiClient.getGeofences(childId: child.id) {
                    allGeofences.append(contentsOf: childGeofences)
                }
            }

            self.childLocations = locations
            self.geofences = allGeofences

            // Center map on first location
            if let first = locations.first {
                region = MKCoordinateRegion(
                    center: first.location.coordinate,
                    span: MKCoordinateSpan(latitudeDelta: 0.05, longitudeDelta: 0.05)
                )
            }
        } catch {
            // Handle error
        }
    }

    func refreshLocations() async {
        await loadData()
    }

    func centerOnGeofence(_ geofence: Geofence) {
        region = MKCoordinateRegion(
            center: geofence.coordinate,
            span: MKCoordinateSpan(latitudeDelta: 0.01, longitudeDelta: 0.01)
        )
    }

    func addGeofence(_ geofence: Geofence) async {
        do {
            let created = try await apiClient.createGeofence(geofence)
            geofences.append(created)
        } catch {
            // Handle error
        }
    }
}

#Preview {
    LocationView()
}
