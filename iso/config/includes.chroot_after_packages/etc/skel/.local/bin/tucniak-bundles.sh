#!/bin/sh
# Volitelne balicky aplikacii: nic sa neinstaluje automaticky,
# pouzivatel si vyberie a instalacia bezi v terminali so sudo heslom.
# Pouzitie: tucniak-bundles.sh [kancelaria|tvorba|hry|vyvoj|komunikacia|virtualizacia|europske]
L=$(cat "$HOME/.config/tucniak/lang" 2>/dev/null || echo sk)
case "$L" in sk|en|cs|de|pl|hu|uk|fr|es|it|nl|pt|ro|hr|sl|bg|sr|el|sv|da|fi|nb|lt|lv|et|ga) L10N="$L" ;; mt) L10N="en" ;; *) L10N="sk" ;; esac
case "$L" in de) HUN="hunspell-de-de" ;; en|mt) HUN="hunspell-en-us" ;; pt) HUN="hunspell-pt-pt" ;; nb) HUN="hunspell-no" ;; fi) HUN="voikko-fi" ;; et) HUN="myspell-et" ;; ga) HUN="myspell-ga" ;; *) HUN="hunspell-$L10N" ;; esac
case "$L" in pt) TB="pt-pt" ;; sv) TB="sv-se" ;; nb) TB="nb-no" ;; ga) TB="ga-ie" ;; mt) TB="en-gb" ;; es) TB="es-es" ;; *) TB="$L10N" ;; esac

run_term() {
  if command -v foot >/dev/null 2>&1; then foot sh -c "$1; echo; read -p 'Hotovo, Enter zatvorí...' x"
  else sh -c "$1"; fi
}
apt_install() { run_term "sudo apt update && sudo apt install -y $1"; }
flatpak_install() { run_term "flatpak install -y flathub $1"; }


# Európske služby (1.3): voliteľné, nič predinštalované. Natívna appka len
# z oficiálneho zdroja výrobcu, inak Flatpak z Flathubu alebo web appka.
# Brave Origin zostáva predvolený prehliadač, Vivaldi je len na výber.
euro_install() {
  case "$1" in
    vivaldi) run_term 'sudo apt update && sudo apt install -y curl gnupg && curl -fsSL https://repo.vivaldi.com/archive/linux_signing_key.pub | sudo gpg --dearmor --yes -o /usr/share/keyrings/vivaldi.gpg && echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/vivaldi.gpg] https://repo.vivaldi.com/archive/deb stable main" | sudo tee /etc/apt/sources.list.d/vivaldi.list >/dev/null && sudo apt update && sudo apt install -y vivaldi-stable' ;;
    proton-mail) run_term 'cd /tmp && curl -fLO https://proton.me/download/mail/linux/ProtonMail-desktop-beta.deb && sudo apt install -y ./ProtonMail-desktop-beta.deb' ;;
    proton-drive) "$HOME/.local/bin/tucniak-webapp.sh" add "Proton Drive" https://drive.proton.me ;;
    tuta) flatpak_install "com.tutanota.Tutanota" ;;
    collabora) flatpak_install "com.collaboraoffice.Office" ;;
    organic-maps) flatpak_install "app.organicmaps.desktop" ;;
    osmand) "$HOME/.local/bin/tucniak-webapp.sh" add "OsmAnd" https://osmand.net/map ;;
    element) run_term 'sudo apt update && sudo apt install -y wget && sudo wget -O /usr/share/keyrings/element-io-archive-keyring.gpg https://packages.element.io/debian/element-io-archive-keyring.gpg && echo "deb [signed-by=/usr/share/keyrings/element-io-archive-keyring.gpg] https://packages.element.io/debian/ default main" | sudo tee /etc/apt/sources.list.d/element-io.list >/dev/null && sudo apt update && sudo apt install -y element-desktop' ;;
    threema) flatpak_install "ch.threema.threema-desktop" ;;
    joplin) flatpak_install "net.cozic.joplin_desktop" ;;
    proton-pass) run_term 'cd /tmp && curl -fLO https://proton.me/download/PassDesktop/linux/x64/ProtonPass.deb && sudo apt install -y ./ProtonPass.deb' ;;
    proton-vpn) run_term 'cd /tmp && curl -fLO https://repo.protonvpn.com/debian/dists/stable/main/binary-all/protonvpn-stable-release_1.0.8_all.deb && sudo apt install -y ./protonvpn-stable-release_1.0.8_all.deb && sudo apt update && sudo apt install -y proton-vpn-gnome-desktop' ;;
    mullvad) run_term 'sudo apt update && sudo apt install -y curl && sudo curl -fsSLo /usr/share/keyrings/mullvad-keyring.asc https://repository.mullvad.net/deb/mullvad-keyring.asc && echo "deb [signed-by=/usr/share/keyrings/mullvad-keyring.asc arch=$(dpkg --print-architecture)] https://repository.mullvad.net/deb/stable stable main" | sudo tee /etc/apt/sources.list.d/mullvad.list >/dev/null && sudo apt update && sudo apt install -y mullvad-vpn' ;;
    deepl) "$HOME/.local/bin/tucniak-webapp.sh" add "DeepL" https://www.deepl.com/translator ;;
    le-chat) "$HOME/.local/bin/tucniak-webapp.sh" add "Le Chat" https://chat.mistral.ai ;;
    qobuz) "$HOME/.local/bin/tucniak-webapp.sh" add "Qobuz" https://play.qobuz.com ;;
    deezer) "$HOME/.local/bin/tucniak-webapp.sh" add "Deezer" https://www.deezer.com ;;
    mastodon) flatpak_install "dev.geopjr.Tuba" ;;
    peertube) "$HOME/.local/bin/tucniak-webapp.sh" add "PeerTube" https://joinpeertube.org ;;
  esac
}

