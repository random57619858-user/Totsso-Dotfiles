#!/bin/bash

mode="${1:-full}"
cache="${XDG_CACHE_HOME:-$HOME/.cache}/totsso-network"

wifi_icon() {
    local signal="${1:-0}"
    if [ "$signal" -ge 75 ] 2>/dev/null; then
        printf ''
    elif [ "$signal" -ge 50 ] 2>/dev/null; then
        printf ''
    elif [ "$signal" -ge 25 ] 2>/dev/null; then
        printf ''
    else
        printf ''
    fi
}

wireless_signal() {
    [ -r /proc/net/wireless ] || return 1
    awk '/:/ {
        quality = $3
        gsub(/\./, "", quality)
        if (quality !~ /^[0-9]+$/) exit 1
        percent = int(quality * 100 / 70)
        if (percent > 100) percent = 100
        print percent
        exit
    }' /proc/net/wireless
}

ssid=""
signal=""

if command -v iw >/dev/null 2>&1; then
    ssid=$(timeout 1 iw dev 2>/dev/null | awk '/ssid / { sub(/^.*ssid /, ""); print; exit }')
fi

if [ -z "$ssid" ] && command -v nmcli >/dev/null 2>&1; then
    ssid=$(timeout 2 nmcli -t -f ACTIVE,SSID dev wifi 2>/dev/null | awk -F: '$1 == "yes" { print $2; exit }')
fi

if [ -z "$ssid" ] && command -v iwgetid >/dev/null 2>&1; then
    ssid=$(timeout 1 iwgetid -r 2>/dev/null)
fi

[ -n "$ssid" ] || ssid=$(head -n1 "$cache" 2>/dev/null)

signal="$(wireless_signal 2>/dev/null)"
if [ -z "$signal" ] && command -v nmcli >/dev/null 2>&1; then
    signal=$(timeout 2 nmcli -t -f ACTIVE,SIGNAL dev wifi 2>/dev/null | awk -F: '$1 == "yes" { print $2; exit }')
fi
signal="${signal:-0}"

if [ -n "$ssid" ]; then
    printf '%s\n' "$ssid" > "$cache" 2>/dev/null
    ip=$(ip -4 -o addr show scope global 2>/dev/null | awk '{ print $4 }' | cut -d/ -f1 | head -n1)
    icon="<span font_family='Font Awesome 7 Free' weight='bold'>$(wifi_icon "$signal")</span>"
    if [ "$mode" = "icon" ]; then
        text="$icon"
    else
        text="$icon  $ssid"
    fi
    printf '{"text": "%s", "class": "wifi", "tooltip": "%s\\n%s\\nSeñal: %s%%"}\n' \
        "$text" "$ssid" "${ip:-no IP}" "$signal"
    exit 0
fi

ip=$(ip -4 -o addr show scope global 2>/dev/null | awk '{ print $4 }' | cut -d/ -f1 | head -n1)
if [ -n "$ip" ]; then
    if [ "$mode" = "icon" ]; then
        text="<span font_family='Font Awesome 7 Free' weight='bold'></span>"
    else
        text="<span font_family='Font Awesome 7 Free' weight='bold'></span>  $ip"
    fi
    printf '{"text": "%s", "class": "ethernet", "tooltip": "Ethernet\\n%s"}\n' "$text" "$ip"
    exit 0
fi

if [ "$mode" = "icon" ]; then
    text="<span font_family='Font Awesome 7 Free' weight='bold'></span>"
else
    text="<span font_family='Font Awesome 7 Free' weight='bold'></span>  No network"
fi
printf '{"text": "%s", "class": "disconnected", "tooltip": "No connection"}\n' "$text"
