#!/bin/sh
# SPDX-License-Identifier: MIT
# Copyright (c) 2026-2027 Matúš Kačmár
choice=$(printf "Vypnúť\nReštartovať\nOdhlásiť\nZrušiť" | fuzzel --dmenu --prompt "Napájanie: ")
case "$choice" in
  Vypnúť) systemctl poweroff ;;
  Reštartovať) systemctl reboot ;;
  Odhlásiť) hyprctl dispatch exit ;;
esac
