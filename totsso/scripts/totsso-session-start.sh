#!/bin/bash

CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}"
SCRIPTS_DIR="$CONFIG_DIR/totsso/scripts"

. "$CONFIG_DIR/totsso/common.sh" || exit 0

COMPOSITOR="$(totsso_compositor 2>/dev/null)" || exit 0
totsso_remember_compositor "$COMPOSITOR"

export_activation_env() {
    local args=(WAYLAND_DISPLAY XDG_CURRENT_DESKTOP XDG_SESSION_TYPE)
    command -v dbus-update-activation-environment >/dev/null 2>&1 || return 0
    [ -d /run/systemd/system ] && args=(--systemd "${args[@]}")
    case "$COMPOSITOR" in
        sway)
            dbus-update-activation-environment "${args[@]}" SWAYSOCK >/dev/null 2>&1
            ;;
        hyprland)
            dbus-update-activation-environment "${args[@]}" DISPLAY \
                XDG_SESSION_DESKTOP HYPRLAND_INSTANCE_SIGNATURE >/dev/null 2>&1
            ;;
    esac
    return 0
}

launch() {
    local bin="$1"
    shift
    command -v "$bin" >/dev/null 2>&1 || return 0
    pgrep -x "$bin" >/dev/null 2>&1 && return 0
    setsid "$@" >/dev/null 2>&1 </dev/null &
    return 0
}

start_clipboard_watchers() {
    command -v cliphist >/dev/null 2>&1 || return 0
    command -v wl-paste >/dev/null 2>&1 || return 0
    pgrep -f "cliphist store" >/dev/null 2>&1 && return 0
    setsid wl-paste --type text --watch cliphist store >/dev/null 2>&1 </dev/null &
    setsid wl-paste --type image --watch cliphist store >/dev/null 2>&1 </dev/null &
    return 0
}

start_dock_watcher() {
    [ -x "$SCRIPTS_DIR/totsso-dock.sh" ] || return 0
    pgrep -f "$SCRIPTS_DIR/totsso-dock.sh" >/dev/null 2>&1 && return 0
    setsid "$SCRIPTS_DIR/totsso-dock.sh" >/dev/null 2>&1 </dev/null &
    return 0
}

start_polkit_agent() {
    [ -x "$SCRIPTS_DIR/totsso-polkit.sh" ] || return 0
    pgrep -f "polkit.*authentication-agent|hyprpolkitagent" >/dev/null 2>&1 && return 0
    setsid "$SCRIPTS_DIR/totsso-polkit.sh" >/dev/null 2>&1 </dev/null &
    return 0
}

export_activation_env
launch waybar waybar
start_dock_watcher
launch mako mako
[ "$COMPOSITOR" = "hyprland" ] && launch hyprpaper hyprpaper
start_polkit_agent
start_clipboard_watchers

if [ -x "$CONFIG_DIR/rofi/wallpaper.sh" ]; then
    setsid sh -c "sleep 2; '$CONFIG_DIR/rofi/wallpaper.sh' restore" >/dev/null 2>&1 </dev/null &
fi

exit 0
