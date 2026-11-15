import Foundation

public enum RecallMatcher: Sendable {
    private static let stopWords: Set<String> = [
        "the", "and", "for", "with", "from", "inc", "llc", "ltd", "co", "corp",
        "company", "foods", "food", "llc.", "inc.", "usa", "us", "brand",
    ]

    public static func tokenize(_ text: String) -> [String] {
        let lowered = text.lowercased()
        let replaced = lowered.unicodeScalars.map { scalar in
            CharacterSet.alphanumerics.contains(scalar) ? Character(scalar) : " "
        }
        let cleaned = String(String(replaced).split(separator: " ").joined(separator: " "))
        return cleaned
            .split(separator: " ")
            .map(String.init)
            .filter { $0.count >= 3 && !stopWords.contains($0) }
    }

    public static func matches(
        watchlist: [WatchlistItem],
        recalls: [RecallRecord]
    ) -> [RecallMatch] {
        var results: [RecallMatch] = []
        for item in watchlist {
            let itemTokens = Set(item.matchTokens)
            let brandTokens = Set(tokenize(item.brand))
            guard !itemTokens.isEmpty else { continue }

            for recall in recalls {
                let firm = recall.recallingFirm ?? ""
                let desc = recall.productDescription ?? ""
                let recallTokens = Set(tokenize("\(firm) \(desc)"))
                let overlap = itemTokens.intersection(recallTokens)
                let brandOverlap = brandTokens.intersection(recallTokens)

                let confidence: MatchConfidence?
                if overlap.count >= 3 || (brandOverlap.count >= 1 && overlap.count >= 2) {
                    confidence = .strong
                } else if overlap.count >= 2 || brandOverlap.count >= 1 {
                    confidence = .possible
                } else {
                    confidence = nil
                }

                if let confidence {
                    results.append(
                        RecallMatch(
                            watchlistItemID: item.id,
                            recall: recall,
                            confidence: confidence,
                            overlappingTokens: Array(overlap).sorted()
                        )
                    )
                }
            }
        }
        return dedupe(results)
    }

    private static func dedupe(_ matches: [RecallMatch]) -> [RecallMatch] {
        var seen = Set<String>()
        var output: [RecallMatch] = []
        for match in matches {
            let key = "\(match.watchlistItemID.uuidString)-\(match.recall.id)"
            if seen.insert(key).inserted {
                output.append(match)
            }
        }
        return output.sorted { lhs, rhs in
            if lhs.confidence != rhs.confidence {
                return lhs.confidence == .strong
            }
            return (lhs.recall.reportDate ?? "") > (rhs.recall.reportDate ?? "")
        }
    }
}