euro_bundle() {
  case "$L" in
    en) ET="European services"; EX="Optional European apps and services. Nothing installs without your choice." ;;
    cs) ET="Evropské služby"; EX="Volitelné evropské aplikace a služby. Nic se neinstaluje bez vašeho výběru." ;;
    de) ET="Europäische Dienste"; EX="Optionale europäische Apps und Dienste. Nichts installiert sich ohne Auswahl." ;;
    pl) ET="Europejskie usługi"; EX="Opcjonalne europejskie aplikacje i usługi. Nic nie instaluje się bez wyboru." ;;
    hu) ET="Európai szolgáltatások"; EX="Opcionális európai alkalmazások és szolgáltatások. Semmi nem települ választás nélkül." ;;
    uk) ET="Європейські служби"; EX="Необов'язкові європейські застосунки та служби. Нічого не встановлюється без вибору." ;;
    fr) ET="Services européens"; EX="Applications et services européens optionnels. Rien ne s'installe sans votre choix." ;;
    es) ET="Servicios europeos"; EX="Aplicaciones y servicios europeos opcionales. Nada se instala sin tu elección." ;;
    it) ET="Servizi europei"; EX="App e servizi europei opzionali. Niente si installa senza la tua scelta." ;;
    nl) ET="Europese diensten"; EX="Optionele Europese apps en diensten. Niets installeert zonder jouw keuze." ;;
    pt) ET="Serviços europeus"; EX="Aplicações e serviços europeus opcionais. Nada se instala sem a sua escolha." ;;
    ro) ET="Servicii europene"; EX="Aplicații și servicii europene opționale. Nimic nu se instalează fără alegerea ta." ;;
    hr) ET="Europske usluge"; EX="Neobavezne europske aplikacije i usluge. Ništa se ne instalira bez tvog odabira." ;;
    sl) ET="Evropske storitve"; EX="Izbirne evropske aplikacije in storitve. Nič se ne namesti brez vaše izbire." ;;
    bg) ET="Европейски услуги"; EX="Незадължителни европейски приложения и услуги. Нищо не се инсталира без вашия избор." ;;
    sr) ET="Evropske usluge"; EX="Opcione evropske aplikacije i usluge. Ništa se ne instalira bez vašeg izbora." ;;
    el) ET="Ευρωπαϊκές υπηρεσίες"; EX="Προαιρετικές ευρωπαϊκές εφαρμογές και υπηρεσίες. Τίποτα δεν εγκαθίσταται χωρίς την επιλογή σας." ;;
    sv) ET="Europeiska tjänster"; EX="Valfria europeiska appar och tjänster. Inget installeras utan ditt val." ;;
    da) ET="Europæiske tjenester"; EX="Valgfri europæiske apps og tjenester. Intet installeres uden dit valg." ;;
    fi) ET="Eurooppalaiset palvelut"; EX="Valinnaiset eurooppalaiset sovellukset ja palvelut. Mikään ei asennu ilman valintaasi." ;;
    nb) ET="Europeiske tjenester"; EX="Valgfrie europeiske apper og tjenester. Ingenting installeres uten ditt valg." ;;
    lt) ET="Europos paslaugos"; EX="Pasirenkamos Europos programos ir paslaugos. Nieko neįdiegiama be jūsų pasirinkimo." ;;
    lv) ET="Eiropas pakalpojumi"; EX="Izvēles Eiropas lietotnes un pakalpojumi. Nekas neinstalējas bez jūsu izvēles." ;;
    et) ET="Euroopa teenused"; EX="Valikulised Euroopa rakendused ja teenused. Midagi ei installi ilma sinu valikuta." ;;
    ga) ET="Seirbhísí Eorpacha"; EX="Feidhmchláir agus seirbhísí Eorpacha roghnacha. Ní shuiteáiltear aon rud gan do rogha." ;;
    mt) ET="Servizzi Ewropej"; EX="Applikazzjonijiet u servizzi Ewropej mhux obbligatorji. Xejn ma jiġi installat mingħajr l-għażla tiegħek." ;;
    *) ET="Európske služby"; EX="Voliteľné európske aplikácie a služby. Nič sa neinštaluje bez tvojho výberu." ;;
  esac
  if command -v zenity >/dev/null 2>&1; then
    sel=$(zenity --list --checklist --title "$ET" --text "$EX" \
      --width 680 --height 560 --hide-column=2 --column "" --column "ID" --column "Služba" --column "Pôvod / cesta" \
      FALSE "vivaldi" "Vivaldi" "Nórsko, oficiálny APT repozitár" \
      FALSE "proton-mail" "Proton Mail" "Švajčiarsko, oficiálny .deb (beta)" \
      FALSE "proton-drive" "Proton Drive" "Švajčiarsko, web appka (bez Linux GUI)" \
      FALSE "tuta" "Tuta Mail" "Nemecko, Flatpak" \
      FALSE "collabora" "Collabora Office" "Spojené kráľovstvo, Flatpak" \
      FALSE "organic-maps" "Organic Maps" "Estónsko, Flatpak" \
      FALSE "osmand" "OsmAnd" "Holandsko, web appka (mapa)" \
      FALSE "element" "Element" "Spojené kráľovstvo, oficiálny APT repozitár" \
      FALSE "threema" "Threema" "Švajčiarsko, Flatpak (beta)" \
      FALSE "joplin" "Joplin" "Francúzsko, Flatpak" \
      FALSE "proton-pass" "Proton Pass" "Švajčiarsko, oficiálny .deb" \
      FALSE "proton-vpn" "Proton VPN" "Švajčiarsko, oficiálny APT repozitár" \
      FALSE "mullvad" "Mullvad VPN" "Švédsko, oficiálny APT repozitár" \
      FALSE "deepl" "DeepL" "Nemecko, web appka" \
      FALSE "le-chat" "Le Chat (Mistral)" "Francúzsko, web appka" \
      FALSE "qobuz" "Qobuz" "Francúzsko, web appka" \
      FALSE "deezer" "Deezer" "Francúzsko, web appka" \
      FALSE "mastodon" "Mastodon (Tuba)" "Nemecko, Flatpak klient" \
      FALSE "peertube" "PeerTube" "Francúzsko, web appka" 2>/dev/null) || return 0
    [ -n "$sel" ] || return 0
    oldIFS=$IFS; IFS='|'
    for b in $sel; do IFS=$oldIFS; euro_install "$b"; IFS='|'; done
    IFS=$oldIFS
  else
    b=$(printf '%s\n' vivaldi proton-mail proton-drive tuta collabora organic-maps osmand element threema joplin proton-pass proton-vpn mullvad deepl le-chat qobuz deezer mastodon peertube \
        | fuzzel --dmenu --prompt "$ET: " --width 60 --lines 19)
    [ -n "$b" ] && euro_install "$b"
  fi
}

