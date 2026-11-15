import Foundation
import RecallWatchCore

enum BackendAPI {
    struct MatchResponse: Decodable {
        let matches: [RemoteMatch]
        let checkedAt: String?
        let cacheFetchedAt: String?
    }

    struct RemoteMatch: Decodable {
        let watchlistItemID: String
        let recall: RemoteRecall
        let confidence: String
        let overlappingTokens: [String]

        func toModel() -> RecallMatch? {
            guard let itemId = UUID(uuidString: watchlistItemID),
                  let conf = MatchConfidence(rawValue: confidence)
            else { return nil }
            let recall = RecallRecord(
                id: recall.id,
                recallingFirm: recall.recallingFirm,
                productDescription: recall.productDescription,
                reasonForRecall: recall.reasonForRecall,
                reportDate: recall.reportDate,
                classification: recall.classification,
                codeInfo: recall.codeInfo,
                distributionPattern: recall.distributionPattern,
                status: recall.status
            )
            return RecallMatch(
                watchlistItemID: itemId,
                recall: recall,
                confidence: conf,
                overlappingTokens: overlappingTokens
            )
        }
    }

    struct RemoteRecall: Decodable {
        let id: String
        let recallingFirm: String?
        let productDescription: String?
        let reasonForRecall: String?
        let reportDate: String?
        let classification: String?
        let codeInfo: String?
        let distributionPattern: String?
        let status: String?
    }

    static func matchWatchlist(_ items: [WatchlistItem]) async throws -> [RecallMatch] {
        guard let base = AppConfiguration.workerBaseURL else {
            throw BackendError.workerNotConfigured
        }
        let url = base.appendingPathComponent("v1/match")
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        let payload: [String: Any] = [
            "watchlist": items.map { item in
                [
                    "id": item.id.uuidString,
                    "brand": item.brand,
                    "productName": item.productName,
                ]
            },
        ]
        request.httpBody = try JSONSerialization.data(withJSONObject: payload)

        let (data, response) = try await URLSession.shared.data(for: request)
        guard let http = response as? HTTPURLResponse, (200 ..< 300).contains(http.statusCode) else {
            throw URLError(.badServerResponse)
        }
        let decoded = try JSONDecoder().decode(MatchResponse.self, from: data)
        return decoded.matches.compactMap { $0.toModel() }
    }

    enum BackendError: LocalizedError {
        case workerNotConfigured
        var errorDescription: String? {
            switch self {
            case .workerNotConfigured: return "Worker URL is not configured in Info.plist."
            }
        }
    }
}