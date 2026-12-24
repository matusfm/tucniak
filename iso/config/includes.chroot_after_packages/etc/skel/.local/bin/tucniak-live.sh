#!/bin/sh
# Len v live systéme: bez zámku obrazovky, inštalátor sa spustí sám.
# V nainštalovanom systéme nerobí nič (prvý boot rieši tucniak-firstboot.sh).
grep -q "boot=live" /proc/cmdline 2>/dev/null || exit 0
[ -d /run/live/medium ] || grep -q "toram" /proc/cmdline 2>/dev/null || exit 0
pkill -x hypridle 2>/dev/null || true
sleep 2
pgrep -x calamares >/dev/null 2>&1 && exit 0
notify-send "tucniaK. 1.4" "Otváram inštalátor. Len vyskúšať? Klikni Ukončiť, live systém beží ďalej. Heslo zámku: tucniak" 2>/dev/null || true
exec /usr/local/bin/tucniak-installer
