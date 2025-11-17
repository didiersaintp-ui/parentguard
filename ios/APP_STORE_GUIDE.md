# ParentGuard App Store Submission Guide

## Pre-Submission Checklist

### Technical Requirements

- [ ] Xcode 15.0+ installed
- [ ] iOS 16.0 deployment target set
- [ ] All compiler warnings resolved
- [ ] No crashes or memory leaks (tested with Instruments)
- [ ] App works on all supported devices (iPhone, iPad)
- [ ] All features tested on physical devices
- [ ] VoiceOver accessibility tested
- [ ] Dynamic Type tested (text scaling)

### Legal & Business

- [ ] Family Controls entitlement approved by Apple
- [ ] Privacy Policy published at https://parentguard.app/privacy
- [ ] Terms of Service published at https://parentguard.app/terms
- [ ] EULA (if applicable)
- [ ] Copyright notices in place
- [ ] Export compliance documentation

### App Store Connect Setup

- [ ] App Store Connect account created
- [ ] Bundle IDs registered:
  - `app.parentguard.parent` (Parent App)
  - `app.parentguard.child` (Child App)
- [ ] App Icons created (1024x1024 PNG, no alpha)
- [ ] App created in App Store Connect
- [ ] Team members assigned roles

## Family Controls Entitlement

### Requesting Entitlement

1. Go to https://developer.apple.com/contact/request/family-controls-distribution
2. Fill out the form with:

**Company Information**:
- Company Name: ParentGuard Inc.
- Contact Email: legal@parentguard.app
- App Name: ParentGuard Child
- Bundle ID: app.parentguard.child

**Use Case Description**:
```
ParentGuard is a comprehensive parental control platform that helps parents
monitor and manage their children's screen time, with the child's knowledge
and consent. The app uses the Screen Time API to:

1. Monitor app usage and provide usage reports to parents
2. Enforce time limits set by parents
3. Block or allow apps based on parental settings
4. Track screen time across categories

Privacy Commitments:
- No data is sold to third parties
- All data is encrypted in transit and at rest
- Children and parents are clearly informed about data collection
- Users can delete their data at any time
- No advertising or tracking

Authorization Flow:
- Explicit parental consent required during setup
- Child installs the app and enters a pairing code from parent
- Face ID/Touch ID confirmation required for Screen Time authorization
- Clear in-app explanations of what data is collected

The app operates in "individual" mode (iOS 16+) and does not require
Family Sharing to be configured.
```

**Expected Timeline**: 2-4 weeks for approval

### Adding Entitlement to App

Once approved, add to `ParentGuard-Child.entitlements`:

```xml
<key>com.apple.developer.family-controls</key>
<true/>
<key>com.apple.developer.deviceactivity</key>
<true/>
<key>com.apple.developer.managedsettings</key>
<true/>
```

## Screenshots & Media

### Required Screenshots

Create screenshots for:
1. iPhone 6.7" (iPhone 15 Pro Max) - Required
2. iPhone 6.5" (iPhone 14 Plus) - Required
3. iPhone 5.5" (iPhone 8 Plus) - Optional but recommended
4. iPad Pro 12.9" (6th gen) - Required if iPad support

### Screenshot Content Guidelines

#### Parent App Screenshots (5-10 screenshots):

1. **Dashboard** - Family overview with child cards
2. **Child Detail** - Individual child statistics
3. **Requests** - Request approval interface
4. **App Limits** - Time limit configuration
5. **Location** - Map with child location
6. **Reports** - Usage charts and analytics
7. **Settings** - Family management

#### Child App Screenshots (5-10 screenshots):

1. **Pairing** - Code entry screen
2. **Home** - Child dashboard
3. **Safe Browser** - Web browsing interface
4. **Time Warning** - Countdown notification
5. **Blocked** - App limit reached screen
6. **Request** - Request more time flow

### Screenshot Tips

- Use clean, representative data (not test data)
- Show key features clearly
- Include status bar (localized time: 9:41 AM)
- No transparency or rounded corners
- Actual device screenshots (not mockups)

