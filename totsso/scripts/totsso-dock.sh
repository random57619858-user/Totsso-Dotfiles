#!/bin/bash

CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}"
STATE_FILE="$CONFIG_DIR/totsso/theme"
HOT_ZONE=110
SHOW_HITS=1
HIDE_HITS=2

. "$CONFIG_DIR/totsso/common.sh" 2>/dev/null || true

dock_active() {
    [ "$(head -n1 "$STATE_FILE" 2>/dev/null)" = "dock" ]
}

compositor() {
    local comp
    comp="$(totsso_compositor 2>/dev/null)"
    [ -n "$comp" ] || comp="$(head -n1 "$CONFIG_DIR/totsso/compositor" 2>/dev/null)"
    [ -n "$comp" ] || comp="hyprland"
    printf '%s' "$comp"
}

window_count() {
    case "$COMPOSITOR" in
        sway)
            swaymsg -t get_tree 2>/dev/null | grep -o '"pid"' | wc -l
            ;;
        *)
            printf '0'
            ;;
    esac
}

screen_bottom() {
    hyprctl monitors 2>/dev/null | awk '
        / at / {
            split($1, size, "x")
            split($3, pos, "x")
            bottom = pos[2] + size[2]
            if (bottom > max) max = bottom
        }
        END { print max + 0 }'
}

cursor_y() {
    hyprctl cursorpos 2>/dev/null | awk -F', *' 'NF > 1 { print $2 }'
}

bar_pid() {
    pgrep -x waybar 2>/dev/null | head -n1
}

COMPOSITOR="$(compositor)"
dock_active || exit 0

case "$COMPOSITOR" in
    hyprland) INTERVAL=0.2 ;;
    *) INTERVAL=0.8 ;;
esac

shown=-1
hits=0
misses=0
pid="$(bar_pid)"

while dock_active; do
    current="$(bar_pid)"
    if [ -n "$current" ] && [ "$current" != "$pid" ]; then
        pid="$current"
        shown=-1
        hits=0
        misses=0
    fi

    want=0
    case "$COMPOSITOR" in
        hyprland)
            bottom="$(screen_bottom)"
            y="$(cursor_y)"
            if [ -n "$bottom" ] && [ -n "$y" ] && [ "$y" -ge $((bottom - HOT_ZONE)) ] 2>/dev/null; then
                want=1
            fi
            ;;
        *)
            [ "$(window_count)" -eq 0 ] && want=1
            ;;
    esac

    # Aparece al instante, pero espera dos lecturas para esconderse y no parpadear.
    if [ "$want" -eq 1 ]; then
        hits=$((hits + 1))
        misses=0
        [ "$hits" -ge "$SHOW_HITS" ] || want=0
    else
        hits=0
        misses=$((misses + 1))
        if [ "$shown" -eq 1 ] && [ "$misses" -lt "$HIDE_HITS" ]; then
            want=1
        fi
    fi

    if [ "$shown" -eq -1 ]; then
        if [ "$want" -eq 1 ]; then
            pkill -SIGUSR1 -x waybar 2>/dev/null && shown=1
        else
            pkill -SIGUSR2 -x waybar 2>/dev/null && shown=0
        fi
    elif [ "$want" -eq 1 ] && [ "$shown" -eq 0 ]; then
        pkill -SIGUSR1 -x waybar 2>/dev/null && shown=1
    elif [ "$want" -eq 0 ] && [ "$shown" -eq 1 ]; then
        pkill -SIGUSR2 -x waybar 2>/dev/null && shown=0
    fi

    sleep "$INTERVAL"
done

exit 0
