#!/bin/bash

CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}"

. "$CONFIG_DIR/totsso/common.sh" || exit 1

totsso_session_exit
