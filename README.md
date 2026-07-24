# Host Fontconfig for Flatpak

Flatpak exposes host fonts, but uses the runtime's Fontconfig rules. This can
produce worse fallback for languages whose host distro has tuned font aliases.

`sync` copies the host's Fontconfig snippets into a Flatpak-only configuration.
It copies dereferenced files, because distro `conf.d` entries are commonly
symlinks that do not resolve correctly inside a sandbox. Re-run `sync` after a
Fontconfig package update or after changing host Fontconfig rules.

## Install

```bash
git clone https://github.com/Bukutsu/fontconfig-flatpak-fonts.git
cd fontconfig-flatpak-fonts
./scripts/setup-fonts.sh sync
```

Restart running Flatpak apps after syncing.

## Check or remove

```bash
./scripts/setup-fonts.sh state
./scripts/setup-fonts.sh unsync
```

`sync` requires `/etc/fonts/conf.d` and the `flatpak` command.

## License

MIT. See [LICENSE](LICENSE).
