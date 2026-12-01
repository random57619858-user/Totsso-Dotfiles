#!/bin/bash

mode="${1:-full}"

wifi_icon() {
    local signal="${1:-0}"
    if [ "$signal" -ge 75 ] 2>/dev/null; then
        printf '󰤨'
    elif [ "$signal" -ge 50 ] 2>/dev/null; then
        printf '󰤥'
    elif [ "$signal" -ge 25 ] 2>/dev/null; then
        printf '󰤢'
    else
        printf '󰤟'
    fi
}

ssid=""
signal=""

if command -v nmcli >/dev/null 2>&1; then
    ssid=$(nmcli -t -f ACTIVE,SSID dev wifi 2>/dev/null | awk -F: '$1 == "yes" { print $2; exit }')
    signal=$(nmcli -t -f ACTIVE,SIGNAL dev wifi 2>/dev/null | awk -F: '$1 == "yes" { print $2; exit }')
fi

[ -z "$ssid" ] && ssid=$(iwgetid -r 2>/dev/null)

if [ -n "$ssid" ]; then
    ip=$(ip -4 -o addr show scope global 2>/dev/null | awk '{ print $4 }' | cut -d/ -f1 | head -n1)
    icon="$(wifi_icon "$signal")"
    if [ "$mode" = "icon" ]; then
        text="$icon"
    else
        text="$icon $ssid"
    fi
    printf '{"text": "%s", "class": "wifi", "tooltip": "%s\\n%s\\nSignal: %s%%"}\n' \
        "$text" "$ssid" "${ip:-no IP}" "${signal:-0}"
    exit 0
fi

ip=$(ip -4 -o addr show scope global 2>/dev/null | awk '{ print $4 }' | cut -d/ -f1 | head -n1)
if [ -n "$ip" ]; then
    if [ "$mode" = "icon" ]; then
        text="󰈀"
    else
        text="󰈀 $ip"
    fi
    printf '{"text": "%s", "class": "ethernet", "tooltip": "Ethernet\\n%s"}\n' "$text" "$ip"
    exit 0
fi

if [ "$mode" = "icon" ]; then
    text="󰤭"
else
    text="󰤭 No network"
fi
printf '{"text": "%s", "class": "disconnected", "tooltip": "No connection"}\n' "$text"
