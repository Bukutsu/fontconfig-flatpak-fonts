#!/bin/bash

set -e

ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT
mkdir -p "$TMP/bin" "$TMP/home"
cp "$ROOT/scripts/setup-fonts.sh" "$TMP/setup-fonts.sh"
cd "$TMP"

cat >"$TMP/bin/flatpak" <<'EOF_FLATPAK'
#!/bin/sh
printf '%s\n' "$*" >>"$FLATPAK_LOG"
EOF_FLATPAK
chmod +x "$TMP/bin/flatpak"

unset XDG_DATA_HOME FONTCONFIG_FILE
export HOME="$TMP/home"
export FLATPAK_LOG="$TMP/flatpak.log"
export PATH="$TMP/bin:/usr/bin:/bin"
mkdir -p "$HOME/.config/fontconfig/conf.d"
touch "$HOME/.config/fontconfig/conf.d/99-flatpak-host-sync.conf"

config_dir="$HOME/.local/share/flatpak-fontconfig"
./setup-fonts.sh sync >/dev/null
test -f "$config_dir/fonts.conf"
test ! -e "$HOME/.config/fontconfig/conf.d/99-flatpak-host-sync.conf"
grep -q -- '--nofilesystem=host-os' "$FLATPAK_LOG"
test -n "$(find "$HOME/.local/share/flatpak-fontconfig/conf.d" -type f -name '[0-9]*.conf')"
grep -q -- '--filesystem=xdg-data/flatpak-fontconfig:ro' "$FLATPAK_LOG"
grep -q -- "--env=FONTCONFIG_PATH=$config_dir" "$FLATPAK_LOG"
touch "$config_dir/conf.d/99-stale-test.conf"
ln -s /bin/false "$TMP/bin/cp"
if ./setup-fonts.sh sync >/dev/null; then
    echo 'sync succeeded despite copy failure' >&2
    exit 1
fi
test -f "$config_dir/conf.d/99-stale-test.conf"
rm "$TMP/bin/cp"
./setup-fonts.sh sync >/dev/null
test ! -e "$config_dir/conf.d/99-stale-test.conf"
grep -q -- '--unset-env=FONTCONFIG_FILE' "$FLATPAK_LOG"

# Stand in for the runtime-only include, then let Fontconfig resolve conf.d.
printf '<fontconfig/>\n' >"$config_dir/50-flatpak.conf"
sed -i 's|/etc/fonts/conf.d/50-flatpak.conf|50-flatpak.conf|' "$config_dir/fonts.conf"
FONTCONFIG_PATH="$config_dir" fc-conflist | grep -F "+ $config_dir/conf.d/" >/dev/null

: >"$FLATPAK_LOG"

./setup-fonts.sh unsync >/dev/null
test ! -e "$HOME/.local/share/flatpak-fontconfig"
grep -q -- '--unset-env=FONTCONFIG_PATH' "$FLATPAK_LOG"
grep -q -- '--nofilesystem=xdg-data/flatpak-fontconfig' "$FLATPAK_LOG"
grep -q -- '--unset-env=FONTCONFIG_FILE' "$FLATPAK_LOG"