bundle() {
  case "$1" in
    kancelaria-libreoffice) apt_install "libreoffice libreoffice-l10n-$L10N $HUN" ;;
    kancelaria-onlyoffice) flatpak_install "org.onlyoffice.desktopeditors" ;;
    tvorba) apt_install "gimp krita inkscape blender kdenlive obs-studio audacity" ;;
    hry) apt_install "lutris retroarch gamescope moonlight-qt" ;;
    vyvoj) apt_install "git build-essential neovim tmux distrobox podman" ;;
    komunikacia) apt_install "thunderbird thunderbird-l10n-$TB" ;;
    komunikacia-irc) "$HOME/.local/bin/tucniak-irc.sh" >/dev/null 2>&1 & ;;
    komunikacia-signal) flatpak_install "org.signal.Signal" ;;
    komunikacia-obsidian) flatpak_install "md.obsidian.Obsidian" ;;
    virtualizacia) apt_install "virt-manager qemu-system-x86 libvirt-daemon-system" ;;
    europske) euro_bundle ;;
  esac
}

if [ -n "$1" ]; then bundle "$1"; exit 0; fi

# vyber balickov: zenity checklist, zalozne fuzzel
if command -v zenity >/dev/null 2>&1; then
  case "$L" in
    en) TITLE="Optional app bundles"; TEXT="Pick what to install. Nothing installs without your choice." ;;
    cs) TITLE="Volitelné balíčky aplikací"; TEXT="Vyberte, co nainstalovat. Nic se neinstaluje bez vašeho výběru." ;;
    de) TITLE="Optionale App-Pakete"; TEXT="Wählen, was installiert wird. Nichts installiert sich ohne Auswahl." ;;
    pl) TITLE="Opcjonalne pakiety aplikacji"; TEXT="Wybierz, co zainstalować. Nic nie instaluje się bez wyboru." ;;
    hu) TITLE="Opcionális alkalmazáscsomagok"; TEXT="Válaszd ki, mit telepítsünk. Semmi nem települ választás nélkül." ;;
    uk) TITLE="Необов'язкові пакети застосунків"; TEXT="Виберіть, що встановити. Нічого не встановлюється без вибору." ;;
    fr) TITLE="Paquets d'applications optionnels"; TEXT="Choisissez quoi installer. Rien ne s'installe sans votre choix." ;;
    es) TITLE="Paquetes de aplicaciones opcionales"; TEXT="Elige qué instalar. Nada se instala sin tu elección." ;;
    it) TITLE="Pacchetti di applicazioni opzionali"; TEXT="Scegli cosa installare. Niente si installa senza la tua scelta." ;;
    nl) TITLE="Optionele appbundels"; TEXT="Kies wat je wilt installeren. Niets installeert zonder jouw keuze." ;;
    pt) TITLE="Pacotes de aplicações opcionais"; TEXT="Escolha o que instalar. Nada se instala sem a sua escolha." ;;
    ro) TITLE="Pachete opționale de aplicații"; TEXT="Alege ce să instalezi. Nimic nu se instalează fără alegerea ta." ;;
    hr) TITLE="Neobavezni paketi aplikacija"; TEXT="Odaberi što instalirati. Ništa se ne instalira bez tvog odabira." ;;
    sl) TITLE="Izbirni svežnji aplikacij"; TEXT="Izberite, kaj želite namestiti. Nič se ne namesti brez vaše izbire." ;;
    bg) TITLE="Незадължителни комплекти приложения"; TEXT="Изберете какво да инсталирате. Нищо не се инсталира без вашия избор." ;;
    sr) TITLE="Opcioni paketi aplikacija"; TEXT="Izaberite šta da instalirate. Ništa se ne instalira bez vašeg izbora." ;;
    el) TITLE="Προαιρετικά πακέτα εφαρμογών"; TEXT="Επιλέξτε τι να εγκαταστήσετε. Τίποτα δεν εγκαθίσταται χωρίς την επιλογή σας." ;;
    sv) TITLE="Valfria appaket"; TEXT="Välj vad som ska installeras. Inget installeras utan ditt val." ;;
    da) TITLE="Valgfri app-pakker"; TEXT="Vælg, hvad der skal installeres. Intet installeres uden dit valg." ;;
    fi) TITLE="Valinnaiset sovelluspaketit"; TEXT="Valitse, mitä asennetaan. Mikään ei asennu ilman valintaasi." ;;
    nb) TITLE="Valgfrie app-pakker"; TEXT="Velg hva som skal installeres. Ingenting installeres uten ditt valg." ;;
    lt) TITLE="Pasirenkami programų paketai"; TEXT="Pasirinkite, ką įdiegti. Nieko neįdiegiama be jūsų pasirinkimo." ;;
    lv) TITLE="Izvēles lietotņu pakotnes"; TEXT="Izvēlieties, ko instalēt. Nekas neinstalējas bez jūsu izvēles." ;;
    et) TITLE="Valikulised rakendusepaketid"; TEXT="Vali, mida installida. Midagi ei installi ilma sinu valikuta." ;;
    ga) TITLE="Bearta roghnacha feidhmchlár"; TEXT="Roghnaigh cad atá le suiteáil. Ní shuiteáiltear aon rud gan do rogha." ;;
    mt) TITLE="Pakketti ta' applikazzjonijiet mhux obbligatorji"; TEXT="Agħżel x'tinstalla. Xejn ma jiġi installat mingħajr l-għażla tiegħek." ;;
    *) TITLE="Voliteľné balíčky aplikácií"; TEXT="Vyber, čo nainštalovať. Nič sa neinštaluje bez tvojho výberu." ;;
  esac
  sel=$(zenity --list --checklist --title "$TITLE" --text "$TEXT" \
    --width 620 --height 420 --hide-column=2 --column "" --column "ID" --column "Balíček" --column "Veľkosť" \
    FALSE "kancelaria-libreoffice" "Kancelária LibreOffice" "~800 MB" \
    FALSE "kancelaria-onlyoffice" "Kancelária OnlyOffice" "~400 MB, Flatpak" \
    FALSE "tvorba" "Tvorba" "GIMP, Krita, Inkscape, Blender, Kdenlive, OBS, Audacity" \
    FALSE "hry" "Hry" "Lutris, RetroArch, Gamescope, Moonlight" \
    FALSE "vyvoj" "Vývoj" "git, build-essential, Neovim, Tmux, Distrobox, Podman" \
    FALSE "komunikacia" "Komunikácia" "Thunderbird" \
    FALSE "komunikacia-irc" "IRC Halloy" "Halloy IRC #tucniak, Flatpak" \
    FALSE "komunikacia-signal" "Signal" "Signal, Flatpak" \
    FALSE "komunikacia-obsidian" "Obsidian" "Obsidian, Flatpak" \
    FALSE "virtualizacia" "Virtualizácia" "virt-manager, QEMU" \
    FALSE "europske" "Európske služby" "Vivaldi, Proton, Tuta, Element, Mullvad..." 2>/dev/null) || exit 0
  [ -n "$sel" ] || exit 0
  oldIFS=$IFS; IFS='|'
  for b in $sel; do IFS=$oldIFS; bundle "$b"; IFS='|'; done
  IFS=$oldIFS
else
  b=$(printf '%s\n' kancelaria-libreoffice kancelaria-onlyoffice tvorba hry vyvoj \
      komunikacia komunikacia-irc komunikacia-signal komunikacia-obsidian virtualizacia europske \
      | fuzzel --dmenu --prompt "tucniaK.: " --width 60 --lines 10)
  [ -n "$b" ] && bundle "$b"
fi
