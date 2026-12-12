# Agent testers (Recall Watch)

Automated **Claude Code** personas exercise Recall Watch on the **iOS Simulator** via GitHub Actions,
using tooling vendored from [mobile-agent-testers](https://github.com/pierridotite/mobile-agent-testers)
(MIT — see [`third-party/mobile-agent-testers/`](../third-party/mobile-agent-testers/)).

Recall Watch has **no Android app**. Always set `android_personas=none`.

## Prerequisites

- [GitHub CLI](https://cli.github.com/) authenticated: `gh auth login`
- **Actions** enabled on the repo (public repos: macOS minutes still apply for iOS builds)
- One-time local setup (secrets + encryption key): [**Setup**](#one-time-setup-setupsh) below
- Anthropic: `CLAUDE_CODE_OAUTH_TOKEN` **or** `ANTHROPIC_API_KEY` (set by `setup.sh`)

## One-time setup (`setup.sh`)

From the repo root on macOS:

```bash
./setup.sh
```

This script:

1. Generates your artifact keypair (`~/.mobile-agent-testers/<repo>_private.pem` — **never commit**)
2. Sets GitHub Actions secrets: `ARTIFACT_PASSPHRASE`, and your Claude credential
3. Commits **`results_public.pem`** to this repo (required for the workflow)

On Windows, use `setup.ps1` if you prefer PowerShell.

The workflow **refuses to run** while `results_public.pem` is still the template’s public key.

## Run iOS agents (recommended inputs)

Workflow file: [`.github/workflows/agent-testers.yml`](../.github/workflows/agent-testers.yml)

Defaults are already tuned for Recall Watch (`app_dir=ios`, `framework=native`, `brief=briefs/recallwatch.md`).
You can dispatch from the Actions UI or:

```bash
gh workflow run agent-testers.yml \
  -f android_personas=none \
  -f ios_personas=clara,jonas \
  -f app_dir=ios \
  -f app_id=com.recallwatch.app \
  -f framework=native \
  -f source_repo= \
  -f brief=briefs/recallwatch.md
```

- `source_repo` empty = **this repository** (correct for Recall Watch).
- More personas: comma-separated ids from [`personas.json`](../personas.json), or `all` (costly).
- Cheaper model: add `-f model=haiku`.

Optional repo variable if scheme detection fails:

```bash
gh variable set IOS_SCHEME --body RecallWatch
```

Watch the run:

```bash
gh run watch
```

## Collect and read results

After the run finishes:

```bash
bash scripts/collect.sh <run_id>
```

Decrypt uses your local private key from `~/.mobile-agent-testers/`. Output lands under
`runs/<run_id>/`, including **`SUMMARY.md`** and per-persona reports/screenshots.

Optional local dashboard (not uploaded):

```bash
python3 scripts/dashboard.py runs/<run_id>
```

## iOS build notes (Recall Watch)

| Setting | Value |
|--------|--------|
| Xcode project | `ios/RecallWatch.xcodeproj` |
| Scheme | **RecallWatch** (set `IOS_SCHEME` repo variable if needed) |
| Bundle id | `com.recallwatch.app` |
| SPM | `RecallWatchCore/` at repo root (resolved when CI checks out the full repo) |

CI builds an unsigned **Simulator `.app`** with `CODE_SIGNING_ALLOWED=NO` via
[`scripts/build/ios.sh`](../scripts/build/ios.sh).

### If the iOS build job fails

1. Collect artifacts: `bash scripts/collect.sh <run_id>` and open `runs/<run_id>/results/build-ios.log`.
2. Re-run with an explicit scheme (repo variable above), or custom build inputs:

```bash
gh workflow run agent-testers.yml \
  -f android_personas=none \
  -f ios_personas=clara \
  -f app_dir=ios \
  -f framework=native \
  -f ios_build='cd ios && xcodebuild -project RecallWatch.xcodeproj -scheme RecallWatch -configuration Release -sdk iphonesimulator -destination "generic/platform=iOS Simulator" -derivedDataPath "$RUNNER_TEMP/dd" EXCLUDED_ARCHS=x86_64 ONLY_ACTIVE_ARCH=YES CODE_SIGNING_ALLOWED=NO build' \
  -f ios_app_path='$RUNNER_TEMP/dd/Build/Products/Release-iphonesimulator/RecallWatch.app'
```

Adjust `Release-iphonesimulator` vs `Debug-iphonesimulator` to match the log path under `Build/Products/`.

## Secrets reference

| Secret | Purpose |
|--------|---------|
| `ARTIFACT_PASSPHRASE` | Encrypt uploaded logs/screenshots |
| `CLAUDE_CODE_OAUTH_TOKEN` or `ANTHROPIC_API_KEY` | Agent model access |
| `BUILD_ARGS` | Optional compile-time args (never put secrets in workflow `build_args` on a public repo) |
| `SOURCE_REPO_TOKEN` | Only if the app repo is **private** |

## Audit context for agents

- Legal URLs and disclaimers: `docs/legal/`, in-app Settings links.
- Backend: Cloudflare Worker (`WORKER_BASE_URL` in `ios/RecallWatch/Info.plist`); agents should report UX when the network is blocked or slow.
- Demo UPC for manual entry: see [`briefs/recallwatch.md`](../briefs/recallwatch.md).

## Upstream updates

Runtime files were copied from mobile-agent-testers (workflow, `scripts/`, `personas.json`, `setup.sh`).
To pull upstream fixes, compare against the template repo or use `git subtree`/`git fetch` of that remote.