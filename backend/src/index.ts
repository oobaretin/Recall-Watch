import { getCachedRecalls, readFDACache } from "./cache";
import { runRecallCron, type CronEnv } from "./cron";
import { registerDevice, syncWatchlist } from "./devices";
import { matchWatchlist, type WatchlistItem } from "./matcher";
import { clientKeyFromRequest, rateLimit } from "./rateLimit";
import type { DeviceRegisterBody, WatchlistSyncBody } from "./types";
import {
  validateDeviceId,
  validateMatchBody,
  validateRegisterBody,
  validateSyncBody,
} from "./validation";

export interface Env extends CronEnv {
  FDA_LOOKBACK_LIMIT?: string;
  CRON_SECRET?: string;
}

function json(data: unknown, status = 200, extraHeaders?: Record<string, string>): Response {
  return Response.json(data, {
    status,
    headers: {
      "X-Content-Type-Options": "nosniff",
      "Referrer-Policy": "no-referrer",
      "X-Frame-Options": "DENY",
      "Permissions-Policy": "interest-cohort=()",
      ...extraHeaders,
    },
  });
}

export default {
  async fetch(request: Request, env: Env): Promise<Response> {
    const url = new URL(request.url);
    const rate = await rateLimit(env.RECALLWATCH_KV, clientKeyFromRequest(request));
    if (!rate.allowed) {
      return json({ error: "Too many requests" }, 429, { "Retry-After": "60" });
    }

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
      const err = validateRegisterBody(body);
      if (err) return json({ error: err }, 400);
      const record = await registerDevice(env.RECALLWATCH_KV, body);
      return json({
        device: {
          deviceId: record.deviceId,
          hasPushToken: Boolean(record.pushToken),
          itemCount: record.items.length,
          updatedAt: record.updatedAt,
        },
      });
    }

    if (request.method === "POST" && url.pathname === "/v1/watchlist/sync") {
      let body: WatchlistSyncBody;
      try {
        body = (await request.json()) as WatchlistSyncBody;
      } catch {
        return json({ error: "Invalid JSON" }, 400);
      }
      const err = validateSyncBody(body);
      if (err) return json({ error: err }, 400);
      try {
        const record = await syncWatchlist(env.RECALLWATCH_KV, body);
        return json({
          device: {
            deviceId: record.deviceId,
            itemCount: record.items.length,
            updatedAt: record.updatedAt,
          },
        });
      } catch {
        return json({ error: "Device not registered" }, 404);
      }
    }

    if (request.method === "POST" && url.pathname === "/v1/match") {
      let body: { watchlist?: WatchlistItem[] };
      try {
        body = (await request.json()) as { watchlist?: WatchlistItem[] };
      } catch {
        return json({ error: "Invalid JSON" }, 400);
      }

      const watchlist = body.watchlist ?? [];
      const err = validateMatchBody(watchlist);
      if (err) return json({ error: err }, 400);
      if (watchlist.length === 0) {
        return json({ matches: [] });
      }

      const limit = Number(env.FDA_LOOKBACK_LIMIT ?? "250");
      const cache = await getCachedRecalls(env.RECALLWATCH_KV, limit);
      const matches = matchWatchlist(watchlist, cache.recalls);
      return json({ matches, checkedAt: new Date().toISOString(), cacheFetchedAt: cache.fetchedAt });
    }

    if (request.method === "POST" && url.pathname === "/v1/cron/run") {
      if (!env.CRON_SECRET) {
        return json({ error: "Manual cron disabled (set CRON_SECRET)" }, 503);
      }
      const token = request.headers.get("x-cron-secret");
      if (token !== env.CRON_SECRET) {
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