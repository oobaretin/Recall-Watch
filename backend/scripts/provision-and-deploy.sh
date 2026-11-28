#!/usr/bin/env bash
# Creates KV namespaces (if needed), updates wrangler.toml, deploys, prints iOS WORKER_BASE_URL.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

WHOAMI_OUT=$(npx wrangler whoami 2>&1) || true
if echo "$WHOAMI_OUT" | grep -qi "not authenticated"; then
  echo "Not logged in. Run: npx wrangler login"
  echo "Or export CLOUDFLARE_API_TOKEN (Workers + KV edit)."
  exit 1
fi

npm install

TOML="$ROOT/wrangler.toml"
CURRENT_ID=$(grep -A1 'binding = "RECALLWATCH_KV"' "$TOML" | grep 'id = ' | head -1 | sed 's/.*id = "\([^"]*\)".*/\1/' || true)

needs_provision() {
  [[ -z "$CURRENT_ID" || "$CURRENT_ID" == "00000000000000000000000000000000" ]]
}

parse_kv_id_from_create_output() {
  echo "$1" | grep -Eo 'id = "[a-f0-9]{32}"' | head -1 | sed 's/id = "\(.*\)"/\1/'
}

list_recallwatch_kv_ids() {
  npx wrangler kv namespace list 2>/dev/null | python3 -c "
import json, sys
raw = sys.stdin.read().strip()
if not raw:
    sys.exit(1)
data = json.loads(raw)
matches = [n for n in data if 'RECALLWATCH' in (n.get('title') or '')]
if not matches:
    sys.exit(1)
for n in matches:
    print(n['id'])
" 2>/dev/null || true
}

load_recallwatch_kv_ids() {
  RECALL_KV_IDS=()
  while IFS= read -r _id; do
    [[ -n "$_id" ]] && RECALL_KV_IDS+=("$_id")
  done < <(list_recallwatch_kv_ids)
}

update_wrangler_kv_ids() {
  local prod="$1"
  local preview="$2"
  if [[ "$(uname -s)" == Darwin ]]; then
    sed -i '' "s/^id = .*/id = \"${prod}\"/" "$TOML"
    sed -i '' "s/^preview_id = .*/preview_id = \"${preview}\"/" "$TOML"
  else
    sed -i "s/^id = .*/id = \"${prod}\"/" "$TOML"
    sed -i "s/^preview_id = .*/preview_id = \"${preview}\"/" "$TOML"
  fi
  echo "Updated wrangler.toml (prod=$prod preview=$preview)"
}

if needs_provision; then
  echo "Provisioning KV namespaces..."
  load_recallwatch_kv_ids
  PROD_ID="${RECALL_KV_IDS[0]:-}"
  PREVIEW_ID="${RECALL_KV_IDS[1]:-${RECALL_KV_IDS[0]:-}}"

  if [[ -n "$PROD_ID" ]]; then
    echo "Found existing RECALLWATCH KV namespace(s): ${RECALL_KV_IDS[*]}"
  fi

  if [[ -z "$PROD_ID" ]]; then
    echo "Creating production KV RECALLWATCH_KV..."
    set +e
    PROD_OUT=$(npx wrangler kv namespace create RECALLWATCH_KV 2>&1)
    PROD_EC=$?
    set -e
    if [[ $PROD_EC -ne 0 ]]; then
      echo "$PROD_OUT"
    else
      PROD_ID=$(parse_kv_id_from_create_output "$PROD_OUT")
    fi
  fi

  if [[ -z "$PREVIEW_ID" ]]; then
    echo "Creating preview KV RECALLWATCH_KV (--preview)..."
    set +e
    PREVIEW_OUT=$(npx wrangler kv namespace create RECALLWATCH_KV --preview 2>&1)
    PREVIEW_EC=$?
    set -e
    if [[ $PREVIEW_EC -ne 0 ]]; then
      echo "$PREVIEW_OUT"
    else
      PREVIEW_ID=$(parse_kv_id_from_create_output "$PREVIEW_OUT")
    fi
  fi

  if [[ -z "$PROD_ID" || -z "$PREVIEW_ID" ]]; then
    load_recallwatch_kv_ids
    PROD_ID="${RECALL_KV_IDS[0]:-}"
    PREVIEW_ID="${RECALL_KV_IDS[1]:-${RECALL_KV_IDS[0]:-}}"
  fi

  if [[ -z "$PROD_ID" || -z "$PREVIEW_ID" ]]; then
    echo "Failed to resolve KV namespace IDs."
    echo "Run: npx wrangler kv namespace list"
    echo "Then set id / preview_id in wrangler.toml manually."
    exit 1
  fi

  update_wrangler_kv_ids "$PROD_ID" "$PREVIEW_ID"
else
  echo "KV already configured in wrangler.toml (id $CURRENT_ID)"
fi

echo "Deploying Worker..."
echo "If this is your first Worker on Cloudflare, register workers.dev when Wrangler asks (or open the onboarding URL in the error)."
set +e
DEPLOY_OUT=$(npx wrangler deploy 2>&1)
DEPLOY_EC=$?
set -e
echo "$DEPLOY_OUT"
if [[ $DEPLOY_EC -ne 0 ]]; then
  if echo "$DEPLOY_OUT" | grep -q "workers.dev subdomain"; then
    echo ""
    echo "=== One-time: register workers.dev ==="
    echo "Open: https://dash.cloudflare.com/?to=/:account/workers/onboarding"
    echo "Pick a subdomain (e.g. yourname), then run in this terminal (interactive):"
    echo "  npx wrangler deploy"
    echo "Or run: npm run provision   (after subdomain exists)"
    exit 1
  fi
  echo "Deploy failed (exit $DEPLOY_EC)."
  exit "$DEPLOY_EC"
fi

WORKER_URL=$(echo "$DEPLOY_OUT" | grep -Eo 'https://[a-zA-Z0-9_.-]+\.workers\.dev' | head -1 || true)
if [[ -z "$WORKER_URL" ]]; then
  echo "Could not parse workers.dev URL from deploy output."
  echo "Try: curl https://recallwatch-api.<your-subdomain>.workers.dev/health"
else
  echo ""
  echo "=== iOS Info.plist ==="
  echo "Set WORKER_BASE_URL to: $WORKER_URL"
  if curl -sf "${WORKER_URL}/health"; then
    echo ""
    echo "Health OK"
  else
    echo "Health check failed (try again in a minute)"
  fi
fi

echo ""
echo "Optional APNs (push):"
echo "  npx wrangler secret put APNS_KEY_ID"
echo "  npx wrangler secret put APNS_TEAM_ID"
echo "  npx wrangler secret put APNS_PRIVATE_KEY"
echo "  npx wrangler secret put CRON_SECRET   # optional manual cron"