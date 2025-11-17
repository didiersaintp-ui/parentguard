# Screen Time API Implementation Guide

## Overview

The Screen Time API (introduced in iOS 15, enhanced in iOS 16+) allows apps to monitor and restrict device usage. ParentGuard uses three main frameworks:

1. **FamilyControls** - Authorization and permissions
2. **DeviceActivity** - Monitoring and usage tracking
3. **ManagedSettings** - Applying restrictions

## Architecture

```
┌─────────────────────────────────────────────────┐
│         ParentGuard Child App                   │
│                                                  │
│  ┌────────────────┐      ┌──────────────────┐  │
│  │ScreenTimeManager│─────▶│ Authorization    │  │
│  │                 │      │ Center          │  │
│  └────────────────┘      └──────────────────┘  │
│         │                                        │
│         │                                        │
│         ▼                                        │
│  ┌────────────────┐      ┌──────────────────┐  │
│  │ DeviceActivity │      │ ManagedSettings  │  │
│  │ Monitor        │      │ Store            │  │
│  └────────────────┘      └──────────────────┘  │
│         │                        │              │
│         │                        │              │
└─────────┼────────────────────────┼──────────────┘
          │                        │
          ▼                        ▼
    ┌──────────────────────────────────┐
    │        iOS System                │
    │  ┌────────────────────────────┐  │
    │  │  Screen Time Framework     │  │
    │  │  - Usage Monitoring        │  │
    │  │  - App Blocking            │  │
    │  │  - Shield Configuration    │  │
    │  └────────────────────────────┘  │
    └──────────────────────────────────┘
```

## 1. FamilyControls - Authorization

### Setup

Add capability in Xcode:
- Target → Signing & Capabilities → + Capability → Family Controls

### Request Authorization

```swift
import FamilyControls

// In app initialization
Task {
    do {
        try await AuthorizationCenter.shared.requestAuthorization(for: .individual)
        print("Authorization granted")
    } catch {
        print("Authorization failed: \(error)")
    }
}
```

### Check Authorization Status

```swift
let status = AuthorizationCenter.shared.authorizationStatus

switch status {
case .notDetermined:
    // Haven't requested yet
    print("Not requested")

case .denied:
    // User denied
    print("Denied - show explanation")

case .approved:
    // Ready to use API
    print("Approved!")

@unknown default:
    break
}
```

### Individual vs Family Mode

**Individual Mode** (iOS 16+, recommended):
```swift
try await AuthorizationCenter.shared.requestAuthorization(for: .individual)
```

Benefits:
- Works without Family Sharing
- User authenticates with Face ID/Touch ID
- Can be used for self-control or parental control
- Simpler setup process

**Family Mode** (Legacy):
```swift
try await AuthorizationCenter.shared.requestAuthorization(for: .family)
```

Requirements:
- Requires Family Sharing to be set up
- Child account must be in family
- More complex setup

## 2. DeviceActivity - Monitoring

### Overview

DeviceActivity framework tracks app usage, notifications, and device pickups. Monitoring happens through an extension (not in main app).

### Create DeviceActivity Extension

1. File → New → Target → Device Activity Monitor Extension
2. Name: `ParentGuardMonitor`
3. Add to ParentGuard Child target

### Implementation

**DeviceActivityMonitor.swift** (in extension):

