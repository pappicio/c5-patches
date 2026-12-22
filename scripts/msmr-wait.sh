#!/bin/sh
# C5 Patches - Moonraker parte solo dopo che esiste il socket di Klipper (/tmp/uds).
#
# Senza attesa Moonraker accetta Mainsail/KlipperScreen prima di essersi collegato
# a Klipper: le API printer.* non esistono ancora e Mainsail resta su
# "Initialization failed - Method not found".
#
# Uso: msmr-wait.sh            rimette la patch in 20-msmr.sh se un update l'ha tolta
#      msmr-wait.sh --uninstall  la toglie
#
# Lo script viene SOSTITUITO (file nuovo + mv), mai riscritto sul posto: 20-msmr.sh
# e' in esecuzione (ciclo di Moonraker) e sh lo legge man mano. La patch vale dal
# boot successivo.

F="${OC_MSMR:-/usr/data/opencreator/startup/scripts/20-msmr.sh}"
MARK="# c5-patches: attesa socket Klipper"
LOG=/tmp/oc-c5-patches.log

log() { echo "$(date '+%Y-%m-%d %H:%M:%S') msmr-wait: $*" >> "$LOG"; }

[ -f "$F" ] || { log "$F non trovato, niente da fare"; exit 0; }

replace() { # file_nuovo
    cp -p "$F" "$F.c5tmp" && cat "$1" > "$F.c5tmp" && mv -f "$F.c5tmp" "$F"
    rc=$?
    rm -f "$1" "$F.c5tmp"
    return $rc
}

if [ "${1:-}" = "--uninstall" ]; then
    grep -qF "$MARK" "$F" || exit 0
    # toglie la riga marcata e le 3 che seguono
    awk -v mark="$MARK" 'index($0, mark) { skip = 4 } skip > 0 { skip--; next } { print }' "$F" > "$F.c5new" &&
        sh -n "$F.c5new" && replace "$F.c5new" && log "patch rimossa da $F"
    exit 0
fi

# gia' a posto (patch nostra o attesa messa a mano)
if grep -qF "$MARK" "$F" || grep -q -- '-S /tmp/uds' "$F"; then
    exit 0
fi

if ! grep -q 'log_launcher "Launching Moonraker\.\.\."' "$F"; then
    log "riga 'Launching Moonraker...' non trovata in $F: 20-msmr.sh e' cambiato, patch NON applicata"
    exit 0
fi

awk -v mark="$MARK" '
/^[ \t]*log_launcher "Launching Moonraker\.\.\."/ && !done {
    ind = $0; sub(/[^ \t].*/, "", ind)
    print ind mark
    print ind "i=0"
    print ind "while [ ! -S /tmp/uds ] && [ \"$i\" -lt 90 ]; do sleep 1; i=$((i + 1)); done"
    print ind "[ -S /tmp/uds ] || log_launcher \"Klipper socket /tmp/uds assente dopo 90 s: avvio Moonraker comunque\""
    done = 1
}
{ print }' "$F" > "$F.c5new" || { rm -f "$F.c5new"; log "awk fallito"; exit 0; }

if ! sh -n "$F.c5new"; then
    rm -f "$F.c5new"
    log "sintassi non valida dopo la patch: lascio $F com'era"
    exit 0
fi

if replace "$F.c5new"; then
    log "patch rimessa in $F (attiva dal prossimo avvio)"
else
    log "sostituzione di $F fallita"
fi
exit 0
