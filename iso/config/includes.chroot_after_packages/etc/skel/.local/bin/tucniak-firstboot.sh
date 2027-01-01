#!/bin/sh
# SPDX-License-Identifier: MIT
# Copyright (c) 2026-2027 Matúš Kačmár
# tucniaK. prvý boot sprievodca: jazyk, wifi, klávesnica, časové pásmo
# Účet a heslo rieši Calamares pri inštalácii, tu len doladenie po prvom prihlásení.
grep -q "boot=live" /proc/cmdline 2>/dev/null && [ "$1" != "--force" ] && exit 0
FLAG="$HOME/.config/tucniak/firstboot-done"
[ -f "$FLAG" ] && [ "$1" != "--force" ] && exit 0
mkdir -p "$HOME/.config/tucniak"
LANGSEL=$(cat "$HOME/.config/tucniak/lang" 2>/dev/null || echo sk)

if command -v zenity >/dev/null 2>&1; then
  # jazyk ako prvá voľba, zvyšok sprievodcu už v ňom
  choice=$(printf 'Slovenčina\nEnglish\nČeština\nDeutsch\nPolski\nMagyar\nУкраїнська\nFrançais\nEspañol\nItaliano\nNederlands\nPortuguês\nRomână\nHrvatski\nSlovenščina\nБългарски\nSrpski\nΕλληνικά\nSvenska\nDansk\nSuomi\nNorsk bokmål\nLietuvių\nLatviešu\nEesti\nGaeilge\nMalti\n' | zenity --width=560 --height=700 --list --title="tucniaK." --column="Jazyk / Language" 2>/dev/null)
  case "$choice" in
    English) LANGSEL=en ;; Čeština) LANGSEL=cs ;; Deutsch) LANGSEL=de ;;
    Polski) LANGSEL=pl ;; Magyar) LANGSEL=hu ;; Українська) LANGSEL=uk ;;
    Français) LANGSEL=fr ;; Español) LANGSEL=es ;; Italiano) LANGSEL=it ;;
    Nederlands) LANGSEL=nl ;; Português) LANGSEL=pt ;; Română) LANGSEL=ro ;; Hrvatski) LANGSEL=hr ;; Slovenščina) LANGSEL=sl ;; Български) LANGSEL=bg ;; Srpski) LANGSEL=sr ;; Ελληνικά) LANGSEL=el ;;
    Svenska) LANGSEL=sv ;; Dansk) LANGSEL=da ;; Suomi) LANGSEL=fi ;; Norsk\ bokmål) LANGSEL=nb ;; Lietuvių) LANGSEL=lt ;; Latviešu) LANGSEL=lv ;; Eesti) LANGSEL=et ;; Gaeilge) LANGSEL=ga ;; Malti) LANGSEL=mt ;;
    Slovenčina) LANGSEL=sk ;;
  esac
  "$HOME/.local/bin/tucniak-lang.sh" set "$LANGSEL" >/dev/null 2>&1 || echo "$LANGSEL" > "$HOME/.config/tucniak/lang"
  case "$LANGSEL" in
    en) WELCOME="Welcome to tucniaK.!\n\nWe will go through wifi, keyboard and time zone.\nSuper opens the menu, Super+K shortcuts."
        T_NET="Network"; T_KB="Keyboard"; T_LAYOUT="Layout"; T_TZ="Time zone"; T_ZONE="Zone"
        T_DONE="Done. The menu is Super+M, shortcuts Super+K.\nHave a nice day with the penguin."; KBDEF="us" ;;
    cs) WELCOME="Vítejte v tucniaK.!\n\nProjdem wifi, klávesnici a časové pásmo.\nSuper otevře menu, Super+K zkratky."
        T_NET="Síť"; T_KB="Klávesnice"; T_LAYOUT="Rozložení"; T_TZ="Časové pásmo"; T_ZONE="Pásmo"
        T_DONE="Hotovo. Menu je Super+M, zkratky Super+K.\nHezký den s tučňákem."; KBDEF="cz" ;;
    de) WELCOME="Willkommen bei tucniaK.!\n\nWir gehen WLAN, Tastatur und Zeitzone durch.\nSuper öffnet das Menü, Super+K die Kürzel."
        T_NET="Netzwerk"; T_KB="Tastatur"; T_LAYOUT="Layout"; T_TZ="Zeitzone"; T_ZONE="Zone"
        T_DONE="Fertig. Das Menü ist Super, Kürzel Super+K.\nEinen schönen Tag mit dem Pinguin."; KBDEF="de" ;;
    pl) WELCOME="Witaj w tucniaK.!\n\nPrzejdziemy wifi, klawiaturę i strefę czasową.\nSuper otwiera menu, Super+K skróty."
        T_NET="Sieć"; T_KB="Klawiatura"; T_LAYOUT="Układ"; T_TZ="Strefa czasowa"; T_ZONE="Strefa"
        T_DONE="Gotowe. Menu to Super, skróty Super+K.\nMiłego dnia z pingwinem."; KBDEF="pl" ;;
    hu) WELCOME="Üdvözöl a tucniaK.!\n\nVégigmegyünk a wifin, billentyűzeten és időzónán.\nA Super+M nyitja a menüt, Super+K a parancsokat."
        T_NET="Hálózat"; T_KB="Billentyűzet"; T_LAYOUT="Kiosztás"; T_TZ="Időzóna"; T_ZONE="Zóna"
        T_DONE="Kész. A menü a Super, parancsok Super+K.\nSzép napot a pingvinnel."; KBDEF="hu" ;;
    uk) WELCOME="Ласкаво просимо до tucniaK.!\n\nПройдемо wifi, клавіатуру і часовий пояс.\nSuper відкриває меню, Super+K скорочення."
        T_NET="Мережа"; T_KB="Клавіатура"; T_LAYOUT="Розкладка"; T_TZ="Часовий пояс"; T_ZONE="Пояс"
        T_DONE="Готово. Меню це Super, скорочення Super+K.\nГарного дня з пінгвіном."; KBDEF="ua" ;;
    fr) WELCOME="Bienvenue dans tucniaK. !\n\nNous allons passer en revue le wifi, le clavier et le fuseau horaire.\nSuper ouvre le menu, Super+K les raccourcis."
        T_NET="Réseau"; T_KB="Clavier"; T_LAYOUT="Disposition"; T_TZ="Fuseau horaire"; T_ZONE="Fuseau"
        T_DONE="Terminé. Le menu est Super, raccourcis Super+K.\nBonne journée avec le manchot."; KBDEF="fr" ;;
    es) WELCOME="¡Bienvenido a tucniaK.!\n\nRevisaremos wifi, teclado y zona horaria.\nSuper abre el menú, Super+K los atajos."
        T_NET="Red"; T_KB="Teclado"; T_LAYOUT="Distribución"; T_TZ="Zona horaria"; T_ZONE="Zona"
        T_DONE="Listo. El menú es Super, atajos Super+K.\nQue tengas un buen día con el pingüino."; KBDEF="es" ;;
    it) WELCOME="Benvenuto in tucniaK.!\n\nPasseremo in rassegna wifi, tastiera e fuso orario.\nSuper apre il menu, Super+K le scorciatoie."
        T_NET="Rete"; T_KB="Tastiera"; T_LAYOUT="Layout"; T_TZ="Fuso orario"; T_ZONE="Fuso"
        T_DONE="Fatto. Il menu è Super, scorciatoie Super+K.\nBuona giornata con il pinguino."; KBDEF="it" ;;
    nl) WELCOME="Welkom bij tucniaK.!\n\nWe gaan wifi, toetsenbord en tijdzone instellen.\nSuper opent het menu, Super+K sneltoetsen."
        T_NET="Netwerk"; T_KB="Toetsenbord"; T_LAYOUT="Indeling"; T_TZ="Tijdzone"; T_ZONE="Zone"
        T_DONE="Klaar. Het menu is Super, sneltoetsen Super+K.\nFijne dag met de pinguïn."; KBDEF="nl" ;;
    pt) WELCOME="Bem-vindo ao tucniaK.!\n\nVamos configurar wifi, teclado e fuso horário.\nSuper abre o menu, Super+K atalhos."
        T_NET="Rede"; T_KB="Teclado"; T_LAYOUT="Disposição"; T_TZ="Fuso horário"; T_ZONE="Zona"
        T_DONE="Pronto. O menu é Super, atalhos Super+K.\nTenha um bom dia com o pinguim."; KBDEF="pt" ;;
    ro) WELCOME="Bun venit în tucniaK.!\n\nVom parcurge wifi, tastatura și fusul orar.\nSuper deschide meniul, Super+K scurtăturile."
        T_NET="Rețea"; T_KB="Tastatură"; T_LAYOUT="Aranjament"; T_TZ="Fus orar"; T_ZONE="Zonă"
        T_DONE="Gata. Meniul este Super, scurtăturile Super+K.\nO zi frumoasă cu pinguinul."; KBDEF="ro" ;;
    hr) WELCOME="Dobrodošli u tucniaK.!\n\nProći ćemo wifi, tipkovnicu i vremensku zonu.\nSuper otvara izbornik, Super+K prečace."
        T_NET="Mreža"; T_KB="Tipkovnica"; T_LAYOUT="Raspored"; T_TZ="Vremenska zona"; T_ZONE="Zona"
        T_DONE="Gotovo. Izbornik je Super, prečaci Super+K.\nUgodan dan s pingvinom."; KBDEF="hr" ;;
    sl) WELCOME="Dobrodošli v tucniaK.!\n\nŠli bomo skozi wifi, tipkovnico in časovni pas.\nSuper odpre meni, Super+K bližnjice."
        T_NET="Omrežje"; T_KB="Tipkovnica"; T_LAYOUT="Postavitev"; T_TZ="Časovni pas"; T_ZONE="Območje"
        T_DONE="Končano. Meni je Super, bližnjice Super+K.\nLep dan s pingvinom."; KBDEF="si" ;;
    bg) WELCOME="Добре дошли в tucniaK.!\n\nЩе преминем през wifi, клавиатура и часова зона.\nSuper отваря менюто, Super+K клавишните комбинации."
        T_NET="Мрежа"; T_KB="Клавиатура"; T_LAYOUT="Подредба"; T_TZ="Часова зона"; T_ZONE="Зона"
        T_DONE="Готово. Менюто е Super, комбинациите Super+K.\nПриятен ден с пингвина."; KBDEF="bg" ;;
    sr) WELCOME="Dobrodošli u tucniaK.!\n\nProći ćemo kroz wifi, tastaturu i vremensku zonu.\nSuper otvara meni, Super+K prečice."
        T_NET="Mreža"; T_KB="Tastatura"; T_LAYOUT="Raspored"; T_TZ="Vremenska zona"; T_ZONE="Zona"
        T_DONE="Gotovo. Meni je Super, prečice Super+K.\nPrijatan dan uz pingvina."; KBDEF="rs" ;;
    el) WELCOME="Καλώς ήρθατε στο tucniaK.!\n\nΘα περάσουμε από wifi, πληκτρολόγιο και ζώνη ώρας.\nΤο Super+M ανοίγει το μενού, το Super+K τις συντομεύσεις."
        T_NET="Δίκτυο"; T_KB="Πληκτρολόγιο"; T_LAYOUT="Διάταξη"; T_TZ="Ζώνη ώρας"; T_ZONE="Ζώνη"
        T_DONE="Έτοιμο. Το μενού είναι Super, οι συντομεύσεις Super+K.\nΚαλή μέρα με τον πιγκουίνο."; KBDEF="gr" ;;
    sv) WELCOME="Välkommen till tucniaK.!\n\nVi går igenom wifi, tangentbord och tidszon.\nSuper öppnar menyn, Super+K genvägarna."
        T_NET="Nätverk"; T_KB="Tangentbord"; T_LAYOUT="Layout"; T_TZ="Tidszon"; T_ZONE="Zon"
        T_DONE="Klart. Menyn är Super, genvägar Super+K.\nHa en trevlig dag med pingvinen."; KBDEF="se" ;;
    da) WELCOME="Velkommen til tucniaK.!\n\nVi går igennem wifi, tastatur og tidszone.\nSuper åbner menuen, Super+K genvejene."
        T_NET="Netværk"; T_KB="Tastatur"; T_LAYOUT="Layout"; T_TZ="Tidszone"; T_ZONE="Zone"
        T_DONE="Færdig. Menuen er Super, genveje Super+K.\nHav en god dag med pingvinen."; KBDEF="dk" ;;
    fi) WELCOME="Tervetuloa tucniaK.!\n\nKäymme läpi wifin, näppäimistön ja aikavyöhykkeen.\nSuper avaa valikon, Super+K pikanäppäimet."
        T_NET="Verkko"; T_KB="Näppäimistö"; T_LAYOUT="Asettelu"; T_TZ="Aikavyöhyke"; T_ZONE="Vyöhyke"
        T_DONE="Valmista. Valikko on Super, pikanäppäimet Super+K.\nMukavaa päivää pingviinin kanssa."; KBDEF="fi" ;;
    nb) WELCOME="Velkommen til tucniaK.!\n\nVi går gjennom wifi, tastatur og tidssone.\nSuper åpner menyen, Super+K hurtigtastene."
        T_NET="Nettverk"; T_KB="Tastatur"; T_LAYOUT="Oppsett"; T_TZ="Tidssone"; T_ZONE="Sone"
        T_DONE="Ferdig. Menyen er Super, hurtigtaster Super+K.\nHa en fin dag med pingvinen."; KBDEF="no" ;;
    lt) WELCOME="Sveiki atvykę į tucniaK.!\n\nPeržiūrėsime wifi, klaviatūrą ir laiko juostą.\nSuper atidaro meniu, Super+K sparčiuosius klavišus."
        T_NET="Tinklas"; T_KB="Klaviatūra"; T_LAYOUT="Išdėstymas"; T_TZ="Laiko juosta"; T_ZONE="Juosta"
        T_DONE="Baigta. Meniu yra Super, spartieji klavišai Super+K.\nGeros dienos su pingvinu."; KBDEF="lt" ;;
    lv) WELCOME="Laipni lūdzam tucniaK.!\n\nIesim cauri wifi, tastatūrai un laika joslai.\nSuper atver izvēlni, Super+K īsinājumtaustiņus."
        T_NET="Tīkls"; T_KB="Tastatūra"; T_LAYOUT="Izkārtojums"; T_TZ="Laika josla"; T_ZONE="Josla"
        T_DONE="Gatavs. Izvēlne ir Super, īsinājumtaustiņi Super+K.\nJauku dienu ar pingvīnu."; KBDEF="lv" ;;
    et) WELCOME="Tere tulemast tucniaK.-i!\n\nLäbime wifi, klaviatuuri ja ajavööndi.\nSuper avab menüü, Super+K kiirklahvid."
        T_NET="Võrk"; T_KB="Klaviatuur"; T_LAYOUT="Paigutus"; T_TZ="Ajavöönd"; T_ZONE="Vöönd"
        T_DONE="Valmis. Menüü on Super, kiirklahvid Super+K.\nIlusat päeva pingviiniga."; KBDEF="ee" ;;
    ga) WELCOME="Fáilte go tucniaK.!\n\nRachaimid tríd an wifi, méarchlár agus crios ama.\nOsclaíonn Super an roghchlár, Super+K na haicearraí."
        T_NET="Líonra"; T_KB="Méarchlár"; T_LAYOUT="Leagan amach"; T_TZ="Crios ama"; T_ZONE="Crios"
        T_DONE="Déanta. Is é Super an roghchlár, aicearraí Super+K.\nLá maith agat leis an bpingin."; KBDEF="ie" ;;
    mt) WELCOME="Merħba f'tucniaK.!\n\nSe ngħaddu mill-wifi, tastiera u żona tal-ħin.\nSuper jiftaħ il-menu, Super+K is-shortcuts."
        T_NET="Netwerk"; T_KB="Tastiera"; T_LAYOUT="Tqassim"; T_TZ="Żona tal-ħin"; T_ZONE="Żona"
        T_DONE="Lest. Il-menu huwa Super, shortcuts Super+K.\nJum sabiħ mal-pingwinu."; KBDEF="mt" ;;
    *)  WELCOME="Vitaj v tucniaK.!\n\nPrejdeme wifi, klávesnicu a časové pásmo.\nSuper otvorí menu, Super+K skratky."
        T_NET="Sieť"; T_KB="Klávesnica"; T_LAYOUT="Rozloženie"; T_TZ="Časové pásmo"; T_ZONE="Pásmo"
        T_DONE="Hotovo. Menu je Super+M, skratky Super+K.\nPekný deň s tučniakom."; KBDEF="sk" ;;
  esac
  zenity --width=560 --height=300 --info --title="tucniaK." --text="$WELCOME" 2>/dev/null
  # wifi
  if command -v nmcli >/dev/null 2>&1; then
    ssid=$(nmcli -t -f SSID dev wifi list 2>/dev/null | sort -u | zenity --width=560 --height=380 --list --title="Wifi" --column="$T_NET" 2>/dev/null)
    if [ -n "$ssid" ]; then
      pass=$(zenity --width=560 --password --title="Wifi $ssid" 2>/dev/null)
      nmcli dev wifi connect "$ssid" password "$pass" >/dev/null 2>&1 || true
    fi
  fi
  kb=$(printf '%s\nsk\ncz\nus\nde\npl\nhu\nua\nfr\nes\nit\nnl\npt\nro\nhr\nsi\nbg\nrs\ngr\nse\ndk\nfi\nno\nlt\nlv\nee\nie\nmt\n' "$KBDEF" | awk '!seen[$0]++' | zenity --width=560 --height=420 --list --title="$T_KB" --column="$T_LAYOUT" 2>/dev/null)
  [ -n "$kb" ] && hyprctl keyword input:kb_layout "$kb" >/dev/null 2>&1 && \
    sed -i "s|kb_layout = .*|kb_layout = $kb|" "$HOME/.config/hypr/hyprland.conf" 2>/dev/null
  case "$LANGSEL" in
    en) TZDEF="Europe/London" ;;
    cs) TZDEF="Europe/Prague" ;;
    de) TZDEF="Europe/Berlin" ;;
    pl) TZDEF="Europe/Warsaw" ;;
    hu) TZDEF="Europe/Budapest" ;;
    uk) TZDEF="Europe/Kyiv" ;;
    fr) TZDEF="Europe/Paris" ;;
    es) TZDEF="Europe/Madrid" ;;
    it) TZDEF="Europe/Rome" ;;
    nl) TZDEF="Europe/Amsterdam" ;;
    pt) TZDEF="Europe/Lisbon" ;;
    ro) TZDEF="Europe/Bucharest" ;;
    hr) TZDEF="Europe/Zagreb" ;;
    sl) TZDEF="Europe/Ljubljana" ;;
    bg) TZDEF="Europe/Sofia" ;;
    sr) TZDEF="Europe/Belgrade" ;;
    el) TZDEF="Europe/Athens" ;;
    sv) TZDEF="Europe/Stockholm" ;;
    da) TZDEF="Europe/Copenhagen" ;;
    fi) TZDEF="Europe/Helsinki" ;;
    nb) TZDEF="Europe/Oslo" ;;
    lt) TZDEF="Europe/Vilnius" ;;
    lv) TZDEF="Europe/Riga" ;;
    et) TZDEF="Europe/Tallinn" ;;
    ga) TZDEF="Europe/Dublin" ;;
    mt) TZDEF="Europe/Malta" ;;
    *) TZDEF="Europe/Bratislava" ;;
  esac
  tz=$(printf '%s\nEurope/Bratislava\nEurope/Prague\nEurope/Vienna\nEurope/Berlin\nEurope/Warsaw\nEurope/Budapest\nEurope/Kyiv\nEurope/Paris\nEurope/Madrid\nEurope/Rome\nEurope/Amsterdam\nEurope/Lisbon\nEurope/Bucharest\nEurope/Zagreb\nEurope/Ljubljana\nEurope/Sofia\nEurope/Belgrade\nEurope/Athens\nEurope/Stockholm\nEurope/Copenhagen\nEurope/Helsinki\nEurope/Oslo\nEurope/Vilnius\nEurope/Riga\nEurope/Tallinn\nEurope/Dublin\nEurope/Malta\nUTC\n' "$TZDEF" | awk '!seen[$0]++' | zenity --width=560 --height=420 --list --title="$T_TZ" --column="$T_ZONE" 2>/dev/null)
  [ -n "$tz" ] && timedatectl set-timezone "$tz" 2>/dev/null || true
  zenity --width=560 --height=300 --info --title="tucniaK." --text="$T_DONE" 2>/dev/null
  # Sifrovany disk bez recovery kluca: zabudnute heslo = strata dat.
  # Ponukni vytvorenie hned, kym si heslo cerstvo pamata. Len ponuka,
  # nic sa nevytvara automaticky a heslo zadava pouzivatel cryptsetupu.
  if [ -f /etc/crypttab ] && grep -q "UUID=" /etc/crypttab 2>/dev/null \
     && [ ! -f "$HOME/.config/tucniak/luks-recovery-done" ] \
     && command -v tucniak-luks-recovery >/dev/null 2>&1; then
    case "$LANGSEL" in
      en) T_LUKS="Your disk is encrypted. If you forget the LUKS passphrase, the data is lost.\n\nCreate a recovery key and a header backup now? You will copy the result off this disk afterwards." ;;
      *) T_LUKS="Tvoj disk je šifrovaný. Ak zabudneš LUKS heslo, dáta sú stratené.\n\nVytvoriť teraz recovery kľúč a zálohu hlavičky? Výsledok si potom skopíruješ mimo tento disk." ;;
    esac
    if zenity --width=560 --height=300 --question --title="tucniaK. LUKS" --text="$T_LUKS" 2>/dev/null; then
      foot -e tucniak-luks-recovery >/dev/null 2>&1 &
    fi
  fi
else
  notify-send "tucniaK." "Vitaj! Menu Super+M, skratky Super+K" 2>/dev/null || true
fi
"$HOME/.local/bin/tucniak-gsettings.sh" >/dev/null 2>&1 || true
mkdir -p "$HOME/Obrázky/Snímky" "$HOME/Videá"
: > "$FLAG"