```swift
import DeviceActivity
import ManagedSettings

class ParentGuardMonitor: DeviceActivityMonitor {

    let store = ManagedSettingsStore()

    // Called when monitoring interval starts
    override func intervalDidStart(for activity: DeviceActivityName) {
        super.intervalDidStart(for: activity)
        print("Monitoring started: \(activity)")
    }

    // Called when monitoring interval ends
    override func intervalDidEnd(for activity: DeviceActivityName) {
        super.intervalDidEnd(for: activity)
        print("Monitoring ended: \(activity)")

        // This is where you'd typically remove restrictions
        // that were set during the interval
    }

    // Called when event threshold is reached (e.g., time limit)
    override func eventDidReachThreshold(
        _ event: DeviceActivityEvent.Name,
        activity: DeviceActivityName
    ) {
        super.eventDidReachThreshold(event, activity: activity)
        print("Threshold reached for event: \(event)")

        // Apply restrictions when limit is reached
        applyRestrictions()
    }

    // Called when warning threshold is reached (e.g., 5 min warning)
    override func eventWillReachThresholdWarning(
        _ event: DeviceActivityEvent.Name,
        activity: DeviceActivityName
    ) {
        super.eventWillReachThresholdWarning(event, activity: activity)
        print("Warning: approaching threshold")

        // Show warning notification
        showWarningNotification()
    }

    private func applyRestrictions() {
        // Block apps when limit is reached
        // Implementation in ManagedSettings section below
    }

    private func showWarningNotification() {
        // Trigger local notification
        // Notifications must be handled in main app
    }
}
```

### Starting Monitoring

**In main app**:

```swift
import DeviceActivity

let center = DeviceActivityCenter()

// Define the schedule (e.g., daily from midnight to midnight)
let schedule = DeviceActivitySchedule(
    intervalStart: DateComponents(hour: 0, minute: 0),
    intervalEnd: DateComponents(hour: 23, minute: 59),
    repeats: true
)

// Define events (e.g., when 2 hours of social media is reached)
let event = DeviceActivityEvent(
    applications: socialMediaApps, // ApplicationTokens
    threshold: DateComponents(hour: 2) // 2 hour limit
)

let eventName = DeviceActivityEvent.Name("socialMediaLimit")

do {
    try center.startMonitoring(
        .daily,
        during: schedule,
        events: [eventName: event]
    )
    print("Monitoring started")
} catch {
    print("Failed to start monitoring: \(error)")
}
```

### Selecting Apps

Use `FamilyActivityPicker` to let users select apps:

```swift
import FamilyControls
import SwiftUI

struct AppSelectionView: View {
    @State private var selection = FamilyActivitySelection()
    @State private var isPresented = false

    var body: some View {
        Button("Select Apps") {
            isPresented = true
        }
        .familyActivityPicker(
            isPresented: $isPresented,
            selection: $selection
        )
        .onChange(of: selection) { newSelection in
            // newSelection.applicationTokens contains selected apps
            print("Selected apps: \(newSelection.applicationTokens)")
        }
    }
}
```

## 3. ManagedSettings - Restrictions

### Overview

ManagedSettings framework applies restrictions like blocking apps or websites.

### Setup

```swift
import ManagedSettings

let store = ManagedSettingsStore()
```

### Block Apps

```swift
// Block specific applications
store.shield.applications = Set(appTokens)

// Block app categories
store.shield.applicationCategories = .specific(categoryTokens)

// Block websites
store.shield.webDomains = Set(domainTokens)
```

### Shield Configuration

Customize the blocking screen:

```swift
import ManagedSettings
import ManagedSettingsUI

// In main app
class ShieldConfigurationProvider: ShieldConfigurationDataSource {

    override func configuration(
        shielding application: Application
    ) -> ShieldConfiguration {
        // Customize blocking screen for apps
        ShieldConfiguration(
            backgroundBlurStyle: .systemMaterial,
            backgroundColor: .systemBackground,
            icon: .init(systemName: "hourglass"),
            title: ShieldConfiguration.Label(
                text: "Time Limit Reached",
                color: .label
            ),
            subtitle: ShieldConfiguration.Label(
                text: "You've reached your limit for \(application.localizedDisplayName ?? "this app")",
                color: .secondaryLabel
            ),
            primaryButtonLabel: ShieldConfiguration.Label(
                text: "Request More Time",
                color: .systemBlue
            ),
            primaryButtonBackgroundColor: .systemBlue
        )
    }

    override func configuration(
        shielding webDomain: WebDomain
    ) -> ShieldConfiguration {
        // Customize blocking screen for websites
        ShieldConfiguration(
            title: ShieldConfiguration.Label(text: "Website Blocked"),
            subtitle: ShieldConfiguration.Label(text: webDomain.domain)
        )
    }

    override func configuration(
        shielding category: ActivityCategory
    ) -> ShieldConfiguration {
        // Customize blocking screen for categories
        ShieldConfiguration(
            title: ShieldConfiguration.Label(text: "Category Blocked")
        )
    }
}
```

