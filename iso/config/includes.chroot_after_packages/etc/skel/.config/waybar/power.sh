#!/bin/sh
choice=$(printf "Vypnúť\nReštartovať\nOdhlásiť\nZrušiť" | fuzzel --dmenu --prompt "Napájanie: ")
case "$choice" in
  Vypnúť) systemctl poweroff ;;
  Reštartovať) systemctl reboot ;;
  Odhlásiť) hyprctl dispatch exit ;;
esac
