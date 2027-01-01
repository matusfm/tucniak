#!/bin/sh
# SPDX-License-Identifier: MIT
# Copyright (c) 2026-2027 Matúš Kačmár
# Caffeine v hornej lište pred dátumom.
# Zapnuté znamená zámerné caffeine: obrazovka sa pri nečinnosti
# nezamkne ani nezhasne, lebo hypridle nebeží. Vypnuté znamená,
# že hypridle beží ako zvyčajne.
# Stav určuje výhradne stavový súbor, nie to, či hypridle beží.
# Spadnutý hypridle bez stavového súboru preto nevyzerá ako
# zámerné caffeine: indikátor ukáže vypnuté a heal hypridle
# reštartne. Prepínač zámku pri nečinnosti v menu volá on/off
# tohto skriptu, takže menu, lišta aj stavový súbor sedia.

STATE_DIR="${XDG_STATE_HOME:-$HOME/.local/state}/tucniak"
STATE_FILE="$STATE_DIR/caffeine"
RESTART_STAMP="$STATE_DIR/hypridle-restart"

is_on() {
  [ -f "$STATE_FILE" ]
}

is_live() {
  grep -q "boot=live" /proc/cmdline 2>/dev/null
}

hypridle_running() {
  pgrep -x hypridle >/dev/null 2>&1
}

# hypridle sa v live systéme nespúšťa, tam sa obrazovka nezamyká.
start_hypridle() {
  is_live && return 0
  hypridle_running && return 0
  nohup hypridle >/dev/null 2>&1 &
}

# Ikonka v lište: plná šálka v normálnej farbe, prázdna stlmená.
# Bez textu zapnuté/vypnuté, stav ukazuje len šálka.
sync_icon() {
  if is_on; then target="$HOME/.config/waybar/caffeine-on.png"
  else target="$HOME/.config/waybar/caffeine-off.png"; fi
  link="$HOME/.config/waybar/caffeine.png"
  [ "$(readlink "$link" 2>/dev/null)" = "$target" ] && return 0
  mkdir -p "$HOME/.config/waybar" 2>/dev/null || return 0
  ln -sfn "$target" "$link"
  # Indikátor v lište si stav číta sám cez tucniak-indicators.sh,
  # lištu netreba reštartovať.
}

caffeine_on() {
  # Stavový súbor najprv, aby heal medzitým hypridle nereštartol.
  mkdir -p "$STATE_DIR" && : > "$STATE_FILE"
  rm -f "$RESTART_STAMP"
  pkill -x hypridle 2>/dev/null || true
  sync_icon
}

caffeine_off() {
  rm -f "$STATE_FILE" "$RESTART_STAMP"
  start_hypridle
  sync_icon
}

# Bez stavového súboru má hypridle bežať. Keď spadol, reštartni ho,
# ale najviac raz za minútu, aby pokazená konfigurácia nerobila
# slučku reštartov pri dvojsekundovom pollingu lišty.
heal() {
  is_on && return 0
  is_live && return 0
  hypridle_running && return 0
  now=$(date +%s 2>/dev/null) || return 0
  last=$(cat "$RESTART_STAMP" 2>/dev/null)
  case "$last" in ''|*[!0-9]*) last=0 ;; esac
  [ $((now - last)) -lt 60 ] && return 0
  mkdir -p "$STATE_DIR" && printf '%s\n' "$now" > "$RESTART_STAMP"
  start_hypridle
}

case "${1:-status}" in
  on)
    caffeine_on
    ;;
  off)
    caffeine_off
    ;;
  toggle)
    if is_on; then
      caffeine_off
      notify-send "Caffeine vypnuté" "Obrazovka sa pri nečinnosti zamkne." 2>/dev/null || true
    else
      caffeine_on
      notify-send "Caffeine zapnuté" "Obrazovka sa pri nečinnosti nezamkne ani nezhasne." 2>/dev/null || true
    fi
    ;;
  heal)
    heal
    ;;
  *)
    heal
    sync_icon
    if is_on; then
      printf '{"text":"","class":"on","tooltip":"Caffeine zapnuté: obrazovka sa pri nečinnosti nezamkne ani nezhasne. Klik na šálku vypne."}\n'
    else
      printf '{"text":"","class":"off","tooltip":"Caffeine vypnuté: obrazovka sa pri nečinnosti zamkne. Klik na šálku zapne."}\n'
    fi
    ;;
esac
