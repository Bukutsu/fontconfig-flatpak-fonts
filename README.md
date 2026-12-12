# Host Fontconfig for Flatpak

Use your Linux distribution’s font fallback rules in Flatpak apps. This can help when text looks different in the Flatpak version of an app, such as Thai text showing up in FreeSerif instead of Noto Sans Thai.

![Thai channel names rendered at the same size in FreeSerif before sync and Noto Sans Thai after sync](assets/thai-fallback.png)

## Apply

Run as your regular user, without `sudo`. This affects **all Flatpak apps for your account**.

```bash
curl -fLO https://raw.githubusercontent.com/Bukutsu/fontconfig-flatpak-fonts/main/scripts/setup-fonts.sh &&
bash setup-fonts.sh sync
```

**Fully quit and reopen running Flatpak apps.** For Discord, quit from the system tray. Closing the window may leave it running.

If you already cloned this repository, run `./scripts/setup-fonts.sh sync` from the project root instead.

## Check, refresh, or remove

Run these commands from the directory where you saved the script:

```bash
bash setup-fonts.sh state    # Show installed rules and Flatpak overrides
bash setup-fonts.sh sync     # Refresh after host font or Fontconfig changes
bash setup-fonts.sh unsync   # Return to the runtime’s font rules
```

Restart running Flatpak apps after `sync` or `unsync`.

## How it works

Flatpak shares host fonts but uses its own fallback rules. The script copies numbered rules from `/etc/fonts/conf.d` into `~/.local/share/flatpak-fontconfig` (or `$XDG_DATA_HOME/flatpak-fontconfig`). It follows symlinks so the copies work inside the sandbox.

A per-user Flatpak override gives apps read-only access to that directory and sets `FONTCONFIG_PATH`. The runtime’s `50-flatpak.conf` still provides font directories and caches. The script doesn’t install fonts or change native apps.

## License

MIT. See [LICENSE](LICENSE).
