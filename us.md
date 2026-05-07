# VoxDiary - iOS Development Guide

## Executive Summary

VoxDiary is a privacy-first voice journaling app that transforms spoken thoughts into a searchable, organized diary — 100% on-device. Targeting the US market where 60%+ users prefer dark mode and privacy is paramount, VoxDiary addresses critical pain points from existing competitors: data loss, cloud-dependent transcription, recording limits, and lack of search.

**Key Differentiators**:
- 100% on-device transcription (Apple Speech + optional WhisperKit) — zero cloud processing
- Automatic dual backup (local SwiftData + iCloud) — never lose a memory
- No recording time limits — speak as long as you need
- Real-time streaming transcription — see your words appear as you speak
- Automatic mood detection with trend visualization
- Face ID/Touch ID lock for ultimate privacy
- Free tier with 5 transcriptions/month + affordable Pro subscription ($2.99/mo)

**Target Audience**: US-based professionals, students, and wellness enthusiasts who want a private, reliable voice journaling experience without subscription fatigue.

## Competitive Analysis

| App | Strengths | Weaknesses | VoxDiary Advantage |
|-----|-----------|------------|-------------------|
| Echo Journal | AI reflections, voice-to-text, 3-month free trial | Data loss reported, cloud transcription, $4.99/mo expensive | On-device transcription, dual backup, $2.99/mo lowest subscription |
| Reflect Journal | Clean UI, AI insights, daily prompts | Cloud-dependent, collects audio data, no offline mode | 100% offline, zero data collection, privacy-first |
| CocoonWeaver | 100% offline, private, transcription | Limited features, no mood tracking, no iCloud sync | Full feature set + offline + iCloud sync + mood trends |
| Journo | Simple voice journaling | 3-minute limit, cloud transcription, data loss | No time limits, on-device, dual backup |
| Murmur | Minimal design | 2-min recording cap, AirPods incompatible, recording truncation | Unlimited recording, full AirPods support |
| VoiceFlow | On-device transcription, mood tracking | $5.99/mo expensive, limited editing | $2.99/mo + lifetime option, full editing |

## Apple Design Guidelines Compliance

- **Accessibility**: VoiceOver labels on all controls, Dynamic Type support (XS-XXXL), high contrast mode, reduce motion support, color-blind friendly (mood colors + emoji dual encoding)
- **Audio Session**: AVAudioSessionCategoryPlayAndRecord with .allowBluetooth for AirPods support, proper interruption handling, background audio mode for recording
- **Privacy**: NSMicrophoneUsageDescription and NSSpeechRecognitionUsageDescription in Info.plist, on-device processing only, Face ID/Touch ID via LocalAuthentication
- **HIG Navigation**: TabView with 4 tabs (Journal, Calendar, Insights, Settings), standard navigation patterns, SF Symbols throughout
- **Dark Mode**: Dark mode first design with semantic colors, automatic light/dark adaptation
- **Touch Targets**: Minimum 44x44pt for all interactive elements, bottom-centered recording button for one-handed use
- **Data Entry**: Minimal text input required — voice-first interface, edit transcription only when user chooses

## Technical Architecture

- **Language**: Swift 6.0+ (strict concurrency)
- **Framework**: SwiftUI (primary), AVFoundation (audio), Speech (transcription), NaturalLanguage (mood)
- **Data**: SwiftData with @Model macro, iCloud sync via CloudKit
- **Audio**: AVAudioEngine for recording, AVAudioPlayer for playback
- **Transcription**: Apple Speech (SFSpeechRecognizer, default) + WhisperKit (optional, SPM)
- **Mood Analysis**: NLTagger sentiment scoring + keyword extraction
- **Security**: LocalAuthentication (Face ID/Touch ID)
- **Search**: NSPredicate full-text search on SwiftData
- **Export**: PDF (Quartz), JSON (Codable), TXT (String)
- **IAP**: StoreKit 2 for subscription management
- **Dependency Management**: SPM only

## Module Structure

