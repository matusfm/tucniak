#!/bin/sh
# tucniaK. prvý boot sprievodca: wifi, jazyk, klávesnica, časové pásmo
# Účet a heslo rieši Calamares pri inštalácii, tu len doladenie po prvom prihlásení.
FLAG="$HOME/.config/tucniak/firstboot-done"
[ -f "$FLAG" ] && [ "$1" != "--force" ] && exit 0
mkdir -p "$HOME/.config/tucniak"

if command -v zenity >/dev/null 2>&1; then
  zenity --info --title="tucniaK." --text="Vitaj v tucniaK.!\n\nPrejdeme wifi, klávesnicu a časové pásmo.\nSuper+M otvorí menu, Super+K skratky." 2>/dev/null
  # wifi
  if command -v nmcli >/dev/null 2>&1; then
    ssid=$(nmcli -t -f SSID dev wifi list 2>/dev/null | sort -u | zenity --list --title="Wifi" --column="Sieť" 2>/dev/null)
    if [ -n "$ssid" ]; then
      pass=$(zenity --password --title="Wifi $ssid" 2>/dev/null)
      nmcli dev wifi connect "$ssid" password "$pass" >/dev/null 2>&1 || true
    fi
  fi
  kb=$(printf 'sk\ncz\nus\nde\n' | zenity --list --title="Klávesnica" --column="Rozloženie" 2>/dev/null)
  [ -n "$kb" ] && hyprctl keyword input:kb_layout "$kb" >/dev/null 2>&1 && \
    sed -i "s|kb_layout = .*|kb_layout = $kb|" "$HOME/.config/hypr/hyprland.conf" 2>/dev/null
  tz=$(printf 'Europe/Bratislava\nEurope/Prague\nEurope/Vienna\nEurope/Budapest\nUTC\n' | zenity --list --title="Časové pásmo" --column="Pásmo" 2>/dev/null)
  [ -n "$tz" ] && timedatectl set-timezone "$tz" 2>/dev/null || true
  zenity --info --title="tucniaK." --text="Hotovo. Menu je Super+M, skratky Super+K.\nPekný deň s tučniakom." 2>/dev/null
else
  notify-send "tucniaK." "Vitaj! Menu Super+M, skratky Super+K" 2>/dev/null || true
fi
: > "$FLAG"
