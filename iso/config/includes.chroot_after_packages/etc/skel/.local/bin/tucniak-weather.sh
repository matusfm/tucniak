#!/bin/sh
# SPDX-License-Identifier: MIT
# Copyright (c) 2026-2027 Matúš Kačmár
# Počasie bez účtu a bez kľúča: wttr.in, poloha podľa IP, cache 30 minút.
CACHE="$HOME/.cache/tucniak-weather"
mkdir -p "$HOME/.cache"
fresh() { [ -f "$CACHE" ] && [ $(( $(date +%s) - $(stat -c %Y "$CACHE" 2>/dev/null || echo 0) )) -lt 1800 ]; }
case "$1" in
  full)
    curl -s --max-time 10 "wttr.in/?m&lang=$(cat "$HOME/.config/tucniak/lang" 2>/dev/null || echo sk)" || echo "Počasie sa nepodarilo načítať, skontroluj sieť."
    ;;
  *)
    # waybar JSON, prázdne pri výpadku siete
    if ! fresh; then
      curl -s --max-time 8 "wttr.in/?format=%c+%t&m" -o "$CACHE.tmp" 2>/dev/null && [ -s "$CACHE.tmp" ] && mv "$CACHE.tmp" "$CACHE"
    fi
    txt=$(cat "$CACHE" 2>/dev/null | tr -d '"\\' | head -1)
    [ -n "$txt" ] && printf '{"text":"%s","tooltip":"wttr.in"}\n' "$txt" || printf '{"text":""}\n'
    ;;
esac
