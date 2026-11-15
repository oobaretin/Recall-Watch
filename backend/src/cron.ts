import { getCachedRecalls, refreshFDACache } from "./cache";
import { listDevices, saveDevice } from "./devices";
import { matchWatchlist } from "./matcher";
import { sendApnsPush, type ApnsEnv } from "./apns";

export type CronEnv = ApnsEnv & {
  RECALLWATCH_KV: KVNamespace;
  FDA_LOOKBACK_LIMIT?: string;
};

export async function runRecallCron(env: CronEnv): Promise<void> {
  const limit = Number(env.FDA_LOOKBACK_LIMIT ?? "250");
  await refreshFDACache(env.RECALLWATCH_KV, limit);
  const cache = await getCachedRecalls(env.RECALLWATCH_KV, limit, 24 * 60);

  const devices = await listDevices(env.RECALLWATCH_KV);
  for (const device of devices) {
    if (!device.pushToken || device.items.length === 0) continue;

    const matches = matchWatchlist(device.items, cache.recalls);
    const notified = new Set(device.notifiedRecallIds);

    for (const match of matches) {
      if (notified.has(match.recall.id)) continue;
      if (match.confidence !== "strong" && !device.isPro) continue;

      const title =
        match.confidence === "strong" ? "Likely recall match" : "Possible recall match";
      const product = match.recall.productDescription ?? "A product on your watchlist";
      const sent = await sendApnsPush(env, device.pushToken, device.pushEnvironment, {
        title,
        body: product.slice(0, 180),
        recallId: match.recall.id,
        confidence: match.confidence,
      });

      if (sent) {
        notified.add(match.recall.id);
      }
    }

    device.notifiedRecallIds = [...notified].slice(-500);
    await saveDevice(env.RECALLWATCH_KV, device);
  }
}