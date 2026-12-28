#!/bin/bash
set -eu
umask 077
cd "$(dirname "$0")"
lib="$HOME/Library/Script Libraries/Qlab"
runtime="$HOME/Library/Application Support/QLab Show Logger"
test -f "$lib/Applescript Utilities.scpt" || { echo "Instale Utilities 1.13.0+ primeiro."; exit 1; }
mkdir -p "$runtime" "$lib/V5/Tools" "$lib/Recall Script"
tmp=$(mktemp -d)
/usr/bin/clang -Os Native/marker.c -o "$tmp/marker-send"
install -m 700 "$tmp/marker-send" "$runtime/marker-send"
for f in ../../Scripts/"Recall Script"/Show\ Logger\ -\ *.applescript Native/Setup.applescript; do
    osacompile -o "$tmp/$(basename "$f").scpt" "$f"
done
osacompile -o "$tmp/Show Logger.scpt" "../../Scripts/V5/Tools/Show Logger.applescript"
/usr/bin/python3 -B Engine/control.py --help >/dev/null
if [[ ! -e "$runtime/exports.json" ]]; then install -m 600 Engine/exports.json "$runtime/exports.json"; fi
for f in session_notes.py control.py timing.py logger.py event_writer.py recovery.py wire.py; do
    install -m 600 "Engine/$f" "$runtime/$f"
done
install -m 600 "$tmp/Show Logger.scpt" "$lib/V5/Tools/Show Logger.scpt"
for f in ../../Scripts/"Recall Script"/Show\ Logger\ -\ *.applescript; do
    install -m 600 "$f" "$lib/Recall Script/$(basename "$f")"
done
install -m 600 Web/report.html Native/midi.swift "$runtime/"
bash Engine/helper.sh
echo "Show Logger instalado. Use Configurar Workspace.command em cada projeto."
