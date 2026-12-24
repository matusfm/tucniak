#!/bin/sh
# Caffeine v hornej lište pred dátumom, ako prepínač v Omarchy.
# Zapnuté znamená, že hypridle nebeží: obrazovka sa pri nečinnosti
# nezamkne ani nezhasne. Vypnuté znamená, že hypridle beží ako zvyčajne.
# Stav sa odvodzuje z bežiaceho hypridle, takže sedí aj s prepínačom
# zámku pri nečinnosti v menu Prepínače.

is_on() {
  ! pgrep -x hypridle >/dev/null 2>&1
}

# Ikonka v lište: plná šálka v normálnej farbe, prázdna stlmená.
# Bez textu zapnuté/vypnuté, stav ukazuje len šálka.
sync_icon() {
  if is_on; then target="$HOME/.config/waybar/caffeine-on.png"
  else target="$HOME/.config/waybar/caffeine-off.png"; fi
  link="$HOME/.config/waybar/caffeine.png"
  [ "$(readlink "$link" 2>/dev/null)" = "$target" ] && return 0
  ln -sfn "$target" "$link"
  # SIGUSR2 reload waybaru na tomto systéme padá, horná lišta sa reštartuje.
  for pid in $(pgrep -x waybar 2>/dev/null); do
    tr '\0' ' ' <"/proc/$pid/cmdline" 2>/dev/null | grep -q dock && continue
    kill "$pid" 2>/dev/null || true
  done
  sleep 0.5
  nohup waybar >/dev/null 2>&1 &
}

case "${1:-status}" in
  toggle)
    if is_on; then
      nohup hypridle >/dev/null 2>&1 &
      sleep 0.3
      sync_icon
      notify-send "Caffeine vypnuté" "Obrazovka sa pri nečinnosti zamkne." 2>/dev/null || true
    else
      pkill -x hypridle 2>/dev/null || true
      sleep 0.3
      sync_icon
      notify-send "Caffeine zapnuté" "Obrazovka sa pri nečinnosti nezamkne ani nezhasne." 2>/dev/null || true
    fi
    ;;
  *)
    sync_icon
    if is_on; then
      printf '{"text":"","class":"on","tooltip":"Caffeine zapnuté: obrazovka sa pri nečinnosti nezamkne ani nezhasne. Klik na šálku vypne."}\n'
    else
      printf '{"text":"","class":"off","tooltip":"Caffeine vypnuté: obrazovka sa pri nečinnosti zamkne. Klik na šálku zapne."}\n'
    fi
    ;;
esac
