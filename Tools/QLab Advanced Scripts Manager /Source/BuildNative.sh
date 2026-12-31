#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
dest="${1:?output directory}"
mkdir -p "$dest"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
for arch in arm64 x86_64; do
  for tool in ShowCuePicker midi; do
    src=../../Shared/ShowCuePicker.swift
    if [[ "$tool" == midi ]]; then src=../../QLabLogger/Native/midi.swift; fi
    swiftc -module-cache-path "$tmp/cache" -O -target "$arch-apple-macos12.0" "$src" -o "$tmp/$tool.$arch"
  done
  clang -arch "$arch" -mmacosx-version-min=12.0 -Os ../../QLabLogger/Native/marker.c -o "$tmp/marker-send.$arch"
done
for tool in ShowCuePicker midi marker-send; do
  lipo -create "$tmp/$tool.arm64" "$tmp/$tool.x86_64" -output "$dest/$tool"
  codesign -f -s - "$dest/$tool"
done
