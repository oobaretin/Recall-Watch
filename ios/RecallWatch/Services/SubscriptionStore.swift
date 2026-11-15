import Foundation
import Observation
import StoreKit

@Observable
final class SubscriptionStore {
  private(set) var products: [Product] = []
  private(set) var isPro: Bool = false

  private let productIDs = ["recallwatch.pro.monthly", "recallwatch.pro.yearly"]
  private var updates: Task<Void, Never>?

  init() {
    updates = listenForTransactions()
    Task { await loadProducts() }
    Task { await refreshEntitlements() }
  }

  deinit {
    updates?.cancel()
  }

  func loadProducts() async {
    do {
      products = try await Product.products(for: productIDs)
        .sorted { $0.price < $1.price }
    } catch {
      products = []
    }
  }

  func purchase(_ product: Product) async throws {
    let result = try await product.purchase()
    switch result {
    case .success(let verification):
      let transaction = try checkVerified(verification)
      await transaction.finish()
      await refreshEntitlements()
    case .userCancelled, .pending:
      break
    @unknown default:
      break
    }
  }

  func restore() async {
    try? await AppStore.sync()
    await refreshEntitlements()
  }

  func refreshEntitlements() async {
    var active = false
    for await result in Transaction.currentEntitlements {
      if let transaction = try? checkVerified(result),
         productIDs.contains(transaction.productID) {
        active = true
      }
    }
    isPro = active
  }

  private func listenForTransactions() -> Task<Void, Never> {
    Task.detached { [weak self] in
      for await result in Transaction.updates {
        guard let self else { continue }
        if let transaction = try? self.checkVerified(result) {
          await transaction.finish()
          await self.refreshEntitlements()
        }
      }
    }
  }

  private func checkVerified<T>(_ result: VerificationResult<T>) throws -> T {
    switch result {
    case .unverified: throw StoreError.failedVerification
    case .verified(let safe): return safe
    }
  }

  enum StoreError: Error {
    case failedVerification
  }
}