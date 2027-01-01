#!/bin/sh
# SPDX-License-Identifier: MIT
# Copyright (c) 2026-2027 Matúš Kačmár
# Volitelne aplikacie: kategoria nikdy neinstaluje cely zvazok.
# Balicky sa vyberaju po jednej appke v apK.y (simulacia a potvrdenie
# pred instalaciou). Tento skript zostava len ako presmerovanie zo
# starych poloziek menu a privitania do spravnej kategorie apK.y.
# Vynimka: europske sluzby a OnlyOffice. apK.y zatial nevie instalovat
# polozky z oficialnych APT repozitarov vyrobcov a .deb suborov a
# OnlyOffice v katalogu apK.y nie je, preto sa tu vybera jedna appka
# a instalacia bezi az po nahade prikazu, simulacii (Flatpak) a
# potvrdeni pouzivatela. Nic sa neinstaluje automaticky.
# Pouzitie: tucniak-bundles.sh [kancelaria-libreoffice|kancelaria-onlyoffice|tvorba|hry|vyvoj|komunikacia|virtualizacia|europske]
L=$(cat "$HOME/.config/tucniak/lang" 2>/dev/null || echo sk)

run_term() {
  if command -v foot >/dev/null 2>&1; then foot sh -c "$1; echo; read -p 'Hotovo, Enter zatvorí...' x"
  else sh -c "$1"; fi
}

# $1 popis, $2 simulacia (prikaz alebo prazdne), $3 prikaz.
# Ukaze popis, simulaciu a presny prikaz, instaluje az po potvrdeni.
confirm_run() {
  TUCNIAK_DESC=$1; TUCNIAK_SIM=$2; TUCNIAK_CMD=$3
  export TUCNIAK_DESC TUCNIAK_SIM TUCNIAK_CMD
  run_term 'echo "$TUCNIAK_DESC"; echo; if [ -n "$TUCNIAK_SIM" ]; then echo "Simulácia / Simulation:"; eval "$TUCNIAK_SIM"; echo; fi; echo "Príkaz / Command:"; echo "$TUCNIAK_CMD"; echo; read -p "Pokračovať? / Continue? [a/N] " x; case "$x" in a|A|y|Y) eval "$TUCNIAK_CMD" ;; *) echo "Zrušené, nič sa nenainštalovalo. / Cancelled, nothing was installed." ;; esac'
}
flatpak_install() { # $1 = jedna Flatpak appka
  confirm_run "Flatpak: $1" "flatpak install --dry-run -y flathub $1" \
    "flatpak install -y flathub $1"
}

