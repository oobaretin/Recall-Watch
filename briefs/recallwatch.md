# Brief: Recall Watch (US product recall watchlist, iOS)

Read [AGENT_BRIEF.md](../AGENT_BRIEF.md) first: its tools, rules, and final report all apply.
This file only changes what you explore and what counts as success.

## What this app is

Recall Watch helps people track grocery and consumer products and surface **informational**
US recall matches (openFDA and related data via a Cloudflare Worker). It is **not** medical
advice, diagnosis, or a guarantee that a product is safe. Matching is heuristic; false
negatives and false positives are possible.

Bundle id: `com.recallwatch.app`. Main tabs: **Scan**, **Watchlist**, **Alerts**, **Settings**.

## Disclaimers to respect as a tester

- Treat all recall alerts as **informational**; note if copy is unclear or overclaims safety.
- Network/API failures are valid findings: the app should still feel usable and explain errors.
- Do not complete real in-app purchases; StoreKit testing on Simulator is enough to inspect paywall UX.

## Charter (follow in order, then branch by persona goal)

1. **First launch / onboarding**
   - Complete onboarding or skip if offered.
   - If notification permission appears, try both paths once (allow vs not now) if your persona would.
   - Confirm you land on the main tab UI (Scan tab by default).

2. **Scan → add a product**
   - Prefer **Enter code manually** (expand disclosure) if the camera/scanner is unreliable in CI.
   - Try a real grocery UPC (example: **0049000040579** — Coca-Cola 12 oz can; any valid UPC is fine).
   - Confirm loading state, success or error banner, and that the product appears on **Watchlist**.
   - If free-tier limits block adds, note the paywall and whether messaging is clear.

3. **Watchlist**
   - Open at least one product card; expand detail if available.
   - Use **Check recalls** (toolbar/menu) and observe loading, errors, or empty state.

4. **Alerts**
   - Open **Alerts** tab. If matches exist, open an alert/detail screen; if none, note empty state copy.

5. **Settings / account / legal**
   - Open **Settings**: notification toggles, “Show onboarding again”, subscription status.
   - Open **Privacy Policy** and **Terms of Use** links if present (may open in Safari).
   - Open paywall entry points if visible (e.g. from watchlist limit); do not buy a subscription.

6. **Resilience**
   - With slow or failed API responses, confirm the app does not crash and errors are readable.
   - Worker base URL is configured in the app; CI may block some hosts—report UX either way.

## Out of scope

- Android (this run is iOS only).
- Creating a real Apple ID purchase or production push notifications.
- Verifying recall data against FDA ground truth (report UX and obvious data bugs only).

## Persona goals

After the charter, continue with your persona’s `goal` from `personas.json`. Tie findings to
tasks a parent, caregiver, or budget-conscious shopper would care about.