# Fontconfig fixes for Flatpak apps

This repository contains a few Fontconfig rules and a script for making them
available to Flatpak apps.

The rules make `system-ui` use Noto Sans, prefer Noto Thai fonts for Thai text,
and keep Sarabun fonts out of UI fallback. The Flatpak rule adds the host font
directories and Fontconfig settings to the sandbox.

## Install

Install the Noto Sans and Noto Thai fonts first, then clone this repository:

```bash
git clone https://github.com/Bukutsu/fontconfig-flatpak-fonts.git
cd fontconfig-flatpak-fonts
```

Install the host rules:

```bash
./scripts/setup-fonts.sh fix
```

To also give Flatpak apps read-only access to the host fonts and Fontconfig
settings, run:

```bash
./scripts/setup-fonts.sh sync
```

Use `state` to check the current setup:

```bash
./scripts/setup-fonts.sh state
```

Restart running Flatpak apps after changing the setup. `sync` needs the
`flatpak` command. Without it, the host rules still install, but the Flatpak
filesystem overrides are skipped.

## Remove

```bash
./scripts/setup-fonts.sh unfix
./scripts/setup-fonts.sh unsync
```

`unfix` removes the general host rules. `unsync` removes the Flatpak rule and
the user filesystem overrides.

## License

MIT. See [LICENSE](LICENSE).
