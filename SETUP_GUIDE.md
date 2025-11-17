# ParentGuard Setup Guide

Complete step-by-step guide to set up, build, and deploy ParentGuard applications.

## Table of Contents
1. [Development Environment Setup](#development-environment-setup)
2. [Project Configuration](#project-configuration)
3. [Backend API Setup](#backend-api-setup)
4. [Firebase Configuration](#firebase-configuration)
5. [Google Services Setup](#google-services-setup)
6. [Samsung Knox Setup](#samsung-knox-setup-optional)
7. [Building the Apps](#building-the-apps)
8. [Testing](#testing)
9. [Deployment](#deployment)

---

## Development Environment Setup

### 1. Install Required Software

#### Android Studio
```bash
# Download Android Studio Hedgehog (2023.1.1) or newer
# https://developer.android.com/studio

# After installation, open Android Studio and install:
- Android SDK Platform 34
- Android SDK Build-Tools 34
- Android SDK Platform-Tools
- Android Emulator
- Intel/AMD Hardware Accelerated Execution Manager (HAXM)
```

#### JDK 17
```bash
# macOS (using Homebrew)
brew install openjdk@17

# Ubuntu/Debian
sudo apt install openjdk-17-jdk

# Windows
# Download from: https://adoptium.net/

# Verify installation
java -version
# Should show: openjdk version "17.x.x"
```

#### Git
```bash
# macOS
brew install git

# Ubuntu/Debian
sudo apt install git

# Windows
# Download from: https://git-scm.com/
```

### 2. Clone Repository

```bash
git clone https://github.com/your-org/parentguard.git
cd parentguard
```

### 3. Open in Android Studio

1. Launch Android Studio
2. Select "Open an Existing Project"
3. Navigate to `parentguard` directory
4. Click "Open"
5. Wait for Gradle sync to complete

---

## Project Configuration

### 1. Update API Base URL

Edit `shared/build.gradle.kts`:

```kotlin
buildConfigField("String", "API_BASE_URL", "\"https://api.parentguard.app/v1/\"")
```

Replace with your actual backend API URL.

### 2. Configure Certificate Pinning

Edit `shared/src/main/java/com/parentguard/shared/network/NetworkModule.kt`:

```kotlin
fun provideCertificatePinner(): CertificatePinner {
    return CertificatePinner.Builder()
        .add("api.parentguard.app", "sha256/YOUR_ACTUAL_CERTIFICATE_HASH")
        .add("api.parentguard.app", "sha256/YOUR_BACKUP_CERTIFICATE_HASH")
        .build()
}
```

To get certificate hash:
```bash
openssl s_client -connect api.parentguard.app:443 | openssl x509 -pubkey -noout | openssl pkey -pubin -outform der | openssl dgst -sha256 -binary | openssl enc -base64
```

---

## Backend API Setup

ParentGuard requires a backend API. You can:

### Option 1: Use Existing Backend
If you have a backend API, ensure it implements endpoints matching `shared/src/main/java/com/parentguard/shared/network/ApiService.kt`

### Option 2: Deploy Sample Backend
```bash
# Clone backend repository (if provided)
git clone https://github.com/your-org/parentguard-backend.git

# Follow backend setup instructions
cd parentguard-backend
npm install
npm run build
npm start
```

### Required Endpoints

Your backend must implement:

**Authentication**
- `POST /auth/register`
- `POST /auth/login`
- `POST /auth/google`
- `POST /auth/refresh`
- `POST /auth/logout`

**Family Management**
- `GET /families/{id}`
- `POST /families`
- `PUT /families/{id}`

**Children & Devices**
- `GET /children/{id}`
- `POST /children`
- `POST /devices/pair`
- `GET /devices/{id}`

**Policies**
- `GET /policies/device/{deviceId}`
- `POST /policies`
- `PUT /policies/{id}`

**Usage & Location**
- `POST /usage/report`
- `GET /usage/weekly/{deviceId}`
- `POST /location/update`
- `GET /location/latest/{deviceId}`

**Requests & Alerts**
- `GET /requests/family/{familyId}`
- `POST /requests`
- `POST /requests/{id}/respond`
- `GET /alerts/unread/{familyId}`

---

## Firebase Configuration

### 1. Create Firebase Project

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Click "Add Project"
3. Enter project name: "ParentGuard"
4. Enable Google Analytics (optional)
5. Create project

### 2. Add Android Apps

#### Parent App
1. In Firebase Console, click "Add app" → Android
2. Android package name: `com.parentguard.parent`
3. App nickname: "ParentGuard Parent"
4. Download `google-services.json`
5. Place in `parent-app/google-services.json`

#### Child Agent
1. Click "Add app" → Android
2. Android package name: `com.parentguard.child.agent`
3. App nickname: "ParentGuard Child Agent"
4. Download `google-services.json`
5. Place in `child-agent/google-services.json`

### 3. Enable Firebase Services

#### Cloud Messaging (FCM)
1. In Firebase Console → Cloud Messaging
2. No additional setup required (auto-enabled)

#### Crashlytics
1. In Firebase Console → Crashlytics
2. Click "Enable Crashlytics"
3. Deploy app once to activate

#### Analytics
1. In Firebase Console → Analytics
2. Enable if desired
3. Configure data sharing settings

### 4. Configure FCM Server Key

1. In Firebase Console → Project Settings → Cloud Messaging
2. Copy "Server Key"
3. Add to your backend configuration:
```env
FCM_SERVER_KEY=YOUR_FCM_SERVER_KEY
```

---

## Google Services Setup

### 1. Google Sign-In

#### Create OAuth 2.0 Client

1. Go to [Google Cloud Console](https://console.cloud.google.com/)
2. Select your project (or create one)
3. Navigate to "APIs & Services" → "Credentials"
4. Click "Create Credentials" → "OAuth 2.0 Client ID"
5. Application type: "Web application"
6. Name: "ParentGuard Web Client"
7. Add authorized redirect URIs (your backend OAuth callback)
8. Click "Create"
9. Copy **Client ID** (Web Client ID)

#### Configure Android OAuth

1. In Google Cloud Console → Credentials
2. Create another OAuth 2.0 Client ID
3. Application type: "Android"
4. Name: "ParentGuard Android"
5. Package name: `com.parentguard.parent`
6. Get SHA-1 fingerprint:

```bash
# Debug SHA-1
keytool -list -v -keystore ~/.android/debug.keystore -alias androiddebugkey -storepass android -keypass android

# Release SHA-1 (after creating keystore)
keytool -list -v -keystore /path/to/release.keystore -alias your-alias
```

7. Enter SHA-1 fingerprint
8. Create

#### Update App Code

Edit `parent-app/src/main/java/com/parentguard/parent/ui/auth/LoginScreen.kt`:

```kotlin
val gso = GoogleSignInOptions.Builder(GoogleSignInOptions.DEFAULT_SIGN_IN)
    .requestIdToken("YOUR_WEB_CLIENT_ID") // Paste Web Client ID here
    .requestEmail()
    .build()
```

### 2. Google Maps API

#### Enable Maps SDK

1. In Google Cloud Console
2. Navigate to "APIs & Services" → "Library"
3. Search "Maps SDK for Android"
4. Click "Enable"

#### Create API Key

1. "APIs & Services" → "Credentials"
2. "Create Credentials" → "API Key"
3. Copy API Key
4. Click "Restrict Key"
5. Application restrictions: "Android apps"
6. Add package name: `com.parentguard.parent`
7. Add SHA-1 fingerprint (same as OAuth)
8. API restrictions: "Restrict key"
9. Select "Maps SDK for Android"
10. Save

#### Add to Manifest

Edit `parent-app/src/main/AndroidManifest.xml`:

```xml
<meta-data
    android:name="com.google.android.geo.API_KEY"
    android:value="YOUR_GOOGLE_MAPS_API_KEY" />
```

---

## Samsung Knox Setup (Optional)

### Prerequisites

1. **Samsung Knox Partnership**
   - Apply at: https://partner.samsungknox.com/
   - Requires business verification
   - Processing time: 2-4 weeks

2. **Knox SDK License**
   - After partnership approval, request license
   - Costs vary based on deployment size
   - Test licenses available for development

### Setup Steps

#### 1. Download Knox SDK

1. Log in to Knox Partner Portal
2. Download Knox SDK (e.g., Knox SDK 3.8)
3. Extract SDK

#### 2. Add Knox SDK to Project

```bash
# Create libs directory
mkdir -p child-agent/libs

# Copy Knox JAR
cp /path/to/knox-sdk/knoxsdk.jar child-agent/libs/
```

#### 3. Update Build Configuration

Edit `child-agent/build.gradle.kts`:

```kotlin
dependencies {
    // Samsung Knox SDK
    compileOnly(files("libs/knoxsdk.jar"))
}
```

#### 4. Add Knox License Key

Edit `shared/src/main/java/com/parentguard/shared/utils/Constants.kt`:

```kotlin
const val KNOX_LICENSE_KEY = "YOUR_KNOX_LICENSE_KEY"
```

#### 5. Activate Knox in App

The `KnoxManager` will automatically attempt activation on Samsung devices.

### Testing Knox Features

#### Without Knox Partnership (Development)

The app includes Knox integration code but will gracefully degrade:
- Detects Samsung devices
- Logs Knox availability
- Falls back to standard enforcement

#### With Knox Partnership

Test on Samsung device:
1. Install app
2. Grant Device Admin permission
3. Knox will activate automatically
4. Check logs for: "Knox activated successfully"

---

## Building the Apps

### Debug Build

```bash
# Build all modules
./gradlew build

# Install Parent App on connected device/emulator
./gradlew :parent-app:installDebug

# Install Child Agent
./gradlew :child-agent:installDebug

# Or build APKs
./gradlew :parent-app:assembleDebug
./gradlew :child-agent:assembleDebug

# APKs will be in:
# parent-app/build/outputs/apk/debug/parent-app-debug.apk
# child-agent/build/outputs/apk/debug/child-agent-debug.apk
```

### Release Build

#### 1. Create Keystore

```bash
# Create release keystore
keytool -genkey -v -keystore parentguard-release.keystore -alias parentguard -keyalg RSA -keysize 2048 -validity 10000

# Follow prompts to set passwords and certificate details
```

#### 2. Configure Signing

Create `keystore.properties` in project root:

```properties
storeFile=/path/to/parentguard-release.keystore
storePassword=YOUR_STORE_PASSWORD
keyAlias=parentguard
keyPassword=YOUR_KEY_PASSWORD
```

Add to `.gitignore`:
```
keystore.properties
*.keystore
```

#### 3. Update Build Files

Add to `parent-app/build.gradle.kts` and `child-agent/build.gradle.kts`:

```kotlin
// Load keystore properties
val keystorePropertiesFile = rootProject.file("keystore.properties")
val keystoreProperties = Properties()
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(FileInputStream(keystorePropertiesFile))
}

android {
    signingConfigs {
        create("release") {
            storeFile = file(keystoreProperties["storeFile"] as String)
            storePassword = keystoreProperties["storePassword"] as String
            keyAlias = keystoreProperties["keyAlias"] as String
            keyPassword = keystoreProperties["keyPassword"] as String
        }
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("release")
            // ... other release config
        }
    }
}
```

#### 4. Build Release

```bash
# Build signed APKs
./gradlew :parent-app:assembleRelease
./gradlew :child-agent:assembleRelease

# Build App Bundles (AAB) for Play Store
./gradlew :parent-app:bundleRelease
./gradlew :child-agent:bundleRelease

# Outputs:
# parent-app/build/outputs/apk/release/parent-app-release.apk
# parent-app/build/outputs/bundle/release/parent-app-release.aab
# child-agent/build/outputs/apk/release/child-agent-release.apk
# child-agent/build/outputs/bundle/release/child-agent-release.aab
```

---

## Testing

### Unit Tests

```bash
# Run all unit tests
./gradlew test

# Run specific module tests
./gradlew :shared:test
./gradlew :parent-app:test
./gradlew :child-agent:test

# View results
open parent-app/build/reports/tests/testDebugUnitTest/index.html
```

### Instrumented Tests

```bash
# Connect device or start emulator
./gradlew :parent-app:connectedAndroidTest
./gradlew :child-agent:connectedAndroidTest
```

### Code Coverage

```bash
# Generate coverage report
./gradlew jacocoTestReport

# View report
open parent-app/build/reports/jacoco/jacocoTestReport/html/index.html
```

### Manual Testing Checklist

#### Parent App
- [ ] Registration flow
- [ ] Google Sign-In
- [ ] Create family
- [ ] Add child profile
- [ ] Generate QR code for pairing
- [ ] View dashboard
- [ ] Set app time limits
- [ ] Create geofence
- [ ] View child location
- [ ] Approve/reject requests
- [ ] View usage reports

#### Child Agent
- [ ] QR code scanning
- [ ] Device pairing
- [ ] Grant all permissions
- [ ] Monitoring service starts
- [ ] App usage tracked
- [ ] Time limit warnings
- [ ] App blocking works
- [ ] Location updates
- [ ] Geofence detection
- [ ] Request flow
- [ ] Tamper detection alerts

---

## Deployment

### Pre-Deployment Checklist

- [ ] Update version code and name
- [ ] Set production API URL
- [ ] Enable ProGuard/R8
- [ ] Remove debug logging
- [ ] Test on multiple devices
- [ ] Verify certificate pinning
- [ ] Complete Play Console setup
- [ ] Prepare promotional materials

### Play Store Submission

#### 1. Prepare Assets

**Screenshots** (Required: 2-8 per app)
- Phone: 1080x1920 or 1920x1080
- Tablet: 1536x2048 or 2048x1536

**Feature Graphic** (Required)
- 1024x500 pixels
- Showcases app features

**App Icon** (Already in app)
- 512x512 pixels
- Adaptive icon (XML)

#### 2. Create Play Console Listing

1. Go to [Play Console](https://play.google.com/console/)
2. Create new application
3. Fill in details:
   - Title: "ParentGuard - Parent App" / "ParentGuard Child Agent"
   - Short description (80 chars)
   - Full description (4000 chars)
   - App category: Parenting
   - Contact email
   - Privacy policy URL
   - Upload screenshots
   - Upload feature graphic

#### 3. Configure Release

1. Navigate to "Production" track
2. Click "Create new release"
3. Upload AAB file
4. Fill in release notes
5. Review and rollout

#### 4. Complete Compliance Forms

- Content rating questionnaire
- Target audience (Families, Ages 8+)
- Data safety form (see PLAY_STORE_COMPLIANCE.md)
- App content declarations

#### 5. Submit for Review

- Review all sections
- Submit for review
- Monitor email for Google responses
- Respond to any policy questions

### Post-Launch

1. **Monitor Crashes**
   - Firebase Crashlytics dashboard
   - Fix critical issues ASAP

2. **User Feedback**
   - Respond to reviews
   - Track feature requests
   - Monitor ratings

3. **Updates**
   - Plan regular updates
   - Increment version codes
   - Test on latest Android versions

---

## Troubleshooting

### Build Issues

**Gradle sync failed**
```bash
# Invalidate caches
File → Invalidate Caches → Invalidate and Restart

# Clean and rebuild
./gradlew clean
./gradlew build
```

**Out of memory**
```bash
# Increase Gradle memory in gradle.properties
org.gradle.jvmargs=-Xmx4096m
```

### Firebase Issues

**google-services.json not found**
- Ensure file is in correct directory
- File name must be exact: `google-services.json`
- Sync Gradle after adding

**FCM not receiving messages**
- Check Firebase Console → Cloud Messaging
- Verify app package name matches
- Check device has Google Play Services

### Knox Issues

**Knox activation failed**
- Verify device is Samsung
- Check Knox SDK version compatibility
- Ensure license key is correct
- Check device has Knox support (Knox SDK version)

---

## Additional Resources

- [Android Developer Documentation](https://developer.android.com/)
- [Firebase Documentation](https://firebase.google.com/docs)
- [Google Play Console Help](https://support.google.com/googleplay/android-developer/)
- [Samsung Knox Documentation](https://docs.samsungknox.com/)
- [Kotlin Documentation](https://kotlinlang.org/docs/home.html)

---

**Need Help?**
- Email: dev-support@parentguard.app
- Discord: [Your Discord server]
- GitHub Issues: [Your repo]/issues
