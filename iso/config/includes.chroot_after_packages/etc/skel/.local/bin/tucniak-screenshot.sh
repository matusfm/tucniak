#!/bin/sh
# SPDX-License-Identifier: MIT
# Copyright (c) 2026-2027 Matúš Kačmár
# Screenshot: full | area | annotate (vyber + anotacia v swappy)
mkdir -p "$HOME/Obrázky/Snímky"
F="$HOME/Obrázky/Snímky/screenshot-$(date +%Y%m%d-%H%M%S).png"
case "$1" in
  area) grim -g "$(slurp)" "$F" || exit 0 ;;
  annotate)
    if command -v satty >/dev/null 2>&1; then
      grim -g "$(slurp)" - | satty --filename - --output-filename "$F" || exit 0
      [ -s "$F" ] || exit 0
    elif command -v swappy >/dev/null 2>&1; then
      grim -g "$(slurp)" - | swappy -f - -o "$F" || exit 0
      [ -s "$F" ] || exit 0
    else
      grim -g "$(slurp)" "$F" || exit 0
    fi
    ;;
  *) grim "$F" || exit 0 ;;
esac
wl-copy < "$F" 2>/dev/null || true
python3 "$HOME/.local/bin/tucniak-macos.py" shotpreview "$F" >/dev/null 2>&1 &
L=$(cat "$HOME/.config/tucniak/lang" 2>/dev/null || echo sk)
if [ "$L" = en ]; then notify-send "tucniaK." "Screenshot saved: $F"; else notify-send "tucniaK." "Snímka uložená: $F"; fi 2>/dev/null || true
