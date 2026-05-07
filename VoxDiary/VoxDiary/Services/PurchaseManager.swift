import Foundation
import StoreKit
import Observation

@Observable
final class PurchaseManager {
    var products: [Product] = []
    var purchasedProductIDs: Set<String> = []
    var isProUser: Bool = false
    var isLoading: Bool = false
    var freeEntryCount: Int = 0

    static let maxFreeEntries = 3

    private var transactionListener: Task<Void, Never>?

    static let monthlyID = "com.zzoutuo.VoxDiary.monthly"
    static let yearlyID = "com.zzoutuo.VoxDiary.yearly"
    static let lifetimeID = "com.zzoutuo.VoxDiary.lifetime"

    init() {
        transactionListener = listenForTransactions()
        freeEntryCount = UserDefaults.standard.integer(forKey: "freeEntryCount")
        Task { @MainActor in
            await loadProducts()
        }
    }

    deinit {
        transactionListener?.cancel()
    }

    func loadProducts() async {
        do {
            let storeProducts = try await Product.products(for: [Self.monthlyID, Self.yearlyID, Self.lifetimeID])
            products = storeProducts.sorted { $0.price < $1.price }
            await updatePurchasedProducts()
        } catch {}
    }

    func purchase(_ product: Product) async -> Bool {
        guard !isLoading else { return false }
        isLoading = true
        defer { isLoading = false }

        do {
            let result = try await product.purchase()
            switch result {
            case .success(let verification):
                let transaction = try checkVerified(verification)
                await updatePurchasedProducts()
                await transaction.finish()
                return true
            case .userCancelled, .pending:
                return false
            @unknown default:
                return false
            }
        } catch {
            return false
        }
    }

    func restorePurchases() async {
        do {
            try await AppStore.sync()
            await updatePurchasedProducts()
        } catch {}
    }

    private func listenForTransactions() -> Task<Void, Never> {
        Task.detached { [weak self] in
            for await result in Transaction.updates {
                guard let self else { return }
                do {
                    let transaction = try self.checkVerified(result)
                    await self.updatePurchasedProducts()
                    await transaction.finish()
                } catch {}
            }
        }
    }

    private func checkVerified<T>(_ result: VerificationResult<T>) throws -> T {
        switch result {
        case .unverified(_, let error):
            throw error
        case .verified(let safe):
            return safe
        }
    }

    private func updatePurchasedProducts() async {
        var purchasedIDs: Set<String> = []

        for await result in Transaction.currentEntitlements {
            do {
                let transaction = try checkVerified(result)
                purchasedIDs.insert(transaction.productID)
            } catch {}
        }

        purchasedProductIDs = purchasedIDs
        isProUser = !purchasedIDs.isEmpty
    }

    var monthlyProduct: Product? {
        products.first { $0.id == Self.monthlyID }
    }

    var yearlyProduct: Product? {
        products.first { $0.id == Self.yearlyID }
    }

    var lifetimeProduct: Product? {
        products.first { $0.id == Self.lifetimeID }
    }

    var canRecord: Bool {
        isProUser || freeEntryCount < Self.maxFreeEntries
    }

    var freeEntriesRemaining: Int {
        max(0, Self.maxFreeEntries - freeEntryCount)
    }

    func incrementFreeEntryCount() {
        if !isProUser {
            freeEntryCount += 1
            UserDefaults.standard.set(freeEntryCount, forKey: "freeEntryCount")
        }
    }
}
