#!/bin/bash

SPAN="<span font_family='Font Awesome 6 Free' weight='bold'>"
END="</span>"

case "$1" in
    toggle)
        makoctl mode -t do-not-disturb
        ;;
esac

if makoctl mode | grep -q 'do-not-disturb'; then
    printf '{"text": "%s\uf1f6%s", "tooltip": "Do Not Disturb: On", "class": "active"}\n' "$SPAN" "$END"
else
    printf '{"text": "%s\uf0f3%s", "tooltip": "Do Not Disturb: Off", "class": "inactive"}\n' "$SPAN" "$END"
fi
