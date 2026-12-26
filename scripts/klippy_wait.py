#!/usr/bin/env python3
# C5 Patches - aspetta che Klipper sia davvero avviato prima di lanciare Moonraker.
#
# Interroga il socket di Klipper (protocollo webhooks: JSON terminato da \x03) col
# metodo "info" ed esce appena lo stato e' definitivo: ready, error o shutdown.
# Con "startup" (config ancora in caricamento) o socket non pronto riprova ogni secondo.
#
# Uso: klippy_wait.py [socket=/tmp/uds] [timeout_s=120]
# Exit 0 = Klipper avviato (stato su stdout), 1 = timeout.

import json
import socket
import sys
import time

FINAL = ("ready", "error", "shutdown")


def klippy_state(path):
    s = socket.socket(socket.AF_UNIX, socket.SOCK_STREAM)
    s.settimeout(3)
    try:
        s.connect(path)
        s.sendall(json.dumps({"id": 1, "method": "info", "params": {}}).encode() + b"\x03")
        buf = b""
        while b"\x03" not in buf:
            data = s.recv(4096)
            if not data:
                return None
            buf += data
        msg = json.loads(buf.split(b"\x03", 1)[0].decode("utf-8", "replace"))
        return (msg.get("result") or {}).get("state")
    finally:
        s.close()


def main():
    path = sys.argv[1] if len(sys.argv) > 1 else "/tmp/uds"
    timeout = float(sys.argv[2]) if len(sys.argv) > 2 else 120.0
    deadline = time.time() + timeout
    while time.time() < deadline:
        try:
            state = klippy_state(path)
        except Exception:
            state = None
        if state in FINAL:
            print(state)
            return 0
        time.sleep(1)
    return 1


if __name__ == "__main__":
    sys.exit(main())
