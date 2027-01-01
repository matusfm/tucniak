#!/bin/sh
# SPDX-License-Identifier: MIT
# Copyright (c) 2026-2027 Matúš Kačmár
# Nastaví pozadie: naposledy zvolené, inak predvolená Polárna žiara.
WALL=$(cat "$HOME/.config/tucniak/current-wallpaper" 2>/dev/null)
[ -r "$WALL" ] || WALL=/usr/share/backgrounds/tucniak/wallpaper-25-polarna-ziara.jpg
awww-daemon >/dev/null 2>&1 &
i=0
while [ $i -lt 30 ]; do
  awww img "$WALL" --transition-type none >/dev/null 2>&1 && exit 0
  sleep 0.3; i=$((i+1))
done
exit 0
