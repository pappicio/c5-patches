#!/bin/sh
PLUGIN="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd -P)"
exec sh "$PLUGIN/install.sh" --update
