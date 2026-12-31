#!/bin/bash
# Rebuild on macOS. The QLab 5 dictionary must be available at /Applications/QLab.app.
set -euo pipefail
cd "$(dirname "$0")"
output="${1:-$PWD/QLab Advanced Scripts Manager.app}"
[[ ! -e "$output" ]] || { echo "Output already exists; choose an unused output path."; exit 1; }
[[ -d /Applications/QLab.app ]] || { echo "QLab 5 must be installed at /Applications/QLab.app."; exit 1; }
/usr/bin/osacompile -s -o "$output" "QLab Advanced Scripts Manager.applescript"
/bin/cp Runtime.sh Github.sh BindRuntime.py measure-lufs ManagerBackend.sh ImportNotes.applescript "$output/Contents/Resources/"
bash BuildNative.sh "$output/Contents/Resources/Native"
P="$output/Contents/Info.plist"
PB=/usr/libexec/PlistBuddy
"$PB" -c 'Add :CFBundleIdentifier string com.antonionunes.qlabadvancedscripts.manager' "$P" || "$PB" -c 'Set :CFBundleIdentifier com.antonionunes.qlabadvancedscripts.manager' "$P"
"$PB" -c 'Set :NSAppleEventsUsageDescription Read, import and update explicitly approved QLab Script Cues.' "$P" || "$PB" -c 'Add :NSAppleEventsUsageDescription string Read and update explicitly approved QLab Script Cues.' "$P"
"$PB" -c 'Add :CFBundleShortVersionString string 0.1.28' "$P" || "$PB" -c 'Set :CFBundleShortVersionString 0.1.28' "$P"
"$PB" -c 'Add :CFBundleVersion string 29' "$P" || "$PB" -c 'Set :CFBundleVersion 29' "$P"
"$PB" -c 'Set :OSAAppletStayOpen true' "$P" || "$PB" -c 'Add :OSAAppletStayOpen bool true' "$P"
/bin/bash SetIcon.sh "$output"
/usr/bin/codesign --force --deep --sign - "$output"
/usr/bin/codesign --verify --deep --strict "$output"
echo "Built: $output"
