#!/bin/sh
# SPDX-License-Identifier: MIT
# Copyright (c) 2026-2027 Matúš Kačmár
# tucniaK. webové appky: desktop súbor, ktorý otvorí stránku ako appku
# v Brave Origin (rovnako ako predvolené YouTube/GitHub/Bluesky).
# Použitie: tucniak-webapp.sh add [Názov URL] | remove
APPDIR="$HOME/.local/share/applications"
mkdir -p "$APPDIR"

slug() {
  printf '%s' "$1" | tr '[:upper:]' '[:lower:]' | sed 's/[^a-z0-9]/-/g; s/--*/-/g; s/^-//; s/-$//'
}

add_app() {
  name="$1"; url="$2"
  if [ -z "$name" ] && command -v zenity >/dev/null 2>&1; then
    name=$(zenity --entry --title="tucniaK." --text="Názov webovej appky / Web app name" 2>/dev/null) || exit 0
  fi
  if [ -z "$url" ] && command -v zenity >/dev/null 2>&1; then
    url=$(zenity --entry --title="tucniaK." --text="URL (https://...)" 2>/dev/null) || exit 0
  fi
  [ -n "$name" ] && [ -n "$url" ] || exit 1
  case "$url" in http://*|https://*) ;; *) url="https://$url" ;; esac
  s=$(slug "$name")
  [ -n "$s" ] || s=webapp
  cat > "$APPDIR/tucniak-webapp-$s.desktop" <<EOF
[Desktop Entry]
Type=Application
Name=$name
Comment=Web appka tucniaK.
Exec=brave-origin --app=$url --class=tucniak-webapp-$s
Icon=brave-origin
Terminal=false
Categories=Network;
StartupWMClass=tucniak-webapp-$s
EOF
  notify-send "tucniaK." "$name" 2>/dev/null || true
}

remove_app() {
  list=$(for f in "$APPDIR"/tucniak-webapp-*.desktop; do
    [ -f "$f" ] || continue
    n=$(sed -n 's/^Name=//p' "$f" | head -1)
    printf '%s\t%s\n' "$n" "$f"
  done)
  [ -n "$list" ] || exit 0
  if command -v zenity >/dev/null 2>&1; then
    choice=$(printf '%s\n' "$list" | cut -f1 | zenity --list --title="tucniaK." --column="Web appka / Web app" 2>/dev/null) || exit 0
  elif command -v fuzzel >/dev/null 2>&1; then
    choice=$(printf '%s\n' "$list" | cut -f1 | fuzzel --dmenu --prompt "tucniaK.: ")
  else
    exit 0
  fi
  [ -n "$choice" ] || exit 0
  f=$(printf '%s\n' "$list" | awk -F'\t' -v n="$choice" '$1==n {print $2}')
  [ -n "$f" ] && rm -f "$f"
}

case "${1:-add}" in
  add) add_app "$2" "$3" ;;
  remove) remove_app ;;
  *) echo "Použitie: $0 add [Názov URL] | remove" >&2; exit 1 ;;
esac
