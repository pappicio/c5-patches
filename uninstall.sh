#!/bin/sh
# What versions before 2.0.0 left outside the plugin
MRCONF="${OC_ROOT:-/usr/data/opencreator}/klipper/config/moonraker.conf"
if grep -q '^\[\(kalico_runtime_patch\|klippy_not_ready_patch\)\]' "$MRCONF" 2>/dev/null; then
    sed -i '/^\[\(kalico_runtime_patch\|klippy_not_ready_patch\)\][[:space:]]*$/d' "$MRCONF"
fi
sh "$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)/scripts/msmr-wait.sh" --uninstall || true
exit 0
