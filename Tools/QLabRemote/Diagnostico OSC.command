#!/bin/bash
cd "$(dirname "$0")" || exit 1
export PATH="/usr/local/bin:/opt/homebrew/bin:$PATH"
python3 -c 'import sys; sys.exit(sys.version_info < (3,8))' || { echo "Instale Python 3.8 ou superior."; exit 1; }
read -r -p "O workspace exige senha OSC? [s/N] " answer
case "$answer" in
    s|S) exec python3 Engine/diagnostico.py --senha ;;
    *) exec python3 Engine/diagnostico.py ;;
esac
