#!/bin/bash
set -eu
cd "$(dirname "$0")"
temp=$(mktemp -d)
app="QLab Exchange.app"
contents="$app/Contents"
mkdir -p "$contents/MacOS" "$contents/Resources" "$temp/Exchange.iconset"
for arch in x86_64 arm64; do
    minimum=10.8
    if [[ "$arch" == arm64 ]]; then minimum=11.0; fi
    clang -target "$arch-apple-macos$minimum" -framework Cocoa Native/Launcher.m -o "$temp/start-$arch"
    swiftc -target "$arch-apple-macos13.0" -module-cache-path "/tmp/qlabex-cache" -parse-as-library Native/Exchange.swift -o "$temp/ui-$arch"
done
lipo -create "$temp"/start-* -output "$contents/MacOS/Exchange"
lipo -create "$temp"/ui-* -output "$contents/MacOS/ExchangeUI"
codesign --force --sign - "$contents/MacOS/ExchangeUI"
bash Engine/runtime.sh "$contents/Resources"
cp Engine/engine.sh "$contents/Resources/"
swift -module-cache-path "/tmp/qlabex-cache" Native/Icon.swift "$temp/Exchange.iconset"
python3 Engine/iconpack.py "$temp/Exchange.iconset" "$contents/Resources/Exchange.icns"
cp Engine/bridge.py Engine/convert.py Engine/exchange.py "$contents/Resources/"
cp "../../Templates/Default v4.qlab4" "$contents/Resources/4.7.qlab4"
cp "../../Templates/Default v5.qlab5" "$contents/Resources/5.6.5.qlab5"
cat > "$contents/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<plist version="1.0"><dict>
<key>CFBundleExecutable</key><string>Exchange</string>
<key>CFBundleIdentifier</key><string>local.qlabexchange.mac</string>
<key>CFBundleName</key><string>QLab Exchange</string>
<key>CFBundleIconFile</key><string>Exchange.icns</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleShortVersionString</key><string>0.7.0</string>
<key>CFBundleVersion</key><string>8</string>
<key>LSMinimumSystemVersion</key><string>10.8</string>
</dict></plist>
PLIST
codesign --force --sign - "$app"
codesign --verify --strict "$app"
