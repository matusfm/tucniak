#!/bin/sh
# SPDX-License-Identifier: MIT
# Copyright (c) 2026-2027 Matúš Kačmár
# Diktovanie Voxtype offline. Model sa stahuje az na poziadanie
# podla jazyka, nie je v ISO. Cloud je vypnuty v konfiguracii.
if ! command -v voxtype >/dev/null 2>&1; then
  notify-send "tucniaK." "Voxtype nie je nainštalované" 2>/dev/null || true
  exit 0
fi
if [ ! -d "$HOME/.local/share/voxtype/models" ] && [ ! -d "$HOME/.cache/voxtype" ]; then
  if zenity --question --title="tucniaK." --text="Diktovanie potrebuje jazykový model. Stiahnuť ho teraz? Bez modelu diktovanie nefunguje, cloud sa nepoužíva." 2>/dev/null; then
    foot -e sh -c 'voxtype setup --download --model small; echo Hotovo, zatvor okno; read x' &
    exit 0
  else
    exit 0
  fi
fi
systemctl --user start voxtype 2>/dev/null || true
voxtype record toggle 2>/dev/null || voxtype toggle 2>/dev/null || true
