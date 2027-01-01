#!/bin/sh
# SPDX-License-Identifier: MIT
# Copyright (c) 2026-2027 Matúš Kačmár
# Extra moduly hornej listy: aktualizacie, prave hra, klavesnica.
case "$1" in
  updates)
    n=$(apt list --upgradable 2>/dev/null | grep -c upgradable)
    if [ "$n" -gt 0 ]; then
      printf '{"text":"⤴ %s","class":"updates","tooltip":"%s aktualizácií čaká. Klik otvorí apK.y."}\n' "$n" "$n"
    else
      printf '{"text":"","class":"none","tooltip":"Systém je aktuálny"}\n'
    fi
    ;;
  media)
    status=$(playerctl status 2>/dev/null)
    if [ -n "$status" ]; then
      title=$(playerctl metadata --format '{{artist}} - {{title}}' 2>/dev/null | cut -c1-40)
      if [ "$status" = "Playing" ]; then icon="▶"; else icon="❚❚"; fi
      printf '{"text":"%s %s","class":"media","tooltip":"Klik pauza alebo pokračovať"}\n' "$icon" "$title"
    else
      printf '{"text":"","class":"none","tooltip":"Nič nehrá"}\n'
    fi
    ;;
  keyboard)
    # Len ak je viac ako jedno rozlozenie
    layouts=$(hyprctl devices -j 2>/dev/null | python3 -c "import json,sys; d=json.load(sys.stdin); ks=[k for k in d.get('keyboards',[]) if k.get('main')]; print(ks[0].get('layout','') if ks else '')" 2>/dev/null)
    count=$(printf '%s' "$layouts" | tr ',' '\n' | grep -c .)
    if [ "$count" -gt 1 ]; then
      active=$(hyprctl devices -j 2>/dev/null | python3 -c "import json,sys; d=json.load(sys.stdin); ks=[k for k in d.get('keyboards',[]) if k.get('main')]; print(ks[0].get('active_keymap','')[:2].upper() if ks else '')" 2>/dev/null)
      printf '{"text":"%s","class":"keyboard","tooltip":"Rozloženie klávesnice. Klik prepne."}\n' "$active"
    else
      printf '{"text":"","class":"none","tooltip":"Jedno rozloženie klávesnice"}\n'
    fi
    ;;
esac
