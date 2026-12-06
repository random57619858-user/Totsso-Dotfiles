#!/bin/bash

CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}"
. "$CONFIG_DIR/totsso/common.sh" 2>/dev/null || true

CACHE_FILE="$HOME/.cache/current_wallpaper"

cleanup_wallpaper() {
    pkill -x mpvpaper 2>/dev/null || true
    pkill -x swaybg 2>/dev/null || true
    hyprctl hyprpaper unload all >/dev/null 2>&1 || true
}

write_hyprpaper_conf() {
    local file="$1"
    local conf="$CONFIG_DIR/hypr/hyprpaper.conf"

    if [ -f "$conf" ] && grep -qxF "wallpaper = ,$file" "$conf"; then
        return 0
    fi

    mkdir -p "$(dirname "$conf")"
    printf 'splash = false\nipc = on\npreload = %s\nwallpaper = ,%s\n' "$file" "$file" > "$conf"
}

apply_sway_wallpaper() {
    local file="$1" pid
    pkill -x mpvpaper 2>/dev/null || true

    if pgrep -x swaybg >/dev/null 2>&1; then
        for pid in $(pgrep -x swaybg); do
            if tr '\0' ' ' < "/proc/$pid/cmdline" 2>/dev/null | grep -qF -- "-i $file "; then
                return 0
            fi
        done
    fi
    cleanup_wallpaper
    command -v swaybg >/dev/null 2>&1 || return 0
    setsid swaybg -i "$file" -m fill >/dev/null 2>&1 </dev/null &
}

apply_hypr_wallpaper() {
    local file="$1" i
    pkill -x mpvpaper 2>/dev/null || true

    if pgrep -x hyprpaper >/dev/null 2>&1 &&
       hyprctl hyprpaper listactive 2>/dev/null | grep -qF -- "$file"; then
        write_hyprpaper_conf "$file"
        return 0
    fi

    write_hyprpaper_conf "$file"
    cleanup_wallpaper

    if ! pgrep -x hyprpaper >/dev/null 2>&1 && [ -n "${WAYLAND_DISPLAY:-}" ] &&
       command -v hyprpaper >/dev/null 2>&1; then
        setsid hyprpaper >/dev/null 2>&1 </dev/null &
        for i in $(seq 1 30); do
            hyprctl hyprpaper listloaded >/dev/null 2>&1 && break
            sleep 0.1
        done
    fi

    hyprctl hyprpaper preload "$file" >/dev/null 2>&1 || true
    hyprctl hyprpaper wallpaper ",$file" >/dev/null 2>&1 || true
}

apply_animated_wallpaper() {
    local file="$1"
    if ! command -v mpvpaper >/dev/null 2>&1; then
        totsso_notify -u normal -a "Wallpaper" "mpvpaper is not installed"
        return 1
    fi

    cleanup_wallpaper
    # panscan=1.0 ajusta el video/gif a pantalla completa sin bordes negros (igual que 'fill')
    setsid mpvpaper -o "no-audio loop hwdec=auto panscan=1.0" '*' "$file" >/dev/null 2>&1 </dev/null &
}

update_cache_preview() {
    local file="$1"
    local prev_file="${2:-}"
    local ext="${file##*.}"
    ext="${ext,,}"

    case "$ext" in
        gif|mp4|mkv|webm|mov)
            # Si es el mismo archivo animado y ya existe su preview válida, no re-procesa
            if [ "$file" = "$prev_file" ] && [ -f "$CACHE_FILE.jpg" ] && [ ! -L "$CACHE_FILE.jpg" ]; then
                return 0
            fi
            rm -f "$CACHE_FILE.jpg"
            if command -v ffmpeg >/dev/null 2>&1; then
                ffmpeg -y -i "$file" -frames:v 1 -q:v 2 "$CACHE_FILE.jpg" >/dev/null 2>&1 || true
            fi
            ;;
        *)
            ln -sf "$file" "$CACHE_FILE.jpg"
            ;;
    esac
}

apply_wallpaper() {
    local file="$1"
    local ext="${file##*.}"
    ext="${ext,,}"

    case "$ext" in
        png|jpg|jpeg|webp)
            case "$(totsso_compositor 2>/dev/null)" in
                hyprland) apply_hypr_wallpaper "$file" ;;
                *) apply_sway_wallpaper "$file" ;;
            esac
            ;;
        gif|mp4|mkv|webm|mov)
            apply_animated_wallpaper "$file"
            ;;
        *)
            totsso_notify -u normal -a "Wallpaper" "Unsupported format: $ext"
            return 1
            ;;
    esac
}

case "${1:-}" in
    set)
        file="${2:-}"
        if [ ! -f "$file" ]; then
            totsso_notify -a "Wallpaper" "Image not found: ${file:-<empty>}"
            exit 1
        fi
        mkdir -p "$(dirname "$CACHE_FILE")"
        prev=""
        [ -f "$CACHE_FILE" ] && prev=$(cat "$CACHE_FILE")
        printf '%s\n' "$file" > "$CACHE_FILE"
        update_cache_preview "$file" "$prev"
        apply_wallpaper "$file"
        ;;
            restore)
    sleep 0.5
        saved=""
        [ -f "$CACHE_FILE" ] && saved=$(cat "$CACHE_FILE")
        if [ -z "$saved" ] || [ ! -f "$saved" ]; then
            saved="$(totsso_theme_wallpaper 2>/dev/null)" || saved=""
        fi
        [ -n "$saved" ] && [ -f "$saved" ] || exit 0
        update_cache_preview "$saved" "$saved"
        apply_wallpaper "$saved"
        ;;
    *)
        echo "Usage: ${0##*/} {set <image>|restore}" >&2
        exit 1
        ;;
esac