### App Preview Video (Optional)

- 15-30 seconds recommended
- Show key user flows
- Include captions
- No audio required (but helpful)

## App Information

### Parent App

**Name**: ParentGuard

**Subtitle**: Family Screen Time & Safety

**Description** (4000 characters max):
```
ParentGuard gives you peace of mind by helping you guide your family's
digital life with comprehensive monitoring and smart controls.

FEATURES:

📊 Real-Time Dashboard
• See your children's screen time at a glance
• Monitor app usage across categories
• Receive instant alerts for important events
• Track multiple devices per child

⏰ Smart App Limits
• Set daily or weekly time limits per app or category
• Schedule downtime (bedtime, homework time)
• Always-allowed apps for essential communication
• Automatic enforcement with Screen Time API

✋ Request & Approve System
• Kids can request more time when they need it
• Approve or reject with one tap
• Add personal messages to your responses
• View request history

🌐 Safe Browsing
• Built-in safe browser with content filtering
• Block inappropriate websites by category
• Custom whitelist and blacklist
• See blocked attempts

📍 Location Safety (Optional)
• View your child's current location
• Create safe zones with geofencing
• Get notifications when they arrive or leave
• SOS button for emergencies
• Battery-optimized tracking

📈 Detailed Reports
• Daily, weekly, and monthly usage reports
• App usage breakdown with charts
• Screen time trends over time
• Export reports as PDF or CSV

⚙️ Easy Management
• Simple setup with pairing codes
• Manage multiple children
• Customize settings per child
• Push notifications for all events
• Age-appropriate defaults

PRIVACY & SECURITY:

• No ads or tracking
• End-to-end encrypted communication
• Data never sold to third parties
• Compliant with COPPA and GDPR
• Transparent data practices
• Family data stored securely

HOW IT WORKS:

1. Parent installs ParentGuard (this app)
2. Child installs ParentGuard Child on their device
3. Parent generates a pairing code
4. Child enters code and grants Screen Time permissions
5. Parent customizes limits and filters
6. Monitor and adjust as your family grows!

REQUIREMENTS:

• iOS 16.0 or later
• Child device must install ParentGuard Child
• Internet connection for sync
• Subscription required after free trial

SUBSCRIPTION:

• $9.99/month or $89.99/year
• Unlimited children and devices
• All features included
• Free 14-day trial
• Cancel anytime

Download ParentGuard today and guide your family toward a healthier
relationship with technology!

Privacy Policy: https://parentguard.app/privacy
Terms of Service: https://parentguard.app/terms
Support: support@parentguard.app
```

**Keywords**: parental control, screen time, family, monitoring, safety, app limits, content filter, location, kids, children

**Category**: Lifestyle (Primary), Utilities (Secondary)

**Age Rating**: 4+

### Child App

**Name**: ParentGuard Child

**Subtitle**: Stay Safe with Family

