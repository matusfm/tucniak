#!/bin/sh
# SPDX-License-Identifier: MIT
# Copyright (c) 2026-2027 Matúš Kačmár
# tucniaK. menu: jedno menu, písanie hľadá vo všetkom
# Použitie: tucniak-menu.sh [kategória]  (napr. Systém, Akcie, Inštaluj; anglické názvy fungujú tiež)
WALLDIR="$HOME/Pictures/wallpapers"
STATE="$HOME/.local/state/tucniak"
mkdir -p "$STATE"
# jazyk: sk (predvolené) en cs de pl hu uk fr es it nl pt ro hr sl bg sr el sv da fi nb lt lv et ga mt, prepína Nastavenia: jazyk
TUCNIAK_LANG=$(cat "$HOME/.config/tucniak/lang" 2>/dev/null || echo sk)
MENU_DICT="$HOME/.local/share/tucniak/menu-$TUCNIAK_LANG.tsv"
[ -f "$MENU_DICT" ] || MENU_DICT="/usr/share/tucniak/menu-$TUCNIAK_LANG.tsv"
tr_items() { # SK -> jazyk podľa slovníka, slovenčina bez prekladu
  if [ "$TUCNIAK_LANG" != sk ] && [ -f "$MENU_DICT" ]; then
    awk -F'\t' 'NR==FNR { if ($1 !~ /^#/) m[$1]=$2; next } { print ($0 in m) ? m[$0] : $0 }' "$MENU_DICT" -
  else cat; fi
}
untr_items() { # jazyk -> SK, aby case nižšie sedel vo všetkých jazykoch
  if [ "$TUCNIAK_LANG" != sk ] && [ -f "$MENU_DICT" ]; then
    awk -F'\t' 'NR==FNR { if ($1 !~ /^#/) m[$2]=$1; next } { print ($0 in m) ? m[$0] : $0 }' "$MENU_DICT" -
  else cat; fi
}
FILTER=${1:-}

