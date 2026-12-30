#!/bin/bash
# CapsCleet 0.5.15 beta installer. No sudo or security-setting changes.
set -euo pipefail
umask 077

dest="/Applications"
if [[ $# -ne 0 ]]; then
  if [[ $# -eq 2 && "$1" == "--destination" && -d "$2" ]]; then
    dest="$2"
  else
    echo "Usage: bash install.sh [--destination existing-directory]" >&2
    exit 2
  fi
fi

app="$dest/CapsCleet.app"
if [[ -e "$app" || -L "$app" ]]; then
  echo "CapsCleet is already installed: $app"
  exit 0
fi
if [[ ! -d "$dest" || ! -w "$dest" ]]; then
  echo "Cannot write to $dest. Download the DMG and use Finder instead." >&2
  exit 1
fi

tmp=$(/usr/bin/mktemp -d)
mount="$tmp/mount"
dmg="$tmp/CapsCleet.dmg"
mounted=0
cleanup() {
  if [[ "$mounted" -eq 1 ]] && ! /usr/bin/hdiutil detach "$mount" >/dev/null 2>&1; then
    echo "Could not eject temporary disk image at $mount." >&2
    return
  fi
  /bin/rm -f "$dmg"
  /bin/rmdir "$mount" "$tmp" 2>/dev/null || true
}
trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM
/bin/mkdir "$mount"

/usr/bin/curl -fL --proto '=https' --proto-redir '=https' --max-time 120 \
  "https://github.com/videodvoika/CapsCleet/raw/refs/tags/v0.5.15-beta/Downloads/CapsCleet-0.5.15-beta-macos-arm64.dmg" \
  -o "$dmg"
printf '%s  %s\n' '12a744e7abe8ab70d9a9a79dd624f456a7694d161547ec4f788f13b6876939b4' "$dmg" | /usr/bin/shasum -a 256 -c -
/usr/bin/hdiutil attach -nobrowse -readonly -mountpoint "$mount" "$dmg" >/dev/null
mounted=1
/usr/bin/codesign --verify --deep --strict "$mount/CapsCleet.app"

# Check again in case another installation finished during the download.
if [[ -e "$app" || -L "$app" ]]; then
  echo "CapsCleet is already installed: $app"
  exit 0
fi
/usr/bin/ditto "$mount/CapsCleet.app" "$app"
/usr/bin/codesign --verify --deep --strict "$app"
echo "Installed: $app"
echo "Open CapsCleet and allow system audio recording if prompted."
