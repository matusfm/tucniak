#!/bin/sh
# SPDX-License-Identifier: MIT
# Copyright (c) 2026-2027 Matúš Kačmár
# Citanie nahlas Piper: oznaceny text, hlas podla jazyka.
# Hlas sa stahuje az na poziadanie, nie je v ISO.
TEXT=$(wl-paste --primary 2>/dev/null || wl-paste 2>/dev/null)
[ -n "$TEXT" ] || { notify-send "tucniaK." "Najprv označ text na čítanie" 2>/dev/null || true; exit 0; }
VOICE_DIR="$HOME/.local/share/piper/voices"
mkdir -p "$VOICE_DIR"
VOICE=$(ls "$VOICE_DIR"/*.onnx 2>/dev/null | head -1)
if [ -z "$VOICE" ]; then
  notify-send "tucniaK." "Hlas pre čítanie sa stiahne pri prvom použití v nastaveniach prístupnosti" 2>/dev/null || true
  exit 0
fi
printf '%s' "$TEXT" | piper --model "$VOICE" --output-raw 2>/dev/null | pw-play --rate 22050 --channels 1 --format s16 - 2>/dev/null &
