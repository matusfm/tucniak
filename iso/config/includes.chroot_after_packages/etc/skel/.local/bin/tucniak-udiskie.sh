#!/bin/sh
# USB automount, except in no-trace (toram) mode where plugged-in
# drives must not be mounted read-write behind the user's back.
if grep -q "toram" /proc/cmdline 2>/dev/null; then
    exec udiskie --notify --tray
fi
exec udiskie --automount --notify --tray
