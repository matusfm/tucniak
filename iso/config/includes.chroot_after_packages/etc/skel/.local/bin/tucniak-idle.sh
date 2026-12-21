#!/bin/sh
# hypridle len v nainštalovanom systéme, v live sa obrazovka nezamyká.
grep -q "boot=live" /proc/cmdline 2>/dev/null && exit 0
exec hypridle
