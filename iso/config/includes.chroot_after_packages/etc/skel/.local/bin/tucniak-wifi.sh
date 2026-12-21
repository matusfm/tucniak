#!/bin/sh
# Graficky vyber wifi cez zenity + nmcli (namiesto nmtui)
nmcli radio wifi on 2>/dev/null
list=$(nmcli -t -f SSID,SIGNAL,SECURITY device wifi list --rescan yes 2>/dev/null | awk -F: '$1!="" && !seen[$1]++ {print $1"\n"$2"%\n"$3}')
[ -z "$list" ] && { zenity --error --text="Nenasli sa ziadne wifi siete."; exit 1; }
ssid=$(printf '%s\n' "$list" | zenity --list --title="Wifi" --text="Vyber siet" --column="Siet" --column="Signal" --column="Zabezpecenie" --width=420 --height=360)
[ -z "$ssid" ] && exit 0
if nmcli -t -f NAME connection show | grep -Fxq "$ssid"; then
  nmcli connection up "$ssid" && zenity --info --text="Pripojene: $ssid" || zenity --error --text="Nepodarilo sa pripojit: $ssid"
  exit 0
fi
pass=$(zenity --password --title="Wifi $ssid")
[ -z "$pass" ] && exit 0
if nmcli device wifi connect "$ssid" password "$pass"; then
  zenity --info --text="Pripojene: $ssid"
else
  zenity --error --text="Nepodarilo sa pripojit: $ssid. Skontroluj heslo."
fi
