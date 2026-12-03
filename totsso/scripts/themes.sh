#!/bin/bash

CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}"
THEMES_DIR="$CONFIG_DIR/totsso/themes"
STATE_FILE="$CONFIG_DIR/totsso/theme"
. "$CONFIG_DIR/totsso/common.sh" 2>/dev/null || true

theme_field() {
    local dir="$1" key="$2"
    [ -f "$dir/meta.conf" ] || return 1
    sed -n "s/^${key}=//p" "$dir/meta.conf" | head -n1
}

theme_list() {
    local dir
    for dir in "$THEMES_DIR"/*/; do
        [ -d "$dir" ] || continue
        basename "$dir"
    done
}

theme_valid() {
    [ -n "${1:-}" ] && [ -d "$THEMES_DIR/$1" ]
}

theme_current() {
    local name=""
    [ -r "$STATE_FILE" ] && name="$(head -n1 "$STATE_FILE")"
    if theme_valid "$name"; then
        printf '%s' "$name"
    else
        theme_list | head -n1
    fi
}

next_theme() {
    local current list
    current="$(theme_current)"
    list="$(theme_list)"
    [ -n "$list" ] || return 1
    printf '%s\n' "$list" | awk -v current="$current" '
        { rows[NR] = $0 }
        END {
            for (i = 1; i <= NR; i++) {
                if (rows[i] == current) {
                    print (i < NR ? rows[i + 1] : rows[1])
                    exit
                }
            }
            print rows[1]
        }'
}

waybar_workspaces_module() {
    case "$(totsso_compositor 2>/dev/null)" in
        hyprland) printf 'hyprland/workspaces' ;;
        *) printf 'sway/workspaces' ;;
    esac
}

render_waybar_config() {
    local src="$1" dest="$2" module
    module="$(waybar_workspaces_module)"
    [ -f "$src" ] || return 1
    mkdir -p "$(dirname "$dest")"
    awk -v token="{{WORKSPACES}}" -v value="$module" '
        {
            line = $0
            while ((pos = index(line, token)) > 0)
                line = substr(line, 1, pos - 1) value substr(line, pos + length(token))
            print line
        }' "$src" > "$dest"
}

refresh_palette() {
    local matugen="$HOME/.cargo/bin/matugen" wall mode
    [ -s "$CONFIG_DIR/waybar/colors.css" ] && return 0
    [ -x "$matugen" ] || matugen="$(command -v matugen 2>/dev/null)"
    [ -n "${matugen:-}" ] || return 0
    wall="$(cat "$HOME/.cache/current_wallpaper" 2>/dev/null)"
    [ -f "$wall" ] || return 0
    mode="$(cat "$HOME/.cache/matugen_mode" 2>/dev/null)"
    case "$mode" in
        light|dark) ;;
        *) mode="dark" ;;
    esac
    "$matugen" image "$wall" --source-color-index 0 --type scheme-tonal-spot --mode "$mode" >/dev/null 2>&1 || true
}

reload_clients() {
    if pgrep -x waybar >/dev/null 2>&1; then
        pkill -x waybar 2>/dev/null || true
        sleep 0.3
        setsid waybar >/dev/null 2>&1 </dev/null &
    fi
    command -v makoctl >/dev/null 2>&1 && makoctl reload >/dev/null 2>&1 || true
    pkill -SIGUSR1 -x kitty >/dev/null 2>&1 || true
    totsso_reload >/dev/null 2>&1 || true
}

theme_layers() {
    local layers=() fallback

    if [ -f "$CONFIG_DIR/sway/config" ]; then
        layers+=(sway)
    fi
    if [ -f "$CONFIG_DIR/hypr/hyprland.lua" ]; then
        layers+=(hyprland)
    fi
    if [ "${#layers[@]}" -eq 0 ]; then
        fallback="$(totsso_compositor 2>/dev/null)" || fallback=""
        [ -n "$fallback" ] || fallback="$(cat "$CONFIG_DIR/totsso/compositor" 2>/dev/null)"
        [ -n "$fallback" ] || fallback="sway"
        layers+=("$fallback")
    fi

    printf '%s\n' "${layers[@]}"
}

apply_theme() {
    local name="$1" quiet="${2:-}"
    local src="$THEMES_DIR/$name" layers file rel dest

    theme_valid "$name" || return 1

    layers="$(theme_layers)"
    while IFS= read -r file; do
        rel="${file#$src/}"
        case "$rel" in
            meta.conf) continue ;;
            waybar/config.template) continue ;;
            sway/*) printf '%s\n' "$layers" | grep -qx sway || continue ;;
            hypr/theme.lua) printf '%s\n' "$layers" | grep -qx hyprland || continue ;;
        esac
        dest="$CONFIG_DIR/$rel"
        mkdir -p "$(dirname "$dest")"
        cp -f "$file" "$dest"
    done < <(find "$src" -type f 2>/dev/null | sort)

    render_waybar_config "$src/waybar/config.template" "$CONFIG_DIR/waybar/config"

    mkdir -p "$(dirname "$STATE_FILE")"
    printf '%s\n' "$name" > "$STATE_FILE"

    refresh_palette

    if [ -x "$CONFIG_DIR/totsso/scripts/totsso-theme-mode.sh" ]; then
        "$CONFIG_DIR/totsso/scripts/totsso-theme-mode.sh" >/dev/null 2>&1 || true
    fi

    if [ "$quiet" != "--no-reload" ]; then
        reload_clients
        totsso_notify -u low -a "Theme" "$(theme_field "$src" name) is now active." "$(theme_field "$src" description)"
    fi

    return 0
}

markup_escape() {
    printf '%s' "$1" | sed 's/&/\&amp;/g; s/</\&lt;/g; s/>/\&gt;/g'
}

theme_list_from_current() {
    local current="$1"
    theme_list | awk -v current="$current" '
        { rows[NR] = $0 }
        END {
            start = 1
            for (i = 1; i <= NR; i++) {
                if (rows[i] == current) {
                    start = i
                    break
                }
            }
            for (i = 0; i < NR; i++)
                print rows[((start - 1 + i) % NR) + 1]
        }'
}

print_theme_row() {
    local dir="$1" current="$2"
    local name icon label label_raw summary summary_raw search display pad nbsp

    [ -d "$dir" ] || return 0
    name="$(basename "$dir")"
    icon="$(theme_field "$dir" icon)"
    [ -n "$icon" ] || icon="󰏘"
    label="$(theme_field "$dir" name)"
    [ -n "$label" ] || label="$name"
    summary="$(theme_field "$dir" summary)"
    [ -n "$summary" ] || summary="$(theme_field "$dir" description)"

    label_raw="$label"
    summary_raw="$summary"
    label="$(markup_escape "$label_raw")"
    summary="$(markup_escape "$summary_raw")"

    if [ "$name" = "$current" ]; then
        display="<b>✓</b>  $icon  "
    else
        display="   $icon  "
    fi

    pad=$((9 - ${#label_raw}))
    nbsp=""
    while [ "$pad" -gt 0 ]; do
        nbsp="$nbsp&#160;"
        pad=$((pad - 1))
    done

    display="$display<b>$label</b>$nbsp<span size='small' alpha='60%' style='italic'>$summary</span>"

    search="$name $label_raw $summary_raw"
    printf '%s\0display\x1f%s\0info\x1f%s\n' "$search" "$display" "$name"
}

rofi_mode() {
    local row="${1:-}" retv="${ROFI_RETV:-0}" current name lower

    current="$(theme_current)"

    if [ "$retv" != "0" ]; then
        row="${ROFI_INFO:-$row}"
        case "$row" in
            __next) row="$(next_theme)" ;;
        esac
        if ! theme_valid "$row"; then
            row="${1:-}"
            lower="${row,,}"
            for name in $(theme_list); do
                case "$lower" in
                    *"$name"*) row="$name"; break ;;
                esac
            done
        fi
        apply_theme "$row" && exit 0
        exit 0
    fi

    printf '\0prompt\x1f󰏘  Temas\n'
    printf '\0markup-rows\x1ftrue\n'
    printf '\0theme\x1flistview { lines: 6; scrollbar: false; }\n'

    for name in $(theme_list_from_current "$current"); do
        print_theme_row "$THEMES_DIR/$name" "$current"
    done

    printf '%s\0display\x1f%s\0info\x1f__next\n' \
        'Siguiente tema' \
        "󰁔  <b>Siguiente tema</b>   <span size='small' alpha='60%' style='italic'>— rota la lista</span>"
}

case "${1:-}" in
    list)
        theme_list
        ;;
    current)
        theme_current
        printf '\n'
        ;;
    set)
        if [ -z "${2:-}" ]; then
            printf 'Usage: %s set <theme>\n' "${0##*/}" >&2
            exit 1
        fi
        shift
        name="$1"
        shift
        if ! theme_valid "$name"; then
            printf 'Unknown theme: %s\n' "$name" >&2
            printf 'Available: %s\n' "$(theme_list | tr '\n' ' ')" >&2
            exit 1
        fi
        apply_theme "$name" "${1:-}"
        ;;
    next)
        apply_theme "$(next_theme)" "${2:-}"
        ;;
    --modi)
        rofi_mode "${2:-}"
        ;;
    *)
        cat <<'EOF'
Usage: themes.sh <command>

Commands:
  list              print available themes
  current           print the active theme
  set <theme>       apply a theme (--no-reload to skip client reloads)
  next              cycle to the next theme
  --modi [row]      rofi script mode (used by the launcher)
EOF
        exit 1
        ;;
esac
