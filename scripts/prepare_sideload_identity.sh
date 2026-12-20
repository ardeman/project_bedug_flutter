#!/bin/sh
# Makes a Release iOS/macOS build install beside the store app.
# Usage: ./scripts/prepare_sideload_identity.sh
# Delete the generated files before a store build.
set -eu
root="$(CDPATH= cd -- "$(dirname "$0")/.." && pwd)"
cp "$root/ios/Flutter/Sideload.xcconfig" "$root/ios/Flutter/Sideload.local.xcconfig"
cp "$root/macos/Runner/Configs/GitHub.xcconfig" "$root/macos/Runner/Configs/GitHub.local.xcconfig"
echo "Sideload identity enabled. Rebuild, then delete:"
echo "  ios/Flutter/Sideload.local.xcconfig"
echo "  macos/Runner/Configs/GitHub.local.xcconfig"
