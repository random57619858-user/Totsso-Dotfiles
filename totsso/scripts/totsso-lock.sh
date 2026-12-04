#!/bin/bash

CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}"

. "$CONFIG_DIR/totsso/common.sh" || exit 1

if command -v hyprlock >/dev/null 2>&1; then
    exec hyprlock
fi

totsso_notify -u critical "Screen lock" "Install hyprlock to lock the session."
exit 1
