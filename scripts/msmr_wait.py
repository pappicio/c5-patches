#!/usr/bin/env python3
# C5 Patches - gestione dell'attesa di Klipper in 20-msmr.sh.
# Dalla 1.2.0 il plugin la usa solo con --uninstall (pulizia): il problema e' risolto
# dal componente Moonraker klippy_not_ready_patch.py.
#
# Inserisce in 20-msmr.sh, prima di 'log_launcher "Launching Moonraker..."', una chiamata
# a klippy_wait.py. Toglie le versioni vecchie dell'attesa (solo il file /tmp/uds, anche
# quella messa a mano) e la rimette se un update di OpenCreator l'ha tolta.
#
# Uso: msmr_wait.py [--uninstall]
#
# Il file viene SOSTITUITO (temporaneo + os.replace), mai riscritto sul posto:
# 20-msmr.sh e' in esecuzione (ciclo di Moonraker) e sh lo legge man mano.
# La modifica vale dal prossimo avvio di 20-msmr.sh (boot).

import os
import re
import subprocess
import sys
import time

F = os.environ.get("OC_MSMR", "/usr/data/opencreator/startup/scripts/20-msmr.sh")
LOG = "/tmp/oc-c5-patches.log"
MARK = "# c5-patches v2: Moonraker parte quando Klipper e' avviato"
OLD_MARKS = ("# c5-patches: attesa socket Klipper", "# aspetta il socket di Klipper")
LAUNCH = re.compile(r'^(\s*)log_launcher "Launching Moonraker\.\.\."')
WAITER = os.path.join(os.path.dirname(os.path.abspath(__file__)), "klippy_wait.py")


def log(msg):
    try:
        with open(LOG, "a") as f:
            f.write("%s msmr-wait: %s\n" % (time.strftime("%Y-%m-%d %H:%M:%S"), msg))
    except OSError:
        pass


def strip_ours(lines):
    """Toglie il blocco v2 (marker + 2 righe) e tutte le varianti vecchie basate su /tmp/uds."""
    out = []
    skip = 0
    for line in lines:
        if skip:
            skip -= 1
            continue
        if MARK in line:
            skip = 2
            continue
        if any(m in line for m in OLD_MARKS) or "-S /tmp/uds" in line:
            # 'i=0' subito prima del while sul socket fa parte della vecchia attesa
            if "-S /tmp/uds" in line and "while" in line and out and out[-1].strip() == "i=0":
                out.pop()
            continue
        out.append(line)
    return out


def our_block(indent):
    return [
        indent + MARK + "\n",
        indent + 'K="%s"\n' % WAITER,
        indent + 'if [ -f "$K" ]; then "$MPY" "$K" /tmp/uds 120 >/dev/null 2>&1 || '
                 'log_launcher "Klipper non avviato dopo 120 s: avvio Moonraker comunque"; fi\n',
    ]


def replace_file(lines, why):
    data = "".join(lines)
    tmp = F + ".c5tmp"
    with open(tmp, "w") as f:
        f.write(data)
    os.chmod(tmp, os.stat(F).st_mode & 0o7777)
    if subprocess.call(["sh", "-n", tmp]) != 0:
        os.remove(tmp)
        log("sintassi non valida dopo la modifica: lascio %s com'era" % F)
        return False
    os.replace(tmp, F)
    log("%s (%s, attivo dal prossimo avvio)" % (why, F))
    return True


def main():
    if not os.path.isfile(F):
        log("%s non trovato, niente da fare" % F)
        return 0
    with open(F) as f:
        lines = f.readlines()

    if "--uninstall" in sys.argv:
        new = strip_ours(lines)
        if new != lines:
            replace_file(new, "attesa Klipper rimossa")
        return 0

    text = "".join(lines)
    if MARK in text and WAITER in text and not any(m in text for m in OLD_MARKS) and "-S /tmp/uds" not in text:
        return 0                                    # gia' a posto

    new = strip_ours(lines)
    idx = [i for i, l in enumerate(new) if LAUNCH.match(l)]
    if len(idx) != 1:
        log("riga 'Launching Moonraker...' non trovata (o duplicata) in %s: patch NON applicata" % F)
        return 0
    i = idx[0]
    new[i:i] = our_block(LAUNCH.match(new[i]).group(1))
    replace_file(new, "attesa Klipper inserita/aggiornata")
    return 0


if __name__ == "__main__":
    try:
        sys.exit(main())
    except Exception as e:                          # mai bloccare l'avvio della stampante
        log("errore: %s" % e)
        sys.exit(0)
