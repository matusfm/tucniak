#!/bin/sh
# SPDX-License-Identifier: MIT
# Copyright (c) 2026-2027 Matúš Kačmár
# Privítanie pri prvom boote, --force zobrazí vždy. Jazyk podľa ~/.config/tucniak/lang.
FLAG="$HOME/.config/tucniak/welcomed"
mkdir -p "$HOME/.config/tucniak"
if [ "$1" != "--force" ] && [ -f "$FLAG" ]; then exit 0; fi
[ "$1" = "--force" ] || touch "$FLAG"
L=$(cat "$HOME/.config/tucniak/lang" 2>/dev/null || echo sk)
# title|tagline|shortcuts|terminal|files|lock|website|whatsnew|bundles1|bundles2|prompt
case "$L" in
  en) S="Welcome to tucniaK.|Debian + Hyprland for people used to Debian.|keyboard shortcuts|terminal|files|lock screen|Website|What is new|Optional app bundles: office, creation, games, development,|communication, virtualization. Nothing installs on its own.|Press b for bundles, Enter closes..." ;;
  cs) S="Vítejte v tucniaK.|Debian + Hyprland pro lidi zvyklé na Debian.|klávesové zkratky|terminál|soubory|zamknout obrazovku|Stránka|Co je nového|Volitelné balíčky aplikací: kancelář, tvorba, hry, vývoj,|komunikace, virtualizace. Nic se neinstaluje samo.|Stiskněte b pro balíčky, Enter zavře..." ;;
  de) S="Willkommen bei tucniaK.|Debian + Hyprland für Leute, die Debian kennen.|Tastaturkürzel|Terminal|Dateien|Bildschirm sperren|Webseite|Was ist neu|Optionale App-Pakete: Büro, Kreativ, Spiele, Entwicklung,|Kommunikation, Virtualisierung. Nichts installiert sich von selbst.|b für Pakete drücken, Enter schließt..." ;;
  pl) S="Witaj w tucniaK.|Debian + Hyprland dla osób przyzwyczajonych do Debiana.|skróty klawiszowe|terminal|pliki|zablokuj ekran|Strona|Co nowego|Opcjonalne pakiety aplikacji: biuro, twórczość, gry, rozwój,|komunikacja, wirtualizacja. Nic nie instaluje się samo.|Naciśnij b dla pakietów, Enter zamyka..." ;;
  hu) S="Üdvözöl a tucniaK.|Debian + Hyprland azoknak, akik ismerik a Debiant.|billentyűparancsok|terminál|fájlok|képernyő zárolása|Weboldal|Újdonságok|Opcionális alkalmazáscsomagok: iroda, alkotás, játékok, fejlesztés,|kommunikáció, virtualizáció. Semmi nem települ magától.|Nyomd meg a b-t a csomagokhoz, Enter bezár..." ;;
  uk) S="Ласкаво просимо до tucniaK.|Debian + Hyprland для людей, звиклих до Debian.|клавіатурні скорочення|термінал|файли|заблокувати екран|Сторінка|Що нового|Необов'язкові пакети застосунків: офіс, творчість, ігри, розробка,|комунікація, віртуалізація. Нічого не встановлюється само.|Натисніть b для пакетів, Enter закриває..." ;;
  fr) S="Bienvenue dans tucniaK.|Debian + Hyprland pour les personnes habituées à Debian.|raccourcis clavier|terminal|fichiers|verrouiller l'écran|Site web|Nouveautés|Paquets d'applications optionnels : bureautique, création, jeux, développement,|communication, virtualisation. Rien ne s'installe tout seul.|Appuyez sur b pour les paquets, Entrée ferme..." ;;
  es) S="Bienvenido a tucniaK.|Debian + Hyprland para personas acostumbradas a Debian.|atajos de teclado|terminal|archivos|bloquear pantalla|Página web|Novedades|Paquetes de aplicaciones opcionales: oficina, creación, juegos, desarrollo,|comunicación, virtualización. Nada se instala solo.|Pulsa b para paquetes, Enter cierra..." ;;
  it) S="Benvenuto in tucniaK.|Debian + Hyprland per chi conosce Debian.|scorciatoie da tastiera|terminale|file|blocca schermo|Sito web|Novità|Pacchetti di applicazioni opzionali: ufficio, creazione, giochi, sviluppo,|comunicazione, virtualizzazione. Niente si installa da solo.|Premi b per i pacchetti, Invio chiude..." ;;
  nl) S="Welkom bij tucniaK.|Debian + Hyprland voor mensen die aan Debian gewend zijn.|sneltoetsen|terminal|bestanden|scherm vergrendelen|Website|Wat is nieuw|Optionele appbundels: kantoor, creatie, games, ontwikkeling,|communicatie, virtualisatie. Niets installeert vanzelf.|Druk op b voor bundels, Enter sluit..." ;;
  pt) S="Bem-vindo ao tucniaK.|Debian + Hyprland para quem está habituado ao Debian.|atalhos de teclado|terminal|ficheiros|bloquear ecrã|Site|O que há de novo|Pacotes de aplicações opcionais: escritório, criação, jogos, desenvolvimento,|comunicação, virtualização. Nada se instala sozinho.|Prima b para pacotes, Enter fecha..." ;;
  ro) S="Bun venit în tucniaK.|Debian + Hyprland pentru oameni obișnuiți cu Debian.|scurtături de tastatură|terminal|fișiere|blochează ecranul|Site web|Ce este nou|Pachete opționale de aplicații: birou, creație, jocuri, dezvoltare,|comunicare, virtualizare. Nimic nu se instalează singur.|Apasă b pentru pachete, Enter închide..." ;;
  hr) S="Dobrodošli u tucniaK.|Debian + Hyprland za ljude navikle na Debian.|tipkovnički prečaci|terminal|datoteke|zaključaj zaslon|Web stranica|Što je novo|Neobavezni paketi aplikacija: ured, stvaranje, igre, razvoj,|komunikacija, virtualizacija. Ništa se ne instalira samo.|Pritisni b za pakete, Enter zatvara..." ;;
  sl) S="Dobrodošli v tucniaK.|Debian + Hyprland za ljudi, vajene Debiana.|bližnjice na tipkovnici|terminal|datoteke|zaklep zaslona|Spletna stran|Kaj je novega|Izbirni svežnji aplikacij: pisarna, ustvarjanje, igre, razvoj,|komunikacija, virtualizacija. Nič se ne namesti samo od sebe.|Pritisnite b za svežnje, Enter zapre..." ;;
  bg) S="Добре дошли в tucniaK.|Debian + Hyprland за хора, свикнали с Debian.|клавишни комбинации|терминал|файлове|заключване на екрана|Уебсайт|Какво е новото|Незадължителни комплекти приложения: офис, творчество, игри, разработка,|комуникация, виртуализация. Нищо не се инсталира само.|Натиснете b за комплекти, Enter затваря..." ;;
  sr) S="Dobrodošli u tucniaK.|Debian + Hyprland za ljude navikle na Debian.|prečice na tastaturi|terminal|datoteke|zaključaj ekran|Veb sajt|Šta je novo|Opcioni paketi aplikacija: kancelarija, stvaranje, igre, razvoj,|komunikacija, virtualizacija. Ništa se ne instalira samo od sebe.|Pritisnite b za pakete, Enter zatvara..." ;;
  el) S="Καλώς ήρθατε στο tucniaK.|Debian + Hyprland για ανθρώπους συνηθισμένους στο Debian.|συντομεύσεις πληκτρολογίου|τερματικό|αρχεία|κλείδωμα οθόνης|Ιστότοπος|Τι νέο υπάρχει|Προαιρετικά πακέτα εφαρμογών: γραφείο, δημιουργία, παιχνίδια, ανάπτυξη,|επικοινωνία, εικονικοποίηση. Τίποτα δεν εγκαθίσταται μόνο του.|Πατήστε b για πακέτα, το Enter κλείνει..." ;;
  sv) S="Välkommen till tucniaK.|Debian + Hyprland för personer som är vana vid Debian.|tangentbordsgenvägar|terminal|filer|lås skärmen|Webbplats|Vad är nytt|Valfria appaket: kontor, skapande, spel, utveckling,|kommunikation, virtualisering. Inget installeras av sig självt.|Tryck på b för paket, Enter stänger..." ;;
  da) S="Velkommen til tucniaK.|Debian + Hyprland til folk, der er vant til Debian.|tastaturgenveje|terminal|filer|lås skærmen|Websted|Hvad er nyt|Valgfri app-pakker: kontor, skabelse, spil, udvikling,|kommunikation, virtualisering. Intet installeres af sig selv.|Tryk på b for pakker, Enter lukker..." ;;
  fi) S="Tervetuloa tucniaK.|Debian + Hyprland Debianin käyttäjille.|pikanäppäimet|pääte|tiedostot|lukitse näyttö|Verkkosivusto|Mitä uutta|Valinnaiset sovelluspaketit: toimisto, luominen, pelit, kehitys,|viestintä, virtualisointi. Mikään ei asennu itsestään.|Paina b paketteja varten, Enter sulkee..." ;;
  nb) S="Velkommen til tucniaK.|Debian + Hyprland for folk som er vant til Debian.|hurtigtaster|terminal|filer|lås skjermen|Nettside|Hva er nytt|Valgfrie app-pakker: kontor, kreativt, spill, utvikling,|kommunikasjon, virtualisering. Ingenting installeres av seg selv.|Trykk b for pakker, Enter lukker..." ;;
  lt) S="Sveiki atvykę į tucniaK.|Debian + Hyprland žmonėms, įpratusiems prie Debian.|spartieji klavišai|terminalas|failai|užrakinti ekraną|Tinklalapis|Kas naujo|Pasirenkami programų paketai: biuras, kūryba, žaidimai, kūrimas,|komunikacija, virtualizacija. Nieko neįdiegiama savaime.|Paspauskite b paketams, Enter uždaro..." ;;
  lv) S="Laipni lūdzam tucniaK.|Debian + Hyprland cilvēkiem, kuri pieraduši pie Debian.|īsinājumtaustiņi|terminālis|faili|bloķēt ekrānu|Tīmekļa vietne|Kas jauns|Izvēles lietotņu pakotnes: birojs, radošais darbs, spēles, izstrāde,|saziņa, virtualizācija. Nekas neinstalējas pats.|Nospiediet b pakotnēm, Enter aizver..." ;;
  et) S="Tere tulemast tucniaK.-i|Debian + Hyprland neile, kes on Debianiga harjunud.|kiirklahvid|terminal|failid|ekraani lukustamine|Veebileht|Mis on uut|Valikulised rakendusepaketid: kontor, loomine, mängud, arendus,|suhtlus, virtualiseerimine. Midagi ei installi ennast ise.|Vajuta b pakettide jaoks, Enter sulgeb..." ;;
  ga) S="Fáilte go tucniaK.|Debian + Hyprland do dhaoine a bhfuil taithí acu ar Debian.|aicearraí méarchláir|teirminéal|comhaid|scáileán a ghlasáil|Suíomh gréasáin|Cad atá nua|Bearta roghnacha feidhmchlár: oifig, cruthú, cluichí, forbairt,|cumarsáid, fíorúlú. Ní shuiteáiltear aon rud leis féin.|Brúigh b le haghaidh beart, dúnann Enter..." ;;
  mt) S="Merħba f'tucniaK.|Debian + Hyprland għal nies imdorrija b'Debian.|shortcuts tat-tastiera|terminal|fajls|aqfel l-iskrin|Sit web|X'hemm ġdid|Pakketti ta' applikazzjonijiet mhux obbligatorji: uffiċċju, kreazzjoni, logħob, żvilupp,|komunikazzjoni, virtwalizzazzjoni. Xejn ma jiġi installat waħdu.|Agħfas b għall-pakketti, Enter jagħlaq..." ;;
  *)  S="Vitaj v tucniaK.|Debian + Hyprland pre ľudí zvyknutých na Debian.|klávesové skratky|terminál|súbory|zamknúť obrazovku|Stránka|Čo je nové|Voliteľné balíčky aplikácií: kancelária, tvorba, hry, vývoj,|komunikácia, virtualizácia. Nič sa neinštaluje samo.|Stlač b pre balíčky, Enter zatvorí..." ;;
