#!/bin/sh
# SPDX-License-Identifier: MIT
# Copyright (c) 2026-2027 Matúš Kačmár
# Indikátory v hornej lište pred dátumom.
# Aktívne svietia stále, neaktívne sa ukážu pri prejdení myšou
# cez skupinu v lište (Waybar drawer). Klik prepína.
# Používajú tie isté mechanizmy ako prepínače v menu, žiadne duplicity:
# caffeine cez stavový súbor tucniak-caffeine.sh (nie cez bežiaci
# hypridle, spadnutý hypridle nie je zámerné caffeine), nerušiť cez
# swaync, nočné svetlo cez tucniak-nightlight.sh, nahrávanie cez
# wf-recorder.

ICON_CAFFEINE='☕︎'
ICON_DND='◉'
ICON_NIGHT='☾'
ICON_RECORD='●'
ICON_DICTATE='◍'
ICON_PHONE='▭'
ICON_BACKUP='⤓'
ICON_MIC='◐'
ICON_FIREWALL='⛨'

is_on() {
  case "$1" in
    caffeine) [ -f "${XDG_STATE_HOME:-$HOME/.local/state}/tucniak/caffeine" ] ;;
    dnd) [ "$(swaync-client -D 2>/dev/null)" = "true" ] ;;
    nightlight) [ "$("$HOME/.local/bin/tucniak-nightlight.sh" status 2>/dev/null)" = "on" ] ;;
    record) pgrep -x wf-recorder >/dev/null 2>&1 ;;
    dictate) pgrep -x voxtype >/dev/null 2>&1 ;;
    phone) pgrep -f localsend_app >/dev/null 2>&1 || pgrep -x kdeconnectd >/dev/null 2>&1 ;;
    backup) pgrep -f pika-backup >/dev/null 2>&1 ;;
    mic) pgrep -x easyeffects >/dev/null 2>&1 ;;
    firewall) systemctl is-active --quiet opensnitch 2>/dev/null ;;
  esac
}

icon_of() {
  case "$1" in
    caffeine) printf '%s' "$ICON_CAFFEINE" ;;
    dnd) printf '%s' "$ICON_DND" ;;
    nightlight) printf '%s' "$ICON_NIGHT" ;;
    record) printf '%s' "$ICON_RECORD" ;;
    dictate) printf '%s' "$ICON_DICTATE" ;;
    phone) printf '%s' "$ICON_PHONE" ;;
    backup) printf '%s' "$ICON_BACKUP" ;;
    mic) printf '%s' "$ICON_MIC" ;;
    firewall) printf '%s' "$ICON_FIREWALL" ;;
  esac
}

label_of() {
  case "$1" in
    caffeine) printf 'Caffeine' ;;
    dnd) printf 'Nerušiť' ;;
    nightlight) printf 'Nočné svetlo' ;;
    record) printf 'Nahrávanie obrazovky' ;;
    dictate) printf 'Diktovanie' ;;
    phone) printf 'LocalSend' ;;
    backup) printf 'Záloha' ;;
    mic) printf 'Mikrofón EasyEffects' ;;
    firewall) printf 'Firewall OpenSnitch' ;;
  esac
}

json() {
  # $1 text, $2 class, $3 tooltip
  printf '{"text":"%s","class":"%s","tooltip":"%s"}\n' "$1" "$2" "$3"
}

case "${1:-active}" in
  active)
    # Vedúci modul skupiny: len aktívne indikátory, inak stlmená bodka
    # ako cieľ pre myš. Hover skupinu rozbalí.
    # Spadnutý hypridle bez zámerného caffeine sa tu reštartne
    # (throttlované v tucniak-caffeine.sh), indikátor neklame.
    "$HOME/.local/bin/tucniak-caffeine.sh" heal >/dev/null 2>&1 || true
    text=""; names=""
    for name in caffeine dnd nightlight record dictate phone backup mic firewall; do
      if is_on "$name"; then
        if [ "$(cat "$HOME/.config/tucniak/theme" 2>/dev/null)" = light ]; then
          case "$name" in
            record) color="#c2185b" ;;
            nightlight) color="#9a6200" ;;
            *) color="#0b6e4f" ;;
          esac
        else
          case "$name" in
            record) color="#ff7bac" ;;
            nightlight) color="#ffcf87" ;;
            *) color="#7fe0b0" ;;
          esac
        fi
        text="$text<span color=\\\"$color\\\">$(icon_of "$name")</span> "
        names="$names$(label_of "$name"), "
      fi
    done
    if [ -n "$text" ]; then
      json "${text% }" "active" "Zapnuté: ${names%, }. Prejdi myšou pre všetky indikátory."
    else
      json "<span color=\\\"#5a6b76\\\">·</span>" "none" "Indikátory: prejdi myšou, klik prepína."
    fi
    ;;
  status)
    name="$2"
    if [ "$name" = caffeine ]; then
      "$HOME/.local/bin/tucniak-caffeine.sh" heal >/dev/null 2>&1 || true
    fi
    if is_on "$name"; then
      json "$(icon_of "$name")" "on" "$(label_of "$name") zapnuté. Klik vypne."
    else
      json "$(icon_of "$name")" "off" "$(label_of "$name") vypnuté. Klik zapne."
    fi
    ;;
  toggle)
    case "$2" in
      caffeine) "$HOME/.local/bin/tucniak-caffeine.sh" toggle ;;
      dnd)
        swaync-client -d >/dev/null 2>&1
        notify-send "Nerušiť prepnuté" 2>/dev/null || true
        ;;
      nightlight) "$HOME/.local/bin/tucniak-nightlight.sh" toggle ;;
      record)
        if pgrep -x wf-recorder >/dev/null; then
          pkill -INT -x wf-recorder
          notify-send "Nahrávanie uložené do ~/Videá" 2>/dev/null || true
        else
          mkdir -p "$HOME/Videá"
          nohup wf-recorder -f "$HOME/Videá/tucniak-$(date +%Y%m%d-%H%M%S).mp4" >/dev/null 2>&1 &
          notify-send "Nahrávam obrazovku, stop kliknutím na indikátor" 2>/dev/null || true
        fi
        ;;
      mic)
        if pgrep -x easyeffects >/dev/null; then
          easyeffects --bypass 2 2>/dev/null || pkill -x easyeffects
          notify-send "EasyEffects mikrofón vypnutý" 2>/dev/null || true
        else
          nohup easyeffects --gapplication-service >/dev/null 2>&1 &
          notify-send "EasyEffects mikrofón zapnutý" 2>/dev/null || true
        fi
        ;;
    esac
    ;;
esac
