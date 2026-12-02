#!/bin/bash

SPAN="<span font_family='Font Awesome 6 Free' weight='bold'>"
END="</span>"

count=0
if command -v makoctl >/dev/null 2>&1; then
    count=$(makoctl list -j 2>/dev/null | grep -c '"id"')
    count=${count:-0}
fi

if [ "$count" -eq 0 ] 2>/dev/null; then
    label="No notifications"
elif [ "$count" -eq 1 ] 2>/dev/null; then
    label="1 notification"
else
    label="$count notifications"
fi

case "$1" in
    toggle)
        makoctl mode -t do-not-disturb
        ;;
esac

if makoctl mode 2>/dev/null | grep -q 'do-not-disturb'; then
    printf '{"text": "%s\uf1f6%s %s", "tooltip": "Do Not Disturb: On\\n%s", "class": "active"}\n' \
        "$SPAN" "$END" "$label" "$label"
else
    printf '{"text": "%s\uf0f3%s %s", "tooltip": "Do Not Disturb: Off\\n%s", "class": "inactive"}\n' \
        "$SPAN" "$END" "$label" "$label"
fi
