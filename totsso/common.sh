#!/bin/bash

totsso_config_dir() {
    printf '%s' "${XDG_CONFIG_HOME:-$HOME/.config}/totsso"
}

totsso_theme_dir() {
    printf '%s/themes' "$(totsso_config_dir)"
}

totsso_active_theme() {
    local file name
    file="$(totsso_config_dir)/theme"
    [ -r "$file" ] || return 1
    name="$(head -n1 "$file" 2>/dev/null)"
    [ -n "$name" ] || return 1
    printf '%s' "$name"
}

totsso_theme_meta() {
    local theme file
    theme="$(totsso_active_theme)" || return 1
    file="$(totsso_theme_dir)/$theme/meta.conf"
    [ -r "$file" ] || return 1
    sed -n "s/^${1}=//p" "$file" | head -n1
}

totsso_wallpaper_dir() {
    local dir
    if command -v xdg-user-dir >/dev/null 2>&1; then
        dir="$(xdg-user-dir PICTURES 2>/dev/null)"
        if [ -n "$dir" ] && [ "$dir" != "$HOME" ] && [ -d "$dir" ]; then
            printf '%s' "$dir"
            return 0
        fi
    fi
    for dir in "$HOME/Pictures" "$HOME/Images" "$HOME/Imágenes"; do
        if [ -d "$dir" ]; then
            printf '%s' "$dir"
            return 0
        fi
    done
    printf '%s' "$HOME"
}

totsso_theme_wallpaper() {
    local name dir file
    name="$(totsso_theme_meta wallpaper 2>/dev/null)" || return 1
    [ -n "$name" ] || return 1
    dir="$(totsso_wallpaper_dir)"
    file="$dir/$name"
    [ -f "$file" ] || return 1
    printf '%s' "$file"
}

totsso_theme_wallpapers() {
    local list dir name file
    list="$(totsso_theme_meta wallpapers 2>/dev/null)" || return 1
    [ -n "$list" ] || return 1
    dir="$(totsso_wallpaper_dir)"
    IFS=',' read -ra names <<< "$list"
    for name in "${names[@]}"; do
        name="${name// /}"
        [ -n "$name" ] || continue
        file="$dir/$name"
        [ -f "$file" ] && printf '%s\n' "$file"
    done
}

totsso_theme_add_wallpaper() {
    local theme="$1" name="$2" meta current new
    [ -n "$theme" ] && [ -n "$name" ] || return 1
    meta="$(totsso_theme_dir)/$theme/meta.conf"
    [ -f "$meta" ] || return 2

    current="$(sed -n 's/^wallpapers=//p' "$meta" | head -n1)"
    case ",$current," in
        *",$name,"*) return 3 ;;
    esac

    if [ -n "$current" ]; then
        new="$current,$name"
    else
        new="$name"
    fi

    if grep -q '^wallpapers=' "$meta"; then
        sed -i "s|^wallpapers=.*|wallpapers=$new|" "$meta"
    else
        printf 'wallpapers=%s\n' "$new" >> "$meta"
    fi
    return 0
}

totsso_theme_remove_wallpaper() {
    local theme="$1" name="$2" meta current new item
    [ -n "$theme" ] && [ -n "$name" ] || return 1
    meta="$(totsso_theme_dir)/$theme/meta.conf"
    [ -f "$meta" ] || return 2

    current="$(sed -n 's/^wallpapers=//p' "$meta" | head -n1)"
    new=""
    IFS=',' read -ra items <<< "$current"
    for item in "${items[@]}"; do
        item="${item// /}"
        [ -n "$item" ] || continue
        [ "$item" = "$name" ] && continue
        [ -z "$new" ] && new="$item" || new="$new,$item"
    done

    if grep -q '^wallpapers=' "$meta"; then
        sed -i "s|^wallpapers=.*|wallpapers=$new|" "$meta"
    fi
    return 0
}

totsso_compositor() {
    local cache value=""

    if [ -n "${TOTSSO_FORCE_COMPOSITOR:-}" ]; then
        case "$TOTSSO_FORCE_COMPOSITOR" in
            sway|hyprland|niri) printf '%s' "$TOTSSO_FORCE_COMPOSITOR"; return 0 ;;
        esac
    fi

    if [ -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" ]; then
        printf 'hyprland'; return 0
    fi
    if [ -n "${NIRI_SOCKET:-}" ]; then
        printf 'niri'; return 0
    fi
    if [ -n "${SWAYSOCK:-}" ]; then
        printf 'sway'; return 0
    fi
    if pgrep -x Hyprland >/dev/null 2>&1; then
        printf 'hyprland'; return 0
    fi
    if pgrep -x niri >/dev/null 2>&1; then
        printf 'niri'; return 0
    fi
    if pgrep -x sway >/dev/null 2>&1; then
        printf 'sway'; return 0
    fi

    cache="$(totsso_config_dir)/compositor"
    if [ -r "$cache" ]; then
        value="$(head -n1 "$cache" 2>/dev/null)"
        case "$value" in
            sway|hyprland|niri) printf '%s' "$value"; return 0 ;;
        esac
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
        hyprland) hyprctl dispatch 'hl.dsp.exit()' ;;
        niri) niri msg action quit ;;
        *) return 1 ;;
    esac
}

totsso_reload() {
    case "$(totsso_compositor)" in
        sway) swaymsg reload ;;
        hyprland) hyprctl reload ;;
        niri) touch "${XDG_CONFIG_HOME:-$HOME/.config}/niri/config.kdl" 2>/dev/null || return 1 ;;
        *) return 1 ;;
    esac
}

totsso_wallpaper_stop() {
    pkill -x mpvpaper 2>/dev/null || true
    pkill -x swaybg 2>/dev/null || true
    hyprctl hyprpaper unload all >/dev/null 2>&1 || true
    return 0
}
