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

## UX & design system

The iOS app uses a small shared design layer under `ios/RecallWatch/Design/` and reusable components in `ios/RecallWatch/Components/`.

| Token / helper | Purpose |
|----------------|---------|
| `ColorTokens`, `SpacingTokens`, `MotionTokens` | Semantic colors, 44pt touch targets, spring timing (under ~400ms feedback) |
| `HapticFeedback`, `SuccessPulse` | Success pulse + `UIImpact`/`UINotification` haptics |
| `MotionAccess` | Respects **Reduce Motion** |
| `PrimaryActionButton`, `EmptyStateView`, `ErrorBannerView`, `LoadingRow` | One primary CTA per screen, loading / empty / error |

**Tab UX (high level):**

- **Scan** — bottom **Scan barcode** CTA, redacted lookup preview, manual UPC in a disclosure group.
- **Watchlist** — SwiftData persistence; cards expand with `matchedGeometryEffect` into item detail → FDA recall drill-down.
- **Alerts** — staggered mask reveal on match cards; bottom **Check for recalls**.
- **Settings / onboarding / paywall** — card layout, progressive disclosure, selectable StoreKit plans with a single subscribe CTA.

Persistence: watchlist items live in **SwiftData** (`WatchlistEntity`); one-time migration from legacy `UserDefaults` JSON. See [docs/DEVICE_TESTING.md](docs/DEVICE_TESTING.md) for Personal Team signing.

## Legal (App Store)

Draft policies live in [docs/legal/](docs/legal/). Host them at public HTTPS URLs and match `PRIVACY_POLICY_URL` / `TERMS_OF_USE_URL` in `Info.plist` (default suggestion: GitHub Pages — see [docs/legal/README.md](docs/legal/README.md)).

## Disclaimer

Informational only—not medical or legal advice. Users should confirm with FDA, CPSC, and the manufacturer.