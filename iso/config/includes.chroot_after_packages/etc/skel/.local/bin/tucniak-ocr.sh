#!/bin/sh
# SPDX-License-Identifier: MIT
# Copyright (c) 2026-2027 Matúš Kačmár
# Shift+Print: vyber oblasti, OCR a QR do schranky.
# NormCap ak je, inak tesseract a zbar priamo, ziadna duplicita v UI.
TMP=$(mktemp /tmp/tucniak-ocr-XXXXXX.png)
trap 'rm -f "$TMP"' EXIT
grim -g "$(slurp)" "$TMP" || exit 0
[ -s "$TMP" ] || exit 0
QR=$(zbarimg -q --raw "$TMP" 2>/dev/null | head -1)
if [ -n "$QR" ]; then
  printf '%s' "$QR" | wl-copy
  notify-send "tucniaK." "QR kód skopírovaný do schránky" 2>/dev/null || true
  exit 0
fi
LANG_OCR=$(cat "$HOME/.config/tucniak/lang" 2>/dev/null || echo sk)
case "$LANG_OCR" in
  sk) T=slk ;; cs) T=ces ;; de) T=deu ;; en) T=eng ;; *) T=eng ;;
esac
TEXT=$(tesseract "$TMP" stdout -l "$T+eng" 2>/dev/null)
if [ -n "$TEXT" ]; then
  printf '%s' "$TEXT" | wl-copy
  notify-send "tucniaK." "Text skopírovaný do schránky" 2>/dev/null || true
else
  notify-send "tucniaK." "V oblasti sa nenašiel text ani QR kód" 2>/dev/null || true
fi
