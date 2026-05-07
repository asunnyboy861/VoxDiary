import SwiftUI
import SwiftData
import LocalAuthentication

@main
struct VoxDiaryApp: App {
    @State private var purchaseManager = PurchaseManager()
    @State private var appLockService = AppLockService()

    var body: some Scene {
        WindowGroup {
            ZStack {
                ContentView()
                    .environment(purchaseManager)
                    .environment(appLockService)

                if appLockService.isLocked && appLockService.isAppLockEnabled {
                    AppLockView(appLockService: appLockService)
                        .transition(.opacity)
                }
            }
            .animation(.easeInOut(duration: 0.3), value: appLockService.isLocked)
        }
        .modelContainer(for: JournalEntry.self)
    }
}

struct AppLockView: View {
    let appLockService: AppLockService

    var body: some View {
        ZStack {
            Color(.systemBackground).ignoresSafeArea()

            VStack(spacing: 24) {
                Spacer()

                Image(systemName: appLockService.biometricType == .faceID ? "faceid" : "touchid")
                    .font(.system(size: 64))
                    .foregroundStyle(Color(hex: "6C5CE7"))

                Text("VoxDiary is Locked")
                    .font(.title2.bold())

                Text("Authenticate to access your journal")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                Button {
                    appLockService.authenticate()
                } label: {
                    Text("Unlock with \(appLockService.biometricName)")
                        .font(.headline)
                        .foregroundStyle(.white)
                        .frame(width: 240, height: 50)
                        .background(Color(hex: "6C5CE7"))
                        .clipShape(Capsule())
                }

                Spacer()
            }
        }
        .onAppear {
            appLockService.authenticate()
        }
    }
}
