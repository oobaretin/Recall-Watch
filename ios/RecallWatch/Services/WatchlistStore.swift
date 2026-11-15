import Foundation
import Observation
import RecallWatchCore

@Observable
final class WatchlistStore {
    static let freeItemLimit = 10

    private(set) var items: [WatchlistItem] = []
    var isPro: Bool = false

    private let storageKey = "watchlist.items.v1"

    init() {
        load()
    }

    var canAddItem: Bool {
        isPro || items.count < Self.freeItemLimit
    }

    var onWatchlistChanged: (([WatchlistItem]) -> Void)?

    func add(barcode: String?, brand: String, productName: String) throws {
        guard canAddItem else {
            throw WatchlistError.limitReached
        }
        let item = WatchlistItem(barcode: barcode, brand: brand, productName: productName)
        items.insert(item, at: 0)
        save()
        onWatchlistChanged?(items)
    }

    func remove(at offsets: IndexSet) {
        items.remove(atOffsets: offsets)
        save()
        onWatchlistChanged?(items)
    }

    func remove(id: UUID) {
        items.removeAll { $0.id == id }
        save()
        onWatchlistChanged?(items)
    }

    private func load() {
        guard let data = UserDefaults.standard.data(forKey: storageKey) else { return }
        items = (try? JSONDecoder().decode([WatchlistItem].self, from: data)) ?? []
    }

    private func save() {
        guard let data = try? JSONEncoder().encode(items) else { return }
        UserDefaults.standard.set(data, forKey: storageKey)
    }

    enum WatchlistError: LocalizedError {
        case limitReached

        var errorDescription: String? {
            "Free plan allows \(WatchlistStore.freeItemLimit) items. Upgrade to Pro for unlimited."
        }
    }
}