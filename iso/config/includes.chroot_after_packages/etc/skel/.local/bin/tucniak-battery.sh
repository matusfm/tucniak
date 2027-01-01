#!/bin/sh
# SPDX-License-Identifier: MIT
# Copyright (c) 2026-2027 Matúš Kačmár
# Upozornenie na slabu bateriu pri 20 a 10 percentach.
# Bez argumentu bezi ako daemon (exec-once v hyprland.conf),
# --once skontroluje raz a skonci (test).
PSDIR=${TUCNIAK_POWER_SUPPLY_DIR:-/sys/class/power_supply}
# notify-send potrebuje session bus aj ked daemon startuje mimo grafickej session
XDG_RUNTIME_DIR=${XDG_RUNTIME_DIR:-/run/user/$(id -u)}
export XDG_RUNTIME_DIR
if [ -z "$DBUS_SESSION_BUS_ADDRESS" ] && [ -S "$XDG_RUNTIME_DIR/bus" ]; then
  DBUS_SESSION_BUS_ADDRESS="unix:path=$XDG_RUNTIME_DIR/bus"
  export DBUS_SESSION_BUS_ADDRESS
fi
STATE="$HOME/.local/state/tucniak"
mkdir -p "$STATE"
L=$(cat "$HOME/.config/tucniak/lang" 2>/dev/null || echo sk)

check() {
  for bat in "$PSDIR"/BAT*; do
    [ -d "$bat" ] || continue
    cap=$(cat "$bat/capacity" 2>/dev/null) || continue
    status=$(cat "$bat/status" 2>/dev/null || echo Unknown)
    name=$(basename "$bat")
    flag20="$STATE/battery-$name-20"
    flag10="$STATE/battery-$name-10"
    if [ "$status" != "Discharging" ] || [ "$cap" -gt 20 ]; then
      rm -f "$flag20" "$flag10"
      continue
    fi
    if [ "$cap" -le 10 ] && [ ! -f "$flag10" ]; then
      : > "$flag10"; : > "$flag20"
      if [ "$L" = en ]; then
        notify-send -u critical "tucniaK." "Battery $name at $cap percent, plug in now" 2>/dev/null || true
      else
        notify-send -u critical "tucniaK." "Batéria $name má $cap percent, zapoj nabíjačku" 2>/dev/null || true
      fi
    elif [ "$cap" -le 20 ] && [ ! -f "$flag20" ]; then
      : > "$flag20"
      if [ "$L" = en ]; then
        notify-send -u normal "tucniaK." "Battery $name at $cap percent" 2>/dev/null || true
      else
        notify-send -u normal "tucniaK." "Batéria $name má $cap percent" 2>/dev/null || true
      fi
    fi
  done
}

if [ "$1" = "--once" ]; then check; exit 0; fi
# jedna instancia
exec 9>"$STATE/battery.lock"
flock -n 9 || exit 0
while true; do check; sleep 60 9>&-; done
