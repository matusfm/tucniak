#!/bin/sh
# Volitelne balicky aplikacii: nic sa neinstaluje automaticky,
# pouzivatel si vyberie a instalacia bezi v terminali so sudo heslom.
# Pouzitie: tucniak-bundles.sh [kancelaria|tvorba|hry|vyvoj|komunikacia|virtualizacia]
L=$(cat "$HOME/.config/tucniak/lang" 2>/dev/null || echo sk)
case "$L" in sk|en|cs|de|pl|hu|uk|fr|es|it) L10N="$L" ;; *) L10N="sk" ;; esac
case "$L" in de) HUN="hunspell-de-de" ;; en) HUN="hunspell-en-us" ;; *) HUN="hunspell-$L10N" ;; esac

run_term() {
  if command -v foot >/dev/null 2>&1; then foot sh -c "$1; echo; read -p 'Hotovo, Enter zatvorí...' x"
  else sh -c "$1"; fi
}
apt_install() { run_term "sudo apt update && sudo apt install -y $1"; }
flatpak_install() { run_term "flatpak install -y flathub $1"; }

bundle() {
  case "$1" in
    kancelaria-libreoffice) apt_install "libreoffice libreoffice-l10n-$L10N $HUN" ;;
    kancelaria-onlyoffice) flatpak_install "org.onlyoffice.desktopeditors" ;;
    tvorba) apt_install "gimp krita inkscape blender kdenlive obs-studio audacity" ;;
    hry) apt_install "lutris retroarch gamescope moonlight-qt" ;;
    vyvoj) apt_install "git build-essential neovim tmux distrobox podman" ;;
    komunikacia) apt_install "thunderbird thunderbird-l10n-$L10N" ;;
    komunikacia-irc) "$HOME/.local/bin/tucniak-irc.sh" >/dev/null 2>&1 & ;;
    komunikacia-signal) flatpak_install "org.signal.Signal" ;;
    komunikacia-obsidian) flatpak_install "md.obsidian.Obsidian" ;;
    virtualizacia) apt_install "virt-manager qemu-system-x86 libvirt-daemon-system" ;;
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
    FALSE "virtualizacia" "Virtualizácia" "virt-manager, QEMU" 2>/dev/null) || exit 0
  [ -n "$sel" ] || exit 0
  oldIFS=$IFS; IFS='|'
  for b in $sel; do IFS=$oldIFS; bundle "$b"; IFS='|'; done
  IFS=$oldIFS
else
  b=$(printf '%s\n' kancelaria-libreoffice kancelaria-onlyoffice tvorba hry vyvoj \
      komunikacia komunikacia-irc komunikacia-signal komunikacia-obsidian virtualizacia \
      | fuzzel --dmenu --prompt "tucniaK.: " --width 60 --lines 10)
  [ -n "$b" ] && bundle "$b"
fi
