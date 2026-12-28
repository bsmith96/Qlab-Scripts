#!/bin/bash
# Run before signing the Manager bundle.
set -euo pipefail
app="${1:?Manager bundle required}"
plist="$app/Contents/Info.plist"
[[ -f "$plist" && -f "$app/Contents/Resources/ManagerBackend.sh" ]]
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
mkdir "$tmp/Manager.iconset"
/usr/bin/swift "$(dirname "$0")/Icon.swift" "$tmp/Manager.iconset"
/usr/bin/iconutil -c icns "$tmp/Manager.iconset" -o "$tmp/Manager.icns"
/bin/cp "$tmp/Manager.icns" "$app/Contents/Resources/Manager.icns"
# The compiled applet asset catalog otherwise takes precedence over the ICNS.
/usr/bin/plutil -replace CFBundleIconFile -string Manager.icns "$plist"
if /usr/bin/plutil -extract CFBundleIconName raw "$plist" >/dev/null 2>&1; then
  /usr/bin/plutil -remove CFBundleIconName "$plist"
fi
