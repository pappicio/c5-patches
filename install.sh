#!/bin/sh
DIR="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
# the delay that a version before 1.2.0 had added to the start of Moonraker
sh "$DIR/scripts/msmr-wait.sh" --uninstall || true
exec sh "$DIR/scripts/handover.sh"
