#!/bin/sh
# Launcher: Vicinae ako primarny, fuzzel ako zalozny.
# Telemetria, store a AI su v konfiguracii Vicinae vypnute.
if command -v vicinae >/dev/null 2>&1; then
  vicinae toggle 2>/dev/null || vicinae >/dev/null 2>&1 &
else
  exec fuzzel
fi