**Description** (4000 characters max):
```
ParentGuard Child works with your parent's ParentGuard app to help you
stay safe online and maintain a healthy balance with technology.

FEATURES:

🏠 Personal Dashboard
• See your screen time for today
• Check remaining time for apps
• View your daily goals
• Track your progress

🌐 Safe Browser
• Browse the web safely
• Inappropriate content is automatically blocked
• Request access to blocked sites
• Search with SafeSearch enabled

✋ Request More Time
• Need more time for an app? Just ask!
• Send a request to your parent
• Get instant responses
• See your request history

📍 Safety Features (Optional)
• Share your location with your parent
• SOS button for emergencies
• Set with your parent's permission
• Battery-optimized

🔔 Stay Informed
• Get notifications when limits are about to end
• Receive messages from your parent
• See when your requests are answered
• Know when policies update

🎯 Motivational Features
• Countdown timers for app limits
• Encouraging messages when limits reached
• Suggestions for offline activities
• Reward system (coming soon)

PRIVACY & YOUR SAFETY:

• Your parent will know when the app is installed
• Location sharing is optional and with your consent
• All monitoring is done with your knowledge
• Designed to keep you safe, not spy on you
• Your data is never sold or shared with others

HOW IT WORKS:

1. Your parent gives you a pairing code
2. You install this app and enter the code
3. You grant Screen Time permissions (requires Face ID/passcode)
4. Your parent sets appropriate limits
5. The app helps you stay within those limits
6. You can request changes when needed

IMPORTANT NOTES:

• This app requires your parent to have ParentGuard installed
• Screen Time permissions are required for the app to work
• The app cannot be uninstalled without parental notification
• Location sharing is completely optional

DESIGNED FOR KIDS:

• Simple, kid-friendly interface
• Clear explanations of what data is collected
• Easy way to communicate with parents
• Helpful rather than restrictive
• Respects your privacy

If you have questions or concerns, talk to your parent or contact
our support team at support@parentguard.app

Works best with ParentGuard parent app!

Privacy Policy: https://parentguard.app/child-privacy
Terms of Service: https://parentguard.app/terms
Support: support@parentguard.app
```

**Keywords**: screen time, safe browsing, family, parental control, limits, safety, kids, children, balance, healthy

**Category**: Utilities (Primary), Lifestyle (Secondary)

**Age Rating**: 4+

## App Privacy

### Data Collection - Parent App

**Data Linked to User**:
- Email Address (Account Management)
- Name (Account Management)
- User ID (App Functionality)
- Location (App Functionality) - Child's location only

**Data Not Collected**:
- No device tracking
- No advertising identifier
- No usage data for advertising

**Tracking**: No

### Data Collection - Child App

**Data Linked to User**:
- Device ID (App Functionality)
- Precise Location (App Functionality, Optional)
- Product Interaction (App Functionality) - Screen time data

**Data Not Collected**:
- No financial information
- No contact information beyond pairing
- No user content (messages, photos, etc.)

**Tracking**: No

## App Review Information

### Demo Account

Create a test account for App Review:

**Parent Account**:
```
Email: appreview@parentguard.app
Password: [Generate strong password]
```

**Setup Instructions for Reviewers**:
```
1. Log in to Parent app with the credentials above
2. You'll see a demo family with two children: "Emma (12)" and "Jack (9)"
3. Sample data is pre-populated:
   - Today's screen time usage
   - Active app limits
   - Sample requests (approved/rejected)
   - Location history
   - Recent alerts

4. To test Child app:
   - Child app is paired with device ID: DEMO-001
   - No need to install on separate device
   - Pre-configured with sample limits

5. Key flows to test:
   - Dashboard: View child statistics
   - Requests: Tap pending requests, approve/reject
   - App Limits: Navigate to App Limits for Emma
   - Reports: View weekly report
   - Location: See live location on map
```

**Child Account**:
```
Device ID: DEMO-001
Child Name: Emma (demo)
Pairing Code: Not needed (pre-paired)
```

### Notes for App Review

```
IMPORTANT INFORMATION FOR APP REVIEW:

Screen Time API Usage:
This app uses the Screen Time API (Family Controls framework) with proper
entitlements. The entitlement request was approved on [DATE] with reference
number [NUMBER].

Data Privacy:
- All user data is encrypted in transit (TLS 1.3)
- Passwords are hashed with bcrypt
- Tokens are stored in Keychain
- Location data requires explicit user consent
- No data is sold or shared with third parties

Background Location:
The Child app requests "Always" location permission to provide safety features:
1. Parents can view child's location in real-time
2. Geofence alerts when child enters/leaves safe zones
3. SOS emergency button sends location to parent
Location sharing is:
- Completely optional
- Clearly explained during setup
- Can be disabled at any time
- Battery-optimized (updates every 5 minutes)

Family Controls:
- Requires Face ID/Touch ID authentication
- Clear consent flow during pairing
- All restrictions explained to child
- Can be disabled by parent at any time

Testing Instructions:
- Use the demo account provided above
- Sample data is automatically populated
- Both apps can be tested with one account
- Real Screen Time API is integrated but won't affect review device

Support:
If you have any questions during review, please contact:
- Email: appreview-support@parentguard.app
- Phone: [Your support number]
- Response time: < 24 hours

Thank you for reviewing ParentGuard!
```

