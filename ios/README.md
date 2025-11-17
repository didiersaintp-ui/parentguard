# ParentGuard iOS Applications

## Overview

ParentGuard is a comprehensive parental control platform for iOS with two applications:

1. **ParentGuard Parent** - Parent-facing monitoring and control app
2. **ParentGuard Child** - Child-facing agent with Screen Time API integration

## Requirements

- **Xcode**: 15.0+
- **iOS**: 16.0+
- **Swift**: 5.9+
- **macOS**: 13.0+ (for development)

## Project Structure

```
ios/
├── ParentGuard-Parent/          # Parent app
│   ├── App/                     # App entry point
│   ├── Features/                # Feature modules
│   │   ├── Auth/                # Authentication
│   │   ├── Dashboard/           # Dashboard & overview
│   │   ├── Requests/            # Request management
│   │   ├── AppLimits/           # App time limits
│   │   ├── Location/            # Location tracking
│   │   ├── ContentFiltering/    # Web filtering
│   │   ├── Reports/             # Analytics & reports
│   │   └── Settings/            # Settings
│   ├── Common/                  # Shared utilities
│   ├── Resources/               # Assets & configs
│   └── Tests/                   # Unit & UI tests
├── ParentGuard-Child/           # Child agent app
│   ├── App/                     # App entry point
│   ├── Features/                # Feature modules
│   │   ├── Pairing/             # Device pairing
│   │   ├── ScreenTime/          # Screen Time API integration
│   │   ├── SafeBrowser/         # Safe web browser
│   │   ├── Requests/            # Request flow
│   │   ├── Location/            # Location tracking
│   │   └── TamperDetection/     # Security checks
│   ├── Common/                  # Shared utilities
│   ├── Resources/               # Assets & configs
│   └── Tests/                   # Unit & UI tests
└── Shared/                      # Shared between apps
    ├── Models/                  # Data models
    ├── API/                     # Network layer
    └── Extensions/              # Utilities
```

## Features

### Parent App

- **Authentication**: OAuth2, Sign in with Apple, biometric auth
- **Dashboard**: Real-time family overview, usage stats, alerts
- **Request Management**: Approve/reject child requests with one tap
- **App Limits**: Daily/weekly limits, downtime schedules
- **Content Filtering**: Safe browsing, category blocking, URL whitelist/blacklist
- **Location**: Live tracking, geofencing, SOS alerts
- **Reports**: Daily/weekly/monthly analytics, exportable reports
- **Settings**: Family management, notifications, subscription

### Child App

- **Pairing**: QR code or code-based device pairing
- **Screen Time Integration**: Full Apple Screen Time API support
  - FamilyControls for authorization
  - DeviceActivity for monitoring
  - ManagedSettings for restrictions
- **Safe Browser**: WKWebView with content blocking
- **Request Flow**: Request more time, app unlock, URL access
- **Location**: Background tracking, SOS button
- **Tamper Detection**: Jailbreak, VPN, time manipulation detection
- **Enforcement**: Blocking UI, countdown timers, motivational messages

## Setup Instructions

### 1. Prerequisites

```bash
# Install Xcode from App Store
xcode-select --install

# Install CocoaPods (if needed)
sudo gem install cocoapods
```

### 2. Configuration

1. Open `ParentGuard.xcworkspace` in Xcode
2. Update bundle identifiers:
   - Parent: `app.parentguard.parent`
   - Child: `app.parentguard.child`
3. Configure signing & capabilities:
   - Select your development team
   - Enable required capabilities (see Entitlements section)

### 3. Entitlements & Capabilities

#### Parent App Required Capabilities:

- App Groups: `group.app.parentguard`
- Keychain Sharing
- Associated Domains (for deep links)
- Push Notifications

#### Child App Required Capabilities:

- **Family Controls** (Critical - requires special approval)
- **Device Activity** (Critical)
- **Managed Settings** (Critical)
- App Groups: `group.app.parentguard.child`
- Keychain Sharing
- Background Modes:
  - Location updates
  - Background fetch
  - Remote notifications
