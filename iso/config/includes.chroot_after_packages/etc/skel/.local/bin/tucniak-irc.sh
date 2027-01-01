#!/bin/sh
# SPDX-License-Identifier: MIT
# Copyright (c) 2026-2027 Matúš Kačmár
# IRC klient Halloy s prednastavenymi sietami tucniaK.:
#   irc.kacmar.online #tucniak (slovensky)
#   irc.libera.chat   #tucniak (anglicky)
# Prvy start sa spyta na nick cez zenity a ukaze navod na jeho
# registraciu v oboch sietach, zvysok je automaticky.
# Halloy nie je v Debiane, instaluje sa cez Flatpak (Flathub).
# Nic sa neinstaluje bez kliknutia pouzivatela v menu.
L=$(cat "$HOME/.config/tucniak/lang" 2>/dev/null || echo sk)
APP="org.squidowl.halloy"
CFGDIR="$HOME/.var/app/$APP/config/halloy"
CFG="$CFGDIR/config.toml"
GUIDE="$HOME/.config/tucniak/irc-nick-registration.txt"

notify() { command -v notify-send >/dev/null 2>&1 && notify-send "tucniaK. IRC" "$1"; }

# Navod na registraciu nicku v oboch sietach. Ulozi sa aj do suboru,
# aby sa k nemu dalo vratit, a ukaze sa v zenity okne na kopirovanie.
show_registration_guide() {
  mkdir -p "$(dirname "$GUIDE")"
  if [ "$L" = en ]; then
    GTITLE="Register your IRC nickname"
    GOK="Launch Halloy"
    cat > "$GUIDE" <<EOF
Registering the nickname $NICK (optional, but recommended)

IMPORTANT: type these commands in the server window, never in the
#tucniak channel, and always start with a slash /. Never send your
password to a channel or to anyone else. Pick a strong, unique
password, different from your email password. You can select the
commands below and copy them with Ctrl+C, replacing <password>,
<email> and <code> with your own details.

1. irc.kacmar.online (Ergo, Slovak #tucniak)
   /msg NickServ REGISTER <password> <email>
   A verification code arrives by email, then:
   /msg NickServ VERIFY $NICK <code>
   On later connections:
   /msg NickServ IDENTIFY <password>

2. Libera.Chat (English #tucniak)
   /msg NickServ REGISTER <password> <email>
   A verification code arrives by email, then:
   /msg NickServ VERIFY REGISTER $NICK <code>
   On later connections:
   /msg NickServ IDENTIFY <password>
   Optional nickname protection:
   /msg NickServ SET ENFORCE ON

Without registering you can chat right away, but nobody guarantees
the nickname stays yours, someone else could use it.

This guide is also saved in $GUIDE, come back to it any time.
Halloy starts when you close this window.
EOF
  else
    GTITLE="Registrácia IRC nicku"
    GOK="Spustiť Halloy"
    cat > "$GUIDE" <<EOF
Registrácia nicku $NICK (dobrovoľná, ale odporúčaná)

DÔLEŽITÉ: príkazy píš v okne servera, nikdy nie do kanála
#tucniak, a vždy začínaj lomkou /. Heslo nikdy neposielaj do
kanála ani nikomu inému. Zvoľ silné jedinečné heslo, iné než
do emailu. Príkazy nižšie si môžeš označiť a skopírovať
Ctrl+C, <heslo>, <email> a <kod> nahraď svojimi údajmi.

1. irc.kacmar.online (Ergo, slovenský #tucniak)
   /msg NickServ REGISTER <heslo> <email>
   Na email príde overovací kód, potom:
   /msg NickServ VERIFY $NICK <kod>
   Pri ďalšom pripojení:
   /msg NickServ IDENTIFY <heslo>

2. Libera.Chat (anglický #tucniak)
   /msg NickServ REGISTER <heslo> <email>
   Na email príde overovací kód, potom:
   /msg NickServ VERIFY REGISTER $NICK <kod>
   Pri ďalšom pripojení:
   /msg NickServ IDENTIFY <heslo>
   Voliteľne ochrana nicku:
   /msg NickServ SET ENFORCE ON

Bez registrácie môžeš písať hneď, nick ti však nikto
negarantuje a môže ho použiť niekto iný.

Návod je uložený aj v $GUIDE, kedykoľvek sa k nemu vrátiš.
Po zatvorení tohto okna sa Halloy spustí.
EOF
  fi
  if command -v zenity >/dev/null 2>&1; then
    zenity --text-info --title "$GTITLE" --filename "$GUIDE" \
      --width 760 --height 600 --ok-label "$GOK" 2>/dev/null || true
  else
    notify "$GUIDE"
  fi
}

# --- instalacia, ak Halloy chyba: simulacia a potvrdenie, nic samo ---
if ! command -v halloy >/dev/null 2>&1 && ! flatpak info "$APP" >/dev/null 2>&1; then
  if [ "$L" = en ]; then MSG="Halloy IRC client is not installed yet."
  else MSG="IRC klient Halloy zatiaľ nie je nainštalovaný."; fi
  notify "$MSG"
  if command -v foot >/dev/null 2>&1; then
    foot sh -c "echo 'Halloy (Flatpak: $APP)'; echo; echo 'Simulácia / Simulation:'; flatpak install --dry-run -y flathub $APP; echo; echo 'Príkaz / Command: flatpak install -y flathub $APP'; read -p 'Nainštalovať Halloy? / Install Halloy? [a/N] ' x; case \"\$x\" in a|A|y|Y) flatpak install -y flathub $APP ;; *) echo 'Zrušené, nič sa nenainštalovalo. / Cancelled, nothing was installed.' ;; esac; echo; read -p 'Hotovo, Enter zatvori... / Done, Enter closes...' x"
  elif command -v zenity >/dev/null 2>&1; then
    zenity --question --title "tucniaK. IRC" \
      --text "$MSG
flatpak install -y flathub $APP" 2>/dev/null \
      && flatpak install -y flathub "$APP"
  else
    echo "$MSG" >&2
    echo "flatpak install -y flathub $APP" >&2
    exit 1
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
  show_registration_guide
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
