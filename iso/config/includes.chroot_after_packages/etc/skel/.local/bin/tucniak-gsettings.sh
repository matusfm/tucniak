#!/bin/sh
# SPDX-License-Identifier: MIT
# Copyright (c) 2026-2027 Matúš Kačmár
# Téma aj do gsettings, aby GNOME aplikácie vyzerali ako zvyšok systému.
# Hodnoty berieme z gtk-3.0/settings.ini, jeden zdroj pravdy.
ini="$HOME/.config/gtk-3.0/settings.ini"
get() { sed -n "s/^$1=//p" "$ini" 2>/dev/null | head -1; }
theme=$(get gtk-theme-name); icons=$(get gtk-icon-theme-name); font=$(get gtk-font-name)
[ -n "$theme" ] && gsettings set org.gnome.desktop.interface gtk-theme "$theme" 2>/dev/null
[ -n "$icons" ] && gsettings set org.gnome.desktop.interface icon-theme "$icons" 2>/dev/null
[ -n "$font" ] && gsettings set org.gnome.desktop.interface font-name "$font" 2>/dev/null
case "$theme" in *dark*|*Dark*) gsettings set org.gnome.desktop.interface color-scheme prefer-dark 2>/dev/null;; *) gsettings set org.gnome.desktop.interface color-scheme prefer-light 2>/dev/null;; esac