### Handle Shield Actions

```swift
import ManagedSettings

class ShieldActionHandler: ShieldActionDelegate {

    override func handle(
        action: ShieldAction,
        for application: Application,
        completionHandler: @escaping (ShieldActionResponse) -> Void
    ) {
        switch action {
        case .primaryButtonPressed:
            // User tapped "Request More Time"
            showRequestFlow(for: application)
            completionHandler(.close)

        case .secondaryButtonPressed:
            // User tapped secondary button
            completionHandler(.defer)

        @unknown default:
            completionHandler(.defer)
        }
    }
}
```

## 4. Complete Implementation

### ScreenTimeManager.swift

```swift
import Foundation
import FamilyControls
import DeviceActivity
import ManagedSettings

@MainActor
class ScreenTimeManager: ObservableObject {
    static let shared = ScreenTimeManager()

    @Published var isAuthorized = false
    private let center = DeviceActivityCenter()
    private let store = ManagedSettingsStore()

    func requestAuthorization() async throws {
        try await AuthorizationCenter.shared.requestAuthorization(for: .individual)
        checkAuthorization()
    }

    func checkAuthorization() {
        isAuthorized = AuthorizationCenter.shared.authorizationStatus == .approved
    }

    func applyLimits(_ limits: [AppTimeLimit]) async {
        guard isAuthorized else { return }

        // Clear existing restrictions
        store.clearAllSettings()

        for limit in limits {
            guard limit.isEnabled else { continue }

            // Create schedule
            let schedule = DeviceActivitySchedule(
                intervalStart: DateComponents(hour: 0, minute: 0),
                intervalEnd: DateComponents(hour: 23, minute: 59),
                repeats: true
            )

            // Get app selection
            guard let apps = getApps(for: limit) else { continue }

            // Create event for threshold
            let event = DeviceActivityEvent(
                applications: apps,
                threshold: DateComponents(second: Int(limit.duration))
            )

            let eventName = DeviceActivityEvent.Name("limit_\(limit.id)")
            let activityName = DeviceActivityName("activity_\(limit.id)")

            // Start monitoring
            do {
                try center.startMonitoring(
                    activityName,
                    during: schedule,
                    events: [eventName: event]
                )
            } catch {
                print("Failed to start monitoring: \(error)")
            }
        }
    }

    func blockApps(_ apps: Set<ApplicationToken>) {
        store.shield.applications = apps
    }

    func unblockAllApps() {
        store.clearAllSettings()
    }

    private func getApps(for limit: AppTimeLimit) -> Set<ApplicationToken>? {
        // In real implementation, you'd fetch this from storage
        // This requires user selection via FamilyActivityPicker
        return nil
    }
}
```

## 5. Data Synchronization

### Challenge

Screen Time data lives in the extension, but the main app needs access. Communication methods:

#### App Groups

Share data between app and extension:

**Entitlements**:
```xml
<key>com.apple.security.application-groups</key>
<array>
    <string>group.app.parentguard.child</string>
</array>
```

**Extension** (write data):
```swift
let sharedDefaults = UserDefaults(suiteName: "group.app.parentguard.child")
sharedDefaults?.set(usage Data, forKey: "screenTimeUsage")
```

**Main App** (read data):
```swift
let sharedDefaults = UserDefaults(suiteName: "group.app.parentguard.child")
let usageData = sharedDefaults?.data(forKey: "screenTimeUsage")
```

