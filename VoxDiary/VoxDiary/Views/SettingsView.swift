import SwiftUI
import SwiftData
import StoreKit

struct SettingsView: View {
    @Environment(PurchaseManager.self) private var purchaseManager
    @Environment(AppLockService.self) private var appLockService
    @AppStorage("defaultEngine") private var defaultEngine: TranscriptionEngine = .appleSpeech
    @AppStorage("autoDetectLanguage") private var autoDetectLanguage = true
    @AppStorage("enableMoodAnalysis") private var enableMoodAnalysis = true
    @AppStorage("enableICloudSync") private var enableICloudSync = false
    @AppStorage("recordingQuality") private var recordingQuality = 1

    @State private var showPurchaseSheet = false
    @State private var showContactSupport = false

    var body: some View {
        NavigationStack {
            Form {
                transcriptionSection
                moodSection
                cloudSection
                securitySection
                subscriptionSection
                aboutSection
            }
            .navigationTitle("Settings")
            .sheet(isPresented: $showContactSupport) {
                ContactSupportView()
            }
        }
    }

    private var transcriptionSection: some View {
        Section {
            Picker("Default Engine", selection: $defaultEngine) {
                Text("Apple Speech (On-Device)").tag(TranscriptionEngine.appleSpeech)
                Text("WhisperKit (Coming Soon)").tag(TranscriptionEngine.whisperKit)
            }
            .onChange(of: defaultEngine) { _, newValue in
                if newValue == .whisperKit {
                    defaultEngine = .appleSpeech
                }
            }

            Toggle("Auto-detect Language", isOn: $autoDetectLanguage)

            Picker("Recording Quality", selection: $recordingQuality) {
                Text("Standard (64kbps)").tag(0)
                Text("High (128kbps)").tag(1)
                Text("Lossless").tag(2)
            }
        } header: {
            Text("Transcription")
        } footer: {
            Text("Apple Speech uses on-device recognition for maximum privacy. WhisperKit support coming soon.")
        }
    }

    private var moodSection: some View {
        Section {
            Toggle("Mood Analysis", isOn: $enableMoodAnalysis)
        } header: {
            Text("Mood")
        } footer: {
            Text("Automatically detect mood from your journal entries using on-device analysis.")
        }
    }

    private var cloudSection: some View {
        Section {
            Toggle("iCloud Sync", isOn: $enableICloudSync)
                .disabled(!purchaseManager.isProUser)
        } header: {
            Text("Cloud")
        } footer: {
            Text(purchaseManager.isProUser ? "Sync your entries across all your devices via iCloud." : "Upgrade to Pro to enable iCloud sync.")
        }
    }

    private var securitySection: some View {
        Section {
            Toggle("App Lock", isOn: Binding(
                get: { appLockService.isAppLockEnabled },
                set: { appLockService.isAppLockEnabled = $0 }
            ))
        } header: {
            Text("Security")
        } footer: {
            Text("Require \(appLockService.biometricName) to open the app.")
        }
    }

