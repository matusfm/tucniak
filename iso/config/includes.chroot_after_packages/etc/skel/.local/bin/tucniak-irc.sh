#!/bin/sh
# IRC klient Halloy s prednastavenymi sietami tucniaK.:
#   irc.kacmar.online #tucniak (slovensky)
#   irc.libera.chat   #tucniak (anglicky)
# Prvy start sa spyta na nick cez zenity, zvysok je automaticky.
# Halloy nie je v Debiane, instaluje sa cez Flatpak (Flathub).
# Nic sa neinstaluje bez kliknutia pouzivatela v menu.
L=$(cat "$HOME/.config/tucniak/lang" 2>/dev/null || echo sk)
APP="org.squidowl.halloy"
CFGDIR="$HOME/.var/app/$APP/config/halloy"
CFG="$CFGDIR/config.toml"

notify() { command -v notify-send >/dev/null 2>&1 && notify-send "tucniaK. IRC" "$1"; }

# --- instalacia, ak Halloy chyba ---
if ! command -v halloy >/dev/null 2>&1 && ! flatpak info "$APP" >/dev/null 2>&1; then
  if [ "$L" = en ]; then MSG="Installing Halloy IRC client from Flathub..."
  else MSG="Inštalujem IRC klient Halloy z Flathubu..."; fi
  notify "$MSG"
  if command -v foot >/dev/null 2>&1; then
    foot sh -c "flatpak install -y flathub $APP; echo; read -p 'Hotovo, Enter zatvori... / Done, Enter closes...' x"
  else
    flatpak install -y flathub "$APP"
  fi
  flatpak info "$APP" >/dev/null 2>&1 || exit 1
fi

# --- prvy start: nick a config ---
if [ ! -f "$CFG" ]; then
  if [ "$L" = en ]; then
    TITLE="IRC nickname"; TEXT="Pick your IRC nickname for #tucniak (Slovak on irc.kacmar.online, English on Libera.Chat):"
  else
    TITLE="IRC nick"; TEXT="Vyber si IRC nick pre #tucniak (slovensky na irc.kacmar.online, anglicky na Libera.Chat):"
  fi
  NICK=""
  if command -v zenity >/dev/null 2>&1; then
    NICK=$(zenity --entry --title "$TITLE" --text "$TEXT" \
      --entry-text "$USER" --width 460 2>/dev/null) || exit 0
  fi
  # len znaky povolene v IRC nicku, bez medzier a uvodzoviek
  NICK=$(printf '%s' "$NICK" | tr -cd 'A-Za-z0-9_[]{}^`|-')
  case "$NICK" in ''|[0-9-]*) NICK="$USER" ;; esac
  NICK=$(printf '%s' "$NICK" | tr -cd 'A-Za-z0-9_[]{}^`|-')
  [ -n "$NICK" ] || NICK="tucniak"
  mkdir -p "$CFGDIR"
  cat > "$CFG" <<EOF
# Halloy config vygenerovany tucniaK. pri prvom starte.
# Uprav si ho lubovolne, tucniaK. ho uz neprepise.

[servers.kacmar]
nickname = "$NICK"
alt_nicks = ["${NICK}_", "${NICK}__"]
server = "irc.kacmar.online"
port = 6697
use_tls = true
channels = ["#tucniak"]

[servers.liberachat]
nickname = "$NICK"
alt_nicks = ["${NICK}_", "${NICK}__"]
server = "irc.libera.chat"
port = 6697
use_tls = true
channels = ["#tucniak"]
EOF
fi

# --- spustenie ---
if command -v halloy >/dev/null 2>&1; then
  # nativny Halloy cita ~/.config/halloy, spristupni mu ten isty config
  if [ ! -f "$HOME/.config/halloy/config.toml" ]; then
    mkdir -p "$HOME/.config/halloy"
    cp "$CFG" "$HOME/.config/halloy/config.toml"
  fi
  exec halloy
else
  exec flatpak run "$APP"
fi
