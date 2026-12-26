#!/bin/sh
# C5 Patches - wrapper: Moonraker parte solo quando Klipper e' avviato (vedi msmr_wait.py).
# Uso: msmr-wait.sh [--uninstall]
SCRIPT_DIR="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
PYTHON=/usr/data/python-hf/bin/python3
[ -x "$PYTHON" ] || PYTHON="$(command -v python3 || true)"
[ -n "$PYTHON" ] || { echo "$(date '+%Y-%m-%d %H:%M:%S') msmr-wait: python3 non trovato" >> /tmp/oc-c5-patches.log; exit 0; }
exec "$PYTHON" "$SCRIPT_DIR/msmr_wait.py" "$@"
