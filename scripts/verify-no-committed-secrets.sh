#!/usr/bin/env bash
# Fails CI/local checks if tracked Info.plist contains a live Supabase JWT or project URL.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
PLIST="$ROOT/Birthmate/Resources/Info.plist"

if [[ ! -f "$PLIST" ]]; then
  echo "verify-no-committed-secrets: missing $PLIST"
  exit 1
fi

if git -C "$ROOT" diff --quiet HEAD -- "$PLIST" 2>/dev/null; then
  : # compare committed version below
else
  echo "warn: Birthmate/Resources/Info.plist has local changes (not checked into index diff here)"
fi

REL_PLIST="${PLIST#$ROOT/}"
INDEX_PLIST="$(git -C "$ROOT" show "HEAD:$REL_PLIST")"

if echo "$INDEX_PLIST" | grep -qE 'eyJhbGci'; then
  echo "error: committed Info.plist contains a JWT-looking SUPABASE key. Use YOUR_SUPABASE_* placeholders only."
  exit 1
fi

if echo "$INDEX_PLIST" | grep -qE 'https://[a-z0-9]+\.supabase\.co'; then
  echo "error: committed Info.plist contains a real supabase.co project URL. Use YOUR_SUPABASE_URL."
  exit 1
fi

echo "verify-no-committed-secrets: OK"