# C5 Patches - Moonraker: "printer.*" non ancora registrato -> 503 invece di -32601.
#
# Moonraker crea le API printer.* (printer.info, printer.objects.list, ...) solo dopo
# aver ricevuto da Klipper l'elenco dei suoi endpoint. Nel frattempo pero' dichiara gia'
# klippy_connected=true e, a chi chiama printer.info, risponde -32601 "Method not found".
# Mainsail si fida di klippy_connected, prende l'errore e resta su
# "Initialization failed". Con 503 "Klippy Host not connected" invece mostra
# "Klipper non pronto" e riprova da solo (come gia' fa Fluidd).
#
# Patch in memoria della classe JSON-RPC di moonraker.common: nessun file di Moonraker
# viene modificato. Tocca solo le richieste printer.* che NON esistono.

import logging

from moonraker import common


def _find_rpc_class():
    for name in dir(common):
        obj = getattr(common, name, None)
        if isinstance(obj, type) and hasattr(obj, "process_object") and hasattr(obj, "build_error"):
            return obj
    return None


_rpc_cls = _find_rpc_class()

if _rpc_cls is None:
    logging.warning("c5-patches: classe JSON-RPC non trovata in moonraker.common, patch printer.* NON applicata")
elif not getattr(_rpc_cls.process_object, "_c5_klippy_not_ready", False):
    _original_process_object = _rpc_cls.process_object

    async def _patched_process_object(self, obj, transport):
        method = obj.get("method") if isinstance(obj, dict) else None
        if (
            isinstance(method, str)
            and method.startswith("printer.")
            and obj.get("jsonrpc") == "2.0"
            and method not in self.methods
        ):
            return self.build_error(
                503, "Klippy Host not connected", obj.get("id"), method_name=method
            )
        return await _original_process_object(self, obj, transport)

    _patched_process_object._c5_klippy_not_ready = True
    _rpc_cls.process_object = _patched_process_object
    logging.info("c5-patches: printer.* non ancora registrati -> 503 (classe %s)", _rpc_cls.__name__)


class KlippyNotReadyPatch:
    async def initialize(self):
        pass


def load_component(config):
    return KlippyNotReadyPatch()
