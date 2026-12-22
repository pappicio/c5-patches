
#!/opt/bin/sh
set -eu

SCRIPT_DIR="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
PYTHON="/usr/data/python-hf/bin/python3"

# Moonraker aspetta il socket di Klipper (rimette la patch se un update di OpenCreator l'ha tolta)
sh "$SCRIPT_DIR/msmr-wait.sh" || true

exec "$PYTHON" "$SCRIPT_DIR/c5-patches.py"
