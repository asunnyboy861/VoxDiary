# Pricing Configuration

## Monetization Model: Subscription (IAP)

## Subscription Group
- **Group Name**: VoxDiary Pro
- **Group ID**: VoxDiaryPro

## Free Tier

- **Price**: Free
- **Transcription Limit**: 5 entries per month
- **Features Included**:
  - Voice recording (unlimited duration)
  - Apple Speech on-device transcription (50+ languages)
  - Transcription text editing
  - Basic mood detection (6 moods)
  - Journal list view
  - Face ID/Touch ID lock
  - Local data storage
  - Data export (TXT format)
- **Features Locked**:
  - iCloud sync
  - Calendar view
  - Mood trend charts
  - AI weekly insights
  - WhisperKit enhanced engine
  - Photo attachments
  - Custom tags
  - Widget quick recording
  - PDF/JSON export

## Subscription Tiers

### 1. Monthly Subscription
- **Reference Name**: Monthly Premium
- **Product ID**: `com.zzoutuo.VoxDiary.monthly`
- **Price**: $2.99 per month
- **Display Name**: VoxDiary Pro Monthly
- **Description**: Unlimited entries, iCloud sync, mood trends
- **Localization**: English (US)

### 2. Yearly Subscription
- **Reference Name**: Yearly Premium
- **Product ID**: `com.zzoutuo.VoxDiary.yearly`
- **Price**: $19.99 per year (44% savings vs monthly)
- **Display Name**: VoxDiary Pro Yearly
- **Description**: Best value - save 44% with annual plan
- **Localization**: English (US)

### 3. Lifetime Purchase
- **Reference Name**: Lifetime Access
- **Product ID**: `com.zzoutuo.VoxDiary.lifetime`
- **Price**: $49.99 one-time
- **Display Name**: VoxDiary Pro Lifetime
- **Description**: Pay once, use forever - no subscription
- **Note**: Includes all current Pro features. Future cloud-based AI features may require separate subscription.

## Free Trial
- **Duration**: 7 days
- **Type**: Free trial (auto-converts to monthly)
- **Applies to**: Monthly subscription only

## Policy Pages Required
- Support Page: Required (must include subscription management info)
- Privacy Policy: Required
- Terms of Use: Required (REQUIRED for subscription apps)

## Apple IAP Compliance Checklist
- [ ] Auto-renewal terms included in Terms
- [ ] Cancellation instructions included
- [ ] Pricing clearly stated
- [ ] Free trial terms included
- [ ] Restore purchases functionality implemented

## Competitive Price Comparison

| App | Model | Monthly | Yearly | Lifetime |
|-----|-------|---------|--------|----------|
| Echo Journal | Subscription | $4.99/mo | N/A | N/A |
| Journo | Subscription | $3.99/mo | N/A | N/A |
| Murmur | One-time | N/A | N/A | $9.99 |
| VoiceFlow | Subscription | $5.99/mo | N/A | N/A |
| **VoxDiary** | **Freemium + Sub** | **$2.99/mo** | **$19.99/yr** | **$49.99** |
