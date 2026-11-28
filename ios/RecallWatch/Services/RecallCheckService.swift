import Foundation
import Observation
import RecallWatchCore

@Observable
final class RecallCheckService {
    private(set) var matches: [RecallMatch] = []
    private(set) var isLoading = false
    private(set) var lastChecked: Date?
    private(set) var errorMessage: String?

    private let storageKey = "recall.matches.v1"
    private let lastCheckKey = "recall.lastChecked.v1"

    init() {
        load()
    }

    func refresh(watchlist: [WatchlistItem]) async {
        guard !watchlist.isEmpty else {
            matches = []
            return
        }

        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            let found: [RecallMatch]
            if AppConfiguration.enableCloudChecks {
                found = try await BackendAPI.matchWatchlist(watchlist)
            } else {
                let recalls = try await FDAAPI.fetchRecentRecalls(limit: 250)
                found = RecallMatcher.matches(watchlist: watchlist, recalls: recalls)
            }
            matches = found
            lastChecked = Date()
            persist()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func dismissMatch(_ match: RecallMatch) {
        matches.removeAll { $0.watchlistItemID == match.watchlistItemID && $0.recall.id == match.recall.id }
        persist()
    }

    func clearError() {
        errorMessage = nil
    }

    private func persist() {
        if let data = try? JSONEncoder().encode(matches) {
            UserDefaults.standard.set(data, forKey: storageKey)
        }
        if let lastChecked {
            UserDefaults.standard.set(lastChecked, forKey: lastCheckKey)
        }
    }

    private func load() {
        if let data = UserDefaults.standard.data(forKey: storageKey),
           let decoded = try? JSONDecoder().decode([RecallMatch].self, from: data) {
            matches = decoded
        }
        lastChecked = UserDefaults.standard.object(forKey: lastCheckKey) as? Date
    }
}