#### Notifications

Extension triggers local notification, app handles it:

**Extension**:
```swift
import UserNotifications

let content = UNMutableNotificationContent()
content.title = "Time Limit Reached"
content.body = "2 hours of social media"
content.userInfo = ["eventId": "socialMediaLimit"]

let request = UNNotificationRequest(
    identifier: UUID().uuidString,
    content: content,
    trigger: nil
)

UNUserNotificationCenter.current().add(request)
```

**Main App**:
```swift
func userNotificationCenter(
    _ center: UNUserNotificationCenter,
    didReceive response: UNNotificationResponse
) async {
    let eventId = response.notification.request.content.userInfo["eventId"] as? String
    // Handle the event
}
```

## 6. Testing

### Testing on Simulator

⚠️ **Screen Time API does NOT work in simulator**. You must test on a physical device.

### Testing on Device

1. Install app on physical iPhone/iPad (iOS 16+)
2. Trigger authorization dialog
3. Authenticate with Face ID/Touch ID
4. Set short time limits for testing (e.g., 1 minute)
5. Use test apps to trigger limits
6. Verify blocking works

### Debugging

**Check authorization**:
```swift
print("Status: \(AuthorizationCenter.shared.authorizationStatus)")
```

**Check if monitoring is active**:
```swift
let activities = DeviceActivityCenter().activities
print("Active activities: \(activities)")
```

**View extension logs**:
```bash
# In Console.app, filter for your extension
# Extension logs appear separately from main app
```

## 7. Common Issues

### Authorization Keeps Failing

**Problem**: User taps "Don't Allow" repeatedly

**Solution**:
- Reset Screen Time authorization: Settings → Screen Time → Turn Off → Turn On
- Uninstall and reinstall app
- Explain clearly why permission is needed

### Monitoring Not Triggering

**Problem**: Events don't fire when expected

**Checklist**:
- [ ] Authorization status is `.approved`
- [ ] Schedule dates are correct (check time zones)
- [ ] App tokens are valid (not empty)
- [ ] Threshold is set correctly
- [ ] Monitoring was actually started (check for errors)

### Extension Not Running

**Problem**: DeviceActivityMonitor callbacks never called

**Solution**:
- Verify extension is included in build
- Check extension's Info.plist is configured
- Ensure extension principal class is set correctly
- Look for extension crashes in Console.app

### Apps Not Blocking

**Problem**: ManagedSettings not applying shield

**Checklist**:
- [ ] App tokens are correct
- [ ] Shield is actually set: `store.shield.applications`
- [ ] No conflicting settings clearing shield
- [ ] Device is not in DND or low power mode (can affect shields)

## 8. Best Practices

### Battery Optimization

- Use `intervalStart` and `intervalEnd` wisely
- Don't monitor 24/7 unnecessarily
- Batch updates when possible

### User Experience

- Clear explanations before requesting authorization
- Meaningful shield messages
- Grace periods before blocking (warnings)
- Easy request/appeal process

### Privacy

- Only collect necessary usage data
- Explain data usage clearly
- Give users control over data
- Don't share usage data with third parties

### Performance

- Cache app tokens (don't recreate constantly)
- Use app groups efficiently
- Minimize extension processing time
- Clean up old monitoring activities

## 9. Resources

- WWDC 2021: Meet the Screen Time API
  https://developer.apple.com/videos/play/wwdc2021/10123/

- WWDC 2022: What's new in Screen Time API
  https://developer.apple.com/videos/play/wwdc2022/110336/

- FamilyControls Documentation
  https://developer.apple.com/documentation/familycontrols

- DeviceActivity Documentation
  https://developer.apple.com/documentation/deviceactivity

- ManagedSettings Documentation
  https://developer.apple.com/documentation/managedsettings

---

**Last Updated**: November 17, 2025
