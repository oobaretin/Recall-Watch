import { fetchRecentFoodRecalls } from "./fda";
import type { FDACache } from "./types";

const FDA_CACHE_KEY = "fda:cache";

export async function getCachedRecalls(
  kv: KVNamespace,
  limit: number,
  maxAgeMinutes = 360,
): Promise<FDACache> {
  const raw = await kv.get(FDA_CACHE_KEY);
  if (raw) {
    const cached = JSON.parse(raw) as FDACache;
    const ageMs = Date.now() - new Date(cached.fetchedAt).getTime();
    if (ageMs < maxAgeMinutes * 60_000 && cached.recalls.length > 0) {
      return cached;
    }
  }
  return refreshFDACache(kv, limit);
}

export async function refreshFDACache(kv: KVNamespace, limit: number): Promise<FDACache> {
  const recalls = await fetchRecentFoodRecalls(limit);
  const payload: FDACache = {
    fetchedAt: new Date().toISOString(),
    recalls,
  };
  await kv.put(FDA_CACHE_KEY, JSON.stringify(payload), { expirationTtl: 86_400 });
  return payload;
}

export async function readFDACache(kv: KVNamespace): Promise<FDACache | null> {
  const raw = await kv.get(FDA_CACHE_KEY);
  return raw ? (JSON.parse(raw) as FDACache) : null;
}