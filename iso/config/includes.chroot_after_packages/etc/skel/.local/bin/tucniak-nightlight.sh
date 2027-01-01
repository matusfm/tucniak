#!/bin/sh
# SPDX-License-Identifier: MIT
# Copyright (c) 2026-2027 Matúš Kačmár
# Nočné svetlo: teplý filter cez Hyprland screen shader.
# Bez ďalšieho balíka, stav sa číta priamo z Hyprlandu,
# takže sedí aj po reštarte plochy. Volá ho menu Prepínače
# aj indikátor v hornej lište.

SHADER="$HOME/.config/hypr/nightlight.glsl"

is_on() {
  hyprctl getoption decoration:screen_shader 2>/dev/null | grep -q 'nightlight.glsl'
}

case "${1:-toggle}" in
  status)
    if is_on; then echo on; else echo off; fi
    ;;
  toggle)
    if is_on; then
      hyprctl keyword decoration:screen_shader "" >/dev/null 2>&1
      notify-send "Nočné svetlo vypnuté" 2>/dev/null || true
    else
      hyprctl keyword decoration:screen_shader "$SHADER" >/dev/null 2>&1
      notify-send "Nočné svetlo zapnuté" 2>/dev/null || true
    fi
    ;;
esac
