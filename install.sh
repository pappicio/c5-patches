#!/opt/bin/sh
set -eu

PLUGIN_DIR="${OC_PLUGIN_DIR:-$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)}"
OLD_PATH="/usr/data/opencreator/plugins/c5-patches"

remove_stale_link() {
    LINK="$1"

    if [ -L "$LINK" ]; then
        TARGET="$(readlink "$LINK" 2>/dev/null || true)"

        case "$TARGET" in
            "$OLD_PATH"/*)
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

if [ ! -f "$PLUGIN_DIR/moonraker/kalico_runtime_patch.py" ]; then
    echo "[C5 Patches] ERROR: Missing Moonraker component."
    exit 1
fi

for f in msmr-wait.sh msmr_wait.py klippy_wait.py; do
    [ -f "$PLUGIN_DIR/scripts/$f" ] && continue
    echo "[C5 Patches] ERROR: Missing $f."
    exit 1
done

# Apply the Moonraker start delay now too (active from the next boot)
sh "$PLUGIN_DIR/scripts/msmr-wait.sh" || true

if [ ! -f "$PLUGIN_DIR/scripts/c5-patches.sh" ]; then
    echo "[C5 Patches] ERROR: Missing startup script."
    exit 1
fi

echo "[C5 Patches] Cleanup completed."
echo "[C5 Patches] All modules verified."
echo "[C5 Patches] Installation checks completed."
