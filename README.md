# Recall Watch (US)

iOS utility that watches pantry products (barcode via Open Food Facts) and alerts you when they may match [openFDA](https://open.fda.gov/) recall enforcement records.

**Stack:** SwiftUI (iOS 17+), Swift package for matching logic, optional Cloudflare Worker for batched FDA polling and future push.

## Open in Xcode

1. Open `ios/RecallWatch.xcodeproj` in Xcode 16+.
2. Select your Team under **Signing & Capabilities**.
3. Run on simulator or device (camera scan needs a physical device).

## Backend (optional)

For scheduled FDA fetches and a central match API:

```bash
cd backend
npm install
npm run dev
```

Deploy:

```bash
npm run deploy
```

Set `FDA_LOOKBACK_DAYS` in `wrangler.toml` vars if needed.

## Architecture

```text
iOS (SwiftUI + VisionKit barcode)
  → Keychain deviceId (+ optional Supabase anonymous user id)
  → Worker (Cloudflare, KV + cron every 6h)
      → cache openFDA recalls by date
      → match watchlist (brand + product name; no UPC on server)
      → APNs for new matches
  → On-device openFDA fallback if WORKER_BASE_URL is unset
```

See [docs/CLOUD_SETUP.md](docs/CLOUD_SETUP.md) for Worker, APNs, and Supabase.

## App Store products (configure in App Store Connect)

| ID | Type |
|----|------|
| `recallwatch.pro.monthly` | Auto-renewable subscription |
| `recallwatch.pro.yearly` | Auto-renewable subscription |

Free tier: 10 watchlist items (see `WatchlistStore.freeItemLimit`).

### StoreKit in Simulator

The **RecallWatch** scheme uses `RecallWatch/Configuration/RecallWatch.storekit` so `recallwatch.pro.monthly` and `recallwatch.pro.yearly` load without App Store Connect. Stop and **Run (⌘R)** again after pulling this file.

For TestFlight/App Store, create matching auto-renewable subscriptions in App Store Connect with the same product IDs.

## Disclaimer

Informational only—not medical or legal advice. Users should confirm with FDA, CPSC, and the manufacturer.