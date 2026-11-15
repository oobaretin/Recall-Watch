const STOP = new Set([
  "the",
  "and",
  "for",
  "with",
  "from",
  "inc",
  "llc",
  "ltd",
  "co",
  "corp",
  "company",
  "foods",
  "food",
  "usa",
  "us",
  "brand",
]);

export type WatchlistItem = {
  id: string;
  brand: string;
  productName: string;
};

export type RecallRecord = {
  id: string;
  recallingFirm?: string;
  productDescription?: string;
  reasonForRecall?: string;
  reportDate?: string;
};

export type MatchConfidence = "strong" | "possible";

export type RecallMatch = {
  watchlistItemID: string;
  recall: RecallRecord;
  confidence: MatchConfidence;
  overlappingTokens: string[];
};

export function tokenize(text: string): string[] {
  return text
    .toLowerCase()
    .replace(/[^a-z0-9]+/g, " ")
    .split(" ")
    .map((t) => t.trim())
    .filter((t) => t.length >= 3 && !STOP.has(t));
}

export function matchWatchlist(
  watchlist: WatchlistItem[],
  recalls: RecallRecord[],
): RecallMatch[] {
  const results: RecallMatch[] = [];

  for (const item of watchlist) {
    const itemTokens = new Set(tokenize(`${item.brand} ${item.productName}`));
    const brandTokens = new Set(tokenize(item.brand));
    if (itemTokens.size === 0) continue;

    for (const recall of recalls) {
      const recallTokens = new Set(
        tokenize(`${recall.recallingFirm ?? ""} ${recall.productDescription ?? ""}`),
      );
      const overlap = [...itemTokens].filter((t) => recallTokens.has(t));
      const brandOverlap = [...brandTokens].filter((t) => recallTokens.has(t));

      let confidence: MatchConfidence | null = null;
      if (overlap.length >= 3 || (brandOverlap.length >= 1 && overlap.length >= 2)) {
        confidence = "strong";
      } else if (overlap.length >= 2 || brandOverlap.length >= 1) {
        confidence = "possible";
      }

      if (confidence) {
        results.push({
          watchlistItemID: item.id,
          recall,
          confidence,
          overlappingTokens: overlap.sort(),
        });
      }
    }
  }

  const seen = new Set<string>();
  return results.filter((m) => {
    const key = `${m.watchlistItemID}-${m.recall.id}`;
    if (seen.has(key)) return false;
    seen.add(key);
    return true;
  });
}