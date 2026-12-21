#!/bin/sh
# tucniaK. menu na spôsob Omarchy/Armbian: jedno menu, písanie hľadá vo všetkom
# Použitie: tucniak-menu.sh [kategória]  (napr. System, Trigger, Install)
WALLDIR="$HOME/Pictures/wallpapers"
STATE="$HOME/.local/state/tucniak"
mkdir -p "$STATE"
# jazyk: sk (predvolené) alebo en, prepína Setup: jazyk / tucniak-lang.sh
TUCNIAK_LANG=$(cat "$HOME/.config/tucniak/lang" 2>/dev/null || echo sk)
MENU_DICT="$HOME/.local/share/tucniak/menu-en.tsv"
[ -f "$MENU_DICT" ] || MENU_DICT="/usr/share/tucniak/menu-en.tsv"
tr_items() { # SK -> EN podľa slovníka, len v angličtine
  if [ "$TUCNIAK_LANG" = en ] && [ -f "$MENU_DICT" ]; then
    awk -F'\t' 'NR==FNR { if ($1 !~ /^#/) m[$1]=$2; next } { print ($0 in m) ? m[$0] : $0 }' "$MENU_DICT" -
  else cat; fi
}
untr_items() { # EN -> SK, aby case nižšie sedel v oboch jazykoch
  if [ "$TUCNIAK_LANG" = en ] && [ -f "$MENU_DICT" ]; then
    awk -F'\t' 'NR==FNR { if ($1 !~ /^#/) m[$2]=$1; next } { print ($0 in m) ? m[$0] : $0 }' "$MENU_DICT" -
  else cat; fi
}
FILTER=${1:-}

menu() { # $1 = pocet riadkov (predvolene 12)
  if [ "$TUCNIAK_LANG" = en ]; then ph="Search or pick a category"
  else ph="Hľadaj alebo vyber kategóriu"; fi
  fuzzel --dmenu --prompt "tucniaK. › " --placeholder "$ph" --width 46 --lines "${1:-12}"
}
# ikona podla kategorie (Papirus-Dark), rofi dmenu protokol
add_icons() {
  awk '
    function icon(cat) {
      if (cat ~ /^Aplik/) return "applications-all"
      if (cat == "Learn") return "applications-education"
      if (cat == "Trigger") return "applications-utilities"
      if (cat == "Toggle") return "preferences-desktop"
      if (cat == "Style") return "preferences-desktop-theme"
      if (cat == "Setup") return "preferences-system"
      if (cat ~ /^Install/) return "system-software-install"
      if (cat == "Remove") return "user-trash"
      if (cat == "Update") return "system-software-update"
      if (cat == "System") return "system-shutdown"
      if (cat == "App") return "applications-all"
      return "applications-utilities"
    }
    {
      line = $0
      cat = line
      sub(/:.*/, "", cat)
      sub(/ ›$/, "", cat)
      printf "%s\0icon\x1f%s\n", line, icon(cat)
    }'
}
categories() {
  cat <<'EOF'
Aplikácie ›
Learn ›
Trigger ›
Toggle ›
Style ›
Setup ›
Install ›
Remove ›
Update ›
System ›
EOF
}
term() {
  if command -v foot >/dev/null 2>&1; then foot sh -c "$1"; else kitty -e sh -c "$1"; fi
}
term_hold() {
  if [ "$TUCNIAK_LANG" = en ]; then term "$1; echo; read -p \"Done, Enter closes...\" x"
  else term "$1; echo; read -p \"Hotovo, Enter zatvorí...\" x"; fi
}
notify() { notify-send "tucniaK." "$(printf '%s\n' "$1" | tr_items)" 2>/dev/null || true; }
set_wall() {
  mkdir -p "$HOME/.config/tucniak"
  echo "$1" > "$HOME/.config/tucniak/current-wallpaper"
  awww img "$1" --transition-type fade --transition-duration 1 >/dev/null 2>&1 || { awww-daemon >/dev/null 2>&1 & sleep 1; awww img "$1" >/dev/null 2>&1; }
}
pick_pkg() { # $1 = zoznam balíkov, nainštaluje vybraný
  p=$(printf '%s\n' $1 | menu)
  [ -n "$p" ] && term_hold "sudo apt update && sudo apt install -y $p"
}
toggle_file() { # $1 názov, vráti 0 ak bolo zapnuté (a vypne), 1 ak bolo vypnuté (a zapne)
  if [ -f "$STATE/$1" ]; then rm -f "$STATE/$1"; return 0; else : > "$STATE/$1"; return 1; fi
}

