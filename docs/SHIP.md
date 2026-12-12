# Ship checklist (Recall Watch)

Use this after feature work is on `main`.

## 1. Legal URLs (GitHub Pages)

1. Repo **Settings → Pages → Build from branch `main`, folder `/docs`**.
2. Confirm in Safari:
   - `https://oobaretin.github.io/Recall-Watch/privacy.html`
   - `https://oobaretin.github.io/Recall-Watch/terms.html`
3. `Info.plist` already points at `/privacy` and `/terms`; if Pages serves `.html` only, either add redirects or update plist to `.../privacy.html` and `.../terms.html`.

## 2. Cloudflare Worker

```bash
cd backend
npm install
npx wrangler login          # once
npm run provision           # or: npm run deploy
```

Set `WORKER_BASE_URL` in `ios/RecallWatch/Info.plist` to your workers.dev URL.

## 3. iOS build

- Deployment target **iOS 18.0**.
- Scheme **RecallWatch** → Run → StoreKit config **RecallWatch.storekit**.
- App icon: **1024×1024, no alpha** (flattened in asset catalog).

## 4. TestFlight (Personal Team → paid Program for distribution)

1. Xcode → **Product → Archive** (Generic iOS Device or Any iOS).
2. **Distribute App → App Store Connect** (requires Apple Developer Program for external testers).
3. Fill App Store Connect metadata, age rating, privacy nutrition labels (align with `docs/legal/PRIVACY.md`).
4. For simulator-only QA: run on device from Xcode per `docs/DEVICE_TESTING.md`.

## 5. App Review notes

- Informational recall matching; not medical advice (copy in app + Terms).
- Demo: manual UPC **0049000040579** or any grocery barcode.
- Pro: StoreKit sandbox / subscription disclosure on paywall.