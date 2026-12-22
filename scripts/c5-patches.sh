
#!/opt/bin/sh
set -eu

SCRIPT_DIR="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
PYTHON="/usr/data/python-hf/bin/python3"

# Toglie da 20-msmr.sh la vecchia attesa di Klipper (sostituita dal componente
# Moonraker klippy_not_ready_patch.py)
sh "$SCRIPT_DIR/msmr-wait.sh" --uninstall || true

exec "$PYTHON" "$SCRIPT_DIR/c5-patches.py"
