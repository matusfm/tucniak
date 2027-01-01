#!/bin/sh
# SPDX-License-Identifier: MIT
# Copyright (c) 2026-2027 Matúš Kačmár
L=$(cat "$HOME/.config/tucniak/lang" 2>/dev/null || echo sk)
[ "$L" = en ] && P="Clipboard: " || P="Schránka: "
cliphist list | fuzzel --dmenu --prompt "$P" --width 60 --lines 16 | cliphist decode | wl-copy
