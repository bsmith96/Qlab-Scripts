#!/bin/bash
set -euo pipefail
backend="$(cd "$(dirname "$0")/.." && pwd)/ManagerBackend.sh"
t="$(mktemp -d /tmp/qlab-manager-source.XXXXXX)"
trap 'rm -rf "$t"' EXIT
export QLAB_MANAGER_TEST_ONLY=1
run(){ bash "$backend" "$1" "$t/state" "$t/lib" "${@:2}"; }
repo="$t/repo"
td="$t/state/test-templates"
mkdir -p "$repo/Scripts/V5" "$repo/Scripts/V4" "$repo/Templates/old backups" "$repo/Manager" "$repo/Scripts/Recall Script" "$repo/Templates/audio"
echo 'return "five"' > "$repo/Scripts/V5/Five.applescript"
cp "$repo/Scripts/V5/Five.applescript" "$repo/Scripts/V5/Same.applescript"
echo 'return "four"' > "$repo/Scripts/V4/Same.applescript"
echo 'return "four"'  > "$repo/Scripts/V4/Four.applescript"
echo 'return 42' > "$repo/Scripts/Recall Script/One.applescript"
for d in "$repo" "$repo/Scripts" "$repo/Scripts/V5" "$repo/Scripts/Recall Script"; do
 mkdir -p "$d/QLabExchange" "$d/QLab Advanced Scripts Manager 0.1.5/Source"
 echo 'set to' > "$d/QLabExchange/Bad.applescript"
 echo 'set to' > "$d/QLab Advanced Scripts Manager 0.1.5/Source/Bad.applescript"
 echo 'set to' > "$d/Download and compile script.applescript"
 echo "return 1" > "$d/Import scripts as cues or linked.applescript"
 echo "legacy" > "$d/Import scripts as cues or linked.scpt"
done
echo 'bad' > "$repo/Templates/old backups/Old.qlab5"
echo 'abc' > "$repo/Templates/Example.qlab4"
fixture(){
 plutil -create binary1 "$1"
 plutil -insert '$archiver' -string NSKeyedArchiver "$1"
 plutil -insert QLabShortVersionString -string 5.6.5 "$1"
 plutil -insert cueLists -string "$2" "$1"
}
echo invalid > "$repo/Templates/Invalid.qlab5"
fixture "$repo/Templates/Example.qlab5" original
fixture "$repo/Templates/Example_Free.qlab5" Frog.aiff
echo 'audio' > "$repo/Templates/audio/Frog.aiff"
if run download local master "$repo/Manager"; then exit 1; fi
run download local master "$repo"
run prepare 5
p="$(cat "$t/state/plan-current")"
test ! -s "$p/failed.tsv"
test "$(wc -l < "$p/new.tsv")" -eq 3
test ! -e "$td"
run apply no
test -z "$(find "$t/lib" \( -name 'Import scripts as cues or linked.*' -o -name 'Download and compile script.*' \) -print)"
test -f "$t/lib/V5/Five.scpt" && test -f "$t/lib/Recall Script/One.applescript"
test ! -e "$t/lib/V4/Four.scpt"
test ! -e "$td/Example.qlab4"
test ! -e "$td/old backups"
test ! -e "$td/Example_Free.qlab5"
test ! -e "$td/Invalid.qlab5template"
cmp "$repo/Templates/Example_Free.qlab5" "$td/Example_Free.qlab5template"
echo custom > "$td/Example.qlab5template"
plutil -replace cueLists -string updated "$repo/Templates/Example_Free.qlab5"
test ! -e "$td/audio"
echo 'local' > "$td/Example.qlab5"
fixture "$repo/Templates/New.qlab5" extra
run download local master "$repo/Scripts/"
run prepare 5
run apply no
test "$(cat "$td/Example.qlab5")" = local
test -f "$td/New.qlab5template"
test "$(cat "$td/Example.qlab5template")" = custom
cmp "$td/Example_Free.qlab5template" "$repo/Templates/Example_Free.qlab5"
cmp "$t/state"/template-backup.*/Example_Free.qlab5template "$p/templates/Example_Free.qlab5template"
cp "$repo/Templates/New.qlab5" "$td/New.qlab5"
mkdir "$t/state/plan.history"
printf 'NEW\tNew.qlab5\t%s\n' "$(shasum -a 256 < "$td/New.qlab5" | cut -d' ' -f1)" > "$t/state/plan.history/templates.tsv"
printf '@@QLAB\tSUCCESS\tInstallation\tInstalled template resource: New.qlab5\n' > "$t/state/operation.history"
run prepare 5
run apply no
test ! -e "$td/New.qlab5"
cmp "$t/state"/template-backup.*/New.qlab5 "$repo/Templates/New.qlab5"
test -f "$td/Example.qlab5"
run prepare 4
run apply no
test -f "$td/Example.qlab4"
test -f "$t/lib/V4/Four.scpt"
test -f "$t/lib/V5/Five.scpt"
test ! -e "$t/lib/Same.scpt"
test "$(osascript "$t/lib/V4/Same.scpt")" = four
test "$(osascript "$t/lib/V5/Same.scpt")" = five
echo 'PASS: strict source, nested exclusions, version-specific templates, existing files and template-only updates.'
