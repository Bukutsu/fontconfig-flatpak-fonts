#!/bin/bash

set -e

DATA_HOME=${XDG_DATA_HOME:-$HOME/.local/share}
DATA_DIR=$DATA_HOME/flatpak-fontconfig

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

    # Build the snapshot before replacing a working installation.
    mkdir -p "$DATA_HOME"
    staging=$(mktemp -d "$DATA_HOME/.flatpak-fontconfig.XXXXXXXX")
    trap 'rm -rf "$staging"' EXIT
    mkdir "$staging/conf.d"
    cp -L /etc/fonts/conf.d/[0-9]*.conf "$staging/conf.d/"
    cat >"$staging/fonts.conf" <<'EOF'
<?xml version="1.0"?>
<!DOCTYPE fontconfig SYSTEM "urn:fontconfig:fonts.dtd">
<fontconfig>
  <include>/etc/fonts/conf.d/50-flatpak.conf</include>
  <include>conf.d</include>
</fontconfig>
EOF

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
    mv "$staging" "$DATA_DIR"
    trap - EXIT
    flatpak override --user \
        --filesystem=xdg-data/flatpak-fontconfig:ro \
        --unset-env=FONTCONFIG_FILE \
        --env="FONTCONFIG_PATH=$DATA_DIR"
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
                --unset-env=FONTCONFIG_FILE \
                --unset-env=FONTCONFIG_PATH
        fi
        echo 'Removed host Fontconfig sync. Restart running Flatpak apps.'
        ;;

    state)
        printf 'Flatpak Fontconfig sync: '
        [[ -f "$DATA_DIR/fonts.conf" ]] && echo INSTALLED || echo 'not installed'
        shopt -s nullglob
        snippets=("$DATA_DIR"/conf.d/[0-9]*.conf)
        printf 'Copied host snippets: %d\n' "${#snippets[@]}"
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