```
VoxDiary/
├── App/
│   └── VoxDiaryApp.swift
├── Models/
│   ├── JournalEntry.swift
│   ├── MoodType.swift
│   └── TranscriptionEngine.swift
├── Services/
│   ├── AudioRecordingService.swift
│   ├── TranscriptionService.swift
│   ├── AppleSpeechEngine.swift
│   ├── WhisperKitEngine.swift
│   ├── MoodAnalysisService.swift
│   ├── SearchService.swift
│   ├── BackupService.swift
│   └── PurchaseManager.swift
├── Views/
│   ├── Main/
│   │   ├── ContentView.swift
│   │   ├── JournalListView.swift
│   │   └── CalendarView.swift
│   ├── Recording/
│   │   ├── RecordingView.swift
│   │   └── TranscriptionPreview.swift
│   ├── Detail/
│   │   ├── EntryDetailView.swift
│   │   └── TranscriptionEditor.swift
│   ├── Insights/
│   │   ├── MoodTrendsView.swift
│   │   └── WeeklySummaryView.swift
│   ├── Settings/
│   │   ├── SettingsView.swift
│   │   └── ContactSupportView.swift
│   └── Paywall/
│       └── PaywallView.swift
├── Components/
│   ├── WaveformView.swift
│   ├── MoodIndicator.swift
│   └── RecordingButton.swift
└── Utilities/
    ├── DateHelper.swift
    └── ExportHelper.swift
```

## Implementation Flow

1. Configure Xcode project: Bundle ID com.zzoutuo.VoxDiary, iOS 17.0, SwiftData
2. Create SwiftData models: JournalEntry, MoodType, TranscriptionEngine
3. Implement AudioRecordingService with AVAudioEngine
4. Implement AppleSpeechEngine with SFSpeechRecognizer (on-device)
5. Implement MoodAnalysisService with NLTagger sentiment scoring
6. Build ContentView with 4-tab TabView (Journal, Calendar, Insights, Settings)
7. Build JournalListView with date-grouped entries and search
8. Build RecordingView with waveform, timer, real-time transcription
9. Build EntryDetailView with audio playback, editable transcription, mood display
10. Build CalendarView with mood-colored date grid
11. Build MoodTrendsView with Swift Charts mood trend graphs
12. Implement SearchService with NSPredicate full-text search
13. Implement Face ID/Touch ID lock with LocalAuthentication
14. Implement PurchaseManager with StoreKit 2 (monthly, yearly, lifetime)
15. Build PaywallView with subscription options
16. Build SettingsView with all configuration options
17. Implement BackupService for data export (PDF/JSON/TXT)
18. Build ContactSupportView with feedback submission
19. Configure iCloud sync with CloudKit
20. Test on iPhone and iPad simulators

## UI/UX Design Specifications

- **Color Scheme**: Primary #6C5CE7 (warm purple), gradient #6C5CE7 to #A29BFE
- **Mood Colors**: Joyful #FFD700, Calm #87CEEB, Neutral #B8B8B8, Anxious #FFA500, Sad #6495ED, Angry #FF6347
- **Dark Mode (Default)**: Background #0A0A0F, Card #1C1C2E, Text Primary #F5F5F7, Text Secondary #8E8E93
- **Light Mode**: Background #F2F2F7, Card #FFFFFF, Text Primary #1C1C1E, Text Secondary #8E8E93
- **Typography**: SF Pro Display 34pt Bold (titles), SF Pro Text 17pt Regular (body), SF Mono 48pt Medium (timer)
- **Layout**: Max content width 720pt on iPad, bottom-centered recording button, card-based list items
- **Animations**: Recording button scale 0.95->1.05 spring, waveform 60fps, transcription fade-in 0.2s, mood tag bounce 0.4s spring
- **Accessibility**: VoiceOver on all controls, Dynamic Type XS-XXXL, high contrast support, reduce motion, color-blind friendly

## Code Generation Rules

- Swift 6.0+ with strict concurrency
- iOS 17.0 minimum deployment target
- MVVM + Service Layer architecture
- SwiftData with @Model macro, no CoreData
- async/await + Actor, no DispatchQueue
- Pure SwiftUI, no UIKit mixing (except AVFoundation)
- SPM only, no CocoaPods/Carthage
- All AI features 100% on-device, zero network requests
- Custom Error enums with typed throws
- American English naming, no comments in code
- XCTest + SwiftData TestContainer for testing

## Build & Deployment Checklist

- [ ] Xcode project configured with com.zzoutuo.VoxDiary
- [ ] Info.plist: NSMicrophoneUsageDescription, NSSpeechRecognitionUsageDescription
- [ ] SwiftData models created and tested
- [ ] AudioRecordingService with AVAudioEngine
- [ ] AppleSpeechEngine with on-device transcription
- [ ] MoodAnalysisService with NLTagger
- [ ] All SwiftUI views built and connected
- [ ] Face ID/Touch ID lock implemented
- [ ] StoreKit 2 subscription with PurchaseManager
- [ ] iCloud sync configured
- [ ] Data export (PDF/JSON/TXT) working
- [ ] Contact support with backend integration
- [ ] Tested on iPhone XS Max simulator
- [ ] Tested on iPad Pro 13-inch (M4) simulator
- [ ] No secrets in source code
- [ ] Pushed to GitHub repository
- [ ] Policy pages deployed to GitHub Pages
