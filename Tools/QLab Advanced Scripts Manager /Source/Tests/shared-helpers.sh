#!/bin/bash
set -euo pipefail
backend="$(cd "$(dirname "$0")/.." && pwd)/ManagerBackend.sh"
t="$(mktemp -d /tmp/qlab-helpers.XXXXXX)"
trap 'rm -rf "$t"' EXIT
export QLAB_MANAGER_TEST_ONLY=1
run(){ bash "$backend" "$1" "$t/state" "$t/lib" "${@:2}"; }
mkdir -p "$t/repo/Scripts/V5" "$t/repo/Tools/Shared"
for f in MediaTools.py ShowControl.py; do echo "# $f" > "$t/repo/Tools/Shared/$f"; done
run download local master "$t/repo/Scripts"
run prepare 5
plan="$(cat "$t/state/plan-current")"
for f in MediaTools.py ShowControl.py; do
 cmp "$t/repo/Tools/Shared/$f" "$plan/tree/$f"
done
echo "Shared helpers OK"
