#!/bin/sh
# SPDX-License-Identifier: MIT
# Copyright (c) 2026-2027 Matúš Kačmár
# Pristupnost: vacsi text, menej animacii, vacsi kurzor.
L=$(cat "$HOME/.config/tucniak/lang" 2>/dev/null || echo sk)
STATE="$HOME/.local/state/tucniak"
mkdir -p "$STATE"
menu() { fuzzel --dmenu --prompt "tucniaK.: " --width 60 --lines 10; }
if [ "$L" = en ]; then
  choice=$(printf '%s\n' "Larger text on/off" "Reduce animations on/off" "Larger cursor on/off" | menu)
else
  choice=$(printf '%s\n' "Väčší text zap/vyp" "Menej animácií zap/vyp" "Väčší kurzor zap/vyp" | menu)
fi
[ -n "$choice" ] || exit 0
toggle() { if [ -f "$STATE/$1" ]; then rm -f "$STATE/$1"; return 0; else : > "$STATE/$1"; return 1; fi; }
case "$choice" in
  *"text"*)
    if toggle a11y-text; then
      gsettings set org.gnome.desktop.interface text-scaling-factor 1.0 2>/dev/null || true
      notify-send "tucniaK." "Text: 100%" 2>/dev/null || true
    else
      gsettings set org.gnome.desktop.interface text-scaling-factor 1.25 2>/dev/null || true
      notify-send "tucniaK." "Text: 125%" 2>/dev/null || true
    fi ;;
  *"anim"*)
    if toggle a11y-anim; then
      hyprctl keyword animations:enabled true >/dev/null 2>&1 || true
      notify-send "tucniaK." "$([ "$L" = en ] && echo "Animations on" || echo "Animácie zapnuté")" 2>/dev/null || true
    else
      hyprctl keyword animations:enabled false >/dev/null 2>&1 || true
      notify-send "tucniaK." "$([ "$L" = en ] && echo "Animations off" || echo "Animácie vypnuté")" 2>/dev/null || true
    fi ;;
  *"kurzor"*|*"cursor"*)
    if toggle a11y-cursor; then
      hyprctl setcursor Bibata-Modern-Ice 24 >/dev/null 2>&1 || true
      notify-send "tucniaK." "Kurzor: 24" 2>/dev/null || true
    else
      hyprctl setcursor Bibata-Modern-Ice 36 >/dev/null 2>&1 || true
      notify-send "tucniaK." "Kurzor: 36" 2>/dev/null || true
    fi ;;
esac
