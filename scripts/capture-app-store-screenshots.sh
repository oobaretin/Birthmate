#!/bin/bash
# Capture Simulator screenshots for App Store listing.
# Run after onboarding, or complete onboarding manually when prompted.
set -euo pipefail

export DEVELOPER_DIR="${DEVELOPER_DIR:-/Applications/Xcode.app/Contents/Developer}"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
# BNW Dev — iPhone 16 (6.1"); 1179×2556 screenshots.
SIM_ID="${SIM_ID:-E8412BD4-50D3-4D27-9E4E-D423021C0F49}"
OUT="$ROOT/AppStoreScreenshots"
mkdir -p "$OUT"

shot() {
  local name="$1"
  local path="$OUT/$name.png"
  xcrun simctl io "$SIM_ID" screenshot "$path"
  echo "Saved $path"
}

echo "Capturing current Simulator screen..."
shot "01-current-screen"

echo ""
echo "For a full set, manually navigate and re-run:"
echo "  ./scripts/capture-app-store-screenshots.sh"
echo ""
echo "Suggested shots (rename after capture):"
echo "  02-onboarding.png   — month/day picker"
echo "  03-today.png        — Today tab"
echo "  04-birthmates.png   — Birthmates tab"
echo "  05-history.png      — History tab"
echo "  06-welcome.png      — welcome sheet (reset birthmate_has_seen_welcome_tips)"