# Európske služby (1.3): voliteľné, nič predinštalované. Natívna appka len
# z oficiálneho zdroja výrobcu, inak Flatpak z Flathubu alebo web appka.
# Brave Origin zostáva predvolený prehliadač, Vivaldi je len na výber.
# Vzdy len jedna vybrana sluzba, po potvrdeni.
euro_install() {
  case "$1" in
    vivaldi) confirm_run "Vivaldi (Nórsko, oficiálny APT repozitár)" "" 'sudo apt update && sudo apt install -y curl gnupg && curl -fsSL https://repo.vivaldi.com/archive/linux_signing_key.pub | sudo gpg --dearmor --yes -o /usr/share/keyrings/vivaldi.gpg && echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/vivaldi.gpg] https://repo.vivaldi.com/archive/deb stable main" | sudo tee /etc/apt/sources.list.d/vivaldi.list >/dev/null && sudo apt update && sudo apt install -y vivaldi-stable' ;;
    proton-mail) confirm_run "Proton Mail (Švajčiarsko, oficiálny .deb beta)" "" 'cd /tmp && curl -fLO https://proton.me/download/mail/linux/ProtonMail-desktop-beta.deb && sudo apt install -y ./ProtonMail-desktop-beta.deb' ;;
    proton-drive) confirm_run "Proton Drive (Švajčiarsko, web appka)" "" '"$HOME/.local/bin/tucniak-webapp.sh" add "Proton Drive" https://drive.proton.me' ;;
    tuta) flatpak_install "com.tutanota.Tutanota" ;;
    collabora) flatpak_install "com.collaboraoffice.Office" ;;
    organic-maps) flatpak_install "app.organicmaps.desktop" ;;
    osmand) confirm_run "OsmAnd (Holandsko, web appka)" "" '"$HOME/.local/bin/tucniak-webapp.sh" add "OsmAnd" https://osmand.net/map' ;;
    element) confirm_run "Element (Spojené kráľovstvo, oficiálny APT repozitár)" "" 'sudo apt update && sudo apt install -y wget && sudo wget -O /usr/share/keyrings/element-io-archive-keyring.gpg https://packages.element.io/debian/element-io-archive-keyring.gpg && echo "deb [signed-by=/usr/share/keyrings/element-io-archive-keyring.gpg] https://packages.element.io/debian/ default main" | sudo tee /etc/apt/sources.list.d/element-io.list >/dev/null && sudo apt update && sudo apt install -y element-desktop' ;;
    threema) flatpak_install "ch.threema.threema-desktop" ;;
    joplin) flatpak_install "net.cozic.joplin_desktop" ;;
    proton-pass) confirm_run "Proton Pass (Švajčiarsko, oficiálny .deb)" "" 'cd /tmp && curl -fLO https://proton.me/download/PassDesktop/linux/x64/ProtonPass.deb && sudo apt install -y ./ProtonPass.deb' ;;
    proton-vpn) confirm_run "Proton VPN (Švajčiarsko, oficiálny APT repozitár)" "" 'cd /tmp && curl -fLO https://repo.protonvpn.com/debian/dists/stable/main/binary-all/protonvpn-stable-release_1.0.8_all.deb && sudo apt install -y ./protonvpn-stable-release_1.0.8_all.deb && sudo apt update && sudo apt install -y proton-vpn-gnome-desktop' ;;
    mullvad) confirm_run "Mullvad VPN (Švédsko, oficiálny APT repozitár)" "" 'sudo apt update && sudo apt install -y curl && sudo curl -fsSLo /usr/share/keyrings/mullvad-keyring.asc https://repository.mullvad.net/deb/mullvad-keyring.asc && echo "deb [signed-by=/usr/share/keyrings/mullvad-keyring.asc arch=$(dpkg --print-architecture)] https://repository.mullvad.net/deb/stable stable main" | sudo tee /etc/apt/sources.list.d/mullvad.list >/dev/null && sudo apt update && sudo apt install -y mullvad-vpn' ;;
    deepl) confirm_run "DeepL (Nemecko, web appka)" "" '"$HOME/.local/bin/tucniak-webapp.sh" add "DeepL" https://www.deepl.com/translator' ;;
    le-chat) confirm_run "Le Chat, Mistral (Francúzsko, web appka)" "" '"$HOME/.local/bin/tucniak-webapp.sh" add "Le Chat" https://chat.mistral.ai' ;;
    qobuz) confirm_run "Qobuz (Francúzsko, web appka)" "" '"$HOME/.local/bin/tucniak-webapp.sh" add "Qobuz" https://play.qobuz.com' ;;
    deezer) confirm_run "Deezer (Francúzsko, web appka)" "" '"$HOME/.local/bin/tucniak-webapp.sh" add "Deezer" https://www.deezer.com' ;;
    mastodon) flatpak_install "dev.geopjr.Tuba" ;;
    peertube) confirm_run "PeerTube (Francúzsko, web appka)" "" '"$HOME/.local/bin/tucniak-webapp.sh" add "PeerTube" https://joinpeertube.org' ;;
  esac
}

