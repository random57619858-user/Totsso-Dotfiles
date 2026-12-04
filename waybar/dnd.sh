#!/bin/bash

SPAN="<span font_family='Font Awesome 7 Free' weight='bold'>"
END="</span>"
BELL=$'\uf0f3'
BELL_OFF=$'\uf1f6'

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
    text="$SPAN$BELL_OFF$END"
    class="active"
    state="On"
else
    text="$SPAN$BELL$END"
    class="inactive"
    state="Off"
fi

if [ "$count" -gt 0 ] 2>/dev/null; then
    text="$text  $count"
fi

printf '{"text": "%s", "tooltip": "Do Not Disturb: %s\\n%s", "class": "%s"}\n' \
    "$text" "$state" "$label" "$class"
