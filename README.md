# C5 Patches: replaced by three plugins

Each patch is now a plugin of its own, to install only the ones you want. Each has its twin for tunneled mode:

| Printer (SoC mode) | SBC (tunneled mode) | What it does |
|---|---|---|
| [oc-c5-pickup-patch](https://github.com/pappicio/oc-c5-pickup-patch) | [oc-tunneled-c5-pickup-patch](https://github.com/pappicio/oc-tunneled-c5-pickup-patch) | before a print homes only Z, when X and Y are already homed |
| [oc-afc-restore-patch](https://github.com/pappicio/oc-afc-restore-patch) | [oc-tunneled-afc-restore-patch](https://github.com/pappicio/oc-tunneled-afc-restore-patch) | after a tool change the head does not go back to the old position |
| [oc-kalico-update-fix](https://github.com/pappicio/oc-kalico-update-fix) | [oc-tunneled-kalico-update-fix](https://github.com/pappicio/oc-tunneled-kalico-update-fix) | hides false warnings of the update page; on the printer also cures Mainsail's "Method not found" |

**If you have c5-patches**, update it:

```sh
oc-plugin update c5-patches
```

Version 2.0.0 has no patches any more: it installs the three plugins, takes its old sections out of `moonraker.conf` (after a
backup) and removes itself. Without network it stays and tries again at the next start of the printer.

**If you do not have it**, do not install it: choose from the table.

> **Disclaimer**
>
> This plugin is provided "as is", without warranty of any kind, express or implied. Whoever installs or uses it does so entirely at
> their own risk and under their own full responsibility. To the maximum extent permitted by law, the author accepts no
> liability of any kind for any damage, loss or injury, direct or indirect, to the printer, to prints, to property, to data or
> to people, arising from installing it, using it or not being able to use it. By installing it you accept these terms.