menu() { # $1 = pocet riadkov (predvolene 12)
  case "$TUCNIAK_LANG" in
    en) ph="Search or pick a category" ;;
    cs) ph="Hledej nebo vyber kategorii" ;;
    de) ph="Suchen oder Kategorie wählen" ;;
    pl) ph="Szukaj lub wybierz kategorię" ;;
    hu) ph="Keress vagy válassz kategóriát" ;;
    uk) ph="Шукайте або виберіть категорію" ;;
    fr) ph="Rechercher ou choisir une catégorie" ;;
    es) ph="Busca o elige una categoría" ;;
    it) ph="Cerca o scegli una categoria" ;;
    nl) ph="Zoek of kies een categorie" ;;
    pt) ph="Pesquisar ou escolher uma categoria" ;;
    ro) ph="Caută sau alege o categorie" ;;
    hr) ph="Pretraži ili odaberi kategoriju" ;;
    sl) ph="Išči ali izberi kategorijo" ;;
    bg) ph="Търси или избери категория" ;;
    sr) ph="Pretražite ili izaberite kategoriju" ;;
    el) ph="Αναζητήστε ή επιλέξτε κατηγορία" ;;
    sv) ph="Sök eller välj en kategori" ;;
    da) ph="Søg eller vælg en kategori" ;;
    fi) ph="Hae tai valitse luokka" ;;
    nb) ph="Søk eller velg en kategori" ;;
    lt) ph="Ieškokite arba pasirinkite kategoriją" ;;
    lv) ph="Meklējiet vai izvēlieties kategoriju" ;;
    et) ph="Otsi või vali kategooria" ;;
    ga) ph="Cuardaigh nó roghnaigh catagóir" ;;
    mt) ph="Fittex jew agħżel kategorija" ;;
    *) ph="Hľadaj alebo vyber kategóriu" ;;
  esac
  fuzzel --dmenu --prompt "tucniaK. › " --placeholder "$ph" --width 46 --lines "${1:-12}"
}
# ikona podla kategorie (Papirus-Dark), rofi dmenu protokol
add_icons() {
  awk '
    function icon(cat) {
      if (cat ~ /^Aplik/ || cat == "Apps" || cat == "App" || cat == "Anwendungen" || cat == "Alkalmazások" || cat == "Застосунки" || cat == "Applications" || cat == "Aplicaciones" || cat == "Applicazioni" || cat == "Aplicações" || cat == "Aplicații" || cat == "Aplikacije" || cat == "Εφαρμογές" || cat == "Приложения" || cat == "Appar" || cat == "Sovellukset" || cat == "Apper" || cat == "Programos" || cat == "Lietotnes" || cat == "Rakendused" || cat == "Feidhmchláir" || cat == "Applikazzjonijiet") return "applications-all"
      if (cat == "Nauč sa" || cat == "Learn" || cat == "Lernen" || cat == "Nauka" || cat == "Tanulás" || cat == "Навчання" || cat == "Apprendre" || cat == "Aprender" || cat == "Impara" || cat == "Leren" || cat == "Nauči" || cat == "Nauči se" || cat == "Învață" || cat == "Μάθε" || cat == "Научи се" || cat == "Lär dig" || cat == "Lær" || cat == "Opi" || cat == "Mokykis" || cat == "Mācies" || cat == "Õpi" || cat == "Foghlaim" || cat == "Tgħallem") return "applications-education"
      if (cat == "Akcie" || cat == "Trigger" || cat == "Aktionen" || cat == "Műveletek" || cat == "Дії" || cat == "Actions" || cat == "Acciones" || cat == "Azioni" || cat == "Acties" || cat == "Acțiuni" || cat == "Akcije" || cat == "Ações" || cat == "Sproži" || cat == "Ενέργειες" || cat == "Действия" || cat == "Åtgärder" || cat == "Handlinger" || cat == "Toiminnot" || cat == "Veiksmai" || cat == "Darbības" || cat == "Toimingud" || cat == "Gníomhartha" || cat == "Azzjonijiet") return "applications-utilities"
      if (cat == "Prepínače" || cat == "Toggle" || cat == "Přepínače" || cat == "Schalter" || cat == "Przełączniki" || cat == "Kapcsolók" || cat == "Перемикачі" || cat == "Interrupteurs" || cat == "Interruptores" || cat == "Interruttori" || cat == "Alternar" || cat == "Comutatoare" || cat == "Prekidači" || cat == "Preklopi" || cat == "Schakelaars" || cat == "Διακόπτες" || cat == "Превключи" || cat == "Växla" || cat == "Skift" || cat == "Vaihda" || cat == "Brytere" || cat == "Jungikliai" || cat == "Slēdži" || cat == "Lülitid" || cat == "Lasca" || cat == "Swiċċijiet") return "preferences-desktop"
      if (cat == "Vzhľad" || cat == "Style" || cat == "Vzhled" || cat == "Aussehen" || cat == "Wygląd" || cat == "Megjelenés" || cat == "Вигляд" || cat == "Apparence" || cat == "Apariencia" || cat == "Aspetto" || cat == "Aspect" || cat == "Estilo" || cat == "Izgled" || cat == "Stijl" || cat == "Videz" || cat == "Εμφάνιση" || cat == "Изглед" || cat == "Utseende" || cat == "Udseende" || cat == "Ulkoasu" || cat == "Išvaizda" || cat == "Izskats" || cat == "Välimus" || cat == "Stíl" || cat == "Dehra") return "preferences-desktop-theme"
      if (cat == "Nastavenia" || cat == "Setup" || cat == "Nastavení" || cat == "Einstellungen" || cat == "Ustawienia" || cat == "Beállítások" || cat == "Налаштування" || cat == "Paramètres" || cat == "Ajustes" || cat == "Impostazioni" || cat == "Definições" || cat == "Instellingen" || cat == "Nastavitve" || cat == "Podešavanja" || cat == "Postavke" || cat == "Setări" || cat == "Ρυθμίσεις" || cat == "Настройки" || cat == "Inställningar" || cat == "Indstillinger" || cat == "Asetukset" || cat == "Innstillinger" || cat == "Nustatymai" || cat == "Iestatījumi" || cat == "Seaded" || cat == "Socruithe" || cat == "Settings") return "preferences-system"
      if (cat == "Inštaluj" || cat == "Balíčky" || cat == "AI" || cat == "Install" || cat == "Bundles" || cat == "Instaluj" || cat == "Installieren" || cat == "Pakete" || cat == "Pakiety" || cat == "Telepítés" || cat == "Csomagok" || cat == "Встановлення" || cat == "Пакети" || cat == "Installer" || cat == "Paquets" || cat == "Instalar" || cat == "Paquetes" || cat == "Installa" || cat == "Pacchetti" || cat == "KI" || cat == "MI" || cat == "ШІ" || cat == "IA" || cat == "AI installeren" || cat == "Bundel installeren" || cat == "Bundels" || cat == "Instalar AI" || cat == "Instalar pacote" || cat == "Instalează" || cat == "Instalează AI" || cat == "Instalează pachet" || cat == "Instaliraj" || cat == "Instaliraj AI" || cat == "Instaliraj paket" || cat == "Installeren" || cat == "Namesti" || cat == "Namesti UI" || cat == "Namesti sveženj" || cat == "Pachete" || cat == "Pacotes" || cat == "Paketi" || cat == "Svežnji" || cat == "UI" || cat == "Εγκατέστησε" || cat == "Πακέτα" || cat == "ΤΝ" || cat == "ИИ" || cat == "Инсталирай" || cat == "Инсталирай ИИ" || cat == "Инсталирай комплект" || cat == "Комплекти" || cat == "Installera" || cat == "Installér" || cat == "Asenna" || cat == "Diegti" || cat == "Instalēt" || cat == "Installi" || cat == "Suiteáil") return "system-software-install"
      if (cat == "Odinštaluj" || cat == "Remove" || cat == "Odinstaluj" || cat == "Entfernen" || cat == "Usuń" || cat == "Eltávolítás" || cat == "Видалення" || cat == "Supprimer" || cat == "Eliminar" || cat == "Rimuovi" || cat == "Elimină" || cat == "Odstrani" || cat == "Remover" || cat == "Ukloni" || cat == "Verwijderen" || cat == "Αφαίρεσε" || cat == "Премахни" || cat == "Avinstallera" || cat == "Afinstallér" || cat == "Poista" || cat == "Avinstaller" || cat == "Pašalinti" || cat == "Atinstalēt" || cat == "Eemalda" || cat == "Bain" || cat == "Neħħi") return "user-trash"
      if (cat == "Aktualizuj" || cat == "Update" || cat == "Aktualisieren" || cat == "Frissítés" || cat == "Оновлення" || cat == "Mettre à jour" || cat == "Actualizar" || cat == "Aggiorna" || cat == "Actualizează" || cat == "Atualizar" || cat == "Ažuriraj" || cat == "Bijwerken" || cat == "Posodobi" || cat == "Ενημέρωσε" || cat == "Актуализирай" || cat == "Uppdatera" || cat == "Opdatér" || cat == "Päivitä" || cat == "Oppdater" || cat == "Atnaujinti" || cat == "Atjaunināt" || cat == "Uuenda" || cat == "Nuashonraigh" || cat == "Aġġorna") return "system-software-update"
      if (cat == "Systém" || cat == "System" || cat == "Rendszer" || cat == "Система" || cat == "Système" || cat == "Sistema" || cat == "Sistem" || cat == "Sustav" || cat == "Systeem" || cat == "Σύστημα" || cat == "Järjestelmä" || cat == "Sistēma" || cat == "Süsteem" || cat == "Córas") return "system-shutdown"
      if (cat == "Aplikácia") return "applications-all"
      return "applications-utilities"
    }
    {
      line = $0
      cat = line
      sub(/:.*/, "", cat)
      sub(/ ›$/, "", cat)
      printf "%s%cicon%c%s\n", line, 0, 31, icon(cat)
    }'
}
categories() {
  cat <<'EOF'
Aplikácie ›
Nauč sa ›
Akcie ›
Prepínače ›
Vzhľad ›
Nastavenia ›
Inštaluj ›
Odinštaluj ›
Aktualizuj ›
Systém ›
EOF
}
term() {
  foot sh -c "$1"
}
term_hold() {
  case "$TUCNIAK_LANG" in
    en) done_msg="Done, Enter closes..." ;;
    cs) done_msg="Hotovo, Enter zavře..." ;;
    de) done_msg="Fertig, Enter schließt..." ;;
    pl) done_msg="Gotowe, Enter zamyka..." ;;
    hu) done_msg="Kész, Enter bezár..." ;;
    uk) done_msg="Готово, Enter закриває..." ;;
    fr) done_msg="Terminé, Entrée ferme..." ;;
    es) done_msg="Listo, Enter cierra..." ;;
    it) done_msg="Fatto, Invio chiude..." ;;
    nl) done_msg="Klaar, Enter sluit..." ;;
    pt) done_msg="Pronto, Enter fecha..." ;;
    ro) done_msg="Gata, Enter închide..." ;;
    hr) done_msg="Gotovo, Enter zatvara..." ;;
    sl) done_msg="Končano, Enter zapre..." ;;
    bg) done_msg="Готово, Enter затваря..." ;;
    sr) done_msg="Gotovo, Enter zatvara..." ;;
    el) done_msg="Έτοιμο, το Enter κλείνει..." ;;
    sv) done_msg="Klart, Enter stänger..." ;;
    da) done_msg="Færdig, Enter lukker..." ;;
    fi) done_msg="Valmista, Enter sulkee..." ;;
    nb) done_msg="Ferdig, Enter lukker..." ;;
    lt) done_msg="Baigta, Enter uždaro..." ;;
    lv) done_msg="Gatavs, Enter aizver..." ;;
    et) done_msg="Valmis, Enter sulgeb..." ;;
    ga) done_msg="Déanta, dúnann Enter..." ;;
    mt) done_msg="Lest, Enter jagħlaq..." ;;
    *) done_msg="Hotovo, Enter zatvorí..." ;;
  esac
  term "$1; echo; read -p \"$done_msg\" x"
}
notify() { notify-send "tucniaK." "$(printf '%s\n' "$1" | tr_items)" 2>/dev/null || true; }
set_wall() {
  mkdir -p "$HOME/.config/tucniak"
  echo "$1" > "$HOME/.config/tucniak/current-wallpaper"
  awww img "$1" --transition-type fade --transition-duration 1 >/dev/null 2>&1 || { awww-daemon >/dev/null 2>&1 & sleep 1; awww img "$1" >/dev/null 2>&1; }
}
pick_pkg() { # $1 = zoznam balíkov, vyberie sa jeden, simulácia a potvrdenie
  p=$(printf '%s\n' $1 | menu)
  [ -n "$p" ] && install_confirm "Balík: $p" "apt-get -s install $p" \
    "sudo apt update && sudo apt install -y $p"
}
# Inštalácia mimo apK.y: ukáže popis, simuláciu ($2, môže byť prázdna)
# a presný príkaz ($3), nainštaluje až po potvrdení používateľa.
# Kategória nikdy neinštaluje celý zväzok, vždy len vybraná appka.
install_confirm() {
  TUCNIAK_DESC=$1; TUCNIAK_SIM=$2; TUCNIAK_CMD=$3
  export TUCNIAK_DESC TUCNIAK_SIM TUCNIAK_CMD
  term_hold 'echo "$TUCNIAK_DESC"; echo; if [ -n "$TUCNIAK_SIM" ]; then echo "Simulácia:"; eval "$TUCNIAK_SIM"; echo; fi; echo "Príkaz:"; echo "$TUCNIAK_CMD"; echo; read -p "Pokračovať? [a/N] " x; case "$x" in a|A|y|Y) eval "$TUCNIAK_CMD" ;; *) echo "Zrušené, nič sa nenainštalovalo." ;; esac'
}
apky_open() { # $1 = kategória apK.y, výber po jednej appke tam
  if [ -x /usr/local/bin/apky ]; then /usr/local/bin/apky --view="$1" >/dev/null 2>&1 &
  elif command -v apky >/dev/null 2>&1; then apky --view="$1" >/dev/null 2>&1 &
  else notify "apK.y sa nenašlo"; fi
}
toggle_file() { # $1 názov, vráti 0 ak bolo zapnuté (a vypne), 1 ak bolo vypnuté (a zapne)
  if [ -f "$STATE/$1" ]; then rm -f "$STATE/$1"; return 0; else : > "$STATE/$1"; return 1; fi
}

