#!/bin/sh
# tucniaK. prvý boot sprievodca: jazyk, wifi, klávesnica, časové pásmo
# Účet a heslo rieši Calamares pri inštalácii, tu len doladenie po prvom prihlásení.
grep -q "boot=live" /proc/cmdline 2>/dev/null && [ "$1" != "--force" ] && exit 0
FLAG="$HOME/.config/tucniak/firstboot-done"
[ -f "$FLAG" ] && [ "$1" != "--force" ] && exit 0
mkdir -p "$HOME/.config/tucniak"
LANGSEL=$(cat "$HOME/.config/tucniak/lang" 2>/dev/null || echo sk)

if command -v zenity >/dev/null 2>&1; then
  # jazyk ako prvá voľba, zvyšok sprievodcu už v ňom
  choice=$(printf 'Slovenčina\nEnglish\n' | zenity --width=560 --height=380 --list --title="tucniaK." --column="Jazyk / Language" 2>/dev/null)
  case "$choice" in
    English) LANGSEL=en ;;
    Slovenčina) LANGSEL=sk ;;
  esac
  "$HOME/.local/bin/tucniak-lang.sh" set "$LANGSEL" >/dev/null 2>&1 || echo "$LANGSEL" > "$HOME/.config/tucniak/lang"
  if [ "$LANGSEL" = en ]; then
    zenity --width=560 --height=300 --info --title="tucniaK." --text="Welcome to tucniaK.!\n\nWe will go through wifi, keyboard and time zone.\nSuper+M opens the menu, Super+K shortcuts." 2>/dev/null
    T_NET="Network"; T_KB="Keyboard"; T_LAYOUT="Layout"; T_TZ="Time zone"; T_ZONE="Zone"
    T_DONE="Done. The menu is Super+M, shortcuts Super+K.\nHave a nice day with the penguin."
  else
    zenity --width=560 --height=300 --info --title="tucniaK." --text="Vitaj v tucniaK.!\n\nPrejdeme wifi, klávesnicu a časové pásmo.\nSuper+M otvorí menu, Super+K skratky." 2>/dev/null
    T_NET="Sieť"; T_KB="Klávesnica"; T_LAYOUT="Rozloženie"; T_TZ="Časové pásmo"; T_ZONE="Pásmo"
    T_DONE="Hotovo. Menu je Super+M, skratky Super+K.\nPekný deň s tučniakom."
  fi
  # wifi
  if command -v nmcli >/dev/null 2>&1; then
    ssid=$(nmcli -t -f SSID dev wifi list 2>/dev/null | sort -u | zenity --width=560 --height=380 --list --title="Wifi" --column="$T_NET" 2>/dev/null)
    if [ -n "$ssid" ]; then
      pass=$(zenity --width=560 --password --title="Wifi $ssid" 2>/dev/null)
      nmcli dev wifi connect "$ssid" password "$pass" >/dev/null 2>&1 || true
    fi
  fi
  if [ "$LANGSEL" = en ]; then KBDEF="us"; else KBDEF="sk"; fi
  kb=$(printf '%s\nsk\ncz\nus\nde\n' "$KBDEF" | awk '!seen[$0]++' | zenity --width=560 --height=380 --list --title="$T_KB" --column="$T_LAYOUT" 2>/dev/null)
  [ -n "$kb" ] && hyprctl keyword input:kb_layout "$kb" >/dev/null 2>&1 && \
    sed -i "s|kb_layout = .*|kb_layout = $kb|" "$HOME/.config/hypr/hyprland.conf" 2>/dev/null
  tz=$(printf 'Europe/Bratislava\nEurope/Prague\nEurope/Vienna\nEurope/Budapest\nUTC\n' | zenity --width=560 --height=380 --list --title="$T_TZ" --column="$T_ZONE" 2>/dev/null)
  [ -n "$tz" ] && timedatectl set-timezone "$tz" 2>/dev/null || true
  zenity --width=560 --height=300 --info --title="tucniaK." --text="$T_DONE" 2>/dev/null
else
  notify-send "tucniaK." "Vitaj! Menu Super+M, skratky Super+K / Welcome! Menu Super+M, shortcuts Super+K" 2>/dev/null || true
fi
: > "$FLAG"
