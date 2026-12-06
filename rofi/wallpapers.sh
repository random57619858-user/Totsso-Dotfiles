#!/bin/bash

set -o pipefail

ROFI_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/rofi"
CACHE_DIR="${XDG_CACHE_HOME:-$HOME/.cache}/totsso-wallpapers"
THUMB_DIR="$CACHE_DIR/thumbs"
THUMB_SIZE=96
CURRENT_FILE="$HOME/.cache/current_wallpaper"

. "${XDG_CONFIG_HOME:-$HOME/.config}/totsso/common.sh" 2>/dev/null || true

is_animated() {
    case "${1##*.}" in
        gif|mp4|mkv|webm|mov) return 0 ;;
        *) return 1 ;;
    esac
}

make_thumb() {
    local file="$1" thumb="$2"
    if [ -s "$thumb" ]; then printf '%s' "$thumb"; return 0; fi
    if is_animated "$file"; then
        command -v ffmpeg >/dev/null 2>&1 || return 1
        ffmpeg -y -ss 0 -i "$file" -frames:v 1 -vf "scale=${THUMB_SIZE}:-1" "$thumb" >/dev/null 2>&1 && [ -s "$thumb" ] || { rm -f "$thumb"; return 1; }
    else
        command -v magick >/dev/null 2>&1 || return 1
        magick "$file" -thumbnail "${THUMB_SIZE}x${THUMB_SIZE}^" -background none -gravity center -extent "${THUMB_SIZE}x${THUMB_SIZE}" "png:$thumb" 2>/dev/null || { rm -f "$thumb"; return 1; }
    fi
    printf '%s' "$thumb"
}

pick_wallpaper() {
    local file="$1"
    [ -f "$file" ] || return 1
    "$ROFI_DIR/wallpaper.sh" set "$file" >/dev/null 2>&1
    command -v notify-send >/dev/null 2>&1 && notify-send -u low -t 1200 -a Wallpaper "Wallpaper: $(basename "$file")" 2>/dev/null
    return 0
}

list_wallpapers() {
    local cur file name thumb

    mkdir -p "$THUMB_DIR" || return 1
    cur="$(cat "$CURRENT_FILE" 2>/dev/null)"

    while IFS= read -r file; do
        [ -f "$file" ] || continue
        name="$(basename "$file")"
        thumb="$THUMB_DIR/${name%.*}.png"
        thumb="$(make_thumb "$file" "$thumb")" || thumb=""

        if [ "$file" = "$cur" ]; then
            name="✓ $name"
        fi

        if [ -n "$thumb" ]; then
            printf '%s\0icon\x1f%s\0info\x1f%s\n' "$name" "$thumb" "$file"
        else
            printf '%s\0info\x1f%s\n' "$name" "$file"
        fi
    done < <(totsso_theme_wallpapers 2>/dev/null)
}

case "${1:-}" in
    --modi)
        retv="${ROFI_RETV:-0}"
        target="${ROFI_INFO:-}"

        if [ "$retv" -gt 0 ]; then
            if [ -n "$target" ] && [ -f "$target" ]; then
                pick_wallpaper "$target"
                exit 0
            fi
            
            row="${2:-}"
            row="${row#✓ }"; row="${row#  }"; row="${row##* }"
            if [ -n "$row" ]; then
                target="$(totsso_theme_wallpapers 2>/dev/null | while IFS= read -r f; do
                    [ "$(basename "$f")" = "$row" ] && { printf '%s' "$f"; break; }
                done)"
                if [ -n "$target" ] && [ -f "$target" ]; then
                    pick_wallpaper "$target"
                    exit 0
                fi
            fi
        fi

        printf '\0prompt\x1f󰸉\n'
        list_wallpapers
        ;;
esac
