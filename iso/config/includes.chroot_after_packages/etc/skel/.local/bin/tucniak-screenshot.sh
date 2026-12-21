#!/bin/sh
mkdir -p "$HOME/Pictures/Screenshots"
F="$HOME/Pictures/Screenshots/screenshot-$(date +%Y%m%d-%H%M%S).png"
if [ "$1" = area ]; then grim -g "$(slurp)" "$F" || exit 0; else grim "$F" || exit 0; fi
wl-copy < "$F" 2>/dev/null || true
notify-send "tucniaK." "Screenshot: $F" 2>/dev/null || true
