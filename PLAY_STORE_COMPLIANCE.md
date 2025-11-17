# Google Play Store Compliance Guide

## Critical Compliance Requirements for ParentGuard

This document outlines the **mandatory** steps and considerations for publishing ParentGuard apps on Google Play Store.

## Table of Contents
1. [Accessibility Service Policy](#accessibility-service-policy)
2. [Permissions Declaration](#permissions-declaration)
3. [Data Safety Form](#data-safety-form)
4. [Privacy Policy Requirements](#privacy-policy-requirements)
5. [Dangerous Permissions Justification](#dangerous-permissions-justification)
6. [Device Admin Policy](#device-admin-policy)
7. [Family Policy Compliance](#family-policy-compliance)
8. [Pre-Submission Checklist](#pre-submission-checklist)

---

## Accessibility Service Policy

### ⚠️ CRITICAL WARNING

Google Play has **extremely strict** policies regarding Accessibility Services. Misuse can result in:
- App rejection
- Developer account suspension
- Permanent ban from Play Store

### Policy Requirements

#### 1. Primary Use Case
Accessibility Services **MUST** be designed for users with disabilities. Acceptable use cases:
- Screen readers
- Voice control
- Switch access
- Assistive touch

#### 2. Parental Control Exceptions
Google may allow Accessibility Services for parental controls **ONLY IF**:
- You have explicit written approval from Google Play
- You provide extensive justification
- You demonstrate no alternative exists
- You implement strict privacy protections

### Recommendation for ParentGuard

**DO NOT** rely on Accessibility Service as primary monitoring method.

#### Primary Method: UsageStatsManager
```kotlin
// Preferred approach
val usageStatsManager = getSystemService(USAGE_STATS_SERVICE) as UsageStatsManager
```

**Advantages**:
- ✅ Google-approved for monitoring
- ✅ No special Play Store approval needed
- ✅ Designed for app usage tracking
- ✅ Privacy-respecting

#### Alternative Methods
1. **Android Enterprise** (Work Profile) - Best for corporate/family management
2. **Samsung Knox** - For Samsung devices with partnership
3. **Device Admin** - Limited but acceptable

#### If You Must Use Accessibility Service

1. **Disable by Default**
   - Do not enable automatically
   - Require explicit user opt-in

2. **Clear Disclosure**
   - Explain exactly what data is accessed
   - Show privacy policy before enabling
   - Allow easy disable

3. **Minimal Data Collection**
   - Only collect package names
   - Never collect text content
   - Never collect passwords or sensitive data

4. **Strong Justification in Play Console**
   ```
   This Accessibility Service is used solely for parental control purposes
   to monitor which apps children are using. It does NOT collect any text
   content, passwords, or sensitive information. It only detects app switches
   to enforce time limits set by parents. We collect only:
   - App package names
   - Timestamp of app launches

   No other data is accessed or collected. Parents must explicitly enable
   this feature and children are informed that monitoring is active.
   ```

---

## Permissions Declaration

### Required Permissions with Justifications

#### Parent App

| Permission | Justification for Play Console |
|------------|-------------------------------|
| `INTERNET` | "Required to communicate with ParentGuard servers for syncing family settings and receiving real-time updates about child devices." |
| `ACCESS_FINE_LOCATION` | "Allows parents to view the real-time location of their child's device when location tracking is enabled." |
| `POST_NOTIFICATIONS` | "Sends important alerts to parents about their children's device usage, location, and requests." |
| `CAMERA` | "Used only for scanning QR codes when pairing child devices with parent accounts." |
| `USE_BIOMETRIC` | "Optional biometric authentication for secure access to parental control settings." |

#### Child Agent

| Permission | Justification for Play Console |
|------------|-------------------------------|
| `INTERNET` | "Required to sync parental control policies and report usage statistics to parent's account." |
| `PACKAGE_USAGE_STATS` | "**PRIMARY MONITORING METHOD** - Tracks app usage time to enforce screen time limits set by parents. This is the official Android API designed for usage tracking." |
| `ACCESS_FINE_LOCATION` & `ACCESS_BACKGROUND_LOCATION` | "Allows parents to track their child's device location for safety purposes, including geofence alerts when child enters or exits designated areas." |
| `FOREGROUND_SERVICE` | "Maintains parental control enforcement even when app is not in foreground, ensuring continuous protection." |
| `SYSTEM_ALERT_WINDOW` | "Displays time limit warnings and app blocking screens when screen time limits are exceeded." |
| `RECEIVE_BOOT_COMPLETED` | "Automatically starts protection after device restarts to maintain consistent parental controls." |
| `REQUEST_IGNORE_BATTERY_OPTIMIZATIONS` | "Prevents Android from stopping parental control services to ensure continuous protection." |
| `QUERY_ALL_PACKAGES` | "Lists installed apps so parents can configure which apps are allowed or blocked for their children." |
| `BIND_DEVICE_ADMIN` (optional) | "Prevents children from easily uninstalling the app, maintaining consistent parental oversight." |
| `BIND_ACCESSIBILITY_SERVICE` (optional) | "**USE WITH EXTREME CAUTION** - Only enable if approved by Google. Provides backup monitoring method. Collects only app package names and timestamps, no sensitive content." |

---

## Data Safety Form

Complete the Data Safety section in Play Console with **complete accuracy**.

### Data Types Collected

#### Parent App
```
✓ Personal Information
  - Name
  - Email address
  - User IDs

✓ Location
  - Approximate location (for geofencing)
  - Precise location (child device tracking)

✓ App Activity
  - App interactions (dashboard usage)

✓ App Info and Performance
  - Crash logs
  - Diagnostics

✓ Device or Other IDs
  - Device ID (for pairing)
```

#### Child Agent
```
✓ Location
  - Precise location (continuous)
  - Purpose: Safety tracking, geofence monitoring

✓ App Activity
  - Installed apps
  - App usage statistics
  - Other user-generated content
  - Purpose: Enforce screen time limits

✓ Device or Other IDs
  - Device ID
  - Purpose: Link device to parent account

✓ App Info and Performance
  - Crash logs
  - Purpose: Improve app stability
```

### Data Usage Declaration

**For each data type, declare**:

1. **Is data collected?** Yes/No
2. **Is data shared?** No (unless you share with third parties)
3. **Is data processed ephemerally?** No
4. **Is collection required or optional?** Required for core functionality
5. **Purpose of collection**:
   - App functionality
   - Analytics (if applicable)
   - Fraud prevention, security

### Data Security Practices

✓ **Data encrypted in transit** (TLS 1.3)
✓ **Data encrypted at rest** (EncryptedSharedPreferences)
✓ **Users can request deletion**
✓ **Data retention policy**: [Specify your policy]
✓ **Independent security review**: [If applicable]

---

## Privacy Policy Requirements

Your privacy policy **MUST** include:

### 1. Data Collection
```
We collect the following information:

From Parent App:
- Account information (name, email)
- Family structure (children's names, ages)
- Device location (to view child's location)

From Child's Device:
- App usage data (which apps, for how long)
- Device location (continuous background tracking)
- Installed applications list
- Device information (model, OS version)
```

### 2. How Data is Used
```
We use collected data to:
- Enforce screen time limits set by parents
- Track child's device location for safety
- Provide usage reports to parents
- Send alerts about location or app usage
- Improve app functionality
```

### 3. Data Sharing
```
We DO NOT sell your data.

We may share data with:
- Cloud service providers (Firebase, Google Cloud) for app functionality
- Analytics services (Firebase Analytics) - anonymized only
- Law enforcement (if legally required)
```

### 4. Data Retention
```
We retain data for:
- Account data: Until account deletion
- Usage statistics: 90 days
- Location history: 30 days
- Crash logs: 90 days

Parents can request data deletion at any time.
```

### 5. Children's Privacy
```
This app is designed for parental control of children's devices.
We comply with COPPA and similar regulations.

Child data is:
- Only accessible by authorized parents
- Encrypted in transit and at rest
- Never used for advertising
- Deletable upon parent request
```

### 6. User Rights
```
Parents have the right to:
- Access all collected data
- Request data deletion
- Export data
- Disable location tracking
- Unlink devices

Contact us at: privacy@parentguard.app
```

### 7. Security
```
We implement:
- End-to-end encryption
- Secure authentication (OAuth2, biometric)
- Regular security audits
- Tamper detection
- Certificate pinning
```

### 8. Changes to Policy
```
We will notify users of privacy policy changes via:
- Email notification
- In-app notification
- Policy version history available
```

### 9. Contact Information
```
For privacy concerns:
Email: privacy@parentguard.app
Address: [Your company address]
Data Protection Officer: [If applicable]
```

---

## Dangerous Permissions Justification

### PACKAGE_USAGE_STATS

**Play Console Declaration**:
```
Permission: PACKAGE_USAGE_STATS
Usage: Monitor app usage to enforce screen time limits

Detailed Explanation:
This is our PRIMARY monitoring method, using the official Android UsageStatsManager API.
We track:
- Which apps are used
- For how long
- When they are launched

This data enables parents to:
- Set daily time limits per app
- Monitor total screen time
- Receive reports on app usage

We DO NOT access app content, only usage metadata.
This is the recommended Android API for app usage tracking.
```

### SYSTEM_ALERT_WINDOW

**Play Console Declaration**:
```
Permission: SYSTEM_ALERT_WINDOW
Usage: Display time limit warnings and blocking screens

Detailed Explanation:
When a child reaches their screen time limit, we display an overlay that:
- Warns them of remaining time (15, 5, 1 minute warnings)
- Blocks the app when limit is reached
- Allows them to request more time from parents

This overlay is essential for enforcing parental controls.
Without it, time limits cannot be effectively enforced.
```

### QUERY_ALL_PACKAGES

**Play Console Declaration**:
```
Permission: QUERY_ALL_PACKAGES
Usage: List installed apps for parental control configuration

Detailed Explanation:
Parents need to see which apps are installed on their child's device to:
- Set individual app time limits
- Block inappropriate apps
- Allow educational apps unconditionally

This permission is required to display the full app list to parents.
We do not access app data, only package names and metadata.
```

### ACCESS_BACKGROUND_LOCATION

**Play Console Declaration**:
```
Permission: ACCESS_BACKGROUND_LOCATION
Usage: Continuous location tracking for child safety

Detailed Explanation:
Parents enable location tracking for child safety, which requires background access to:
- Track child's location when app is not in foreground
- Monitor geofence entry/exit (home, school, restricted areas)
- Provide SOS emergency location

Users are clearly informed and must explicitly grant this permission.
Location tracking can be disabled by parents at any time.
```

---

## Device Admin Policy

### When to Use
Device Admin should be **optional** but recommended for:
- Preventing easy app uninstall
- Emergency device lock
- Remote wipe (extreme cases)

### Play Console Declaration
```
We request Device Administrator permission to:

1. Prevent Uninstall
   - Makes it harder for children to remove parental controls
   - Parents are informed and must explicitly enable
   - Can be disabled by parents at any time

2. Emergency Lock
   - Allows parents to remotely lock device if lost or stolen
   - Used only when parent initiates lock via parent app

3. Data Wipe (Optional)
   - Only for lost/stolen devices
   - Requires explicit parent confirmation
   - Complies with FRP (Factory Reset Protection)

Parents maintain full control and can revoke Device Admin at any time
through Android Settings → Security → Device Administrators.
```

### Important Notes
- ⚠️ Device Admin cannot prevent factory reset
- ⚠️ User can always disable via Settings
- ⚠️ Do not use for ad fraud or malicious purposes
- ✅ Make it easy to disable in your app settings

---

## Family Policy Compliance

Since ParentGuard targets families with children:

### 1. Age Rating
- Parent App: **PEGI 3** / **ESRB Everyone**
- Child Agent: **PEGI 3** / **ESRB Everyone**

### 2. COPPA Compliance
```
✓ No behavioral advertising to children
✓ No data sharing for marketing
✓ Parent controls over data
✓ Clear privacy policy for families
✓ Parental consent for data collection
```

### 3. Content Guidelines
```
✓ No inappropriate content
✓ No in-app purchases by children (only parents)
✓ No misleading claims
✓ Clear explanation of monitoring to children
```

---

## Pre-Submission Checklist

### Code Review
- [ ] Remove all debug logging
- [ ] Remove test API keys
- [ ] Update API URLs to production
- [ ] Enable ProGuard/R8
- [ ] Test on multiple devices (Samsung, Google, Xiaomi, Huawei)
- [ ] Test with different Android versions (8-14)
- [ ] Verify all features work without root
- [ ] Test battery consumption

### Play Console
- [ ] Complete App Content questionnaire
- [ ] Fill out Data Safety form accurately
- [ ] Upload privacy policy (publicly accessible URL)
- [ ] Write clear app description
- [ ] Add screenshots (6-8 per app)
- [ ] Create feature graphic
- [ ] Set correct age rating
- [ ] Declare ads (if any)
- [ ] Select correct category (Parenting)

### Permissions
- [ ] Justify PACKAGE_USAGE_STATS
- [ ] Justify SYSTEM_ALERT_WINDOW
- [ ] Justify QUERY_ALL_PACKAGES
- [ ] Justify background location
- [ ] Explain Device Admin use
- [ ] **If using Accessibility**: Get pre-approval from Google

### Documentation
- [ ] Privacy policy published
- [ ] Terms of service published
- [ ] Support email configured
- [ ] Website or landing page
- [ ] Help documentation
- [ ] Data deletion process documented

### Testing
- [ ] Internal testing (closed track)
- [ ] Alpha/Beta testing with real families
- [ ] Collect feedback
- [ ] Fix critical bugs
- [ ] Optimize battery usage

### Compliance
- [ ] COPPA compliance verified
- [ ] GDPR compliance (if EU users)
- [ ] CCPA compliance (if California users)
- [ ] No violations of Designed for Families policy
- [ ] No misleading functionality

---

## Common Rejection Reasons & How to Avoid

### 1. Accessibility Service Violation
**Rejection**: "Accessibility services must be designed for users with disabilities"

**Solution**:
- Remove Accessibility Service OR
- Get explicit pre-approval from Google OR
- Use only UsageStatsManager

### 2. Insufficient Permission Justification
**Rejection**: "Permission use not sufficiently justified"

**Solution**:
- Write detailed, specific justifications (see above)
- Provide video showing permission necessity
- Explain alternatives considered and why they don't work

### 3. Privacy Policy Issues
**Rejection**: "Privacy policy does not adequately disclose data usage"

**Solution**:
- Be extremely detailed about what data is collected
- Explain exactly how each data type is used
- Include data retention and deletion policies

### 4. Deceptive Behavior
**Rejection**: "App hides its true purpose"

**Solution**:
- Clearly state this is parental control software
- Inform children that monitoring is active
- Don't disguise the app or hide its purpose

### 5. Device Admin Abuse
**Rejection**: "Improper use of Device Admin"

**Solution**:
- Make Device Admin optional
- Clearly explain why it's needed
- Make it easy to disable
- Don't lock users into Device Admin

---

## Post-Approval Monitoring

### 1. User Reviews
- Respond to negative reviews about privacy concerns
- Address bugs promptly
- Update app based on feedback

### 2. Policy Changes
- Monitor Google Play policy updates
- Update app to comply with new policies
- Communicate changes to users

### 3. Security
- Regular security audits
- Penetration testing
- Vulnerability disclosure program
- Prompt security updates

---

## Resources

- [Google Play Policy Center](https://play.google.com/about/developer-content-policy/)
- [Accessibility Service Policy](https://support.google.com/googleplay/android-developer/answer/10964491)
- [Permissions Best Practices](https://developer.android.com/training/permissions/usage-notes)
- [Data Safety](https://support.google.com/googleplay/android-developer/answer/10787469)
- [Designed for Families](https://support.google.com/googleplay/android-developer/answer/9893335)

---

**FINAL NOTE**: When in doubt, contact Google Play Developer Support BEFORE submitting. It's better to get pre-approval for sensitive features than to risk rejection or account suspension.
