#!/bin/sh
# Indikátory v hornej lište pred dátumom, ako v Omarchy.
# Aktívne svietia stále, neaktívne sa ukážu pri prejdení myšou
# cez skupinu v lište (Waybar drawer). Klik prepína.
# Používajú tie isté mechanizmy ako prepínače v menu, žiadne duplicity:
# caffeine cez hypridle, nerušiť cez swaync, nočné svetlo cez
# tucniak-nightlight.sh, nahrávanie cez wf-recorder.

ICON_CAFFEINE=$(printf '\357\203\264')
ICON_DND=$(printf '\357\207\266')
ICON_NIGHT=$(printf '\357\206\206')
ICON_RECORD=$(printf '\357\204\221')

is_on() {
  case "$1" in
    caffeine) ! pgrep -x hypridle >/dev/null 2>&1 ;;
    dnd) [ "$(swaync-client -D 2>/dev/null)" = "true" ] ;;
    nightlight) [ "$("$HOME/.local/bin/tucniak-nightlight.sh" status 2>/dev/null)" = "on" ] ;;
    record) pgrep -x wf-recorder >/dev/null 2>&1 ;;
  esac
}

icon_of() {
  case "$1" in
    caffeine) printf '%s' "$ICON_CAFFEINE" ;;
    dnd) printf '%s' "$ICON_DND" ;;
    nightlight) printf '%s' "$ICON_NIGHT" ;;
    record) printf '%s' "$ICON_RECORD" ;;
  esac
}

label_of() {
  case "$1" in
    caffeine) printf 'Caffeine' ;;
    dnd) printf 'Nerušiť' ;;
    nightlight) printf 'Nočné svetlo' ;;
    record) printf 'Nahrávanie obrazovky' ;;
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
    text=""; names=""
    for name in caffeine dnd nightlight record; do
      if is_on "$name"; then
        case "$name" in
          record) color="#ff7bac" ;;
          nightlight) color="#ffcf87" ;;
          *) color="#7fe0b0" ;;
        esac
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
          notify-send "Nahrávanie uložené do ~/Videos" 2>/dev/null || true
        else
          mkdir -p "$HOME/Videos"
          nohup wf-recorder -f "$HOME/Videos/tucniak-$(date +%Y%m%d-%H%M%S).mp4" >/dev/null 2>&1 &
          notify-send "Nahrávam obrazovku, stop kliknutím na indikátor" 2>/dev/null || true
        fi
        ;;
    esac
    ;;
esac
