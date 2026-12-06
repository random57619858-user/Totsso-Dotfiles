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
        niri) printf 'niri/workspaces' ;;
        *) printf 'sway/workspaces' ;;
    esac
}

waybar_workspace_format() {
    case "$(totsso_compositor 2>/dev/null)" in
        niri) printf '{value}' ;;
        *) printf '{name}' ;;
    esac
}

replace_token() {
    local src="$1" token="$2" value="$3"
    awk -v token="$token" -v value="$value" '
        {
            line = $0
            while ((pos = index(line, token)) > 0)
                line = substr(line, 1, pos - 1) value substr(line, pos + length(token))
            print line
        }' "$src"
}

has_battery() {
    compgen -G "/sys/class/power_supply/BAT*" >/dev/null 2>&1
}

render_waybar_config() {
    local src="$1" dest="$2" battery tmp
    [ -f "$src" ] || return 1
    if has_battery; then
        battery='"battery",'
    else
        battery=''
    fi
    mkdir -p "$(dirname "$dest")"
    tmp="$(mktemp)" || return 1
    replace_token "$src" "{{WORKSPACES}}" "$(waybar_workspaces_module)" > "$tmp"
    replace_token "$tmp" "{{WORKSPACE_FORMAT}}" "$(waybar_workspace_format)" > "$tmp.format"
    replace_token "$tmp.format" "{{BATTERY}}" "$battery" > "$dest"
    rm -f "$tmp" "$tmp.format"
}

refresh_waybar() {
    local current src
    current="$(theme_current)" || return 1
    src="$THEMES_DIR/$current"
    [ -f "$src/waybar/config.template" ] || return 1
    render_waybar_config "$src/waybar/config.template" "$CONFIG_DIR/waybar/config"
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
    if [ -f "$CONFIG_DIR/niri/config.kdl" ]; then
        layers+=(niri)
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
    local src="$THEMES_DIR/$name" layers file rel dest wall
    local manifest="$CONFIG_DIR/totsso/theme-files"
    local new_manifest tmp_niri

    theme_valid "$name" || return 1

    layers="$(theme_layers)"
    new_manifest="$(mktemp)" || return 1

    while IFS= read -r file; do
        rel="${file#$src/}"
        case "$rel" in
            meta.conf) continue ;;
            waybar/config.template) continue ;;
            sway/*) printf '%s\n' "$layers" | grep -qx sway || continue ;;
            niri/*) printf '%s\n' "$layers" | grep -qx niri || continue ;;
            hypr/theme.lua) printf '%s\n' "$layers" | grep -qx hyprland || continue ;;
            hypr/*)
                printf '%s\n' "$layers" | grep -qx hyprland ||
                    printf '%s\n' "$layers" | grep -qx sway ||
                    printf '%s\n' "$layers" | grep -qx niri || continue
                ;;
        esac
        dest="$CONFIG_DIR/$rel"
        mkdir -p "$(dirname "$dest")"
        cp -f "$file" "$dest"
        printf '%s\n' "$rel" >> "$new_manifest"
    done < <(find "$src" -type f 2>/dev/null | sort)

    render_waybar_config "$src/waybar/config.template" "$CONFIG_DIR/waybar/config"

    if [ -f "$manifest" ]; then
        while IFS= read -r rel; do
            [ -n "$rel" ] || continue
            grep -qxF "$rel" "$new_manifest" || rm -f "$CONFIG_DIR/$rel"
        done < "$manifest"
    fi
    mv -f "$new_manifest" "$manifest"

    if printf '%s\n' "$layers" | grep -qx niri && [ -f "$CONFIG_DIR/niri/config.base.kdl" ]; then
        tmp_niri="$(mktemp)" || return 1
        cat "$CONFIG_DIR/niri/config.base.kdl" > "$tmp_niri"
        if [ -f "$CONFIG_DIR/niri/theme.kdl" ]; then
            cat "$CONFIG_DIR/niri/theme.kdl" >> "$tmp_niri"
        fi
        mv -f "$tmp_niri" "$CONFIG_DIR/niri/config.kdl"
    fi

    mkdir -p "$(dirname "$STATE_FILE")"
    printf '%s\n' "$name" > "$STATE_FILE"

    wall="$(totsso_theme_wallpaper 2>/dev/null)" || wall=""
    if [ -n "$wall" ] && [ -x "$CONFIG_DIR/rofi/wallpaper.sh" ]; then
        "$CONFIG_DIR/rofi/wallpaper.sh" set "$wall" >/dev/null 2>&1 || true
    fi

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
    local name icon label label_raw search display

    [ -d "$dir" ] || return 0
    name="$(basename "$dir")"
    icon="$(theme_field "$dir" icon)"
    [ -n "$icon" ] || icon="󰏘"
    label="$(theme_field "$dir" name)"
    [ -n "$label" ] || label="$name"

    label_raw="$label"
    label="$(markup_escape "$label_raw")"

    if [ "$name" = "$current" ]; then
        display="<b>✓</b>  $icon  "
    else
        display="   $icon  "
    fi

    display="$display<b>$label</b>"

    search="$name $label_raw"
    printf '%s\0display\x1f%s\0info\x1f%s\n' "$search" "$display" "$name"
}

rofi_mode() {
    local row="${1:-}" retv="${ROFI_RETV:-0}" current name lower

    current="$(theme_current)"

    if [ "$retv" != "0" ]; then
        row="${ROFI_INFO:-$row}"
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

    printf '\0prompt\x1f\n'
    printf '\0markup-rows\x1ftrue\n'

    for name in $(theme_list_from_current "$current"); do
        print_theme_row "$THEMES_DIR/$name" "$current"
    done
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
    refresh-waybar)
        refresh_waybar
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
  refresh-waybar    re-render waybar/config for the current compositor
  --modi [row]      rofi script mode (used by the launcher)
EOF
        exit 1
        ;;
esac
