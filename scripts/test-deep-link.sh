#!/bin/bash
# Smoke-test birthmate://day on the booted simulator (no App Store Connect).
set -euo pipefail

export DEVELOPER_DIR="${DEVELOPER_DIR:-/Applications/Xcode.app/Contents/Developer}"
SIM_ID="${SIM_ID:-E8412BD4-50D3-4D27-9E4E-D423021C0F49}"
MONTH="${1:-7}"
DAY="${2:-29}"
URL="birthmate://day?month=${MONTH}&day=${DAY}"

echo "Opening $URL on simulator $SIM_ID ..."
xcrun simctl openurl "$SIM_ID" "$URL"
echo "Done — check onboarding prefill (fresh install) or date switch (existing user)."