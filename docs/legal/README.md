# Legal pages for App Store

Host `PRIVACY.md` and `TERMS.md` as public HTTPS pages (App Store and paywall need **clickable URLs**, not raw GitHub blobs).

## Suggested URLs (pick one approach)

| Approach | Privacy URL | Terms URL |
|----------|-------------|-----------|
| **GitHub Pages** (repo `Recall-Watch`, `/docs`) | `https://oobaretin.github.io/Recall-Watch/privacy.html` | `https://oobaretin.github.io/Recall-Watch/terms.html` |
| **Custom domain** | `https://yourdomain.com/privacy` | `https://yourdomain.com/terms` |
| **Cloudflare Pages** | `https://recall-watch.pages.dev/privacy` | `https://recall-watch.pages.dev/terms` |

After hosting, set the same URLs in `ios/RecallWatch/Info.plist`:

- `PRIVACY_POLICY_URL`
- `TERMS_OF_USE_URL`

Rebuild the app. Links appear on the paywall and in Settings.

## GitHub Pages quick path

1. Enable Pages for this repo (Settings → Pages → branch `main`, folder `/docs` or copy `legal` HTML into `docs/`).
2. Convert or publish these markdown files as `privacy.html` / `terms.html`, or use a static site.
3. Verify both URLs load in Safari before submitting to App Review.