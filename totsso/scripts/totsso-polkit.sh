#!/bin/bash

CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}"

. "$CONFIG_DIR/totsso/common.sh" || exit 0

if [ -d /run/systemd/system ] && command -v systemctl >/dev/null 2>&1; then
    if systemctl --user start hyprpolkitagent.service >/dev/null 2>&1; then
        exit 0
    fi
    if systemctl --user start polkit-gnome-agent.service >/dev/null 2>&1; then
        exit 0
    fi
fi

if command -v hyprpolkitagent >/dev/null 2>&1; then
    exec hyprpolkitagent
fi

for agent in \
    /usr/lib/hyprpolkitagent \
    /usr/libexec/hyprpolkitagent \
    /usr/lib/polkit-kde-authentication-agent-1 \
    /usr/lib/polkit-gnome-authentication-agent-1 \
    /usr/libexec/polkit-gnome-authentication-agent-1; do
    [ -x "$agent" ] || continue
    exec "$agent"
done

totsso_notify -u normal -a "Polkit" "No authentication agent found" \
    "Install hyprpolkitagent or polkit-kde-agent to get authentication dialogs."
exit 0