## Build & Submit

### Archive Build

```bash
# Clean build folder
xcodebuild clean -workspace ParentGuard.xcworkspace -scheme "ParentGuard Parent"

# Archive Parent App
xcodebuild archive \
  -workspace ParentGuard.xcworkspace \
  -scheme "ParentGuard Parent" \
  -archivePath "./build/ParentGuard-Parent.xcarchive" \
  -configuration Release

# Archive Child App
xcodebuild archive \
  -workspace ParentGuard.xcworkspace \
  -scheme "ParentGuard Child" \
  -archivePath "./build/ParentGuard-Child.xcarchive" \
  -configuration Release
```

### Export for App Store

1. Open Xcode
2. Window > Organizer
3. Select archive
4. Click "Distribute App"
5. Select "App Store Connect"
6. Choose "Upload"
7. Select signing certificate
8. Review and upload

### Validation

Before submitting:

```bash
# Validate archive
xcrun altool --validate-app \
  -f ParentGuard-Parent.ipa \
  -t ios \
  -u [YOUR_APPLE_ID] \
  -p [APP_SPECIFIC_PASSWORD]
```

### Submit

1. Go to App Store Connect
2. Select app
3. Create new version (e.g., 1.0.0)
4. Add what's new text
5. Upload build
6. Complete all metadata
7. Submit for review

## Post-Submission

### Monitoring

- Check App Store Connect daily for review status
- Respond to reviewer questions within 24 hours
- Monitor crash reports in Organizer
- Check customer reviews

### If Rejected

Common rejection reasons:
1. **Missing entitlement** - Ensure Family Controls is approved
2. **Background location** - Clarify justification in notes
3. **Privacy policy** - Ensure URL is accessible and complete
4. **Demo account** - Verify credentials work
5. **Crashes** - Fix and resubmit

Response process:
1. Read rejection carefully
2. Fix issues or provide clarification
3. Use Resolution Center to respond
4. Resubmit within 24 hours if possible

### Launch Checklist

- [ ] Monitor first reviews
- [ ] Respond to user feedback
- [ ] Check analytics in App Store Connect
- [ ] Monitor crash reports
- [ ] Prepare marketing materials
- [ ] Announce on social media
- [ ] Submit for app review sites
- [ ] Create press kit

## Version Updates

### Submitting Updates

1. Increment version number (e.g., 1.0.0 → 1.1.0)
2. Update build number
3. Create release notes
4. Archive and upload
5. Submit for review

### What's New Text

```
Version 1.1.0

NEW:
• Weekly digest emails for parents
• Improved location accuracy
• Dark mode support

IMPROVED:
• Faster dashboard loading
• Better battery optimization
• Enhanced request notifications

FIXED:
• Occasional crash when approving requests
• Location not updating in background
• Chart rendering on iPad

As always, thanks for using ParentGuard!
Have feedback? Email us at feedback@parentguard.app
```

## Support Resources

- App Store Connect: https://appstoreconnect.apple.com
- Developer Portal: https://developer.apple.com
- Human Interface Guidelines: https://developer.apple.com/design/human-interface-guidelines/
- App Store Review Guidelines: https://developer.apple.com/app-store/review/guidelines/
- Family Controls Documentation: https://developer.apple.com/documentation/familycontrols

## Timeline

Estimated timeline from code complete to App Store:

- Week 1: Screenshots, metadata, testing
- Week 2: Family Controls entitlement request
- Week 3-4: Wait for entitlement approval
- Week 5: Final testing, archive, submit
- Week 6: App Review (1-3 days typically)
- Week 7: Available on App Store

Total: ~6-7 weeks

---

**Last Updated**: November 17, 2025
**Version**: 1.0.0
