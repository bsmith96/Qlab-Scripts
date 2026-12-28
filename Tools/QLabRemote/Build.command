#!/bin/zsh
set -e
cd "${0:A:h}"
app='QLab Remote.app'
mkdir -p "$app/Contents/MacOS"
cat > "$app/Contents/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<plist version="1.0"><dict>
<key>CFBundleIdentifier</key><string>local.qlabscripts.remote</string>
<key>CFBundleExecutable</key><string>Remote</string>
<key>NSAudioCaptureUsageDescription</key><string>Measure QLab output peaks without recording audio.</string>
<key>NSLocalNetworkUsageDescription</key><string>Discover QLab Remote engines on the network.</string><key>NSBonjourServices</key><array><string>_qlabremote._tcp</string></array>
<key>CFBundleName</key><string>QLab Remote</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleIconFile</key><string>Remote.icns</string>
<key>CFBundleVersion</key><string>1</string>
<key>LSMinimumSystemVersion</key><string>13.0</string>
</dict></plist>
PLIST
icons=$(mktemp -d)/Remote.iconset
mkdir -p "$icons" "$app/Contents/Resources"
swift Native/Icon.swift "$icons"
iconutil -c icns "$icons" -o "$app/Contents/Resources/Remote.icns"
clang -O2 -fobjc-arc -mmacosx-version-min=13.0 -c Native/Meter.m -o "$icons/../Meter.o"
swiftc -import-objc-header Native/Meter.h "$icons/../Meter.o" -framework CoreAudio -parse-as-library -target "$(uname -m)-apple-macosx13.0" Native/Remote.swift Native/AudioMeter.swift Native/Devices.swift Native/Access.swift -o "$app/Contents/MacOS/Remote"
mkdir -p "$app/Contents/Helpers"
swiftc -O -target "$(uname -m)-apple-macosx13.0" Native/Waveform.swift -o "$app/Contents/Helpers/Waveform"
codesign --force -s - "$app/Contents/Helpers/Waveform"
codesign --force -s - "$app"
codesign --verify --strict "$app"
