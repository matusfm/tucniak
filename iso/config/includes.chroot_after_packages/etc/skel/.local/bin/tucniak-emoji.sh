#!/bin/sh
# SPDX-License-Identifier: MIT
# Copyright (c) 2026-2027 Matúš Kačmár
L=$(cat "$HOME/.config/tucniak/lang" 2>/dev/null || echo sk)
[ "$L" = en ] && P="Emoji: " || P="Emoji: "
E=$(printf "%s\n" "😀 úsmev" "😂 smiech" "❤️ srdce" "👍 palec hore" "🙏 prosím" "🔥 oheň" "🐧 tučniak" "✅ hotovo" "❌ nie" "🎉 oslava" "☕ káva" "🍺 pivo" | fuzzel --dmenu --prompt "$P" --width 40 --lines 12 | cut -d" " -f1)
[ -n "$E" ] && printf "%s" "$E" | wl-copy
