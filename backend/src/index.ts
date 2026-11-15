import { getCachedRecalls, readFDACache } from "./cache";
import { runRecallCron, type CronEnv } from "./cron";
import { getDevice, registerDevice, syncWatchlist } from "./devices";
import { matchWatchlist, type WatchlistItem } from "./matcher";
import type { DeviceRegisterBody, WatchlistSyncBody } from "./types";

export interface Env extends CronEnv {
  FDA_LOOKBACK_LIMIT?: string;
  CRON_SECRET?: string;
}

function json(data: unknown, status = 200): Response {
  return Response.json(data, { status });
}

export default {
  async fetch(request: Request, env: Env): Promise<Response> {
    const url = new URL(request.url);

    if (request.method === "GET" && url.pathname === "/health") {
      return json({ ok: true });
    }

    if (request.method === "GET" && url.pathname === "/v1/recalls/recent") {
      const limit = Number(env.FDA_LOOKBACK_LIMIT ?? "100");
      const cache = await getCachedRecalls(env.RECALLWATCH_KV, limit);
      return json(cache);
    }

    if (request.method === "GET" && url.pathname === "/v1/recalls/cache-meta") {
      const cache = await readFDACache(env.RECALLWATCH_KV);
      return json({
        cached: Boolean(cache),
        fetchedAt: cache?.fetchedAt ?? null,
        count: cache?.recalls.length ?? 0,
      });
    }

    if (request.method === "POST" && url.pathname === "/v1/devices/register") {
      let body: DeviceRegisterBody;
      try {
        body = (await request.json()) as DeviceRegisterBody;
      } catch {
        return json({ error: "Invalid JSON" }, 400);
      }
      if (!body.deviceId) return json({ error: "deviceId required" }, 400);
      const record = await registerDevice(env.RECALLWATCH_KV, body);
      return json({ device: sanitizeDevice(record) });
    }

    if (request.method === "POST" && url.pathname === "/v1/watchlist/sync") {
      let body: WatchlistSyncBody;
      try {
        body = (await request.json()) as WatchlistSyncBody;
      } catch {
        return json({ error: "Invalid JSON" }, 400);
      }
      if (!body.deviceId) return json({ error: "deviceId required" }, 400);
      try {
        const record = await syncWatchlist(env.RECALLWATCH_KV, body);
        return json({ device: sanitizeDevice(record) });
      } catch {
        return json({ error: "Device not registered" }, 404);
      }
    }

    if (request.method === "GET" && url.pathname.startsWith("/v1/devices/")) {
      const deviceId = url.pathname.replace("/v1/devices/", "");
      const record = await getDevice(env.RECALLWATCH_KV, deviceId);
      if (!record) return json({ error: "Not found" }, 404);
      return json({ device: sanitizeDevice(record) });
    }

    if (request.method === "POST" && url.pathname === "/v1/match") {
      let body: { watchlist?: WatchlistItem[] };
      try {
        body = (await request.json()) as { watchlist?: WatchlistItem[] };
      } catch {
        return json({ error: "Invalid JSON" }, 400);
      }

      const watchlist = body.watchlist ?? [];
      if (watchlist.length === 0) {
        return json({ matches: [] });
      }

      const limit = Number(env.FDA_LOOKBACK_LIMIT ?? "250");
      const cache = await getCachedRecalls(env.RECALLWATCH_KV, limit);
      const matches = matchWatchlist(watchlist, cache.recalls);
      return json({ matches, checkedAt: new Date().toISOString(), cacheFetchedAt: cache.fetchedAt });
    }

    if (request.method === "POST" && url.pathname === "/v1/cron/run") {
      const token = request.headers.get("x-cron-secret");
      if (env.CRON_SECRET && token !== env.CRON_SECRET) {
        return json({ error: "Unauthorized" }, 401);
      }
      await runRecallCron(env);
      return json({ ok: true });
    }

    return json({ error: "Not found" }, 404);
  },

  async scheduled(_event: ScheduledEvent, env: Env, ctx: ExecutionContext): Promise<void> {
    ctx.waitUntil(runRecallCron(env));
  },
};

function sanitizeDevice(device: Awaited<ReturnType<typeof getDevice>>) {
  if (!device) return null;
  return {
    deviceId: device.deviceId,
    authUserId: device.authUserId,
    hasPushToken: Boolean(device.pushToken),
    pushEnvironment: device.pushEnvironment,
    itemCount: device.items.length,
    updatedAt: device.updatedAt,
    isPro: device.isPro ?? false,
  };
}