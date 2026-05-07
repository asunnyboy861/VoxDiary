# Capabilities Configuration

## Analysis
Based on operation guide analysis:
- Microphone access required for voice recording
- Speech recognition required for on-device transcription
- Background audio mode required for recording
- iCloud sync for data backup (CloudKit)
- Face ID/Touch ID for app lock (LocalAuthentication)
- In-App Purchase for subscription (StoreKit 2)

## Auto-Configured Capabilities

| Capability | Status | Method |
|------------|--------|--------|
| Microphone (NSMicrophoneUsageDescription) | Configured | INFOPLIST_KEY in project.pbxproj |
| Speech Recognition (NSSpeechRecognitionUsageDescription) | Configured | INFOPLIST_KEY in project.pbxproj |
| Background Audio (UIBackgroundModes: audio) | Configured | INFOPLIST_KEY in project.pbxproj |

## Manual Configuration Required

| Capability | Status | Steps |
|------------|--------|-------|
| iCloud (CloudKit) | Pending | 1. Open Xcode > Signing & Capabilities > + Capability > iCloud 2. Check CloudKit 3. Create container: iCloud.com.zzoutuo.VoxDiary 4. Xcode will generate entitlements file automatically |
| In-App Purchase | Pending | 1. Open Xcode > Signing & Capabilities > + Capability > In-App Purchase 2. Xcode will generate entitlements file automatically |
| Keychain Sharing | Pending | 1. Open Xcode > Signing & Capabilities > + Capability > Keychain Sharing 2. Add group: com.zzoutuo.VoxDiary |

## No Configuration Needed

- Face ID/Touch ID: LocalAuthentication framework works without capability entry, just requires NSFaceIDUsageDescription (not needed for Face ID, system handles it)
- Push Notifications: Not required for this app
- HealthKit: Not required for this app
- Camera/Photo Library: Not required for MVP (photo attachment is NICE TO HAVE)
- Location Services: Not required for this app
- Apple Watch: Not required for MVP
- Siri: Not required for MVP

## Verification
- Build succeeded after configuration: ✅ Yes
- All entitlements correct: ⏳ Pending (iCloud and IAP need manual Xcode configuration)
