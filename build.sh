#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
# Build outside synced Desktop directories, avoiding Finder metadata during signing.
dest="${1:-$HOME/Applications/CapsCleet.app}"
if [ -e "$dest" ]; then echo "Destination already exists. Choose a new destination to preserve history: $dest" >&2; exit 1; fi
stage="$(mktemp -d)"
trap 'rm -rf "$stage"' EXIT
app="$stage/CapsCleet.app"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"
cp Info.plist "$app/Contents/Info.plist"
cp Assets/wordmark.png Assets/slogan.png Assets/CapsCleet.icns "$app/Contents/Resources/"
mkdir -p "$app/Contents/Resources/ru.lproj"
cp Assets/ru.lproj/InfoPlist.strings "$app/Contents/Resources/ru.lproj/"
clang -Wall -Wextra -O2 led.c -framework IOKit -framework CoreFoundation -o "$app/Contents/Resources/caps-led"
clang -fobjc-arc -O2 -c KeyboardLight.m -o "$stage/KeyboardLight.o"
swiftc -import-objc-header KeyboardLight.h -parse-as-library -swift-version 5 -O -target arm64-apple-macos26.0 CapsDisco.swift BrandGeometry.swift TypingLight.swift "$stage/KeyboardLight.o" -o "$app/Contents/MacOS/CapsDisco"
codesign --force --sign - "$app/Contents/Resources/caps-led"
codesign --force --sign - "$app"
codesign --verify --deep --strict "$app"
"$app/Contents/Resources/caps-led" --self-test
"$app/Contents/MacOS/CapsDisco" --self-test
mkdir -p "$(dirname "$dest")"
ditto --noextattr "$app" "$dest"
codesign --verify --deep --strict "$dest"
echo "Built: $dest"
