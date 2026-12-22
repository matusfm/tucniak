#!/bin/sh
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
