#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
t="$(mktemp -d /tmp/qlab-manager-logger.XXXXXX)"
trap 'rm -rf "$t"' EXIT
export QLAB_MANAGER_TEST_ONLY=1
mkdir -p "$t/repo/Scripts/V5/Tools" "$t/repo/Tools"
touch "$t/repo/Scripts/V5/Tools/Show Logger.applescript"
for name in QLabLogger "Show Logger"; do
 for sub in Engine Native Web; do
  mkdir -p "$t/repo/Tools/$name/$sub"
  for f in "../../../QLabLogger/$sub/"*; do
   if [[ -f "$f" ]]; then cp "$f" "$t/repo/Tools/$name/$sub/"; fi
  done
 done
 bash ../ManagerBackend.sh download "$t/state" "$t/lib" local local "$t/repo"
 snapshot="$(cat "$t/state/source-current")/Show Logger Runtime Source"
 for f in Engine/logger.py Web/report.html Native/marker.c; do
  cmp "$t/repo/Tools/$name/$f" "$snapshot/${f##*/}"
 done
 mv "$t/repo/Tools/$name" "$t/$name"
done
echo 'Logger sources OK'
