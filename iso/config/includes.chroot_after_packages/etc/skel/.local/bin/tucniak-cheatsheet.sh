#!/bin/sh
# Cheat sheet skratiek, vyhľadávateľný. Jazyk podľa ~/.config/tucniak/lang.
L=$(cat "$HOME/.config/tucniak/lang" 2>/dev/null || echo sk)
if [ "$L" = en ]; then
cat <<'EOF' | fuzzel --dmenu --prompt "Shortcuts" --width 60 --lines 16 --insensitive >/dev/null
Super+Enter  terminal (foot)
Super+Space  application launcher
Super  tucniaK. menu
Super+K  this cheat sheet
Super+B  Brave Origin
Super+E  files (Thunar)
Super+C  VSCodium
Super+Q  close window
Super+F  fullscreen
Super+V  floating window
Super+Shift+V  clipboard history
Super+Ctrl+E  výber emoji
Super+Shift+N  nočné svetlo
Super+L  lock screen
Super+1..5  workspaces
Super+Shift+1..5  move window to workspace
Super+arrows  move focus
Print  screenshot whole screen
Super+Shift+S  screenshot area
Super+Shift+E  log out
Super+left mouse  move window
Super+right mouse  resize window
EOF
else
cat <<'EOF' | fuzzel --dmenu --prompt "Skratky" --width 60 --lines 16 --insensitive >/dev/null
Super+Enter  terminál (foot)
Super+Space  spúšťač aplikácií
Super  menu tucniaK.
Super+K  tento ťahák
Super+B  Brave Origin
Super+E  súbory (Thunar)
Super+C  VSCodium
Super+Q  zavrieť okno
Super+F  celá obrazovka
Super+V  plávajúce okno
Super+Shift+V  história schránky
Super+Ctrl+E  výber emoji
Super+Shift+N  nočné svetlo
Super+L  zamknúť obrazovku
Super+1..5  pracovné plochy
Super+Shift+1..5  presunúť okno na plochu
Super+šípky  presun fokusu
Print  snímka celej obrazovky
Super+Shift+S  snímka výberu
Super+Shift+E  odhlásiť
Super+myš ľavá  presun okna
Super+myš pravá  zmena veľkosti okna
EOF
fi
