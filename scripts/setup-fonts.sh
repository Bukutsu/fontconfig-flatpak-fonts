#!/bin/bash

set -e

DATA_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/flatpak-fontconfig"
HOST_CONF_DIR="$DATA_DIR/conf.d"
ROOT_CONFIG="$DATA_DIR/fonts.conf"
REPO_ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)

usage() {
    cat <<EOF
Usage: $0 {sync|unsync|state}

  sync     Copy host Fontconfig rules for Flatpak apps
  unsync   Remove the copied rules and Flatpak override
  state    Print the current setup
EOF
}

sync() {
    command -v flatpak >/dev/null || {
        echo 'flatpak command not found.' >&2
        exit 1
    }
    [[ -d /etc/fonts/conf.d ]] || {
        echo '/etc/fonts/conf.d not found.' >&2
        exit 1
    }

    if [[ -e "$HOME/.config/fontconfig/conf.d/99-flatpak-host-sync.conf" ]]; then
        rm -f "$HOME/.config/fontconfig/conf.d/99-flatpak-host-sync.conf" \
              "$HOME/.config/fontconfig/conf.d/99-system-ui.conf"
        flatpak override --user \
            --nofilesystem=host-os \
            --nofilesystem=host-etc \
            --nofilesystem=xdg-config/fontconfig \
            --nofilesystem="$HOME/.local/share/fonts"
    fi

    rm -rf "$DATA_DIR"
    mkdir -p "$HOST_CONF_DIR"
    find -L /etc/fonts/conf.d -maxdepth 1 -type f -name '[0-9]*.conf' ! -name '50-user.conf' \
        -exec cp -L -t "$HOST_CONF_DIR" {} +
    install -m644 "$REPO_ROOT/configs/flatpak-fontconfig.conf" "$ROOT_CONFIG"
    flatpak override --user \
        --filesystem=xdg-data/flatpak-fontconfig:ro \
        --env="FONTCONFIG_FILE=$ROOT_CONFIG"
    echo 'Synced host Fontconfig rules. Restart running Flatpak apps.'
}

case "${1:-}" in
    sync)
        sync
        ;;

    unsync)
        rm -rf "$DATA_DIR"
        if command -v flatpak >/dev/null; then
            flatpak override --user \
                --nofilesystem=xdg-data/flatpak-fontconfig \
                --unset-env=FONTCONFIG_FILE
        fi
        echo 'Removed host Fontconfig sync. Restart running Flatpak apps.'
        ;;

    state)
        printf 'Flatpak Fontconfig sync: '
        [[ -f "$ROOT_CONFIG" ]] && echo INSTALLED || echo 'not installed'
        printf 'Copied host snippets: '
        find "$HOST_CONF_DIR" -maxdepth 1 -type f -name '[0-9]*.conf' 2>/dev/null | wc -l
        if command -v flatpak >/dev/null; then
            flatpak override --user --show 2>/dev/null || true
        fi
        ;;

    -h|--help)
        usage
        ;;

    *)
        usage
        exit 1
        ;;
esac
