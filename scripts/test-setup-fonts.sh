#!/bin/bash

set -e

ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT
mkdir -p "$TMP/bin" "$TMP/home"

cat >"$TMP/bin/flatpak" <<'EOF_FLATPAK'
#!/bin/sh
printf '%s\n' "$*" >>"$FLATPAK_LOG"
EOF_FLATPAK
chmod +x "$TMP/bin/flatpak"

export HOME="$TMP/home"
export FLATPAK_LOG="$TMP/flatpak.log"
export PATH="$TMP/bin:/usr/bin:/bin"
mkdir -p "$HOME/.config/fontconfig/conf.d"
touch "$HOME/.config/fontconfig/conf.d/99-flatpak-host-sync.conf"

"$ROOT/scripts/setup-fonts.sh" sync >/dev/null
test -f "$HOME/.local/share/flatpak-fontconfig/fonts.conf"
test ! -e "$HOME/.config/fontconfig/conf.d/99-flatpak-host-sync.conf"
grep -q -- '--nofilesystem=host-os' "$FLATPAK_LOG"
test -n "$(find "$HOME/.local/share/flatpak-fontconfig/conf.d" -type f -name '[0-9]*.conf')"
grep -q -- '--filesystem=xdg-data/flatpak-fontconfig:ro' "$FLATPAK_LOG"
grep -q -- "--env=FONTCONFIG_FILE=$HOME/.local/share/flatpak-fontconfig/fonts.conf" "$FLATPAK_LOG"

"$ROOT/scripts/setup-fonts.sh" unsync >/dev/null
test ! -e "$HOME/.local/share/flatpak-fontconfig"
grep -q -- '--nofilesystem=xdg-data/flatpak-fontconfig' "$FLATPAK_LOG"
grep -q -- '--unset-env=FONTCONFIG_FILE' "$FLATPAK_LOG"
