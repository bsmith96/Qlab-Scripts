#!/bin/bash
dir=$(dirname "$0")
export LC_CTYPE=UTF-8
if [[ -d "$dir/runtime" ]]; then
    version=3.11
    case "$(/usr/bin/sw_vers -productVersion)" in
        10.8|10.8.*) version=3.7 ;;
    esac
    exec "$dir/runtime/$version/bin/python$version" -I -B -S -c 'import sys,runpy; sys.path.insert(0,sys.argv.pop(1)); runpy.run_module(sys.argv.pop(1),run_name="__main__")' "$dir" "$@"
fi
for py in /Library/Frameworks/Python.framework/Versions/Current/bin/python3 /opt/homebrew/bin/python3 /usr/local/bin/python3 /usr/bin/python3; do
    [[ -x "$py" ]] || continue
    if [[ "$py" == /usr/bin/python3 ]]; then
        /usr/bin/xcode-select -p >/dev/null 2>&1 || continue
    fi
    "$py" -I -c 'import plistlib; plistlib.UID' 2>/dev/null || continue
    exec "$py" -I -B -c 'import sys,runpy; sys.path.insert(0,sys.argv.pop(1)); runpy.run_module(sys.argv.pop(1),run_name="__main__")' "$dir" "$@"
done
echo "Instale Python 3.8 ou superior compatível com este Mac."
exit 1
