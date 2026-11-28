import Foundation
import Observation
import RecallWatchCore
import SwiftData

@Observable
@MainActor
final class WatchlistStore {
    static let freeItemLimit = 10

    private(set) var items: [WatchlistItem] = []
    private(set) var persistenceError: String?
    private(set) var isLoading = true

    var isPro: Bool = false

    private let modelContext: ModelContext

    var onWatchlistChanged: (([WatchlistItem]) -> Void)?

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
        WatchlistMigration.migrateIfNeeded(context: modelContext)
        reload()
        isLoading = false
    }

    var canAddItem: Bool {
        isPro || items.count < Self.freeItemLimit
    }

    func add(barcode: String?, brand: String, productName: String) throws {
        guard canAddItem else {
            throw WatchlistError.limitReached
        }

        let item = WatchlistItem(barcode: barcode, brand: brand, productName: productName)
        let previous = items
        items.insert(item, at: 0)
        onWatchlistChanged?(items)

        modelContext.insert(WatchlistEntity(from: item))
        do {
            try modelContext.save()
            persistenceError = nil
        } catch {
            items = previous
            onWatchlistChanged?(items)
            persistenceError = error.localizedDescription
            throw WatchlistError.saveFailed
        }
    }

    func remove(at offsets: IndexSet) {
        let ids = offsets.map { items[$0].id }
        for id in ids {
            remove(id: id)
        }
    }

    func remove(id: UUID) {
        let previous = items
        items.removeAll { $0.id == id }
        onWatchlistChanged?(items)

        if let entity = fetchEntity(id: id) {
            modelContext.delete(entity)
        }
        do {
            try modelContext.save()
            persistenceError = nil
        } catch {
            items = previous
            onWatchlistChanged?(items)
            persistenceError = error.localizedDescription
        }
    }

    func clearPersistenceError() {
        persistenceError = nil
    }

    private func reload() {
        let descriptor = FetchDescriptor<WatchlistEntity>(
            sortBy: [SortDescriptor(\.addedAt, order: .reverse)]
        )
        do {
            items = try modelContext.fetch(descriptor).map { $0.toDomain() }
            persistenceError = nil
        } catch {
            items = []
            persistenceError = error.localizedDescription
        }
    }

    private func fetchEntity(id: UUID) -> WatchlistEntity? {
        var descriptor = FetchDescriptor<WatchlistEntity>(
            predicate: #Predicate { $0.id == id }
        )
        descriptor.fetchLimit = 1
        return try? modelContext.fetch(descriptor).first
    }

    enum WatchlistError: LocalizedError {
        case limitReached
        case saveFailed

        var errorDescription: String? {
            switch self {
            case .limitReached:
                "Free plan allows \(WatchlistStore.freeItemLimit) items. Upgrade to Pro for unlimited."
            case .saveFailed:
                "Could not save your watchlist. Try again."
            }
        }
    }
}