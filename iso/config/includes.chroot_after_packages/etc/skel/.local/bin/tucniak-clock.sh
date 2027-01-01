#!/bin/bash
# SPDX-License-Identifier: MIT
# Copyright (c) 2026-2027 Matúš Kačmár
# Hodiny hornej lišty: dátum mätový, čas biely, dvojbodka bliká
# pol sekundy viditeľná a pol sekundy neviditeľná, jeden blik za sekundu.
# Locale dňa berieme z konfigurácie Waybaru, prepínač jazyka ju tam píše.
# Jedna kópia: nová inštancia ukončí predchádzajúcu, inak po reštartoch
# lišty bežia hodiny viackrát naraz.
for pid in $(pgrep -f 'tucniak-clock.sh' 2>/dev/null); do
  [ "$pid" != "$$" ] && kill "$pid" 2>/dev/null
 done
while true; do
  loc=$(sed -n 's/.*"locale":[[:space:]]*"\([^"]*\)".*/\1/p' "$HOME/.config/waybar/config" 2>/dev/null | head -1)
  [ -n "$loc" ] || loc=${LANG:-sk_SK.UTF-8}
  ms=$(( $(date +%s%N) / 1000000 ))
  phase=$(( (ms / 500) % 2 ))
  datum=$(LC_TIME="$loc" date '+%d.%m.')
  hodina=$(date '+%H')
  minuta=$(date '+%M')
  tooltip=$(LC_TIME="$loc" date '+%d. %B %Y')
  if [ "$phase" -eq 0 ]; then
    dvojbodka=":"
  else
    dvojbodka="<span alpha='1'>:</span>"
  fi
  if [ "$(cat "$HOME/.config/tucniak/theme" 2>/dev/null)" = light ]; then datum_farba='#0b6e4f'; cas_farba='#071a2b'; else datum_farba='#7fe0b0'; cas_farba='#eef5f7'; fi
  printf '{"text":"<span color='\''%s'\''>%s</span> <span color='\''%s'\''>%s%s%s</span>","tooltip":"%s"}\n' \
    "$datum_farba" "$datum" "$cas_farba" "$hodina" "$dvojbodka" "$minuta" "$tooltip"
  rem=$(( 500 - ms % 500 ))
  sleep "$(printf '0.%03d' "$rem")"
done