esac
TITLE=$(printf '%s' "$S" | cut -d'|' -f1)
TAGLINE=$(printf '%s' "$S" | cut -d'|' -f2)
T_SHORT=$(printf '%s' "$S" | cut -d'|' -f3)
T_TERM=$(printf '%s' "$S" | cut -d'|' -f4)
T_FILES=$(printf '%s' "$S" | cut -d'|' -f5)
T_LOCK=$(printf '%s' "$S" | cut -d'|' -f6)
T_WEB=$(printf '%s' "$S" | cut -d'|' -f7)
T_NEW=$(printf '%s' "$S" | cut -d'|' -f8)
T_B1=$(printf '%s' "$S" | cut -d'|' -f9)
T_B2=$(printf '%s' "$S" | cut -d'|' -f10)
T_PROMPT=$(printf '%s' "$S" | cut -d'|' -f11)
if [ "$L" = sk ]; then CHANGELOG="/usr/share/tucniak/CHANGELOG.md"
else CHANGELOG="/usr/share/tucniak/CHANGELOG.en.md"; fi
[ -f "$CHANGELOG" ] || CHANGELOG="/usr/share/tucniak/CHANGELOG.md"
export TITLE TAGLINE T_SHORT T_TERM T_FILES T_LOCK T_WEB T_NEW T_B1 T_B2 T_PROMPT CHANGELOG
exec foot --title "$TITLE" sh -c '
clear
echo "  tucniaK."
echo "  $TAGLINE"
echo
echo "  Super          menu"
echo "  Super+K        $T_SHORT"
echo "  Super+Enter    $T_TERM"
echo "  Super+B        Brave Origin"
echo "  Super+E        $T_FILES"
echo "  Super+L        $T_LOCK"
echo
echo "  $T_WEB: https://kacmar.online/tucniak"
echo
echo "  $T_NEW:"
sed -n "1,25p" "$CHANGELOG" 2>/dev/null || sed -n "1,25p" "$HOME/CHANGELOG.md" 2>/dev/null
echo
echo
echo "  $T_B1"
echo "  $T_B2"
read -p "$T_PROMPT" x
[ "$x" = b ] && "$HOME/.local/bin/tucniak-bundles.sh"'
