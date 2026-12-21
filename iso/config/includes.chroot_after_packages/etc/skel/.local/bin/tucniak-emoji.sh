#!/bin/sh
E=$(printf "%s
" "😀 úsmev" "😂 smiech" "❤️ srdce" "👍 palec hore" "🙏 prosím" "🔥 oheň" "🐧 tučniak" "✅ hotovo" "❌ nie" "🎉 oslava" "☕ káva" "🍺 pivo" | fuzzel --dmenu --prompt "Emoji: " --width 40 --lines 12 | cut -d" " -f1)
[ -n "$E" ] && printf "%s" "$E" | wl-copy
