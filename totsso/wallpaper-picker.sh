#!/bin/bash

ROFI_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/rofi"
CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/totsso"
. "$CONFIG_DIR/common.sh" 2>/dev/null || true

current() {
    local f="$HOME/.cache/current_wallpaper"
    [ -r "$f" ] && cat "$f"
}

pick() {
    local file="$1"
    [ -f "$file" ] || return 1
    "$ROFI_DIR/wallpaper.sh" set "$file" >/dev/null 2>&1 || return 1
    totsso_notify -u low -a "Wallpaper" "$(basename "$file")" "Applied"
}

rofi_mode() {
    local row="${1:-}" retv="${ROFI_RETV:-0}" file cur
    cur="$(current 2>/dev/null)"

    if [ "$retv" != "0" ]; then
        row="${ROFI_INFO:-$row}"
        [ -f "$row" ] || {
            local match
            match="$(totsso_theme_wallpapers 2>/dev/null | while IFS= read -r f; do
                [ "$(basename "$f")" = "$row" ] && { printf '%s' "$f"; break; }
            done)"
            row="$match"
        }
        pick "$row" && exit 0
        exit 1
    fi

    printf '\0prompt\x1fWallpapers\n'
    printf '\0markup-rows\x1ftrue\n'

    while IFS= read -r file; do
        [ -f "$file" ] || continue
        local name display icon
        name="$(basename "$file")"
        case "${file##*.}" in
            gif|mp4|mkv|webm|mov) icon="" ;;
            *) icon="" ;;
        esac
        if [ "$file" = "$cur" ]; then
            display="<b>✓</b>  $icon  <b>$name</b>"
        else
            display="   $icon  $name"
        fi
        printf '%s\0display\x1f%s\0info\x1f%s\n' "$name" "$display" "$file"
    done < <(totsso_theme_wallpapers 2>/dev/null)
}

case "${1:-}" in
    --modi) rofi_mode "${2:-}" ;;
    *) echo "Usage: ${0##*/} --modi [row]" >&2; exit 1 ;;
esac
