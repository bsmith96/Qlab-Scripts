#!/bin/bash
# Offline tests for legacy source binding and rejected archives.
set -euo pipefail
cd "$(dirname "$0")/.."
t="$(mktemp -d '/tmp/qlab portable.XXXXXX')"
trap 'rm -rf "$t"' EXIT
state="$t/state"
resources="$t/resources"
mkdir -p "$state" "$resources/Offline"
. ./Runtime.sh
emit(){ :; }
die(){ echo "$*" >&2; exit 1; }
sha(){ shasum -a 256 < "$1" | cut -d' ' -f1; }
echo invalid > "$resources/Offline/bad.tgz"
work="$t"
if (asset bad.tgz https://example.invalid/ invalid) 2>"$t/error"; then exit 1; fi
grep -q 'Checksum mismatch' "$t/error"
mkdir "$t/Scripts" "$t/Show Logger Runtime Source"
cp '../../../Scripts/Applescript Utilities.applescript' "$t/Scripts/"
cp '../../QLabLogger/Native/OpenProject.applescript' '../../QLabLogger/Engine/logger.py' "$t/Show Logger Runtime Source/"
cp -R ../../../Scripts/V5 "$t/Scripts/"
python3 -IB BindRuntime.py "$t" "$runtime"
python3 -IB - "$t" "$runtime" <<'PY'
import pathlib, sys
root, runtime = map(pathlib.Path, sys.argv[1:])
scripts = root / 'Scripts'
logger = root / 'Show Logger Runtime Source'
assert str(runtime / 'bin') in (scripts / 'Applescript Utilities.applescript').read_text('utf-16')
for name in ['Show Logger', 'Devamp Beat Grid', 'Level Normalize', 'Trim Audio Silence']:
    raw = next(scripts.rglob(name + '.applescript')).read_bytes()
    text = raw.decode('utf-16' if raw.startswith(b'\xff\xfe') else 'utf-8')
    assert str(runtime / 'bin') in text, name
    assert '/usr/local/bin/r128x-cli' not in text and '/usr/bin/python3' not in text
assert '/usr/bin/swift' not in (logger / 'logger.py').read_text()
assert str(runtime / 'bin/python3') in (logger / 'OpenProject.applescript').read_text()
PY
echo 'PASS: runtime paths and archive checksums'
