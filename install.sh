#!/opt/bin/sh
set -eu

PLUGIN_DIR="${OC_PLUGIN_DIR:-$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)}"
OLD_PATH="/usr/data/opencreator/plugins/c5-patches"
# Other side (SoC / SBC), mDNS, API Server and Mode Monitor: asks, and installs only what is missing. Never fatal.
sh "$PLUGIN_DIR/scripts/oc-peer.sh" soc "${1:-}" || true

remove_stale_link() {
    LINK="$1"

    if [ -L "$LINK" ]; then
        TARGET="$(readlink "$LINK" 2>/dev/null || true)"

        case "$TARGET" in
            "$OLD_PATH"/*)
                # OLD_PATH coincide con la cartella attuale del plugin: togli solo i link rotti
                [ -e "$LINK" ] && return 0
                rm -f "$LINK"
                echo "[C5 Patches] Removed legacy link: $LINK"
                ;;
        esac
    fi
}

echo "[C5 Patches] Cleaning legacy integrations..."

# Legacy Klipper links
for MODULE in c5_pickup_patch.py afc_restore_patch.py; do
    remove_stale_link \
        "/usr/data/opencreator/klipper/klipper/klippy/extras/$MODULE"
done

# Legacy Moonraker component
remove_stale_link \
    "/usr/prog/moonraker/moonraker/moonraker/components/kalico_runtime_patch.py"

# Legacy shared manager link
remove_stale_link \
    "/usr/data/opencreator/scripts/c5-patches.py"

echo "[C5 Patches] Checking plugin modules..."

for MODULE in c5_pickup_patch.py afc_restore_patch.py; do
    if [ ! -f "$PLUGIN_DIR/scripts/$MODULE" ]; then
        echo "[C5 Patches] ERROR: Missing module: $MODULE"
        exit 1
    fi
done

for f in kalico_runtime_patch.py klippy_not_ready_patch.py; do
    if [ ! -f "$PLUGIN_DIR/moonraker/$f" ]; then
        echo "[C5 Patches] ERROR: Missing Moonraker component: $f"
        exit 1
    fi
done

for f in msmr-wait.sh msmr_wait.py; do
    [ -f "$PLUGIN_DIR/scripts/$f" ] && continue
    echo "[C5 Patches] ERROR: Missing $f."
    exit 1
done

# Remove the old Moonraker start delay from 20-msmr.sh (replaced by klippy_not_ready_patch.py)
sh "$PLUGIN_DIR/scripts/msmr-wait.sh" --uninstall || true

if [ ! -f "$PLUGIN_DIR/scripts/c5-patches.sh" ]; then
    echo "[C5 Patches] ERROR: Missing startup script."
    exit 1
fi

# Moonraker carica un componente solo se ha la sua sezione in moonraker.conf
MRCONF="/usr/data/opencreator/klipper/config/moonraker.conf"
if [ -f "$MRCONF" ]; then
    for COMP in kalico_runtime_patch klippy_not_ready_patch; do
        if ! grep -q "^\[$COMP\]" "$MRCONF"; then
            printf '\n[%s]\n' "$COMP" >> "$MRCONF"
            echo "[C5 Patches] Added [$COMP] to moonraker.conf"
        fi
    done
fi

# The sections of the two Klipper patches are in config/c5-patches.cfg, linked by oc-plugin: before, they were written by hand
PYTHON="/usr/data/python-hf/bin/python3"
[ -x "$PYTHON" ] || PYTHON="$(command -v python3 || true)"
[ -z "$PYTHON" ] || "$PYTHON" -I "$PLUGIN_DIR/scripts/move_sections.py" /usr/data/opencreator/klipper/config/my-printer.cfg c5-patches \
    c5_pickup_patch afc_restore_patch || echo "[C5 Patches] WARNING: my-printer.cfg not cleaned."

echo "[C5 Patches] Cleanup completed."
echo "[C5 Patches] All modules verified."
echo "[C5 Patches] Installation checks completed."
