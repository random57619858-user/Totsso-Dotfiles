#!/bin/bash

CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}"

. "$CONFIG_DIR/totsso/common.sh" || exit 1

WLOGOUT=""
if command -v wlogout >/dev/null 2>&1; then
    WLOGOUT="wlogout"
elif [ -x "$HOME/.local/bin/wlogout" ]; then
    WLOGOUT="$HOME/.local/bin/wlogout"
fi

if [ -n "$WLOGOUT" ]; then
    exec "$WLOGOUT" -b 4
fi

logout="Log out"
suspend="Suspend"
reboot="Reboot"
shutdown="Shut down"

choice=$(printf '%s\n' "$logout" "$suspend" "$reboot" "$shutdown" |
    rofi -dmenu -i -no-custom -p " Session" \
        -theme-str 'window { width: 420px; } listview { lines: 4; } entry { placeholder: ""; } element { padding: 12px 16px; } element-icon { size: 32px; }')

case "$choice" in
    "$logout") totsso_session_exit ;;
    "$suspend") loginctl suspend ;;
    "$reboot") loginctl reboot ;;
    "$shutdown") loginctl poweroff ;;
esac