items() {
  cat <<'EOF'
Aplikácie: všetky aplikácie
Aplikácie: kalkulačka
Aplikácie: hodiny a kalendár
Aplikácie: počasie
Aplikácie: archívy a kompresia
Aplikácie: torrent klient
Nauč sa: klávesové skratky (Super+K)
Nauč sa: o tucniaK.
Nauč sa: čo je nové
Nauč sa: privítanie
Nauč sa: manuál tucniaK. (web)
Nauč sa: Hyprland wiki
Nauč sa: Debian wiki
Nauč sa: neovim ťahák
Nauč sa: Bash ťahák
Nauč sa: Tmux ťahák
Nauč sa: komunita (Bluesky)
Nauč sa: režim bez stôp
Akcie: screenshot celej obrazovky
Akcie: screenshot výberu
Akcie: screenshot a anotácia (swappy)
Akcie: nahrávanie obrazovky štart/stop
Akcie: OCR text zo screenshotu
Akcie: história schránky
Akcie: výber emoji
Akcie: pripomienka
Akcie: pomodoro 25 minút
Akcie: zdieľanie súborov (LocalSend)
Akcie: transkódovať video
Akcie: transkódovať obrázok
Akcie: test rýchlosti
Prepínače: nerušiť (notifikácie)
Prepínače: zámok pri nečinnosti
Prepínače: skryť/zobraziť lištu
Prepínače: priehľadnosť okien
Prepínače: medzery medzi oknami
Prepínače: nočné svetlo
Vzhľad: téma tucniaK.
Vzhľad: téma Tokyo Night
Vzhľad: téma Catppuccin
Vzhľad: téma Gruvbox
Vzhľad: téma Nord
Vzhľad: téma Everforest
Vzhľad: téma Rosé Pine
Vzhľad: téma Matte Black
Vzhľad: téma Hackerman
Vzhľad: téma Flexoki Light
Vzhľad: pozadie Mätové bodky
Vzhľad: pozadie Vlny
Vzhľad: pozadie Horizont
Vzhľad: pozadie Kruhy
Vzhľad: pozadie Šachovnica
Vzhľad: pozadie Hory
Vzhľad: pozadie Konfety
Vzhľad: pozadie Dážď
Vzhľad: pozadie Nápis
Vzhľad: pozadie Schody
Vzhľad: pozadie Mätové vlny
Vzhľad: pozadie Tučniak na ľade
Vzhľad: pozadie Polárna žiara
Vzhľad: pozadie Hory a slnko
Vzhľad: pozadie Stopy v snehu
Vzhľad: pozadie Signál
Vzhľad: pozadie Maják
Vzhľad: pozadie Les v hmle
Vzhľad: pozadie Ľadovec a mesiac
Vzhľad: pozadie Oblúky
Vzhľad: pozadie Lomy
Vzhľad: pozadie Jazero
Vzhľad: pozadie Cesta
Vzhľad: font terminálu
Vzhľad: lišta hore/dole
Vzhľad: zaoblenie okien
Vzhľad: rozmazanie
Vzhľad: šetrič obrazovky
Nastavenia: otvoriť Nastavenia
Nastavenia: sieť
Nastavenia: zvuk
Nastavenia: Bluetooth
Nastavenia: displej a monitory
Nastavenia: klávesnica, myš a touchpad
Nastavenia: predvolené aplikácie
Nastavenia: jazyk (slovenčina / English)
Nastavenia: firewall
Nastavenia: SSH server
Nastavenia: upraviť konfigy
Nastavenia: editovať klávesové skratky
Nastavenia: časové pásmo
Nastavenia: používateľ a heslo
Nastavenia: reset konfigov tucniaK.
Inštaluj: apK.y obchod
Inštaluj: nainštalovať balík
Inštaluj: TUI aplikácie
Inštaluj: Docker a služby
Inštaluj: vývojárske nástroje
Inštaluj: hry (Steam)
Nauč sa: zdroje balíkov (Debian)
Nauč sa: Windows aplikácie a .exe
Nastavenia: napájanie a batéria
Nastavenia: tlačiareň a skener
Nastavenia: hardvér (NVIDIA, kodeky, fingerprint)
Nastavenia: všetko
Nastavenia: prístupnosť
Nastavenia: informácie o systéme
Nastavenia: disky a USB
Nastavenia: LUKS recovery kľúč a záloha hlavičky
Inštaluj: Windows aplikácie (Bottles)
Inštaluj: multimédiá (video, Spotify, Netflix)
Inštaluj: kancelária (dokumenty)
Inštaluj: prehliadač
Inštaluj: editor a terminál
Inštaluj: pridať webovú appku
Inštaluj: Tor Browser (voliteľné)
Inštaluj: IRC klient Halloy (#tucniak)
Balíčky: kancelária LibreOffice
Balíčky: kancelária OnlyOffice
Balíčky: tvorba
Balíčky: hry rozšírené
Balíčky: vývoj
Balíčky: komunikácia
Balíčky: virtualizácia
Balíčky: európske služby
Balíčky: vybrať balíčky
AI: Claude Code
AI: Codex
AI: Gemini CLI
AI: webová appka ChatGPT
AI: webová appka Claude
Odinštaluj: odinštalovať balík
Odinštaluj: odstrániť webovú appku
Odinštaluj: odinštalovať prehliadač
Odinštaluj: vyčistiť systém
Aktualizuj: aktualizovať systém
Aktualizuj: firmware (fwupd)
Aktualizuj: reštartovať služby a lištu
Aktualizuj: migrácia a záloha konfigov
Systém: zamknúť
Systém: šetrič obrazovky
Systém: uspanie
Systém: hibernácia
Systém: odhlásiť
Systém: reštartovať
Systém: vypnúť
EOF
  # vlastné položky používateľa: ~/.config/tucniak/menu-user.txt, formát "Názov | príkaz"
  if [ -f "$HOME/.config/tucniak/menu-user.txt" ]; then
    grep -v '^[[:space:]]*#' "$HOME/.config/tucniak/menu-user.txt" | grep '|' | cut -d'|' -f1 | sed 's/[[:space:]]*$//'
  fi
  # Local desktop files override system ones with the same file name, so
  # a Hidden=true copy in ~/.local/share/applications really hides the app.
  for d in "$HOME/.local/share/applications" /usr/share/applications; do
    [ -d "$d" ] || continue
    grep -l '^Type=Application' "$d"/*.desktop 2>/dev/null | while read -r f; do
      if [ "$d" = /usr/share/applications ] && [ -f "$HOME/.local/share/applications/$(basename "$f")" ]; then
        continue
      fi
      grep -q '^NoDisplay=true' "$f" && continue
      grep -q '^Hidden=true' "$f" && continue
      # Plasma System Settings has no modules in tucniaK., it opens empty.
      # Setup lives in the Nastavenia menu instead.
      case "$(basename "$f")" in systemsettings.desktop|kdesystemsettings.desktop) continue ;; esac
      # Respect OnlyShowIn/NotShowIn for the running desktop (Hyprland).
      desktop=":${XDG_CURRENT_DESKTOP:-Hyprland}:"
      only=$(grep -m1 '^OnlyShowIn=' "$f" | cut -d= -f2-)
      [ -n "$only" ] && case ":$only" in *"$desktop"*) ;; *) continue ;; esac
      not=$(grep -m1 '^NotShowIn=' "$f" | cut -d= -f2-)
      [ -n "$not" ] && case ":$not" in *"$desktop"*) continue ;; esac
      name=$(grep -m1 '^Name=' "$f" | cut -d= -f2-)
      [ -n "$name" ] && printf 'Aplikácia: %s\n' "$name"
    done
  done | sort -u
}

# anglické názvy kategórií ako aliasy (staré skratky v hyprland.conf)
case "$FILTER" in
  Learn) FILTER="Nauč sa" ;; Trigger) FILTER="Akcie" ;; Toggle) FILTER="Prepínače" ;;
  Style) FILTER="Vzhľad" ;; Setup) FILTER="Nastavenia" ;; Install) FILTER="Inštaluj" ;;
  Remove) FILTER="Odinštaluj" ;; Update) FILTER="Aktualizuj" ;; System) FILTER="Systém" ;;
  App|Apps) FILTER="Aplikácia" ;;
esac
if [ -n "$FILTER" ]; then
  if [ "$FILTER" = "Inštaluj" ]; then
    choice=$(items | grep -E '^(Inštaluj|Balíčky|AI):' | tr_items | add_icons | menu 14)
  else
    choice=$(items | grep "^$FILTER" | grep -v '^Nastavenia: všetko' | tr_items | add_icons | menu 14)
  fi
else
  # prva obrazovka: kategorie, pod nimi vsetky polozky, pisanie hlada vo vsetkom
  choice=$({ categories | tr_items; items | tr_items; } | add_icons | menu 10)
fi
choice=$(printf '%s\n' "$choice" | untr_items)
[ -n "$choice" ] || exit 0
case "$choice" in
  "Aplikácie ›") fuzzel; exit 0 ;;
  *" ›") exec "$HOME/.local/bin/tucniak-menu.sh" "${choice% ›}" ;;
esac

case "$choice" in
  "Aplikácie: kalkulačka") gnome-calculator >/dev/null 2>&1 & ;;
  "Aplikácie: hodiny a kalendár") gnome-clocks >/dev/null 2>&1 & ;;
  "Aplikácie: počasie") term_hold '"$HOME/.local/bin/tucniak-weather.sh" full' ;;
  "Aplikácie: archívy a kompresia") file-roller >/dev/null 2>&1 & ;;
  "Aplikácie: torrent klient") transmission-gtk >/dev/null 2>&1 & ;;
  "Aplikácie:"*) if command -v fuzzel >/dev/null 2>&1; then fuzzel; else fuzzel; fi ;;
  # Nauč sa
  "Nauč sa: klávesové"*) "$HOME/.local/bin/tucniak-cheatsheet.sh" ;;
  "Nauč sa: o tucniaK.") term_hold 'clear; echo tucniaK.; echo "Debian + Hyprland pre ľudí zvyknutých na Debian. / for people used to Debian."; echo; fastfetch; echo; [ -f /usr/share/tucniak/CHANGELOG.md ] && head -30 /usr/share/tucniak/CHANGELOG.md' ;;
  "Nauč sa: čo je nové")
    if [ "$TUCNIAK_LANG" != sk ] && [ -f /usr/share/tucniak/CHANGELOG.en.md ]; then term 'less /usr/share/tucniak/CHANGELOG.en.md'
    else term 'less /usr/share/tucniak/CHANGELOG.md 2>/dev/null || less "$HOME/CHANGELOG.md"'; fi ;;
  "Nauč sa: privítanie") "$HOME/.local/bin/tucniak-welcome.sh" --force ;;
  "Nauč sa: režim bez stôp")
    if [ "$TUCNIAK_LANG" != sk ]; then term_hold 'clear; echo "No-trace mode"; echo; echo "When booting from USB, pick in the GRUB menu:"; echo "  tucniaK. rezim bez stop (live v RAM)"; echo; echo "The whole system runs only in RAM, nothing writes to the internal"; echo "disk by itself, no swap and no persistence are used, and the"; echo "contents of RAM vanish at shutdown. No-trace mode does not"; echo "encrypt network traffic, does not turn on Tor, does not wipe RAM"; echo "at shutdown, and does not hide traces on the network, at your"; echo "internet provider, or in the computer firmware."; echo; echo "Note: you need enough RAM, at least 8 GB recommended."'
    else term_hold 'clear; echo "Režim bez stôp"; echo; echo "Pri boote z USB si v GRUB menu vyber:"; echo "  tucniaK. rezim bez stop (live v RAM)"; echo; echo "Celý systém beží len v RAM, na interný disk sa samo nič"; echo "nezapisuje, nepoužíva sa swap ani persistence a po vypnutí"; echo "obsah RAM zanikne. Režim bez stôp nešifruje sieťovú prevádzku,"; echo "nezapína Tor, nemaže RAM pri vypnutí a nezakrýva stopy v sieti,"; echo "u poskytovateľa internetu ani vo firmvéri počítača."; echo; echo "Pozor: potrebuješ dosť RAM, aspoň 8 GB odporúčame."'; fi ;;
  "Nauč sa: manuál"*) xdg-open https://kacmar.online/tucniak ;;
  "Nauč sa: Hyprland wiki") xdg-open https://wiki.hypr.land ;;
  "Nauč sa: Debian wiki") xdg-open https://wiki.debian.org ;;
  "Nauč sa: neovim"*) term 'less "$HOME/.local/share/tucniak/cheatsheets/neovim.txt" 2>/dev/null || nvim +Tutor' ;;
  "Nauč sa: Bash"*) term 'less "$HOME/.local/share/tucniak/cheatsheets/bash.txt"' ;;
  "Nauč sa: Tmux"*) term 'less "$HOME/.local/share/tucniak/cheatsheets/tmux.txt"' ;;
  "Nauč sa: komunita"*) xdg-open https://bsky.app/profile/kacmar.online ;;
  # Akcie: capture a nástroje
  "Akcie: screenshot celej"*) "$HOME/.local/bin/tucniak-screenshot.sh" full ;;
  "Akcie: screenshot výberu") "$HOME/.local/bin/tucniak-screenshot.sh" area ;;
  "Akcie: screenshot a anotácia"*) "$HOME/.local/bin/tucniak-screenshot.sh" annotate ;;
  "Akcie: nahrávanie"*)
    if pgrep -x wf-recorder >/dev/null; then pkill -INT -x wf-recorder; notify "Nahrávanie uložené do ~/Videá"
    else mkdir -p "$HOME/Videá"; wf-recorder -f "$HOME/Videá/tucniak-$(date +%Y%m%d-%H%M%S).mp4" >/dev/null 2>&1 & notify "Nahrávam obrazovku, stop cez menu Akcie"; fi ;;
  "Akcie: OCR"*)
    grim -g "$(slurp)" - | tesseract stdin stdout -l slk+eng 2>/dev/null | wl-copy && notify "OCR text skopírovaný do schránky" ;;
  "Akcie: história"*) "$HOME/.local/bin/tucniak-clipboard.sh" ;;
  "Akcie: emoji"*) "$HOME/.local/bin/tucniak-emoji.sh" ;;
  "Akcie: pripomienka")
    m=$(printf '5\n15\n30\n60\n' | menu); [ -n "$m" ] && (sleep $((m*60)); notify-send "Pripomienka tucniaK." "Uplynulo $m minút") & notify "Pripomienka o $m minút" ;;
  "Akcie: pomodoro"*)
    (notify-send "Pomodoro" "25 minút sústredenia"; sleep 1500; notify-send "Pomodoro" "Hotovo, 5 minút pauza"; sleep 300; notify-send "Pomodoro" "Pauza skončila") & ;;
  "Akcie: zdieľanie"*)
    if command -v localsend >/dev/null 2>&1; then localsend >/dev/null 2>&1 &
    elif command -v flatpak >/dev/null 2>&1; then install_confirm "LocalSend (Flatpak)" 'flatpak install --dry-run -y flathub org.localsend.localsend_app' 'flatpak install -y flathub org.localsend.localsend_app && flatpak run org.localsend.localsend_app'
    else notify "LocalSend nie je nainštalovaný"; fi ;;
  "Akcie: transkódovať video") term_hold 'read -p "Cesta k videu: " f; ffmpeg -i "$f" -c:v libx264 -crf 23 -c:a aac "${f%.*}-tucniak.mp4"' ;;
  "Akcie: transkódovať obrázok") term_hold 'read -p "Cesta k obrázku: " f; convert "$f" "${f%.*}.webp" 2>/dev/null || ffmpeg -i "$f" "${f%.*}.webp"' ;;
  "Akcie: test rýchlosti") term_hold 'command -v speedtest-cli >/dev/null && speedtest-cli || curl -s https://raw.githubusercontent.com/sivel/speedtest-cli/master/speedtest.py | python3 -' ;;
  "Inštaluj: kancelária"*) pick_pkg "libreoffice libreoffice-l10n-sk hunspell-sk" ;;
  "Inštaluj: multimédiá"*) pick_pkg "mpv vlc celluloid" ;;
  "Inštaluj: Windows aplikácie"*) install_confirm "Bottles, Windows aplikácie (Flatpak)" 'flatpak install --dry-run -y flathub com.usebottles.bottles' 'flatpak install -y flathub com.usebottles.bottles && flatpak run com.usebottles.bottles' ;;
  "Nastavenia: tlačiareň"*) system-config-printer >/dev/null 2>&1 & ;;
  "Nastavenia: hardvér"*) term_hold '"$HOME/.local/bin/tucniak-hardware.sh"' ;;
  "Nastavenia: všetko") exec "$HOME/.local/bin/tucniak-menu.sh" Nastavenia ;;
  "Nastavenia: prístupnosť") "$HOME/.local/bin/tucniak-accessibility.sh" ;;
  "Nastavenia: informácie o systéme") term_hold 'fastfetch; echo; uname -a; echo; lsblk -o NAME,SIZE,TYPE,MOUNTPOINTS; echo; free -h; df -h /' ;;
  "Nastavenia: LUKS recovery"*) term_hold 'tucniak-luks-recovery' ;;
  "Nastavenia: disky a USB")
    if command -v gnome-disks >/dev/null 2>&1; then gnome-disks >/dev/null 2>&1 &
    else term_hold 'lsblk -o NAME,SIZE,TYPE,MODEL,MOUNTPOINTS; echo; echo "Grafický správca diskov: sudo apt install gnome-disk-utility"' ; fi ;;
  "Nastavenia: napájanie"*) term_hold 'powerprofilesctl list; echo; read -p "Profil (balanced/performance/power-saver): " pr; [ -n "$pr" ] && powerprofilesctl set "$pr"; powerprofilesctl get' ;;
  "Nauč sa: Windows aplikácie"*) term_hold 'echo "Programy .exe z Windowsu v tucniaK. priamo nebežia."; echo "Väčšina vecí má linuxovú alebo webovú verziu:"; echo "  Office -> Inštaluj: kancelária, alebo office.com v prehliadači"; echo "  Teams/Zoom -> webová verzia v Brave Origin"; echo "  Hry -> Inštaluj: hry (Steam) (Steam a Proton)"; echo "  Ostatné .exe -> Inštaluj: Windows aplikácie (Bottles)"' ;;
  "Nauč sa: zdroje balíkov"*) term_hold 'echo "Zdroje balíkov tucniaK.:"; grep -rh ^deb /etc/apt/sources.list /etc/apt/sources.list.d/ 2>/dev/null; grep -rh ^URIs /etc/apt/sources.list.d/*.sources 2>/dev/null; echo; echo "Debian 13 stable + backports pre Hyprland, Brave a VSCodium repozitáre."; echo "Non-free firmware je zapnutý kvôli wifi a grafike na reálnom hardvéri."' ;;
  # Prepínače
  "Prepínače: nerušiť"*)
    if command -v swaync-client >/dev/null 2>&1; then swaync-client -d >/dev/null; notify "Nerušiť prepnuté"
    else swaync-client -d 2>/dev/null; notify "Nerušiť prepnuté"; fi ;;
  "Prepínače: zámok pri nečinnosti"*)
    # Ten istý stavový súbor ako caffeine v lište: zámok vypnutý
    # znamená zámerné caffeine zapnuté a naopak. Prepínač otáča
    # zámerný stav, nie bežiaci proces; spadnutý hypridle bez
    # stavového súboru reštartuje heal v indikátore lišty.
    if [ -f "${XDG_STATE_HOME:-$HOME/.local/state}/tucniak/caffeine" ]; then
      "$HOME/.local/bin/tucniak-caffeine.sh" off; notify "Idle zámok zapnutý"
    else
      "$HOME/.local/bin/tucniak-caffeine.sh" on; notify "Idle zámok vypnutý"
    fi ;;
  "Prepínače: skryť"*)
    if pgrep -x waybar >/dev/null; then pkill -x waybar; notify "Lišta skrytá"
    else waybar >/dev/null 2>&1 & waybar -c "$HOME/.config/waybar/dock.json" -s "$HOME/.config/waybar/dock.css" >/dev/null 2>&1 & notify "Lišta zobrazená"; fi ;;
  "Prepínače: priehľadnosť"*)
    if toggle_file opacity; then hyprctl keyword decoration:active_opacity 1.0 >/dev/null; hyprctl keyword decoration:inactive_opacity 1.0 >/dev/null; notify "Priehľadnosť vypnutá"
    else hyprctl keyword decoration:active_opacity 0.95 >/dev/null; hyprctl keyword decoration:inactive_opacity 0.85 >/dev/null; notify "Priehľadnosť zapnutá"; fi ;;
  "Prepínače: medzery"*)
    if toggle_file gaps; then hyprctl keyword general:gaps_in 5 >/dev/null; hyprctl keyword general:gaps_out 10 >/dev/null; notify "Medzery zapnuté"
    else hyprctl keyword general:gaps_in 0 >/dev/null; hyprctl keyword general:gaps_out 0 >/dev/null; notify "Medzery vypnuté"; fi ;;
  "Prepínače: nočné svetlo") "$HOME/.local/bin/tucniak-nightlight.sh" ;;
  # Vzhľad
  "Vzhľad: téma tucniaK.") "$HOME/.local/bin/tucniak-theme.sh" tucniak ;;
  "Vzhľad: téma Tokyo Night") "$HOME/.local/bin/tucniak-theme.sh" tokyo-night ;;
  "Vzhľad: téma Catppuccin") "$HOME/.local/bin/tucniak-theme.sh" catppuccin ;;
  "Vzhľad: téma Gruvbox") "$HOME/.local/bin/tucniak-theme.sh" gruvbox ;;
  "Vzhľad: téma Nord") "$HOME/.local/bin/tucniak-theme.sh" nord ;;
  "Vzhľad: téma Everforest") "$HOME/.local/bin/tucniak-theme.sh" everforest ;;
  "Vzhľad: téma Rosé Pine") "$HOME/.local/bin/tucniak-theme.sh" rose-pine ;;
  "Vzhľad: téma Matte Black") "$HOME/.local/bin/tucniak-theme.sh" matte-black ;;
  "Vzhľad: téma Hackerman") "$HOME/.local/bin/tucniak-theme.sh" hackerman ;;
  "Vzhľad: téma Flexoki Light") "$HOME/.local/bin/tucniak-theme.sh" flexoki-light ;;
  "Vzhľad: pozadie Mätové bodky") set_wall "$WALLDIR/wallpaper-2-bodky.png" ;;
  "Vzhľad: pozadie Vlny") set_wall "$WALLDIR/wallpaper-5-vlny.png" ;;
  "Vzhľad: pozadie Horizont") set_wall "$WALLDIR/wallpaper-7-horizont.png" ;;
  "Vzhľad: pozadie Kruhy") set_wall "$WALLDIR/wallpaper-8-kruhy.png" ;;
  "Vzhľad: pozadie Šachovnica") set_wall "$WALLDIR/wallpaper-15-sachovnica.png" ;;
  "Vzhľad: pozadie Hory") set_wall "$WALLDIR/wallpaper-11-hory.png" ;;
  "Vzhľad: pozadie Konfety") set_wall "$WALLDIR/wallpaper-14-konfety.png" ;;
  "Vzhľad: pozadie Dážď") set_wall "$WALLDIR/wallpaper-18-dazd.png" ;;
  "Vzhľad: pozadie Nápis") set_wall "$WALLDIR/wallpaper-19-napis.png" ;;
  "Vzhľad: pozadie Schody") set_wall "$WALLDIR/wallpaper-22-schody.png" ;;
  "Vzhľad: pozadie Mätové vlny") set_wall "$WALLDIR/wallpaper-23-matove-vlny.jpg" ;;
  "Vzhľad: pozadie Tučniak na ľade") set_wall "$WALLDIR/wallpaper-24-tucniak-na-lade.jpg" ;;
  "Vzhľad: pozadie Polárna žiara") set_wall "$WALLDIR/wallpaper-25-polarna-ziara.jpg" ;;
  "Vzhľad: pozadie Hory a slnko") set_wall "$WALLDIR/wallpaper-26-hory-a-slnko.jpg" ;;
  "Vzhľad: pozadie Stopy v snehu") set_wall "$WALLDIR/wallpaper-27-stopy-v-snehu.jpg" ;;
  "Vzhľad: pozadie Signál") set_wall "$WALLDIR/wallpaper-28-signal.jpg" ;;
  "Vzhľad: pozadie Maják") set_wall "$WALLDIR/wallpaper-29-majak.jpg" ;;
  "Vzhľad: pozadie Les v hmle") set_wall "$WALLDIR/wallpaper-30-les-v-hmle.jpg" ;;
  "Vzhľad: pozadie Ľadovec a mesiac") set_wall "$WALLDIR/wallpaper-31-ladovec-a-mesiac.jpg" ;;
  "Vzhľad: pozadie Oblúky") set_wall "$WALLDIR/wallpaper-32-obluky.jpg" ;;
  "Vzhľad: pozadie Lomy") set_wall "$WALLDIR/wallpaper-33-lomy.jpg" ;;
  "Vzhľad: pozadie Jazero") set_wall "$WALLDIR/wallpaper-34-jazero.jpg" ;;
  "Vzhľad: pozadie Cesta") set_wall "$WALLDIR/wallpaper-35-cesta.jpg" ;;
  "Vzhľad: font terminálu")
    f=$(fc-list : family | tr ',' '\n' | sort -u | menu)
    [ -n "$f" ] && { sed -i "s|^font=.*|font=$f:size=11|" "$HOME/.config/foot/foot.ini" 2>/dev/null; notify "Font terminálu: $f"; } ;;
  "Vzhľad: lišta hore/dole")
    cfg="$HOME/.config/waybar/config"
    if grep -q '"position": "bottom"' "$cfg"; then sed -i 's/"position": "bottom"/"position": "top"/' "$cfg"
    else sed -i 's/"position": "top"/"position": "bottom"/' "$cfg"; fi
    pkill -x waybar; sleep 1; waybar >/dev/null 2>&1 & waybar -c "$HOME/.config/waybar/dock.json" -s "$HOME/.config/waybar/dock.css" >/dev/null 2>&1 & ;;
  "Vzhľad: zaoblenie okien")
    if toggle_file rounding; then hyprctl keyword decoration:rounding 10 >/dev/null; notify "Zaoblenie zapnuté"
    else hyprctl keyword decoration:rounding 0 >/dev/null; notify "Zaoblenie vypnuté"; fi ;;
  "Vzhľad: rozmazanie"*)
    if toggle_file blur; then hyprctl keyword decoration:blur:enabled true >/dev/null; notify "Blur zapnutý"
    else hyprctl keyword decoration:blur:enabled false >/dev/null; notify "Blur vypnutý"; fi ;;
  "Vzhľad: šetrič obrazovky"|"Systém: šetrič obrazovky")
    if command -v cmatrix >/dev/null 2>&1; then term 'cmatrix -b'; else hyprlock; fi ;;
  # Nastavenia
  "Nastavenia: otvoriť Nastavenia") tucniak-nastavenia >/dev/null 2>&1 & ;;
  "Nastavenia: sieť") exec $HOME/.local/bin/tucniak-wifi.sh ;;
  "Nastavenia: zvuk") if command -v pwvucontrol >/dev/null 2>&1; then pwvucontrol; else pwvucontrol; fi ;;
  "Nastavenia: Bluetooth") blueman-manager ;;
  "Nastavenia: displej"*)
    if command -v nwg-displays >/dev/null 2>&1; then nwg-displays
    elif command -v wdisplays >/dev/null 2>&1; then wdisplays
    else term_hold 'hyprctl monitors'; fi ;;
  "Nastavenia: klávesnica"*) term_hold 'hyprctl devices; echo; echo "Nastavenia vstupu sú v ~/.config/hypr/hyprland.conf v sekcii input."; read -p "Otvoriť config? Enter áno, Ctrl+C nie " x; ${EDITOR:-nvim} "$HOME/.config/hypr/hyprland.conf"' ;;
  "Nastavenia: predvolené"*) term_hold 'echo "Prehliadač: $(xdg-settings get default-web-browser)"; echo "Súbory: $(xdg-mime query default inode/directory)"; echo "Text: $(xdg-mime query default text/plain)"; echo; read -p "Nastaviť Brave Origin ako prehliadač? Enter áno " x; xdg-settings set default-web-browser brave-origin.desktop' ;;
  "Nastavenia: jazyk"*) "$HOME/.local/bin/tucniak-lang.sh" select ;;
  "Nastavenia: SSH server") term_hold 'systemctl is-enabled ssh; systemctl is-active ssh; echo; echo "Firewall povoľuje SSH len cez Tailscale. Pre LAN: sudo ufw allow ssh"; echo; read -p "Zapnúť SSH server? Enter áno, napíš vypnúť pre vypnutie: " x; if [ "$x" = "vypnúť" ]; then sudo systemctl disable --now ssh; else sudo systemctl enable --now ssh; fi; systemctl is-active ssh' ;;
  "Nastavenia: firewall") term_hold 'sudo ufw status verbose; echo; read -p "Zapnúť firewall (ufw enable)? Enter áno, Ctrl+C nie " x; sudo ufw enable' ;;
  "Nastavenia: upraviť konfigy")
    f=$(printf '%s\n' hyprland.conf waybar/config waybar/style.css fuzzel/fuzzel.ini foot/foot.ini swaync/style.css | menu)
    case "$f" in
      hyprland.conf) ${EDITOR:-nvim} "$HOME/.config/hypr/hyprland.conf" & ;;
      *) [ -n "$f" ] && term "\${EDITOR:-nvim} \"\$HOME/.config/$f\"" ;;
    esac ;;
  "Nastavenia: editovať klávesové"*) term '${EDITOR:-nvim} "$HOME/.config/hypr/hyprland.conf"' ;;
  "Nastavenia: časové pásmo") term_hold 'timedatectl; echo; read -p "Nové pásmo (napr. Europe/Bratislava): " z; [ -n "$z" ] && sudo timedatectl set-timezone "$z"' ;;
  "Nastavenia: používateľ a heslo") term_hold 'id; echo; passwd' ;;
  "Nastavenia: reset configov"*) term_hold 'read -p "Zálohovať a resetnúť configy tucniaK. zo skel? Napíš RESET: " x; [ "$x" = RESET ] && { cp -a "$HOME/.config" "$HOME/config-backups/reset-$(date +%Y%m%d-%H%M%S)"; cp -a /etc/skel/.config/. "$HOME/.config/"; echo Hotovo, odhlás sa a prihlás znova; }' ;;
  # Inštaluj
  "Inštaluj: apK.y obchod") apky_open recommended ;;
  "Inštaluj: nainštalovať balík") apky_open allapt ;;
  "Inštaluj: TUI aplikácie") pick_pkg "btop lazygit ranger ncdu mc nnn lf vifm calcurse newsboat" ;;
  "Inštaluj: Docker a služby") install_confirm "Docker a služby" 'apt-get -s install docker.io docker-compose' 'sudo apt update && sudo apt install -y docker.io docker-compose && sudo usermod -aG docker "$USER" && echo "Odhlás sa a prihlás znova pre skupinu docker"' ;;
  "Inštaluj: vývojárske nástroje") pick_pkg "nodejs npm golang cargo rustc default-jdk php python3-pip sqlite3 postgresql-client mariadb-client redis-tools" ;;
  "Inštaluj: hry (Steam)") install_confirm "Hry (Steam): pridá sa architektúra i386, ukáže sa simulácia a až potom sa spýta na inštaláciu" '' 'sudo dpkg --add-architecture i386 && sudo apt update && apt-get -s install steam-installer mangohud gamemode; read -p "Nainštalovať Steam, MangoHud a GameMode? [a/N] " y; case "$y" in a|A|y|Y) sudo apt install -y steam-installer mangohud gamemode ;; *) echo "Zrušené, Steam sa nenainštaloval." ;; esac' ;;
  "Inštaluj: prehliadač") pick_pkg "brave-origin firefox-esr chromium" ;;
  "Inštaluj: editor a terminál") pick_pkg "codium neovim foot helix micro" ;;
  "Inštaluj: pridať webovú appku") "$HOME/.local/bin/tucniak-webapp.sh" add ;;
  "Inštaluj: Tor Browser (voliteľné)") install_confirm "Tor Browser" 'apt-get -s install torbrowser-launcher' 'sudo apt update && sudo apt install -y torbrowser-launcher && echo "Tor Browser nainštalovaný, nájdeš ho v aplikáciách"' ;;
  "Inštaluj: IRC klient Halloy"*) "$HOME/.local/bin/tucniak-irc.sh" >/dev/null 2>&1 & ;;
  # Balíčky: kategória nikdy neinštaluje celý zväzok. Položky otvárajú
  # apK.y do kategórie, vyberá sa po jednej appke so simuláciou a
  # potvrdením. OnlyOffice a európske služby apK.y inštalovať nevie,
  # tie rieši tucniak-bundles.sh po jednej appke s potvrdením.
  "Balíčky: kancelária LibreOffice") apky_open office ;;
  "Balíčky: kancelária OnlyOffice") "$HOME/.local/bin/tucniak-bundles.sh" kancelaria-onlyoffice ;;
  "Balíčky: tvorba") apky_open creation ;;
  "Balíčky: hry rozšírené") apky_open games ;;
  "Balíčky: vývoj") apky_open dev ;;
  "Balíčky: komunikácia") apky_open comm ;;
  "Balíčky: virtualizácia") apky_open system ;;
  "Balíčky: európske služby") "$HOME/.local/bin/tucniak-bundles.sh" europske ;;
  "Balíčky: vybrať balíčky") apky_open recommended ;;
  # AI: len na klik, inštalačný skript sa najprv stiahne a ukáže,
  # spustí sa až po potvrdení. Nič sa neinštaluje automaticky.
  "AI: Claude Code") install_confirm "AI: Claude Code. Skript sa stiahne z https://claude.ai/install.sh a ukáže sa, spustí sa až po potvrdení." 'tmp=$(mktemp /tmp/tucniak-claude-install.XXXXXX.sh); curl -fsSL https://claude.ai/install.sh -o "$tmp" && echo "Stiahnuté do $tmp" && sha256sum "$tmp" && echo "--- prvých 50 riadkov skriptu ---" && head -n 50 "$tmp"' '[ -s "$tmp" ] && bash "$tmp"; rm -f "$tmp"' ;;
  "AI: Codex") install_confirm "AI: Codex. Skript sa stiahne z https://chatgpt.com/codex/install.sh a ukáže sa, spustí sa až po potvrdení." 'tmp=$(mktemp /tmp/tucniak-codex-install.XXXXXX.sh); curl -fsSL https://chatgpt.com/codex/install.sh -o "$tmp" && echo "Stiahnuté do $tmp" && sha256sum "$tmp" && echo "--- prvých 50 riadkov skriptu ---" && head -n 50 "$tmp"' '[ -s "$tmp" ] && sh "$tmp"; rm -f "$tmp"' ;;
  "AI: Gemini CLI") install_confirm "AI: Gemini CLI" 'command -v npm >/dev/null 2>&1 && echo "npm je nainštalované" || apt-get -s install nodejs npm; echo; echo "npm install -g --prefix=$HOME/.local @google/gemini-cli"' 'command -v npm >/dev/null 2>&1 || { sudo apt update && sudo apt install -y nodejs npm; }; npm install -g --prefix="$HOME/.local" @google/gemini-cli' ;;
  "AI: webová appka ChatGPT") "$HOME/.local/bin/tucniak-webapp.sh" add ChatGPT https://chatgpt.com ;;
  "AI: webová appka Claude") "$HOME/.local/bin/tucniak-webapp.sh" add Claude https://claude.ai ;;
  # Odinštaluj
  "Odinštaluj: odinštalovať balík")
    p=$(dpkg-query -W -f='${Package}\n' | menu); [ -n "$p" ] && term_hold "sudo apt remove -y $p" ;;
  "Odinštaluj: odstrániť webovú appku") "$HOME/.local/bin/tucniak-webapp.sh" remove ;;
  "Odinštaluj: odinštalovať prehliadač") pick_pkg_remove=1; p=$(printf 'brave-origin\nfirefox-esr\nchromium\n' | menu); [ -n "$p" ] && term_hold "sudo apt remove -y $p" ;;
  "Odinštaluj: vyčistiť systém"*) term_hold 'sudo apt autoremove -y && sudo apt autoclean && journalctl --vacuum-time=7d' ;;
  # Aktualizuj
  "Aktualizuj: aktualizovať systém") term_hold 'sudo apt update && sudo apt full-upgrade' ;;
  "Aktualizuj: firmware"*) install_confirm "Aktualizácia firmware (fwupd)" 'command -v fwupdmgr >/dev/null 2>&1 && echo "fwupdmgr je nainštalovaný" || apt-get -s install fwupd' 'command -v fwupdmgr >/dev/null || { sudo apt update && sudo apt install -y fwupd; }; fwupdmgr refresh; fwupdmgr get-updates; fwupdmgr update' ;;
  "Aktualizuj: synchronizovať čas") term_hold 'timedatectl; sudo timedatectl set-ntp true; timedatectl' ;;
  "Aktualizuj: zmeniť heslo") term_hold 'passwd' ;;
  "Aktualizuj: reštartovať služby"*) pkill -x waybar; sleep 1; waybar >/dev/null 2>&1 & waybar -c "$HOME/.config/waybar/dock.json" -s "$HOME/.config/waybar/dock.css" >/dev/null 2>&1 & notify "Lišta a dock reštartované" ;;
  "Aktualizuj: migrácia"*) term_hold 'mkdir -p "$HOME/config-backups"; tar czf "$HOME/config-backups/tucniak-config-$(date +%Y%m%d-%H%M%S).tar.gz" -C "$HOME" .config .local/bin CHANGELOG.md 2>/dev/null; ls -lh "$HOME/config-backups" | tail -5' ;;
  # Systém
  "Systém: zamknúť") hyprlock ;;
  "Systém: uspanie"*) systemctl suspend ;;
  "Systém: hibernácia") systemctl hibernate ;;
  "Systém: odhlásiť") hyprctl dispatch exit ;;
  "Systém: reštartovať") systemctl reboot ;;
  "Systém: vypnúť") systemctl poweroff ;;
  "Aplikácia: "*)
    name=${choice#Aplikácia: }
    f=$(grep -l "^Name=$name\$" /usr/share/applications/*.desktop "$HOME"/.local/share/applications/*.desktop 2>/dev/null | head -1)
    [ -n "$f" ] && gtk-launch "$(basename "$f" .desktop)" >/dev/null 2>&1 &
    ;;
  *)
    # vlastná položka používateľa
    if [ -f "$HOME/.config/tucniak/menu-user.txt" ]; then
      cmd=$(grep -F "$choice |" "$HOME/.config/tucniak/menu-user.txt" | head -1 | cut -d'|' -f2- | sed 's/^[[:space:]]*//')
      [ -n "$cmd" ] && sh -c "$cmd" >/dev/null 2>&1 &
    fi
    ;;
esac