    private var subscriptionSection: some View {
        Section {
            if purchaseManager.isProUser {
                HStack {
                    Image(systemName: "crown.fill")
                        .foregroundStyle(.yellow)
                    Text("Pro Active")
                        .foregroundStyle(.green)
                    Spacer()
                }
            } else {
                Button {
                    showPurchaseSheet = true
                } label: {
                    HStack {
                        Image(systemName: "crown")
                        Text("Upgrade to Pro")
                        Spacer()
                        Image(systemName: "chevron.right")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            }

            Button("Restore Purchases") {
                Task { await purchaseManager.restorePurchases() }
            }
        } header: {
            Text("Subscription")
        }
        .sheet(isPresented: $showPurchaseSheet) {
            PurchaseView()
        }
    }

    private var aboutSection: some View {
        Section {
            HStack {
                Text("Version")
                Spacer()
                Text(Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0")
                    .foregroundStyle(.secondary)
            }

            Link(destination: URL(string: "https://asunnyboy861.github.io/VoxDiary/privacy.html")!) {
                HStack {
                    Text("Privacy Policy")
                    Spacer()
                    Image(systemName: "arrow.up.right.square")
                        .foregroundStyle(.secondary)
                }
            }

            Link(destination: URL(string: "https://asunnyboy861.github.io/VoxDiary/terms.html")!) {
                HStack {
                    Text("Terms of Use")
                    Spacer()
                    Image(systemName: "arrow.up.right.square")
                        .foregroundStyle(.secondary)
                }
            }

            Link(destination: URL(string: "mailto:support@zzoutuo.com")!) {
                HStack {
                    Text("Email Us")
                    Spacer()
                    Image(systemName: "arrow.up.right.square")
                        .foregroundStyle(.secondary)
                }
            }

            Button {
                showContactSupport = true
            } label: {
                HStack {
                    Text("Contact Support")
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        } header: {
            Text("About")
        }
    }
}

struct PurchaseView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(PurchaseManager.self) private var purchaseManager

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    headerView

                    if purchaseManager.isLoading {
                        ProgressView()
                            .scaleEffect(1.5)
                    } else {
                        productCards
                    }

                    restoreButton

                    termsText
                }
                .padding()
            }
            .navigationTitle("VoxDiary Pro")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                }
            }
        }
    }

    private var headerView: some View {
        VStack(spacing: 12) {
            Image(systemName: "crown.fill")
                .font(.system(size: 48))
                .foregroundStyle(.yellow)

            Text("Unlock VoxDiary Pro")
                .font(.title2.bold())

            Text("Unlimited entries, iCloud sync, mood insights, and more")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(.top)
    }

    private var productCards: some View {
        VStack(spacing: 12) {
            if let product = purchaseManager.yearlyProduct {
                productCard(
                    product: product,
                    badge: "Best Value",
                    features: ["Unlimited entries", "iCloud sync", "Mood trends", "All export formats"]
                ) {
                    Task { await purchase(purchaseManager.yearlyProduct!) }
                }
            }

            if let product = purchaseManager.monthlyProduct {
                productCard(
                    product: product,
                    badge: nil,
                    features: ["Unlimited entries", "iCloud sync", "Mood trends"]
                ) {
                    Task { await purchase(purchaseManager.monthlyProduct!) }
                }
            }

            if let product = purchaseManager.lifetimeProduct {
                productCard(
                    product: product,
                    badge: "One-time",
                    features: ["Everything in Pro", "Pay once", "Use forever"]
                ) {
                    Task { await purchase(purchaseManager.lifetimeProduct!) }
                }
            }
        }
    }

    private func productCard(product: Product, badge: String?, features: [String], action: @escaping () -> Void) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading) {
                    if let badge {
                        Text(badge)
                            .font(.caption2.bold())
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background(Color(hex: "6C5CE7"))
                            .foregroundStyle(.white)
                            .clipShape(Capsule())
                    }
                    Text(product.displayName)
                        .font(.headline)
                }
                Spacer()
                Text(product.displayPrice)
                    .font(.title3.bold())
                    .foregroundStyle(Color(hex: "6C5CE7"))
            }

            ForEach(features, id: \.self) { feature in
                HStack(spacing: 8) {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(.green)
                        .font(.caption)
                    Text(feature)
                        .font(.subheadline)
                }
            }

            Button(action: action) {
                Text("Subscribe")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(Color(hex: "6C5CE7"))
                    .foregroundStyle(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
            }
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private var restoreButton: some View {
        Button("Restore Purchases") {
            Task { await purchaseManager.restorePurchases() }
        }
        .font(.subheadline)
        .foregroundStyle(Color(hex: "6C5CE7"))
    }

    private var termsText: some View {
        Text("Payment will be charged to your Apple ID account at confirmation of purchase. Subscription automatically renews unless it is canceled at least 24 hours before the end of the current period. Your account will be charged for renewal within 24 hours prior to the end of the current period. You can manage and cancel your subscriptions by going to your account settings on the App Store after purchase.")
            .font(.caption2)
            .foregroundStyle(.tertiary)
            .multilineTextAlignment(.center)
    }

    private func purchase(_ product: Product) async {
        let _ = await purchaseManager.purchase(product)
    }
}

#Preview {
    SettingsView()
        .environment(PurchaseManager())
        .modelContainer(for: JournalEntry.self, inMemory: true)
}
