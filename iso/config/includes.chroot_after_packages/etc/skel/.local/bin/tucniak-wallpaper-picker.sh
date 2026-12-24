#!/bin/sh
# tucniaK. výber pozadia: otvorí sa dvojklikom na prázdnu plochu, ako v Omarchy.
# Rovnakých 10 pozadí ako v menu Vzhľad, s náhľadmi, výber sa uloží a platí aj po reštarte.
WALLDIR="$HOME/Pictures/wallpapers"
[ -f "$WALLDIR/wallpaper-2-bodky.png" ] || WALLDIR=/usr/share/backgrounds/tucniak

# jazyk ako v tucniak-menu.sh, názvy pozadí sa prekladajú zo slovníka menu
TUCNIAK_LANG=$(cat "$HOME/.config/tucniak/lang" 2>/dev/null || echo sk)
MENU_DICT="$HOME/.local/share/tucniak/menu-$TUCNIAK_LANG.tsv"
[ -f "$MENU_DICT" ] || MENU_DICT="/usr/share/tucniak/menu-$TUCNIAK_LANG.tsv"
tr_items() {
  if [ "$TUCNIAK_LANG" != sk ] && [ -f "$MENU_DICT" ]; then
    awk -F'\t' 'NR==FNR { if ($1 !~ /^#/) m[$1]=$2; next } { print ($0 in m) ? m[$0] : $0 }' "$MENU_DICT" -
  else cat; fi
}

set_wall() {
  mkdir -p "$HOME/.config/tucniak"
  echo "$1" > "$HOME/.config/tucniak/current-wallpaper"
  awww img "$1" --transition-type fade --transition-duration 1 >/dev/null 2>&1 || { awww-daemon >/dev/null 2>&1 & sleep 1; awww img "$1" >/dev/null 2>&1; }
}

# položky: slovenský názov a súbor, presne ako v menu Vzhľad
entries() {
  cat <<EOF
Mätové bodky	wallpaper-2-bodky.png
Vlny	wallpaper-5-vlny.png
Horizont	wallpaper-7-horizont.png
Kruhy	wallpaper-8-kruhy.png
Šachovnica	wallpaper-15-sachovnica.png
Hory	wallpaper-11-hory.png
Konfety	wallpaper-14-konfety.png
Dážď	wallpaper-18-dazd.png
Nápis	wallpaper-19-napis.png
Schody	wallpaper-22-schody.png
EOF
}

# zoznam pre fuzzel: preložený názov a náhľad pozadia ako ikona (rofi dmenu protokol)
# mapovanie názov -> súbor si držíme bokom, aby výber sedel vo všetkých jazykoch
MAP=$(mktemp)
trap 'rm -f "$MAP"' EXIT
list=$(entries | while IFS="$(printf '\t')" read -r name file; do
  label=$(printf 'Vzhľad: pozadie %s\n' "$name" | tr_items | sed 's/^[^:]*: *[^ ]* //')
  printf '%s\t%s\n' "$label" "$file" >> "$MAP"
  printf '%s\0icon\037%s/%s\n' "$label" "$WALLDIR" "$file"
done)

choice=$(printf '%s\n' "$list" | fuzzel --dmenu --prompt "tucniaK. › " --width 46 --lines 10)
[ -n "$choice" ] || exit 0

file=$(awk -F'\t' -v n="$choice" '$1 == n { print $2 }' "$MAP")
[ -n "$file" ] && [ -f "$WALLDIR/$file" ] && set_wall "$WALLDIR/$file"
exit 0
