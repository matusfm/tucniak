#!/bin/sh
cliphist list | fuzzel --dmenu --prompt "Schránka: " --width 60 --lines 16 | cliphist decode | wl-copy
