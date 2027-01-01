#!/bin/sh
# SPDX-License-Identifier: MIT
# Copyright (c) 2026-2027 Matúš Kačmár
# Network activity: upload triangle above download triangle.
# Active direction is mint, idle direction is dim, lost connection is red.
iface=$(ip route show default 2>/dev/null | awk 'NR==1{print $5}')
connected=0
if [ -n "$iface" ] && ip route get 1.1.1.1 >/dev/null 2>&1; then
  operstate=$(cat "/sys/class/net/$iface/operstate" 2>/dev/null)
  [ "$operstate" = "up" ] && connected=1
fi
if [ "$connected" -ne 1 ]; then
  printf '{"text":"<span foreground=\\"#FF5A5A\\">▲</span>\\n<span foreground=\\"#FF5A5A\\">▼</span>","tooltip":"Bez pripojenia","class":"netactivity disconnected"}\n'
  exit 0
fi
state="${XDG_RUNTIME_DIR:-/tmp}/tucniak-netactivity.state"
read rx tx <<EOF
$(awk -v i="$iface:" '$1==i{print $2, $10}' /proc/net/dev)
EOF
now=$(date +%s)
prx=0; ptx=0; pnow=$now
[ -f "$state" ] && read prx ptx pnow < "$state"
printf '%s %s %s\n' "$rx" "$tx" "$now" > "$state"
dt=$((now-pnow)); [ "$dt" -gt 0 ] || dt=1
drx=$(( (rx-prx)/dt )); dtx=$(( (tx-ptx)/dt ))
[ "$drx" -ge 0 ] || drx=0
[ "$dtx" -ge 0 ] || dtx=0
up='#5A6B73'; down='#5A6B73'
[ "$dtx" -gt 200 ] && up='#7FE0B0'
[ "$drx" -gt 200 ] && down='#7FE0B0'
printf '{"text":"<span foreground=\\"%s\\">▲</span>\\n<span foreground=\\"%s\\">▼</span>","tooltip":"%s  ↑ %s B/s  ↓ %s B/s","class":"netactivity"}\n' "$up" "$down" "$iface" "$dtx" "$drx"
