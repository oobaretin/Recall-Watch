# Recall Watch Privacy Policy

**Last updated:** November 27, 2026

Recall Watch (“we”, “the app”) helps you track grocery products and compare them to public FDA food enforcement data. This policy describes what the app collects and how it is used.

## Data we process

| Data | Purpose | Stored where |
|------|---------|----------------|
| **Product watchlist** (brand, product name, optional UPC) | Recall matching | On your device (SwiftData); optionally synced to our Cloudflare Worker if you use cloud checks (brand + product name only; UPC is not required on the server) |
| **Device identifier** | Sync watchlist and optional push notifications | Random UUID in your device Keychain |
| **Push notification token** | Send recall alerts | Cloudflare Worker (if you enable notifications and have a paid Apple push setup) |
| **Optional anonymous auth ID** | Link device across reinstall (only if you configure Supabase) | Supabase (if enabled) |
| **Subscription status** | Pro features | Apple StoreKit; entitlement state on device |
| **Barcode scans** | Product lookup | UPC sent to [Open Food Facts](https://world.openfoodfacts.org) when you scan or look up a code |

## Data we do not sell

We do not sell your personal information. We do not use your watchlist for advertising.

## Third-party services

- **openFDA / FDA enforcement API** — public recall records  
- **Open Food Facts** — product metadata from barcodes you submit  
- **Apple** — App Store, in-app purchases, push delivery  
- **Cloudflare Worker** (optional) — watchlist sync and recall matching you enable via `WORKER_BASE_URL`  
- **Supabase** (optional) — only if you replace placeholder keys in the app build

## Your choices

- Delete watchlist items in the app at any time.  
- Turn off notifications in iOS Settings.  
- Remove cloud sync by clearing the Worker URL in a custom build or not using cloud features.  
- Uninstalling the app removes on-device data.

## Children

The app is not directed at children under 13.

## Contact

For privacy questions, contact the developer at the email listed on the App Store product page (or replace this line with your support email).

## Changes

We may update this policy. Continued use after changes means you accept the updated policy.