items() {
  cat <<'EOF'
Aplikácie: všetky aplikácie
Learn: klávesové skratky (Super+K)
Learn: o tucniaK.
Learn: čo je nové
Learn: privítanie
Learn: manuál tucniaK. (web)
Learn: Hyprland wiki
Learn: Debian wiki
Learn: neovim cheat sheet
Learn: Bash cheat sheet
Learn: Tmux cheat sheet
Learn: komunita (Bluesky)
Learn: režim bez stôp
Trigger: screenshot celej obrazovky
Trigger: screenshot výberu
Trigger: screenshot a anotácia (swappy)
Trigger: nahrávanie obrazovky štart/stop
Trigger: OCR text zo screenshotu
Trigger: história schránky
Trigger: emoji picker
Trigger: pripomienka
Trigger: pomodoro 25 minút
Trigger: zdieľanie súborov (LocalSend)
Trigger: transkódovať video
Trigger: transkódovať obrázok
Trigger: speed test
Toggle: nerušiť (notifikácie)
Toggle: idle zámok obrazovky
Toggle: skryť/zobraziť lištu
Toggle: priehľadnosť okien
Toggle: medzery medzi oknami
Toggle: night light
Style: téma Navy a mint
Style: téma Svetlá
Style: téma Tokyo Night
Style: téma Teplá
Style: téma Gruvbox
Style: téma Catppuccin
Style: téma Nord
Style: téma Dracula
Style: pozadie Mint bodky
Style: pozadie Vlny
Style: pozadie Horizont
Style: pozadie Kruhy
Style: pozadie Šachovnica
Style: pozadie Hory
Style: pozadie Konfety
Style: pozadie Dážď
Style: pozadie Nápis
Style: pozadie Schody
Style: font terminálu
Style: lišta hore/dole
Style: zaoblenie okien
Style: blur (rozmazanie)
Style: screensaver
Setup: sieť
Setup: zvuk
Setup: bluetooth
Setup: displej a monitory
Setup: klávesnica, myš a touchpad
Setup: predvolené aplikácie
Setup: jazyk (slovenčina / English)
Setup: firewall
Setup: editovať configy
Setup: editovať klávesové skratky
Setup: časové pásmo
Setup: používateľ a heslo
Setup: reset configov tucniaK.
Install: nainštalovať balík
Install: TUI aplikácie
Install: Docker a služby
Install: vývojárske nástroje
Install: gaming
Learn: zdroje balíkov (Debian)
Learn: Windows aplikácie a .exe
Setup: napájanie a batéria
Setup: tlačiareň a skener
Setup: hardvér (NVIDIA, kodeky, fingerprint)
Setup: nastavenia (všetko)
Setup: prístupnosť
Setup: informácie o systéme
Setup: disky a USB
Install: Windows aplikácie (Bottles)
Install: multimédiá (video, Spotify, Netflix)
Install: kancelária (Office dokumenty)
Install: prehliadač
Install: editor a terminál
Install: pridať web appku
Install: Tor Browser (voliteľné)
Install: IRC klient Halloy (#tucniak)
Install balíček: kancelária LibreOffice
Install balíček: kancelária OnlyOffice
Install balíček: tvorba
Install balíček: hry rozšírené
Install balíček: vývoj
Install balíček: komunikácia
Install balíček: virtualizácia
Install balíček: vybrať balíčky (welcome)
Install AI: Claude Code
Install AI: Codex
Install AI: Gemini CLI
Install AI: web appka ChatGPT
Install AI: web appka Claude
Remove: odinštalovať balík
Remove: odstrániť web appku
Remove: odinštalovať prehliadač
Remove: vyčistiť systém (autoremove a cache)
Update: aktualizovať systém
Update: firmware (fwupd)
Update: synchronizovať čas
Update: zmeniť heslo
Update: reštartovať služby a lištu
Update: migrácia a záloha configov
System: zamknúť
System: screensaver
System: suspend (uspanie)
System: hibernate
System: odhlásiť
System: reštartovať
System: vypnúť
EOF
  # vlastné položky používateľa: ~/.config/tucniak/menu-user.txt, formát "Názov | príkaz"
  if [ -f "$HOME/.config/tucniak/menu-user.txt" ]; then
    grep -v '^[[:space:]]*#' "$HOME/.config/tucniak/menu-user.txt" | grep '|' | cut -d'|' -f1 | sed 's/[[:space:]]*$//'
  fi
  for d in /usr/share/applications "$HOME/.local/share/applications"; do
    [ -d "$d" ] || continue
    grep -l '^Type=Application' "$d"/*.desktop 2>/dev/null | while read -r f; do
      grep -q '^NoDisplay=true' "$f" && continue
      name=$(grep -m1 '^Name=' "$f" | cut -d= -f2-)
      [ -n "$name" ] && printf 'App: %s\n' "$name"
    done
  done | sort -u
}

if [ -n "$FILTER" ]; then
  choice=$(items | grep "^$FILTER" | grep -v '^Setup: nastavenia' | tr_items | add_icons | menu 14)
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
  "Aplikácie:"*) if command -v fuzzel >/dev/null 2>&1; then fuzzel; else fuzzel; fi ;;
  # Learn
  "Learn: klávesové"*) "$HOME/.local/bin/tucniak-cheatsheet.sh" ;;
  "Learn: o tucniaK.") term_hold 'clear; echo tucniaK.; echo "Debian + Hyprland pre ľudí zvyknutých na Debian. / for people used to Debian."; echo; fastfetch; echo; [ -f /usr/share/tucniak/CHANGELOG.md ] && head -30 /usr/share/tucniak/CHANGELOG.md' ;;
  "Learn: čo je nové")
    if [ "$TUCNIAK_LANG" = en ] && [ -f /usr/share/tucniak/CHANGELOG.en.md ]; then term 'less /usr/share/tucniak/CHANGELOG.en.md'
    else term 'less /usr/share/tucniak/CHANGELOG.md 2>/dev/null || less "$HOME/CHANGELOG.md"'; fi ;;
  "Learn: privítanie") "$HOME/.local/bin/tucniak-welcome.sh" --force ;;
  "Learn: režim bez stôp")
    if [ "$TUCNIAK_LANG" = en ]; then term_hold 'clear; echo "No-trace mode"; echo; echo "When booting from USB, pick in the GRUB menu:"; echo "  tucniaK. rezim bez stop (live v RAM)"; echo; echo "The whole system runs only in RAM, nothing is written to disk,"; echo "no swap and no persistence. No traces remain after shutdown."; echo; echo "Note: you need enough RAM, at least 8 GB recommended."'
    else term_hold 'clear; echo "Režim bez stôp"; echo; echo "Pri boote z USB si v GRUB menu vyber:"; echo "  tucniaK. rezim bez stop (live v RAM)"; echo; echo "Celý systém beží len v RAM, nič sa nezapisuje na disk,"; echo "nepoužíva sa swap ani persistence. Po vypnutí nezostanú stopy."; echo; echo "Pozor: potrebuješ dosť RAM, aspoň 8 GB odporúčame."'; fi ;;
  "Learn: manuál"*) xdg-open https://kacmar.online/tucniak ;;
  "Learn: Hyprland wiki") xdg-open https://wiki.hypr.land ;;
  "Learn: Debian wiki") xdg-open https://wiki.debian.org ;;
  "Learn: neovim"*) term 'less "$HOME/.local/share/tucniak/cheatsheets/neovim.txt" 2>/dev/null || nvim +Tutor' ;;
  "Learn: Bash"*) term 'less "$HOME/.local/share/tucniak/cheatsheets/bash.txt"' ;;
  "Learn: Tmux"*) term 'less "$HOME/.local/share/tucniak/cheatsheets/tmux.txt"' ;;
  "Learn: komunita"*) xdg-open https://bsky.app/profile/kacmar.online ;;
  # Trigger capture a nástroje
  "Trigger: screenshot celej"*) "$HOME/.local/bin/tucniak-screenshot.sh" full ;;
  "Trigger: screenshot výberu") "$HOME/.local/bin/tucniak-screenshot.sh" area ;;
  "Trigger: screenshot a anotácia"*) "$HOME/.local/bin/tucniak-screenshot.sh" annotate ;;
  "Trigger: nahrávanie"*)
    if pgrep -x wf-recorder >/dev/null; then pkill -INT -x wf-recorder; notify "Nahrávanie uložené do ~/Videos"
    else mkdir -p "$HOME/Videos"; wf-recorder -f "$HOME/Videos/tucniak-$(date +%Y%m%d-%H%M%S).mp4" >/dev/null 2>&1 & notify "Nahrávam obrazovku, stop cez menu Trigger"; fi ;;
  "Trigger: OCR"*)
    grim -g "$(slurp)" - | tesseract stdin stdout -l slk+eng 2>/dev/null | wl-copy && notify "OCR text skopírovaný do schránky" ;;
  "Trigger: história"*) "$HOME/.local/bin/tucniak-clipboard.sh" ;;
  "Trigger: emoji"*) "$HOME/.local/bin/tucniak-emoji.sh" ;;
  "Trigger: pripomienka")
    m=$(printf '5\n15\n30\n60\n' | menu); [ -n "$m" ] && (sleep $((m*60)); notify-send "Pripomienka tucniaK." "Uplynulo $m minút") & notify "Pripomienka o $m minút" ;;
  "Trigger: pomodoro"*)
    (notify-send "Pomodoro" "25 minút sústredenia"; sleep 1500; notify-send "Pomodoro" "Hotovo, 5 minút pauza"; sleep 300; notify-send "Pomodoro" "Pauza skončila") & ;;
  "Trigger: zdieľanie"*)
    if command -v localsend >/dev/null 2>&1; then localsend >/dev/null 2>&1 &
    elif command -v flatpak >/dev/null 2>&1; then term_hold 'flatpak install -y flathub org.localsend.localsend_app && flatpak run org.localsend.localsend_app'
    else notify "LocalSend nie je nainštalovaný"; fi ;;
  "Trigger: transkódovať video") term_hold 'read -p "Cesta k videu: " f; ffmpeg -i "$f" -c:v libx264 -crf 23 -c:a aac "${f%.*}-tucniak.mp4"' ;;
  "Trigger: transkódovať obrázok") term_hold 'read -p "Cesta k obrázku: " f; convert "$f" "${f%.*}.webp" 2>/dev/null || ffmpeg -i "$f" "${f%.*}.webp"' ;;
  "Trigger: speed test") term_hold 'command -v speedtest-cli >/dev/null && speedtest-cli || curl -s https://raw.githubusercontent.com/sivel/speedtest-cli/master/speedtest.py | python3 -' ;;
  "Install: kancelária"*) pick_pkg "libreoffice libreoffice-writer libreoffice-calc libreoffice-impress" ;;
  "Install: multimédiá"*) pick_pkg "mpv vlc celluloid" ;;
  "Install: Windows aplikácie"*) term_hold 'flatpak install -y flathub com.usebottles.bottles && flatpak run com.usebottles.bottles' ;;
  "Setup: tlačiareň"*) system-config-printer >/dev/null 2>&1 & ;;
  "Setup: hardvér"*) term_hold '"$HOME/.local/bin/tucniak-hardware.sh"' ;;
  "Setup: nastavenia"*) exec "$HOME/.local/bin/tucniak-menu.sh" Setup ;;
  "Setup: prístupnosť") "$HOME/.local/bin/tucniak-accessibility.sh" ;;
  "Setup: informácie o systéme") term_hold 'fastfetch; echo; uname -a; echo; lsblk -o NAME,SIZE,TYPE,MOUNTPOINTS; echo; free -h; df -h /' ;;
  "Setup: disky a USB")
    if command -v gnome-disks >/dev/null 2>&1; then gnome-disks >/dev/null 2>&1 &
    else term_hold 'lsblk -o NAME,SIZE,TYPE,MODEL,MOUNTPOINTS; echo; echo "Grafický správca diskov: sudo apt install gnome-disk-utility"' ; fi ;;
  "Setup: napájanie"*) term_hold 'powerprofilesctl list; echo; read -p "Profil (balanced/performance/power-saver): " pr; [ -n "$pr" ] && powerprofilesctl set "$pr"; powerprofilesctl get' ;;
  "Learn: Windows aplikácie"*) term_hold 'echo "Programy .exe z Windowsu v tucniaK. priamo nebežia."; echo "Väčšina vecí má linuxovú alebo webovú verziu:"; echo "  Office -> Install: kancelária, alebo office.com v prehliadači"; echo "  Teams/Zoom -> webová verzia v Brave Origin"; echo "  Hry -> Install: gaming (Steam a Proton)"; echo "  Ostatné .exe -> Install: Windows aplikácie (Bottles)"' ;;
  "Learn: zdroje balíkov"*) term_hold 'echo "Zdroje balíkov tucniaK.:"; grep -rh ^deb /etc/apt/sources.list /etc/apt/sources.list.d/ 2>/dev/null; grep -rh ^URIs /etc/apt/sources.list.d/*.sources 2>/dev/null; echo; echo "Debian 13 stable + backports pre Hyprland, Brave a VSCodium repozitáre."; echo "Non-free firmware je zapnutý kvôli wifi a grafike na reálnom hardvéri."' ;;
  # Toggle prepínače
  "Toggle: nerušiť"*)
    if command -v swaync-client >/dev/null 2>&1; then swaync-client -d >/dev/null; notify "Nerušiť prepnuté"
    else swaync-client -d 2>/dev/null; notify "Nerušiť prepnuté"; fi ;;
  "Toggle: idle zámok"*)
    if pgrep -x hypridle >/dev/null; then pkill -x hypridle; notify "Idle zámok vypnutý"
    else hypridle >/dev/null 2>&1 & notify "Idle zámok zapnutý"; fi ;;
  "Toggle: skryť"*)
    if pgrep -x waybar >/dev/null; then pkill -x waybar; notify "Lišta skrytá"
    else waybar >/dev/null 2>&1 & waybar -c "$HOME/.config/waybar/dock.json" -s "$HOME/.config/waybar/dock.css" >/dev/null 2>&1 & notify "Lišta zobrazená"; fi ;;
  "Toggle: priehľadnosť"*)
    if toggle_file opacity; then hyprctl keyword decoration:active_opacity 1.0 >/dev/null; hyprctl keyword decoration:inactive_opacity 1.0 >/dev/null; notify "Priehľadnosť vypnutá"
    else hyprctl keyword decoration:active_opacity 0.95 >/dev/null; hyprctl keyword decoration:inactive_opacity 0.85 >/dev/null; notify "Priehľadnosť zapnutá"; fi ;;
  "Toggle: medzery"*)
    if toggle_file gaps; then hyprctl keyword general:gaps_in 5 >/dev/null; hyprctl keyword general:gaps_out 10 >/dev/null; notify "Medzery zapnuté"
    else hyprctl keyword general:gaps_in 0 >/dev/null; hyprctl keyword general:gaps_out 0 >/dev/null; notify "Medzery vypnuté"; fi ;;
  "Toggle: night light") "$HOME/.local/bin/tucniak-nightlight.sh" ;;
  # Style
  "Style: téma Navy a mint") "$HOME/.local/bin/tucniak-theme.sh" navy-mint ;;
  "Style: téma Svetlá") "$HOME/.local/bin/tucniak-theme.sh" svetla ;;
  "Style: téma Tokyo Night") "$HOME/.local/bin/tucniak-theme.sh" tokyo-night ;;
  "Style: téma Teplá") "$HOME/.local/bin/tucniak-theme.sh" tepla ;;
  "Style: téma Gruvbox") "$HOME/.local/bin/tucniak-theme.sh" gruvbox ;;
  "Style: téma Catppuccin") "$HOME/.local/bin/tucniak-theme.sh" catppuccin ;;
  "Style: téma Nord") "$HOME/.local/bin/tucniak-theme.sh" nord ;;
  "Style: téma Dracula") "$HOME/.local/bin/tucniak-theme.sh" dracula ;;
  "Style: pozadie Mint"*) set_wall "$WALLDIR/wallpaper-2-bodky.png" ;;
  "Style: pozadie Vlny") set_wall "$WALLDIR/wallpaper-5-vlny.png" ;;
  "Style: pozadie Horizont") set_wall "$WALLDIR/wallpaper-7-horizont.png" ;;
  "Style: pozadie Kruhy") set_wall "$WALLDIR/wallpaper-8-kruhy.png" ;;
  "Style: pozadie Šachovnica") set_wall "$WALLDIR/wallpaper-15-sachovnica.png" ;;
  "Style: pozadie Hory") set_wall "$WALLDIR/wallpaper-11-hory.png" ;;
  "Style: pozadie Konfety") set_wall "$WALLDIR/wallpaper-14-konfety.png" ;;
  "Style: pozadie Dážď") set_wall "$WALLDIR/wallpaper-18-dazd.png" ;;
  "Style: pozadie Nápis") set_wall "$WALLDIR/wallpaper-19-napis.png" ;;
  "Style: pozadie Schody") set_wall "$WALLDIR/wallpaper-22-schody.png" ;;
  "Style: font terminálu")
    f=$(fc-list : family | tr ',' '\n' | sort -u | menu)
    [ -n "$f" ] && { sed -i "s|^font=.*|font=$f:size=11|" "$HOME/.config/foot/foot.ini" 2>/dev/null; notify "Font terminálu: $f"; } ;;
  "Style: lišta hore/dole")
    cfg="$HOME/.config/waybar/config"
    if grep -q '"position": "bottom"' "$cfg"; then sed -i 's/"position": "bottom"/"position": "top"/' "$cfg"
    else sed -i 's/"position": "top"/"position": "bottom"/' "$cfg"; fi
    pkill -x waybar; sleep 1; waybar >/dev/null 2>&1 & waybar -c "$HOME/.config/waybar/dock.json" -s "$HOME/.config/waybar/dock.css" >/dev/null 2>&1 & ;;
  "Style: zaoblenie okien")
    if toggle_file rounding; then hyprctl keyword decoration:rounding 10 >/dev/null; notify "Zaoblenie zapnuté"
    else hyprctl keyword decoration:rounding 0 >/dev/null; notify "Zaoblenie vypnuté"; fi ;;
  "Style: blur"*)
    if toggle_file blur; then hyprctl keyword decoration:blur:enabled true >/dev/null; notify "Blur zapnutý"
    else hyprctl keyword decoration:blur:enabled false >/dev/null; notify "Blur vypnutý"; fi ;;
  "Style: screensaver"|"System: screensaver")
    if command -v cmatrix >/dev/null 2>&1; then term 'cmatrix -b'; else hyprlock; fi ;;
  # Setup
  "Setup: sieť") exec $HOME/.local/bin/tucniak-wifi.sh ;;
  "Setup: zvuk") if command -v pwvucontrol >/dev/null 2>&1; then pwvucontrol; else pwvucontrol; fi ;;
  "Setup: bluetooth") blueman-manager ;;
  "Setup: displej"*)
    if command -v nwg-displays >/dev/null 2>&1; then nwg-displays
    elif command -v wdisplays >/dev/null 2>&1; then wdisplays
    else term_hold 'hyprctl monitors'; fi ;;
  "Setup: klávesnica"*) term_hold 'hyprctl devices; echo; echo "Nastavenia vstupu sú v ~/.config/hypr/hyprland.conf v sekcii input."; read -p "Otvoriť config? Enter áno, Ctrl+C nie " x; ${EDITOR:-nvim} "$HOME/.config/hypr/hyprland.conf"' ;;
  "Setup: predvolené"*) term_hold 'echo "Prehliadač: $(xdg-settings get default-web-browser)"; echo "Súbory: $(xdg-mime query default inode/directory)"; echo "Text: $(xdg-mime query default text/plain)"; echo; read -p "Nastaviť Brave Origin ako prehliadač? Enter áno " x; xdg-settings set default-web-browser brave-origin.desktop' ;;
  "Setup: jazyk"*) "$HOME/.local/bin/tucniak-lang.sh" select ;;
  "Setup: firewall") term_hold 'sudo ufw status verbose; echo; read -p "Zapnúť firewall (ufw enable)? Enter áno, Ctrl+C nie " x; sudo ufw enable' ;;
  "Setup: editovať configy")
    f=$(printf '%s\n' hyprland.conf waybar/config waybar/style.css fuzzel/fuzzel.ini foot/foot.ini swaync/style.css | menu)
    case "$f" in
      hyprland.conf) ${EDITOR:-nvim} "$HOME/.config/hypr/hyprland.conf" & ;;
      *) [ -n "$f" ] && term "\${EDITOR:-nvim} \"\$HOME/.config/$f\"" ;;
    esac ;;
  "Setup: editovať klávesové"*) term '${EDITOR:-nvim} "$HOME/.config/hypr/hyprland.conf"' ;;
  "Setup: časové pásmo") term_hold 'timedatectl; echo; read -p "Nové pásmo (napr. Europe/Bratislava): " z; [ -n "$z" ] && sudo timedatectl set-timezone "$z"' ;;
  "Setup: používateľ a heslo") term_hold 'id; echo; passwd' ;;
  "Setup: reset configov"*) term_hold 'read -p "Zálohovať a resetnúť configy tucniaK. zo skel? Napíš RESET: " x; [ "$x" = RESET ] && { cp -a "$HOME/.config" "$HOME/config-backups/reset-$(date +%Y%m%d-%H%M%S)"; cp -a /etc/skel/.config/. "$HOME/.config/"; echo Hotovo, odhlás sa a prihlás znova; }' ;;
  # Install
  "Install: nainštalovať balík") "$HOME/.local/bin/tucniak-install.sh" ;;
  "Install: TUI aplikácie") pick_pkg "btop lazygit ranger ncdu mc nnn lf vifm calcurse newsboat" ;;
  "Install: Docker a služby") term_hold 'sudo apt update && sudo apt install -y docker.io docker-compose && sudo usermod -aG docker "$USER" && echo "Odhlás sa a prihlás znova pre skupinu docker"' ;;
  "Install: vývojárske nástroje") pick_pkg "nodejs npm golang cargo rustc default-jdk php python3-pip sqlite3 postgresql-client mariadb-client redis-tools" ;;
  "Install: gaming") term_hold 'sudo dpkg --add-architecture i386 && sudo apt update && sudo apt install -y steam-installer mangohud gamemode' ;;
  "Install: prehliadač") pick_pkg "brave-origin firefox-esr chromium" ;;
  "Install: editor a terminál") pick_pkg "codium neovim foot kitty ghostty helix micro" ;;
  "Install: pridať web appku") "$HOME/.local/bin/tucniak-webapp.sh" add ;;
  "Install: Tor Browser (voliteľné)") term_hold 'sudo apt update && sudo apt install -y torbrowser-launcher && echo "Tor Browser nainštalovaný, nájdeš ho v aplikáciách" ' ;;
  "Install: IRC klient Halloy"*) "$HOME/.local/bin/tucniak-irc.sh" >/dev/null 2>&1 & ;;
  "Install balíček: kancelária LibreOffice") "$HOME/.local/bin/tucniak-bundles.sh" kancelaria-libreoffice ;;
  "Install balíček: kancelária OnlyOffice") "$HOME/.local/bin/tucniak-bundles.sh" kancelaria-onlyoffice ;;
  "Install balíček: tvorba") "$HOME/.local/bin/tucniak-bundles.sh" tvorba ;;
  "Install balíček: hry"*) "$HOME/.local/bin/tucniak-bundles.sh" hry ;;
  "Install balíček: vývoj") "$HOME/.local/bin/tucniak-bundles.sh" vyvoj ;;
  "Install balíček: komunikácia") "$HOME/.local/bin/tucniak-bundles.sh" komunikacia ;;
  "Install balíček: virtualizácia") "$HOME/.local/bin/tucniak-bundles.sh" virtualizacia ;;
  "Install balíček: vybrať"*) "$HOME/.local/bin/tucniak-bundles.sh" ;;
  "Install AI: Claude Code") term_hold 'curl -fsSL https://claude.ai/install.sh | bash' ;;
  "Install AI: Codex") term_hold 'curl -fsSL https://chatgpt.com/codex/install.sh | sh' ;;
  "Install AI: Gemini CLI") term_hold 'command -v npm >/dev/null 2>&1 || sudo apt install -y nodejs npm; npm install -g --prefix="$HOME/.local" @google/gemini-cli' ;;
  "Install AI: web appka ChatGPT") "$HOME/.local/bin/tucniak-webapp.sh" add ChatGPT https://chatgpt.com ;;
  "Install AI: web appka Claude") "$HOME/.local/bin/tucniak-webapp.sh" add Claude https://claude.ai ;;
  # Remove
  "Remove: odinštalovať balík")
    p=$(dpkg-query -W -f='${Package}\n' | menu); [ -n "$p" ] && term_hold "sudo apt remove -y $p" ;;
  "Remove: odstrániť web appku") "$HOME/.local/bin/tucniak-webapp.sh" remove ;;
  "Remove: odinštalovať prehliadač") pick_pkg_remove=1; p=$(printf 'brave-origin\nfirefox-esr\nchromium\n' | menu); [ -n "$p" ] && term_hold "sudo apt remove -y $p" ;;
  "Remove: vyčistiť systém"*) term_hold 'sudo apt autoremove -y && sudo apt autoclean && journalctl --vacuum-time=7d' ;;
  # Update
  "Update: aktualizovať systém") term_hold 'sudo apt update && sudo apt full-upgrade' ;;
  "Update: firmware"*) term_hold 'command -v fwupdmgr >/dev/null || sudo apt install -y fwupd; fwupdmgr refresh; fwupdmgr get-updates; fwupdmgr update' ;;
  "Update: synchronizovať čas") term_hold 'timedatectl; sudo timedatectl set-ntp true; timedatectl' ;;
  "Update: zmeniť heslo") term_hold 'passwd' ;;
  "Update: reštartovať služby"*) pkill -x waybar; sleep 1; waybar >/dev/null 2>&1 & waybar -c "$HOME/.config/waybar/dock.json" -s "$HOME/.config/waybar/dock.css" >/dev/null 2>&1 & notify "Lišta a dock reštartované" ;;
  "Update: migrácia"*) term_hold 'mkdir -p "$HOME/config-backups"; tar czf "$HOME/config-backups/tucniak-config-$(date +%Y%m%d-%H%M%S).tar.gz" -C "$HOME" .config .local/bin CHANGELOG.md 2>/dev/null; ls -lh "$HOME/config-backups" | tail -5' ;;
  # System
  "System: zamknúť") hyprlock ;;
  "System: suspend"*) systemctl suspend ;;
  "System: hibernate") systemctl hibernate ;;
  "System: odhlásiť") hyprctl dispatch exit ;;
  "System: reštartovať") systemctl reboot ;;
  "System: vypnúť") systemctl poweroff ;;
  "App: "*)
    name=${choice#App: }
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
