# C5 Patches

Custom patches for the FlashForge Creator 5 (Mainsail no longer stops on 'Method not found' while Klipper starts).

> **Disclaimer:** use this plugin at your own risk. The author takes no responsibility for any damage to the printer,
> to prints, to property or to people caused by using it.

```sh
oc-plugin install https://github.com/pappicio/c5-patches
```

It installs only on the printer. For the SBC (tunneled mode):
[oc-tunneled-c5-pickup-patch](https://github.com/pappicio/oc-tunneled-c5-pickup-patch), [oc-tunneled-afc-restore-patch](https://github.com/pappicio/oc-tunneled-afc-restore-patch), [oc-tunneled-kalico-update-fix](https://github.com/pappicio/oc-tunneled-kalico-update-fix).

## What it installs or checks

The OpenCreator plugins work together, so installing or updating any of them checks that these are present on both
machines, and installs the missing ones:

| Machine | Plugin | What it is for |
|---|---|---|
| Creator 5 (SoC) | [api-server](https://github.com/pappicio/api-server) | dashboard of the Creator, SoC / tunneled switch, sync with the SBC |
| SBC | [oc-plugin manager for SBC](https://github.com/pappicio/oc-plugin-manager-for-SBC-) | `oc-plugin` on the SBC: installs and starts its plugins |
| SBC | [oc-tunneled-mode-monitor](https://github.com/pappicio/oc-tunneled-mode-monitor) | dashboard of the SBC, SoC / tunneled switch, sync with the Creator |

The two machines find each other with OpenCreator's own link ([oc-plugin link](https://opencreatorcfw.github.io/cfw/rpi-klipper/link/)): mDNS is not needed any more. The plugins opencreator-mdns and oc-tunneled-mdns are removed when all the plugins on both machines are up to date.

For itself, this plugin also installs or checks:

- its Klipper sections `[c5_pickup_patch]` and `[afc_restore_patch]`, in `config/c5-patches.cfg` (before 1.3.0 they were added by hand to `my-printer.cfg`: the update moves them)
- its sections in `moonraker.conf`; removes the links of older versions

- **At install** it asks if an SBC is connected. If yes, it asks IP address (suggested when the two are linked), user `[pi]`,
  SSH port `[22]` and password. Without an SBC, only the Creator side is installed.
- What is already there is updated only when its repository has a newer version; its settings stay. The password goes to `ssh` only and is not stored.
- **An update** asks for the other machine only if something is missing there or too old.
- If the other machine is off or the password is wrong, this plugin is installed all the same.
- During a print nothing of this is installed. To run the check later, from the plugin folder: `sh scripts/oc-peer.sh`
- **Uninstalling** removes only this plugin, never the ones in the table.
