#!/usr/bin/env bash
# Load Blanche Canine's profile + Shopify-shaped events into Terraza.
# Usage:
#   export KLAVIYO_PRIVATE_API_KEY=pk_xxx
#   export KLAVIYO_REVISION=2025-10-15   # optional
#   ./load-into-terraza.sh
set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
export ROOT
export KLAVIYO_PRIVATE_API_KEY="${KLAVIYO_PRIVATE_API_KEY:?Set KLAVIYO_PRIVATE_API_KEY}"
export KLAVIYO_REVISION="${KLAVIYO_REVISION:-2025-10-15}"
export KLAVIYO_API_BASE="${KLAVIYO_API_BASE:-https://a.klaviyo.com}"

echo "Upserting profile..."
curl -sS -X POST "${KLAVIYO_API_BASE}/api/profile-import/" \
  -H "Authorization: Klaviyo-API-Key ${KLAVIYO_PRIVATE_API_KEY}" \
  -H "revision: ${KLAVIYO_REVISION}" \
  -H "Content-Type: application/vnd.api+json" \
  -H "Accept: application/vnd.api+json" \
  --data-binary @"${ROOT}/profile.json"
echo
echo

echo "Creating events..."
python3 <<'PY'
import json, os, subprocess, sys

root = os.environ["ROOT"]
key = os.environ["KLAVIYO_PRIVATE_API_KEY"]
rev = os.environ["KLAVIYO_REVISION"]
base = os.environ["KLAVIYO_API_BASE"]
events = json.load(open(f"{root}/events.json"))["events"]

for i, ev in enumerate(events, 1):
    name = ev["data"]["attributes"]["metric"]["data"]["attributes"]["name"]
    print(f"[{i}/{len(events)}] {name} @ {ev['data']['attributes'].get('time')}")
    proc = subprocess.run(
        [
            "curl", "-sS", "-w", "\nHTTP %{http_code}\n", "-X", "POST", f"{base}/api/events/",
            "-H", f"Authorization: Klaviyo-API-Key {key}",
            "-H", f"revision: {rev}",
            "-H", "Content-Type: application/vnd.api+json",
            "-H", "Accept: application/vnd.api+json",
            "--data-binary", "@-",
        ],
        input=json.dumps(ev).encode(),
        capture_output=True,
    )
    sys.stdout.write(proc.stdout.decode())
    if proc.returncode != 0:
        sys.stderr.write(proc.stderr.decode())
        sys.exit(proc.returncode)

print("Done.")
PY
