#!/bin/sh
# Caffeine v hornej lište pred dátumom, ako prepínač v Omarchy.
# Zapnuté znamená, že hypridle nebeží: obrazovka sa pri nečinnosti
# nezamkne ani nezhasne. Vypnuté znamená, že hypridle beží ako zvyčajne.
# Stav sa odvodzuje z bežiaceho hypridle, takže sedí aj s prepínačom
# zámku pri nečinnosti v menu Prepínače.

is_on() {
  ! pgrep -x hypridle >/dev/null 2>&1
}

case "${1:-status}" in
  toggle)
    if is_on; then
      nohup hypridle >/dev/null 2>&1 &
      sleep 0.3
      notify-send "Caffeine vypnuté" "Obrazovka sa pri nečinnosti zamkne." 2>/dev/null || true
    else
      pkill -x hypridle 2>/dev/null || true
      sleep 0.3
      notify-send "Caffeine zapnuté" "Obrazovka sa pri nečinnosti nezamkne ani nezhasne." 2>/dev/null || true
    fi
    ;;
  *)
    if is_on; then
      printf '{"text":"☕ zapnuté","class":"on","tooltip":"Caffeine zapnuté: obrazovka sa pri nečinnosti nezamkne ani nezhasne. Klik vypne."}\n'
    else
      printf '{"text":"☕ vypnuté","class":"off","tooltip":"Caffeine vypnuté: obrazovka sa pri nečinnosti zamkne. Klik zapne."}\n'
    fi
    ;;
esac