euro_bundle() {
  case "$L" in
    en) ET="European services" ;;
    cs) ET="Evropské služby" ;;
    de) ET="Europäische Dienste" ;;
    pl) ET="Europejskie usługi" ;;
    hu) ET="Európai szolgáltatások" ;;
    uk) ET="Європейські служби" ;;
    fr) ET="Services européens" ;;
    es) ET="Servicios europeos" ;;
    it) ET="Servizi europei" ;;
    nl) ET="Europese diensten" ;;
    pt) ET="Serviços europeus" ;;
    ro) ET="Servicii europene" ;;
    hr) ET="Europske usluge" ;;
    sl) ET="Evropske storitve" ;;
    bg) ET="Европейски услуги" ;;
    sr) ET="Evropske usluge" ;;
    el) ET="Ευρωπαϊκές υπηρεσίες" ;;
    sv) ET="Europeiska tjänster" ;;
    da) ET="Europæiske tjenester" ;;
    fi) ET="Eurooppalaiset palvelut" ;;
    nb) ET="Europeiske tjenester" ;;
    lt) ET="Europos paslaugos" ;;
    lv) ET="Eiropas pakalpojumi" ;;
    et) ET="Euroopa teenused" ;;
    ga) ET="Seirbhísí Eorpacha" ;;
    mt) ET="Servizzi Ewropej" ;;
    *) ET="Európske služby" ;;
  esac
  # Vyber vzdy len jednej sluzby, ziadny checklist celej kategorie.
  sel=$(printf '%s\n' \
    "vivaldi - Vivaldi (Nórsko, oficiálny APT repozitár)" \
    "proton-mail - Proton Mail (Švajčiarsko, oficiálny .deb beta)" \
    "proton-drive - Proton Drive (Švajčiarsko, web appka)" \
    "tuta - Tuta Mail (Nemecko, Flatpak)" \
    "collabora - Collabora Office (Spojené kráľovstvo, Flatpak)" \
    "organic-maps - Organic Maps (Estónsko, Flatpak)" \
    "osmand - OsmAnd (Holandsko, web appka)" \
    "element - Element (Spojené kráľovstvo, oficiálny APT repozitár)" \
    "threema - Threema (Švajčiarsko, Flatpak beta)" \
    "joplin - Joplin (Francúzsko, Flatpak)" \
    "proton-pass - Proton Pass (Švajčiarsko, oficiálny .deb)" \
    "proton-vpn - Proton VPN (Švajčiarsko, oficiálny APT repozitár)" \
    "mullvad - Mullvad VPN (Švédsko, oficiálny APT repozitár)" \
    "deepl - DeepL (Nemecko, web appka)" \
    "le-chat - Le Chat, Mistral (Francúzsko, web appka)" \
    "qobuz - Qobuz (Francúzsko, web appka)" \
    "deezer - Deezer (Francúzsko, web appka)" \
    "mastodon - Mastodon, Tuba (Nemecko, Flatpak)" \
    "peertube - PeerTube (Francúzsko, web appka)" \
    | fuzzel --dmenu --prompt "$ET: " --width 70 --lines 19)
  [ -n "$sel" ] && euro_install "${sel%% *}"
}

# Kategorie z apK.y: vyber po jednej appke, simulacia a potvrdenie tam.
case "$1" in
  kancelaria-onlyoffice) flatpak_install "org.onlyoffice.desktopeditors"; exit 0 ;;
  europske) euro_bundle; exit 0 ;;
  kancelaria-libreoffice|kancelaria) view=office ;;
  tvorba) view=creation ;;
  hry) view=games ;;
  vyvoj) view=dev ;;
  komunikacia*) view=comm ;;
  virtualizacia) view=system ;;
  *) view=recommended ;;
esac
if [ -x /usr/local/bin/apky ]; then
  /usr/local/bin/apky --view="$view" >/dev/null 2>&1 &
elif command -v apky >/dev/null 2>&1; then
  apky --view="$view" >/dev/null 2>&1 &
else
  echo "apK.y sa nenašlo, nič sa nenainštalovalo. / apK.y not found, nothing was installed." >&2
  exit 1
fi
