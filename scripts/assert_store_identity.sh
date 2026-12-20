#!/bin/sh
# Fails when a leftover sideload identity would make a TestFlight or App Store
# build use a different ID from the store app.
# Usage: ./scripts/assert_store_identity.sh
set -eu
root="$(CDPATH= cd -- "$(dirname "$0")/.." && pwd)"
status=0
if [ -f "$root/ios/Flutter/Sideload.local.xcconfig" ]; then
  echo "Delete ios/Flutter/Sideload.local.xcconfig before a TestFlight or App Store build." >&2
  status=1
fi
if [ -f "$root/macos/Runner/Configs/GitHub.local.xcconfig" ]; then
  echo "Delete macos/Runner/Configs/GitHub.local.xcconfig before a Mac App Store build." >&2
  status=1
fi
if [ "$status" -ne 0 ]; then
  exit "$status"
fi
echo "Store identity is clear: TestFlight and the App Store use com.ardeman.bedug."
