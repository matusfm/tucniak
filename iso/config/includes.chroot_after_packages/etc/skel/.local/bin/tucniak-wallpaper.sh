#!/bin/sh
# Nastaví pozadie: naposledy zvolené, inak predvolené Mätové bodky.
WALL=$(cat "$HOME/.config/tucniak/current-wallpaper" 2>/dev/null)
[ -f "$WALL" ] || WALL=/usr/share/backgrounds/tucniak/wallpaper-2-bodky.png
awww-daemon >/dev/null 2>&1 &
i=0
while [ $i -lt 30 ]; do
  awww img "$WALL" --transition-type none >/dev/null 2>&1 && exit 0
  sleep 0.3; i=$((i+1))
done
exit 0
