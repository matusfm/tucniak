#!/bin/sh
# tucniaK. jazyk: slovenčina (sk) alebo English (en)
# Použitie: tucniak-lang.sh [get|set sk|set en|select]
# Nastavenie: ~/.config/tucniak/lang, locale cez environment.d a hyprland env,
# klávesnica kb_layout v hyprland.conf (sk / us) aj naživo cez hyprctl.
LANGFILE="$HOME/.config/tucniak/lang"
mkdir -p "$HOME/.config/tucniak"

get_lang() {
  l=$(cat "$LANGFILE" 2>/dev/null)
  case "$l" in en) echo en ;; *) echo sk ;; esac
}

set_lang() {
  case "$1" in
    en) loc="en_US.UTF-8"; kb="us"; lng="en_US:en" ;;
    *)  loc="sk_SK.UTF-8"; kb="sk"; lng="sk_SK:sk"; set -- sk ;;
  esac
  echo "$1" > "$LANGFILE"
  # locale pre systemd user session a aplikácie po opätovnom prihlásení
  mkdir -p "$HOME/.config/environment.d"
  printf 'LANG=%s\nLANGUAGE=%s\n' "$loc" "$lng" > "$HOME/.config/environment.d/10-tucniak-lang.conf"
  # locale a klávesnica v Hyprlande
  conf="$HOME/.config/hypr/hyprland.conf"
  if [ -f "$conf" ]; then
    if grep -q '^env = LANG,' "$conf"; then
      sed -i "s|^env = LANG,.*|env = LANG,$loc|" "$conf"
    else
      sed -i "1i env = LANG,$loc" "$conf"
    fi
    sed -i "s|kb_layout = .*|kb_layout = $kb|" "$conf"
  fi
  hyprctl keyword input:kb_layout "$kb" >/dev/null 2>&1 || true
  # swaync popisky a fastfetch kľúče podľa jazyka
  mkdir -p "$HOME/.config/swaync"
  if [ "$1" = en ]; then
    printf '%s\n' '{"positionX":"right","positionY":"top","widgets":["title","dnd","notifications"],"widget-config":{"title":{"text":"Notifications","clear-all-button":true,"button-text":"Clear All"},"dnd":{"text":"Do Not Disturb"}}}' > "$HOME/.config/swaync/config.json"
  else
    printf '%s\n' '{"positionX":"right","positionY":"top","widgets":["title","dnd","notifications"],"widget-config":{"title":{"text":"Notifikácie","clear-all-button":true,"button-text":"Vymazať všetko"},"dnd":{"text":"Nerušiť"}}}' > "$HOME/.config/swaync/config.json"
  fi
  swaync-client --reload-config >/dev/null 2>&1 || true
  # systémové locale, ak ide bez hesla (v prototype), inak stačí user nastavenie
  if command -v localectl >/dev/null 2>&1; then
    sudo -n localectl set-locale "LANG=$loc" >/dev/null 2>&1 || true
  fi
  if [ "$1" = en ]; then
    notify-send "tucniaK." "Language set to English. Log out and back in for the full locale." 2>/dev/null || true
  else
    notify-send "tucniaK." "Jazyk nastavený na slovenčinu. Pre celé locale sa odhlás a prihlás znova." 2>/dev/null || true
  fi
}

case "${1:-get}" in
  get) get_lang ;;
  set) set_lang "$2" ;;
  select)
    if command -v zenity >/dev/null 2>&1; then
      choice=$(printf 'Slovenčina\nEnglish\n' | zenity --width=560 --height=380 --list --title="tucniaK. jazyk / language" --column="Jazyk / Language" 2>/dev/null)
    elif command -v fuzzel >/dev/null 2>&1; then
      choice=$(printf 'Slovenčina\nEnglish\n' | fuzzel --dmenu --prompt "Jazyk / Language: " --width 40 --lines 2)
    else
      choice=""
    fi
    case "$choice" in
      English) set_lang en ;;
      Slovenčina) set_lang sk ;;
    esac
    ;;
  *) echo "Použitie: $0 [get|set sk|set en|select]" >&2; exit 1 ;;
esac
