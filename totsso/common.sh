#!/bin/bash

totsso_config_dir() {
    printf '%s' "${XDG_CONFIG_HOME:-$HOME/.config}/totsso"
}

totsso_compositor() {
    local cache value=""
    cache="$(totsso_config_dir)/compositor"
    if [ -r "$cache" ]; then
        value="$(head -n1 "$cache" 2>/dev/null)"
        case "$value" in
            sway|hyprland) printf '%s' "$value"; return 0 ;;
        esac
    fi
    if [ -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" ]; then
        printf 'hyprland'; return 0
    fi
    if [ -n "${SWAYSOCK:-}" ]; then
        printf 'sway'; return 0
    fi
    if pgrep -x Hyprland >/dev/null 2>&1; then
        printf 'hyprland'; return 0
    fi
    if pgrep -x sway >/dev/null 2>&1; then
        printf 'sway'; return 0
    fi
    return 1
}

totsso_remember_compositor() {
    local dir value
    dir="$(totsso_config_dir)"
    value="${1:-}"
    [ -n "$value" ] || value="$(totsso_compositor)" || return 1
    mkdir -p "$dir" 2>/dev/null || return 1
    printf '%s\n' "$value" > "$dir/compositor"
}

totsso_notify() {
    command -v notify-send >/dev/null 2>&1 && notify-send "$@" >/dev/null 2>&1
    return 0
}

totsso_session_exit() {
    case "$(totsso_compositor)" in
        sway) swaymsg exit ;;
        hyprland) hyprctl dispatch exit ;;
        *) return 1 ;;
    esac
}

totsso_reload() {
    case "$(totsso_compositor)" in
        sway) swaymsg reload ;;
        hyprland) hyprctl reload ;;
        *) return 1 ;;
    esac
}

totsso_wallpaper_stop() {
    pkill -x mpvpaper 2>/dev/null || true
    pkill -x swaybg 2>/dev/null || true
    hyprctl hyprpaper unload all >/dev/null 2>&1 || true
    return 0
}
