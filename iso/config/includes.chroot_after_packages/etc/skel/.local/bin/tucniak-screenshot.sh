#!/bin/sh
# Screenshot: full | area | annotate (vyber + anotacia v swappy)
mkdir -p "$HOME/Pictures/Screenshots"
F="$HOME/Pictures/Screenshots/screenshot-$(date +%Y%m%d-%H%M%S).png"
case "$1" in
  area) grim -g "$(slurp)" "$F" || exit 0 ;;
  annotate)
    if command -v swappy >/dev/null 2>&1; then
      grim -g "$(slurp)" - | swappy -f - -o "$F" || exit 0
      [ -s "$F" ] || exit 0
    else
      grim -g "$(slurp)" "$F" || exit 0
    fi
    ;;
  *) grim "$F" || exit 0 ;;
esac
wl-copy < "$F" 2>/dev/null || true
notify-send "tucniaK." "Screenshot: $F" 2>/dev/null || true
