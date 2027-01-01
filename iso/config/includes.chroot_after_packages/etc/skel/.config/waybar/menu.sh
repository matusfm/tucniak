#!/bin/sh
# SPDX-License-Identifier: MIT
# Copyright (c) 2026-2027 Matúš Kačmár
# tucniaK. Štart menu
WALLDIR="$HOME/Pictures/wallpapers"
menu() { fuzzel --dmenu --prompt "$1: " --width 50 --lines 10; }
set_wall() {
  mkdir -p "$HOME/.config/tucniak"
  echo "$1" > "$HOME/.config/tucniak/current-wallpaper"
  awww img "$1" --transition-type fade --transition-duration 1 >/dev/null 2>&1 || { awww-daemon >/dev/null 2>&1 & sleep 1; awww img "$1" >/dev/null 2>&1; }
}
while true; do
  choice=$(printf "Aplikácie\nVzhľad\nNastavenia\nInštalovať\nAktualizovať\nO tucniaK.\nSystém" | menu "tucniaK.")
  case "$choice" in
    Aplikácie) fuzzel; break ;;
    Vzhľad)
      sub=$(printf "Pozadia\nTéma\nSpäť" | menu "Vzhľad")
      case "$sub" in
        Pozadia)
          wp=$(printf "Mätové bodky\nVlny\nHorizont\nKruhy\nŠachovnica\nHory\nKonfety\nDážď\nNápis\nSchody\nMätové vlny\nTučniak na ľade\nPolárna žiara\nHory a slnko\nStopy v snehu\nSignál\nMaják\nLes v hmle\nĽadovec a mesiac\nOblúky\nLomy\nJazero\nCesta\nSpäť" | menu "Pozadia")
          case "$wp" in
            "Mätové bodky") set_wall "$WALLDIR/wallpaper-2-bodky.png" ;;
            Vlny) set_wall "$WALLDIR/wallpaper-5-vlny.png" ;;
            Horizont) set_wall "$WALLDIR/wallpaper-7-horizont.png" ;;
            Kruhy) set_wall "$WALLDIR/wallpaper-8-kruhy.png" ;;
            Šachovnica) set_wall "$WALLDIR/wallpaper-15-sachovnica.png" ;;
            Hory) set_wall "$WALLDIR/wallpaper-11-hory.png" ;;
            Konfety) set_wall "$WALLDIR/wallpaper-14-konfety.png" ;;
            Dážď) set_wall "$WALLDIR/wallpaper-18-dazd.png" ;;
            Nápis) set_wall "$WALLDIR/wallpaper-19-napis.png" ;;
            Schody) set_wall "$WALLDIR/wallpaper-22-schody.png" ;;
            "Mätové vlny") set_wall "$WALLDIR/wallpaper-23-matove-vlny.jpg" ;;
            "Tučniak na ľade") set_wall "$WALLDIR/wallpaper-24-tucniak-na-lade.jpg" ;;
            "Polárna žiara") set_wall "$WALLDIR/wallpaper-25-polarna-ziara.jpg" ;;
            "Hory a slnko") set_wall "$WALLDIR/wallpaper-26-hory-a-slnko.jpg" ;;
            "Stopy v snehu") set_wall "$WALLDIR/wallpaper-27-stopy-v-snehu.jpg" ;;
            Signál) set_wall "$WALLDIR/wallpaper-28-signal.jpg" ;;
            Maják) set_wall "$WALLDIR/wallpaper-29-majak.jpg" ;;
            "Les v hmle") set_wall "$WALLDIR/wallpaper-30-les-v-hmle.jpg" ;;
            "Ľadovec a mesiac") set_wall "$WALLDIR/wallpaper-31-ladovec-a-mesiac.jpg" ;;
            Oblúky) set_wall "$WALLDIR/wallpaper-32-obluky.jpg" ;;
            Lomy) set_wall "$WALLDIR/wallpaper-33-lomy.jpg" ;;
            Jazero) set_wall "$WALLDIR/wallpaper-34-jazero.jpg" ;;
            Cesta) set_wall "$WALLDIR/wallpaper-35-cesta.jpg" ;;
          esac ;;
        Téma)
          th=$(printf "tucniaK.\nTokyo Night\nCatppuccin\nGruvbox\nNord\nEverforest\nRosé Pine\nMatte Black\nHackerman\nFlexoki Light\nSpäť" | menu "Téma")
          case "$th" in
            "tucniaK.") "$HOME/.local/bin/tucniak-theme.sh" tucniak ;;
            "Tokyo Night") "$HOME/.local/bin/tucniak-theme.sh" tokyo-night ;;
            "Catppuccin") "$HOME/.local/bin/tucniak-theme.sh" catppuccin ;;
            "Gruvbox") "$HOME/.local/bin/tucniak-theme.sh" gruvbox ;;
            "Nord") "$HOME/.local/bin/tucniak-theme.sh" nord ;;
            "Everforest") "$HOME/.local/bin/tucniak-theme.sh" everforest ;;
            "Rosé Pine") "$HOME/.local/bin/tucniak-theme.sh" rose-pine ;;
            "Matte Black") "$HOME/.local/bin/tucniak-theme.sh" matte-black ;;
            "Hackerman") "$HOME/.local/bin/tucniak-theme.sh" hackerman ;;
            "Flexoki Light") "$HOME/.local/bin/tucniak-theme.sh" flexoki-light ;;
          esac ;;
      esac ;;
    Nastavenia)
      sub=$(printf "Sieť\nZvuk\nDisplej\nSpäť" | menu "Nastavenia")
      case "$sub" in
        Sieť) $HOME/.local/bin/tucniak-wifi.sh; break ;;
        Zvuk)
          pwvucontrol; if false; then pavucontrol; else foot sh -c 'wpctl status; echo; read -p "Enter zatvorí..." x'; fi
          break ;;
        Displej) foot sh -c 'hyprctl monitors; echo; read -p "Enter zatvorí..." x'; break ;;
      esac ;;
    Inštalovať) foot sh -c 'echo "Napíš: sudo apt install nazov-balika"; exec bash'; break ;;
    Aktualizovať) foot sh -c 'sudo apt update && sudo apt upgrade; echo; read -p "Hotovo, Enter zatvorí..." x'; break ;;
    "O tucniaK.")
      foot sh -c 'clear; echo "tucniaK."; echo "Debian + Hyprland pre ľudí zvyknutých na Debian."; echo; fastfetch; echo; read -p "Enter zatvorí..." x'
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
