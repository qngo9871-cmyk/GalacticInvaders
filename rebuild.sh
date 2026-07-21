#!/bin/bash
# Full clean rebuild script for Galactic Invaders
# Usage: ./rebuild.sh

set -e

echo "=== Regenerating Xcode project ==="
xcodegen generate

echo "=== Cleaning build artifacts ==="
xcodebuild clean -project GalacticInvaders.xcodeproj -scheme GalacticInvaders -quiet 2>/dev/null || true

echo "=== Building for simulator ==="
xcodebuild -project GalacticInvaders.xcodeproj \
    -scheme GalacticInvaders \
    -destination 'generic/platform=iOS Simulator' \
    -quiet build

echo "=== Building for device ==="
xcodebuild -project GalacticInvaders.xcodeproj \
    -scheme GalacticInvaders \
    -destination 'generic/platform=iOS' \
    -configuration Debug \
    -quiet build

echo "=== Installing on device ==="
APP_PATH=$(find ~/Library/Developer/Xcode/DerivedData -path "*GalacticInvaders-*/Build/Products/Debug-iphoneos/GalacticInvaders.app" -maxdepth 6 | head -1)
xcrun devicectl device install app --device F8EF55D6-E237-574F-8AB8-EF8EB0693D45 "$APP_PATH"

echo "=== DONE ==="
