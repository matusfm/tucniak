#!/bin/sh
# Privítanie pri prvom boote, --force zobrazí vždy. Jazyk podľa ~/.config/tucniak/lang.
FLAG="$HOME/.config/tucniak/welcomed"
mkdir -p "$HOME/.config/tucniak"
if [ "$1" != "--force" ] && [ -f "$FLAG" ]; then exit 0; fi
[ "$1" = "--force" ] || touch "$FLAG"
L=$(cat "$HOME/.config/tucniak/lang" 2>/dev/null || echo sk)
if [ "$L" = en ]; then
  TITLE="Welcome to tucniaK."
  CHANGELOG="/usr/share/tucniak/CHANGELOG.en.md"
  [ -f "$CHANGELOG" ] || CHANGELOG="/usr/share/tucniak/CHANGELOG.md"
  exec foot --title "$TITLE" sh -c '
  clear
  echo "  tucniaK."
  echo "  Debian + Hyprland for people used to Debian."
  echo
  echo "  Super          menu"
  echo "  Super+K        keyboard shortcuts"
  echo "  Super+Enter    terminal"
  echo "  Super+B        Brave Origin"
  echo "  Super+E        files"
  echo "  Super+L        lock screen"
  echo
  echo "  Website: https://kacmar.online/tucniak"
  echo
  echo "  What is new:"
  sed -n "1,25p" "'"$CHANGELOG"'" 2>/dev/null || sed -n "1,25p" "$HOME/CHANGELOG.md" 2>/dev/null
  echo
  echo
  echo "  Optional app bundles: office, creation, games, development,"
  echo "  communication, virtualization. Nothing installs on its own."
  read -p "Press b for bundles, Enter closes..." x
  [ "$x" = b ] && "$HOME/.local/bin/tucniak-bundles.sh"'
else
  exec foot --title "Vitaj v tucniaK." sh -c '
  clear
  echo "  tucniaK."
  echo "  Debian + Hyprland pre ľudí zvyknutých na Debian."
  echo
  echo "  Super          menu"
  echo "  Super+K        klávesové skratky"
  echo "  Super+Enter    terminál"
  echo "  Super+B        Brave Origin"
  echo "  Super+E        súbory"
  echo "  Super+L        zamknúť obrazovku"
  echo
  echo "  Stránka: https://kacmar.online/tucniak"
  echo
  echo "  Čo je nové:"
  sed -n "1,25p" /usr/share/tucniak/CHANGELOG.md 2>/dev/null || sed -n "1,25p" "$HOME/CHANGELOG.md" 2>/dev/null
  echo
  echo
  echo "  Voliteľné balíčky aplikácií: kancelária, tvorba, hry, vývoj,"
  echo "  komunikácia, virtualizácia. Nič sa neinštaluje samo."
  read -p "Stlač b pre balíčky, Enter zatvorí..." x
  [ "$x" = b ] && "$HOME/.local/bin/tucniak-bundles.sh"'
fi