- Push Notifications

### 4. Screen Time API Setup

The Child app requires special Screen Time API entitlements:

1. In Xcode, select ParentGuard Child target
2. Go to Signing & Capabilities
3. Add "Family Controls" capability
4. Add "Device Activity" capability
5. Add "Managed Settings" capability

**IMPORTANT**: These entitlements require approval from Apple. Submit a request at:
https://developer.apple.com/contact/request/family-controls-distribution

Include in your request:
- Use case: Parental control application
- How you'll protect user privacy
- Your app's privacy policy

### 5. Backend Configuration

Update API endpoints in `Shared/API/APIClient.swift`:

```swift
// Development
private let baseURL = URL(string: "https://api-dev.parentguard.app")!

// Production
private let baseURL = URL(string: "https://api.parentguard.app")!
```

### 6. Build & Run

```bash
# Parent App
1. Select "ParentGuard Parent" scheme
2. Choose simulator or device
3. Press Cmd+R to run

# Child App
1. Select "ParentGuard Child" scheme
2. Choose simulator or device
3. Press Cmd+R to run
```

## Testing

### Unit Tests

```bash
# Run all unit tests
xcodebuild test -workspace ParentGuard.xcworkspace -scheme "ParentGuard Parent" -destination 'platform=iOS Simulator,name=iPhone 15 Pro'

xcodebuild test -workspace ParentGuard.xcworkspace -scheme "ParentGuard Child" -destination 'platform=iOS Simulator,name=iPhone 15 Pro'
```

### UI Tests

```bash
# Run UI tests
xcodebuild test -workspace ParentGuard.xcworkspace -scheme "ParentGuard Parent UI Tests" -destination 'platform=iOS Simulator,name=iPhone 15 Pro'
```

## Architecture

### MVVM with Combine

- **Models**: Codable structs in `/Shared/Models`
- **Views**: SwiftUI views in `/Features/*/View`
- **ViewModels**: ObservableObject classes with @Published properties
- **Networking**: Async/await with URLSession in `APIClient`
- **Storage**: Keychain for secure data, UserDefaults for preferences
- **Real-time**: WebSocket for live updates

### Screen Time API Integration

The Child app uses three main frameworks:

```swift
import FamilyControls    // Authorization
import DeviceActivity    // Monitoring
import ManagedSettings   // Restrictions
```

**Authorization Flow**:
```swift
// Request authorization
try await AuthorizationCenter.shared.requestAuthorization(for: .individual)

// Check status
let status = AuthorizationCenter.shared.authorizationStatus
```

**Monitoring Usage**:
```swift
// Implemented in DeviceActivityMonitor extension
// Tracks app usage automatically
```

**Applying Restrictions**:
```swift
let store = ManagedSettingsStore()
// Block specific apps
store.shield.applications = blockedApplications
```

## API Integration

### Authentication

```swift
// Login
let response = try await APIClient.shared.login(email: email, password: password)

// Store tokens in Keychain
try KeychainManager.shared.saveAuthToken(response.accessToken)
```

### WebSocket

```swift
// Connect for real-time updates
await WebSocketClient.shared.connect(authToken: token)

// Listen for messages
for await message in WebSocketClient.shared.messages.values {
    handleMessage(message)
}
```

## Privacy & Security

### Privacy Manifest

Both apps include `PrivacyInfo.xcprivacy` files declaring:
- Data collection purposes
- API usage reasons
- No tracking

### Security Features

- **Keychain**: Secure token storage
- **HTTPS**: All network requests use TLS
- **Certificate Pinning**: (Recommended for production)
- **Jailbreak Detection**: Child app monitors for tampering
- **VPN Detection**: Alerts parents if VPN is enabled

## Localization

Apps support multiple languages:

1. Add strings to `Localizable.strings`
2. Use `NSLocalizedString` in code
3. Export for translation: Product > Export for Localization

Currently supported:
- English (en)
- French (fr) - Ready to translate

