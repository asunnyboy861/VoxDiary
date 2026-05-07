import SwiftUI

struct OnboardingView: View {
    @Environment(\.dismiss) private var dismiss
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false
    @State private var currentPage = 0

    private let pages: [OnboardingPage] = [
        OnboardingPage(
            icon: "mic.fill",
            title: "Speak Your Mind",
            description: "Just tap the mic and start talking. VoxDiary turns your voice into a beautiful, searchable journal entry — no typing needed.",
            color: "6C5CE7"
        ),
        OnboardingPage(
            icon: "brain.head.profile.fill",
            title: "Mood Insights",
            description: "VoxDiary automatically detects your mood from your words. See your emotional trends over time with beautiful charts.",
            color: "A29BFE"
        ),
        OnboardingPage(
            icon: "lock.shield.fill",
            title: "Private & Secure",
            description: "All processing happens on your device. Your voice recordings and transcriptions never leave your phone.",
            color: "00B894"
        ),
        OnboardingPage(
            icon: "crown.fill",
            title: "Go Pro",
            description: "Start with 3 free entries. Upgrade to Pro for unlimited entries, iCloud sync, and advanced mood insights.",
            color: "FDCB6E"
        )
    ]

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(hex: pages[currentPage].color).opacity(0.1), Color(hex: pages[currentPage].color).opacity(0.05)],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: 0) {
                Spacer()

                TabView(selection: $currentPage) {
                    ForEach(Array(pages.enumerated()), id: \.offset) { index, page in
                        pageView(page)
                            .tag(index)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .frame(height: 400)

                pageIndicator

                Spacer()

                actionButtons

                Spacer().frame(height: 50)
            }
        }
    }

    private func pageView(_ page: OnboardingPage) -> some View {
        VStack(spacing: 24) {
            ZStack {
                Circle()
                    .fill(Color(hex: page.color).opacity(0.15))
                    .frame(width: 120, height: 120)

                Image(systemName: page.icon)
                    .font(.system(size: 48))
                    .foregroundStyle(Color(hex: page.color))
            }

            Text(page.title)
                .font(.title.bold())
                .multilineTextAlignment(.center)

            Text(page.description)
                .font(.body)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
        }
    }

    private var pageIndicator: some View {
        HStack(spacing: 8) {
            ForEach(0..<pages.count, id: \.self) { index in
                Circle()
                    .fill(index == currentPage ? Color(hex: pages[currentPage].color) : Color.gray.opacity(0.3))
                    .frame(width: index == currentPage ? 10 : 8, height: index == currentPage ? 10 : 8)
            }
        }
        .padding(.top, 20)
    }

    private var actionButtons: some View {
        HStack(spacing: 16) {
            if currentPage < pages.count - 1 {
                Button("Skip") {
                    completeOnboarding()
                }
                .foregroundStyle(.secondary)

                Button {
                    withAnimation { currentPage += 1 }
                } label: {
                    Text("Next")
                        .font(.headline)
                        .foregroundStyle(.white)
                        .frame(width: 160, height: 50)
                        .background(Color(hex: pages[currentPage].color))
                        .clipShape(Capsule())
                }
            } else {
                Button {
                    completeOnboarding()
                } label: {
                    Text("Get Started")
                        .font(.headline)
                        .foregroundStyle(.white)
                        .frame(width: 240, height: 50)
                        .background(Color(hex: pages[currentPage].color))
                        .clipShape(Capsule())
                }
            }
        }
    }

    private func completeOnboarding() {
        hasCompletedOnboarding = true
        dismiss()
    }
}

struct OnboardingPage {
    let icon: String
    let title: String
    let description: String
    let color: String
}

#Preview {
    OnboardingView()
}
