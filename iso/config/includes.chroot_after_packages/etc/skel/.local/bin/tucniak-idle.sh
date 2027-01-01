#!/bin/sh
# SPDX-License-Identifier: MIT
# Copyright (c) 2026-2027 Matúš Kačmár
# hypridle len v nainštalovanom systéme, v live sa obrazovka nezamyká.
grep -q "boot=live" /proc/cmdline 2>/dev/null && exit 0
# Zámerné caffeine zo stavového súboru platí aj po prihlásení,
# inak by lišta ukazovala zapnuté a obrazovka by sa zamykala.
[ -f "${XDG_STATE_HOME:-$HOME/.local/state}/tucniak/caffeine" ] && exit 0
# Heal v lište mohol hypridle už reštartnúť, druhý netreba.
pgrep -x hypridle >/dev/null 2>&1 && exit 0
exec hypridle
