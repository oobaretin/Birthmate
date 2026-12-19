#!/bin/bash
# Build, seed Simulator state, and capture a full App Store screenshot set.
set -euo pipefail

export DEVELOPER_DIR="${DEVELOPER_DIR:-/Applications/Xcode.app/Contents/Developer}"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
# BNW Dev — iPhone 16 (6.1"), iOS 18; screenshots are 1179×2556 (App Store 6.1" display slot).
SIM_ID="${SIM_ID:-E8412BD4-50D3-4D27-9E4E-D423021C0F49}"
BUNDLE="com.birthmate.app"
DERIVED="$ROOT/.derivedData"
APP="$DERIVED/Build/Products/Debug-iphonesimulator/Birthmate.app"
OUT="$ROOT/AppStoreScreenshots"
MONTH="${SCREENSHOT_MONTH:-7}"
DAY="${SCREENSHOT_DAY:-29}"
LOAD_WAIT="${SCREENSHOT_LOAD_WAIT:-35}"
TODAY_LOAD_WAIT="${SCREENSHOT_TODAY_LOAD_WAIT:-50}"

mkdir -p "$OUT"

shot() {
  local name="$1"
  local path="$OUT/$name.png"
  xcrun simctl io "$SIM_ID" screenshot "$path"
  echo "Saved $path"
}

terminate_app() {
  xcrun simctl terminate "$SIM_ID" "$BUNDLE" 2>/dev/null || true
}

prefs_plist() {
  xcrun simctl get_app_container "$SIM_ID" "$BUNDLE" data 2>/dev/null
}

set_pref_int() {
  local key="$1"
  local value="$2"
  local plist="$3/Library/Preferences/${BUNDLE}.plist"
  mkdir -p "$(dirname "$plist")"
  if /usr/libexec/PlistBuddy -c "Print :$key" "$plist" >/dev/null 2>&1; then
    /usr/libexec/PlistBuddy -c "Set :$key $value" "$plist"
  else
    /usr/libexec/PlistBuddy -c "Add :$key integer $value" "$plist"
  fi
}

set_pref_bool() {
  local key="$1"
  local value="$2"
  local plist="$3/Library/Preferences/${BUNDLE}.plist"
  mkdir -p "$(dirname "$plist")"
  if /usr/libexec/PlistBuddy -c "Print :$key" "$plist" >/dev/null 2>&1; then
    /usr/libexec/PlistBuddy -c "Set :$key $value" "$plist"
  else
    /usr/libexec/PlistBuddy -c "Add :$key bool $value" "$plist"
  fi
}

seed_birthdate() {
  local container
  container="$(prefs_plist)"
  set_pref_int birthmate_month "$MONTH" "$container"
  set_pref_int birthmate_day "$DAY" "$container"
}

seed_notification_prompt_seen() {
  local container
  container="$(prefs_plist)"
  set_pref_bool birthmate_has_seen_notification_prompt true "$container"
}

seed_launch_count() {
  local container
  container="$(prefs_plist)"
  set_pref_int birthmate_launch_count 2 "$container"
}

seed_welcome_tips_seen() {
  local container
  container="$(prefs_plist)"
  set_pref_bool birthmate_has_seen_welcome_tips true "$container"
}

launch_with_args() {
  terminate_app
  xcrun simctl launch "$SIM_ID" "$BUNDLE" "$@" >/dev/null
}

echo "Building Birthmate (Debug)..."
xcodebuild -scheme Birthmate \
  -project "$ROOT/Birthmate.xcodeproj" \
  -destination "platform=iOS Simulator,id=$SIM_ID" \
  -derivedDataPath "$DERIVED" \
  build >/dev/null

echo "Fresh install for onboarding screenshot..."
xcrun simctl uninstall "$SIM_ID" "$BUNDLE" 2>/dev/null || true
xcrun simctl install "$SIM_ID" "$APP"
launch_with_args
sleep 4
shot "02-onboarding"

echo "Seeding birth date ($MONTH/$DAY)..."
terminate_app
seed_birthdate
seed_notification_prompt_seen
seed_launch_count

echo "Capturing welcome tips sheet..."
launch_with_args "-ScreenshotBirthdate=${MONTH}/${DAY}" "-ScreenshotTab=today" "-SkipNotificationPrompt"
sleep 5
shot "07-welcome"

terminate_app
seed_welcome_tips_seen

capture_tab() {
  local slug="$1"
  local arg="$2"
  shift 2
  local wait="$LOAD_WAIT"
  if [[ "$slug" == "03-today" ]]; then
    wait="$TODAY_LOAD_WAIT"
  fi
  echo "Capturing $slug..."
  launch_with_args "-ScreenshotBirthdate=${MONTH}/${DAY}" "-ScreenshotTab=$arg" "-SkipNotificationPrompt" "$@"
  sleep "$wait"
  shot "$slug"
}

capture_tab "03-today" "today" -ScreenshotRequireFeaturedPhoto
capture_tab "04-birthmates" "birthmates"
capture_tab "05-history" "history"
capture_tab "06-settings" "settings"

echo "Capturing share / person detail..."
launch_with_args "-ScreenshotBirthdate=${MONTH}/${DAY}" "-ScreenshotTab=share" "-SkipNotificationPrompt" -ScreenshotRequireFeaturedPhoto -ScreenshotOpenPersonDetail
sleep "$TODAY_LOAD_WAIT"
shot "08-share"

echo ""
echo "Done. Screenshots in $OUT"
ls -1 "$OUT"/*.png
