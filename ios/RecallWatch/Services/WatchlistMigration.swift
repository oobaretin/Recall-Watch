import Foundation
import RecallWatchCore
import SwiftData

/// One-time import from `watchlist.items.v1` (UserDefaults JSON).
enum WatchlistMigration {
    private static let legacyKey = "watchlist.items.v1"
    private static let completedKey = "watchlist.swiftdata.migrated.v1"

    @MainActor
    static func migrateIfNeeded(context: ModelContext) {
        guard !UserDefaults.standard.bool(forKey: completedKey) else { return }

        if let data = UserDefaults.standard.data(forKey: legacyKey),
           let legacy = try? JSONDecoder().decode([WatchlistItem].self, from: data)
        {
            for item in legacy {
                context.insert(WatchlistEntity(from: item))
            }
        }

        do {
            try context.save()
            UserDefaults.standard.set(true, forKey: completedKey)
            UserDefaults.standard.removeObject(forKey: legacyKey)
        } catch {
            // Leave legacy data in place so a later launch can retry.
        }
    }
}