import SwiftUI
import SwiftData

@main
struct VoxDiaryApp: App {
    @State private var purchaseManager = PurchaseManager()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(purchaseManager)
        }
        .modelContainer(for: JournalEntry.self)
    }
}
