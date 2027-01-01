#!/bin/sh
# SPDX-License-Identifier: MIT
# Copyright (c) 2026-2027 Matúš Kačmár
# Len v live systéme: bez zámku obrazovky, inštalátor sa spustí sám.
# V nainštalovanom systéme nerobí nič (prvý boot rieši tucniak-firstboot.sh).
grep -q "boot=live" /proc/cmdline 2>/dev/null || exit 0
[ -d /run/live/medium ] || grep -q "toram" /proc/cmdline 2>/dev/null || exit 0
pkill -x hypridle 2>/dev/null || true
# No-trace mode: never auto-open the installer. The user chose a
# RAM-only session, not a disk overwrite waiting on screen.
if grep -q "toram" /proc/cmdline 2>/dev/null; then
    notify-send "tucniaK. 1.6.1" "Režim bez stôp: systém beží len v RAM, inštalátor sa sám neotvorí." 2>/dev/null || true
    exit 0
fi
sleep 2
pgrep -x calamares >/dev/null 2>&1 && exit 0
notify-send -t 30000 "tucniaK. 1.6.1" "LUKS heslo: použi písmená bez diakritiky. Čísla a symboly zo slovenskej klávesnice sa v GRUBe s US rozložením nemusia dať napísať." 2>/dev/null || true
notify-send "tucniaK. 1.6.1" "Otváram inštalátor. Len vyskúšať? Klikni Ukončiť, live systém beží ďalej. Heslo zámku: tucniak" 2>/dev/null || true
exec /usr/local/bin/tucniak-installer
