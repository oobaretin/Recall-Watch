const WINDOW_MS = 60_000;
const DEFAULT_LIMIT = 120;

export async function rateLimit(
  kv: KVNamespace,
  clientKey: string,
  limit = DEFAULT_LIMIT
): Promise<{ allowed: boolean; remaining: number }> {
  const window = Math.floor(Date.now() / WINDOW_MS);
  const key = `rl:${clientKey}:${window}`;
  const raw = await kv.get(key);
  const count = raw ? Number.parseInt(raw, 10) : 0;
  if (Number.isNaN(count)) {
    await kv.put(key, "1", { expirationTtl: 120 });
    return { allowed: true, remaining: limit - 1 };
  }
  if (count >= limit) {
    return { allowed: false, remaining: 0 };
  }
  await kv.put(key, String(count + 1), { expirationTtl: 120 });
  return { allowed: true, remaining: limit - count - 1 };
}

export function clientKeyFromRequest(request: Request): string {
  const ip = request.headers.get("CF-Connecting-IP") ?? "unknown";
  return ip;
}