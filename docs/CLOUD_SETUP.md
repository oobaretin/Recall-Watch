# Cloud setup (Worker + APNs + optional Supabase)

## Architecture

```text
iOS (SwiftUI + VisionKit)
  → Keychain deviceId (+ optional Supabase anonymous user id)
  → Worker: register push token, sync watchlist (brand + product name only; no UPC on server)
  → Cron (every 6h): refresh openFDA cache in KV → match → APNs
```

## 1. Cloudflare Worker

**One-shot (after login):**

```bash
cd backend
npx wrangler login    # once per machine
```

**First time on this Cloudflare account:** open [Workers onboarding](https://dash.cloudflare.com/?to=/:account/workers/onboarding) and **register a `workers.dev` subdomain** (Wrangler cannot deploy without this).

```bash
npm run provision     # KV + update wrangler.toml + deploy + health check
```

If deploy fails with “register a workers.dev subdomain”, complete onboarding, then run **`npx wrangler deploy`** in your terminal (answer **yes** to register if prompted).

Then set `WORKER_BASE_URL` in `ios/RecallWatch/Info.plist` to `https://recallwatch-api.<your-subdomain>.workers.dev`.

**Manual steps** (if you prefer):

```bash
cd backend
npm install
wrangler kv namespace create RECALLWATCH_KV
```

Paste the returned `id` into `wrangler.toml` (`[[kv_namespaces]]`).

```bash
wrangler secret put APNS_KEY_ID
wrangler secret put APNS_TEAM_ID
wrangler secret put APNS_PRIVATE_KEY   # paste .p8 contents; newlines as \n
wrangler secret put CRON_SECRET          # optional
npm run deploy
```

Manual cron test:

```bash
curl -X POST "$WORKER_URL/v1/cron/run" -H "x-cron-secret: $CRON_SECRET"
```

## 2. Apple Push (APNs)

**Personal (free) Apple teams cannot use Push Notifications.** `RecallWatch.entitlements` is intentionally empty so you can run on a device while prototyping. Watchlist sync and local notification permission UI still work; remote APNs tokens require a paid membership.

When you join the Apple Developer Program:

1. In Apple Developer: Keys → create **Apple Push Notifications service (APNs)** key (.p8).
2. Note **Key ID** and **Team ID**.
3. In Xcode: **Signing & Capabilities** → add **Push Notifications** for `com.recallwatch.app`.
4. Add to `RecallWatch.entitlements`: key `aps-environment` → `development` (Debug) or `production` (Release/TestFlight).

## 3. iOS `Info.plist`

Set `WORKER_BASE_URL` to your Worker URL (remove `REPLACE_` prefix behavior by replacing the placeholder value).

Optional Supabase (enable **Anonymous sign-in** in Authentication providers):

- `SUPABASE_URL`
- `SUPABASE_ANON_KEY`

If omitted, the app uses Keychain `deviceId` only.

## 4. Privacy note

The Worker stores **brand + product name + opaque item id** for matching—not full UPC—unless you choose to extend `WatchlistSyncBody` later. Push tokens are stored per device for APNs only.