## App Store Submission

### Preparation

1. **Screenshots**: Required for all device sizes
   - iPhone 6.7" (iPhone 15 Pro Max)
   - iPhone 6.5" (iPhone 14 Plus)
   - iPhone 5.5" (iPhone 8 Plus)
   - iPad Pro 12.9" (6th gen)

2. **App Privacy**: Complete privacy questionnaire
   - Data collection: Email, Name, Device ID, Location
   - Data use: App functionality only
   - No tracking or advertising

3. **App Review Information**:
   - Demo account credentials
   - Family Controls justification
   - Backend API documentation

### Metadata

**Parent App**:
- Category: Lifestyle / Utilities
- Age Rating: 4+
- Keywords: parental control, screen time, family, monitoring

**Child App**:
- Category: Utilities
- Age Rating: 4+
- Keywords: screen time, safe browsing, family

### Review Notes

```
This app uses the Screen Time API (Family Controls framework) to enable
parental control features. Parents can monitor and limit their children's
device usage with the child's consent.

Key Features:
- App time limits via Screen Time API
- Content filtering
- Location sharing (optional)
- Request/approval workflow

Privacy: All data is encrypted in transit and at rest. Location data is
only shared between family members with explicit consent.

Test Account:
Email: demo@parentguard.app
Password: [Provide test password]
```

## Known Limitations

### iOS Restrictions

1. **Cannot prevent app uninstall**: iOS doesn't allow apps to prevent their own uninstallation. Use education + backend monitoring.

2. **Screen Time API requires consent**: The authorization dialog requires Face ID/Touch ID confirmation.

3. **Background location requires justification**: Be specific about why always-on location is needed.

4. **VPN apps cannot be blocked**: System VPN settings are protected.

5. **Jailbreak detection is heuristic**: Not 100% reliable but covers common methods.

### Screen Time API Specifics

- **Individual mode**: Works without Family Sharing (iOS 16+)
- **Data sharing**: Usage data doesn't sync across devices by default
- **Extensions**: DeviceActivityMonitor runs in extension context

## Troubleshooting

### Family Controls Authorization Fails

```
Error: "Authorization denied"
```

**Solution**:
1. Reset Screen Time authorization:
   - Settings > Screen Time > [Your Device] > Turn Off Screen Time
   - Turn it back on
   - Re-run the app

### Build Errors

```
Error: "Missing entitlements"
```

**Solution**:
1. Ensure you've requested and received Family Controls entitlement from Apple
2. Check that entitlements file is included in build target
3. Verify bundle ID matches entitlement

### WebSocket Not Connecting

```
Error: "WebSocket connection failed"
```

**Solution**:
1. Check backend URL configuration
2. Verify SSL certificate (wss:// not ws://)
3. Check firewall/network settings

## Performance Optimization

### Battery Optimization

- Location updates: Use `significantLocationChanges` when possible
- Background tasks: Batch updates every 5 minutes
- WebSocket: Reconnect with exponential backoff

### Memory Management

- Use lazy loading for large lists
- Dispose of unused ViewModels
- Clear image cache periodically

## Contributing

### Code Style

- Follow Swift API Design Guidelines
- Use SwiftLint for consistency
- Document public APIs with DocC comments

### Pull Request Process

1. Create feature branch
2. Write tests
3. Update documentation
4. Submit PR with description

## Support

- Documentation: https://docs.parentguard.app
- Support: support@parentguard.app
- Developer Forum: https://community.parentguard.app

## License

Copyright © 2025 ParentGuard. All rights reserved.

## Version History

### 1.0.0 (2025-11-17)
- Initial release
- Parent app with full monitoring
- Child app with Screen Time API integration
- Real-time updates via WebSocket
- Comprehensive reporting

---

**Note**: This is a production-ready implementation. Before App Store submission:
1. Request Family Controls entitlement from Apple
2. Set up backend API
3. Configure push notification certificates
4. Complete App Store metadata
5. Create demo account for App Review
