#!/bin/sh
# SPDX-License-Identifier: MIT
# Copyright (c) 2026-2027 Matúš Kačmár
# Grafický výber wifi cez zenity + nmcli (namiesto nmtui)
L=$(cat "$HOME/.config/tucniak/lang" 2>/dev/null || echo sk)
if [ "$L" = en ]; then
  T_NONE="No wifi networks found."; T_PICK="Pick a network"; T_NET="Network"; T_SIG="Signal"; T_SEC="Security"
  T_OK="Connected:"; T_FAIL="Could not connect:"; T_PASS="Check the password."
else
  T_NONE="Nenašli sa žiadne wifi siete."; T_PICK="Vyber sieť"; T_NET="Sieť"; T_SIG="Signál"; T_SEC="Zabezpečenie"
  T_OK="Pripojené:"; T_FAIL="Nepodarilo sa pripojiť:"; T_PASS="Skontroluj heslo."
fi
nmcli radio wifi on 2>/dev/null
list=$(nmcli -t -f SSID,SIGNAL,SECURITY device wifi list --rescan yes 2>/dev/null | awk -F: '$1!="" && !seen[$1]++ {print $1"\n"$2"%\n"$3}')
[ -z "$list" ] && { zenity --error --text="$T_NONE"; exit 1; }
ssid=$(printf '%s\n' "$list" | zenity --list --title="Wifi" --text="$T_PICK" --column="$T_NET" --column="$T_SIG" --column="$T_SEC" --width=420 --height=360)
[ -z "$ssid" ] && exit 0
if nmcli -t -f NAME connection show | grep -Fxq "$ssid"; then
  nmcli connection up "$ssid" && zenity --info --text="$T_OK $ssid" || zenity --error --text="$T_FAIL $ssid"
  exit 0
fi
pass=$(zenity --password --title="Wifi $ssid")
[ -z "$pass" ] && exit 0
if nmcli device wifi connect "$ssid" password "$pass"; then
  zenity --info --text="$T_OK $ssid"
else
  zenity --error --text="$T_FAIL $ssid. $T_PASS"
fi
