#!/bin/sh
# c5-patches has become three plugins. This puts them in its place and then removes it. Run by install and update, and by
# oc-plugin at every start of the printer (--boot) until it has worked: without network it stays, and tries again.
#   handover.sh [--boot]
set -u

ROOT="${OC_ROOT:-/usr/data/opencreator}"
PLUGINS="$ROOT/plugins"
OCP="$ROOT/plugin-manager/oc-plugin"
GIT="${OC_PEER_GIT:-https://github.com/pappicio}"
NEW="oc-c5-pickup-patch oc-afc-restore-patch oc-kalico-update-fix"
DIR="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
# the new ones have nothing to ask or to check on the SBC from here
export OC_NO_PEER=1
RES_OPTIONS="${RES_OPTIONS:-single-request-reopen timeout:2 attempts:5}"; export RES_OPTIONS

# an oc-plugin install, update or remove is running now
oc_plugin_works() {
    for f in /proc/[0-9]*/cmdline; do
        tr '\0' ' ' < "$f" 2>/dev/null | grep -q 'oc_plugin\.py.* \(install\|update\|remove\)\( \|$\)' && return 0
    done
    return 1
}
wait_oc_plugin() {
    n=0
    while oc_plugin_works && [ "$n" -lt 360 ]; do sleep "${OC_WAIT:-5}"; n=$((n + 1)); done
}

# the last step, on its own: when oc-plugin has finished, this plugin goes away. Nothing to restart: it has no patches any more
if [ "${1:-}" = --remove ]; then
    trap '' HUP
    LOCK=/tmp/.c5-patches-handover
    mkdir "$LOCK" 2>/dev/null || exit 0
    trap 'rmdir "$LOCK" 2>/dev/null' EXIT
    cd /
    wait_oc_plugin
    [ ! -d "$PLUGINS/c5-patches" ] || sh "$OCP" remove --no-restart c5-patches
    exit 0
fi

[ "${1:-}" != --boot ] || wait_oc_plugin
[ -f "$OCP" ] || { echo "oc-plugin not found: $OCP"; exit 0; }

MISSING=""
for id in $NEW; do
    [ ! -f "$PLUGINS/$id/opencreator-plugin.json" ] || { echo "$id is already there."; continue; }
    if sh "$OCP" install --no-restart "$GIT/$id" && [ -f "$PLUGINS/$id/opencreator-plugin.json" ]; then :; else MISSING="$MISSING $id"; fi
done

# the sections that the old versions wrote by hand
MRCONF="$ROOT/klipper/config/moonraker.conf"
if grep -q '^\[\(kalico_runtime_patch\|klippy_not_ready_patch\)\]' "$MRCONF" 2>/dev/null; then
    cp -p "$MRCONF" "$MRCONF.bak.c5-patches"
    sed '/^\[\(kalico_runtime_patch\|klippy_not_ready_patch\)\][[:space:]]*$/d' "$MRCONF.bak.c5-patches" > "$MRCONF.new" && cat "$MRCONF.new" > "$MRCONF"
    rm -f "$MRCONF.new"
    echo "moonraker.conf: old sections of c5-patches removed."
fi

if [ -n "$MISSING" ]; then
    echo "WARNING: not installed:$MISSING. Tried again at the next start of the printer, or now with: sh $DIR/handover.sh"
    exit 0
fi
echo "c5-patches is now three plugins: $NEW. The old one removes itself in a moment."
# a copy: the folder of this script goes away while it runs
cp "$DIR/handover.sh" /tmp/c5-patches-handover.sh
S=""; ! command -v setsid >/dev/null 2>&1 || S=setsid
$S sh /tmp/c5-patches-handover.sh --remove < /dev/null > /tmp/c5-patches-handover.log 2>&1 &
exit 0
