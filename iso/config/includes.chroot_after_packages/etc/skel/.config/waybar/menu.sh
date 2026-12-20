#!/bin/sh
# tucniaK. Štart menu v štýle Omarchy/Armbian
WALLDIR="$HOME/Pictures/wallpapers"
menu() { wofi --dmenu --prompt "$1" --width 420 --lines 10; }
set_wall() {
  pkill swaybg
  swaybg -i "$1" -m fill >/dev/null 2>&1 &
  sed -i "s|^exec-once = swaybg.*|exec-once = swaybg -i $1 -m fill|" "$HOME/.config/hypr/hyprland.conf"
}
while true; do
  choice=$(printf "Aplikácie\nVzhľad\nNastavenia\nInštalovať\nAktualizovať\nO tucniaK.\nSystém" | menu "tucniaK.")
  case "$choice" in
    Aplikácie) wofi --show drun; break ;;
    Vzhľad)
      sub=$(printf "Pozadia\nTéma\nSpäť" | menu "Vzhľad")
      case "$sub" in
        Pozadia)
          wp=$(printf "Mint bodky\nVlny\nHorizont\nKruhy\nŠachovnica\nHory\nKonfety\nDážď\nNápis\nSchody\nSpäť" | menu "Pozadia")
          case "$wp" in
            "Mint bodky") set_wall "$WALLDIR/wallpaper-2-bodky.png" ;;
            Vlny) set_wall "$WALLDIR/wallpaper-5-vlny.png" ;;
            Horizont) set_wall "$WALLDIR/wallpaper-7-horizont.png" ;;
            Kruhy) set_wall "$WALLDIR/wallpaper-8-kruhy.png" ;;
            Šachovnica) set_wall "$WALLDIR/wallpaper-15-sachovnica.png" ;;
            Hory) set_wall "$WALLDIR/wallpaper-11-hory.png" ;;
            Konfety) set_wall "$WALLDIR/wallpaper-14-konfety.png" ;;
            Dážď) set_wall "$WALLDIR/wallpaper-18-dazd.png" ;;
            Nápis) set_wall "$WALLDIR/wallpaper-19-napis.png" ;;
            Schody) set_wall "$WALLDIR/wallpaper-22-schody.png" ;;
          esac ;;
        Téma) notify-send "tucniaK. téma" "Navy a mint, zatiaľ jediná téma." ;;
      esac ;;
    Nastavenia)
      sub=$(printf "Sieť\nZvuk\nDisplej\nSpäť" | menu "Nastavenia")
      case "$sub" in
        Sieť) kitty -e nmtui; break ;;
        Zvuk)
          if command -v pavucontrol >/dev/null; then pavucontrol; else kitty -e sh -c 'wpctl status; echo; read -p "Enter zatvorí..." x'; fi
          break ;;
        Displej) kitty -e sh -c 'hyprctl monitors; echo; read -p "Enter zatvorí..." x'; break ;;
      esac ;;
    Inštalovať) kitty -e sh -c 'echo "Napíš: sudo apt install nazov-balika"; exec bash'; break ;;
    Aktualizovať) kitty -e sh -c 'sudo apt update && sudo apt upgrade; echo; read -p "Hotovo, Enter zatvorí..." x'; break ;;
    "O tucniaK.")
      kitty -e sh -c 'clear; echo "tucniaK."; echo "Debian + Hyprland pre ľudí zvyknutých na Debian."; echo; fastfetch; echo; read -p "Enter zatvorí..." x'
      break ;;
    Systém)
      sub=$(printf "Zamknúť\nOdhlásiť\nReštartovať\nVypnúť\nSpäť" | menu "Systém")
      case "$sub" in
        Zamknúť)
          if command -v hyprlock >/dev/null; then hyprlock; elif command -v swaylock >/dev/null; then swaylock; else notify-send "tucniaK." "Zámok obrazovky zatiaľ nie je nainštalovaný."; fi
          break ;;
        Odhlásiť) hyprctl dispatch exit; break ;;
        Reštartovať) systemctl reboot; break ;;
        Vypnúť) systemctl poweroff; break ;;
      esac ;;
    *) break ;;
  esac
done
