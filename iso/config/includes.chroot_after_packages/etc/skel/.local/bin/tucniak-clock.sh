#!/bin/bash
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
  datum=$(LC_TIME="$loc" date '+%a %d.%m.')
  hodina=$(date '+%H')
  minuta=$(date '+%M')
  tooltip=$(LC_TIME="$loc" date '+%A %d. %B %Y')
  if [ "$phase" -eq 0 ]; then
    dvojbodka=":"
  else
    dvojbodka="<span alpha='1'>:</span>"
  fi
  printf '{"text":"<span color='\''#7fe0b0'\''>%s</span> <span color='\''#eef5f7'\''>%s%s%s</span>","tooltip":"%s"}\n' \
    "$datum" "$hodina" "$dvojbodka" "$minuta" "$tooltip"
  rem=$(( 500 - ms % 500 ))
  sleep "$(printf '0.%03d' "$rem")"
done
