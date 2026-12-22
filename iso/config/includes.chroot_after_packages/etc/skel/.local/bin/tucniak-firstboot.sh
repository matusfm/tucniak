#!/bin/sh
# tucniaK. prvý boot sprievodca: jazyk, wifi, klávesnica, časové pásmo
# Účet a heslo rieši Calamares pri inštalácii, tu len doladenie po prvom prihlásení.
grep -q "boot=live" /proc/cmdline 2>/dev/null && [ "$1" != "--force" ] && exit 0
FLAG="$HOME/.config/tucniak/firstboot-done"
[ -f "$FLAG" ] && [ "$1" != "--force" ] && exit 0
mkdir -p "$HOME/.config/tucniak"
LANGSEL=$(cat "$HOME/.config/tucniak/lang" 2>/dev/null || echo sk)

if command -v zenity >/dev/null 2>&1; then
  # jazyk ako prvá voľba, zvyšok sprievodcu už v ňom
  choice=$(printf 'Slovenčina\nEnglish\nČeština\nDeutsch\nPolski\nMagyar\nУкраїнська\nFrançais\nEspañol\nItaliano\n' | zenity --width=560 --height=420 --list --title="tucniaK." --column="Jazyk / Language" 2>/dev/null)
  case "$choice" in
    English) LANGSEL=en ;; Čeština) LANGSEL=cs ;; Deutsch) LANGSEL=de ;;
    Polski) LANGSEL=pl ;; Magyar) LANGSEL=hu ;; Українська) LANGSEL=uk ;;
    Français) LANGSEL=fr ;; Español) LANGSEL=es ;; Italiano) LANGSEL=it ;;
    Slovenčina) LANGSEL=sk ;;
  esac
  "$HOME/.local/bin/tucniak-lang.sh" set "$LANGSEL" >/dev/null 2>&1 || echo "$LANGSEL" > "$HOME/.config/tucniak/lang"
  case "$LANGSEL" in
    en) WELCOME="Welcome to tucniaK.!\n\nWe will go through wifi, keyboard and time zone.\nSuper opens the menu, Super+K shortcuts."
        T_NET="Network"; T_KB="Keyboard"; T_LAYOUT="Layout"; T_TZ="Time zone"; T_ZONE="Zone"
        T_DONE="Done. The menu is Super, shortcuts Super+K.\nHave a nice day with the penguin."; KBDEF="us" ;;
    cs) WELCOME="Vítejte v tucniaK.!\n\nProjdem wifi, klávesnici a časové pásmo.\nSuper otevře menu, Super+K zkratky."
        T_NET="Síť"; T_KB="Klávesnice"; T_LAYOUT="Rozložení"; T_TZ="Časové pásmo"; T_ZONE="Pásmo"
        T_DONE="Hotovo. Menu je Super, zkratky Super+K.\nHezký den s tučňákem."; KBDEF="cz" ;;
    de) WELCOME="Willkommen bei tucniaK.!\n\nWir gehen WLAN, Tastatur und Zeitzone durch.\nSuper öffnet das Menü, Super+K die Kürzel."
        T_NET="Netzwerk"; T_KB="Tastatur"; T_LAYOUT="Layout"; T_TZ="Zeitzone"; T_ZONE="Zone"
        T_DONE="Fertig. Das Menü ist Super, Kürzel Super+K.\nEinen schönen Tag mit dem Pinguin."; KBDEF="de" ;;
    pl) WELCOME="Witaj w tucniaK.!\n\nPrzejdziemy wifi, klawiaturę i strefę czasową.\nSuper otwiera menu, Super+K skróty."
        T_NET="Sieć"; T_KB="Klawiatura"; T_LAYOUT="Układ"; T_TZ="Strefa czasowa"; T_ZONE="Strefa"
        T_DONE="Gotowe. Menu to Super, skróty Super+K.\nMiłego dnia z pingwinem."; KBDEF="pl" ;;
    hu) WELCOME="Üdvözöl a tucniaK.!\n\nVégigmegyünk a wifin, billentyűzeten és időzónán.\nA Super nyitja a menüt, Super+K a parancsokat."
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
    *)  WELCOME="Vitaj v tucniaK.!\n\nPrejdeme wifi, klávesnicu a časové pásmo.\nSuper otvorí menu, Super+K skratky."
        T_NET="Sieť"; T_KB="Klávesnica"; T_LAYOUT="Rozloženie"; T_TZ="Časové pásmo"; T_ZONE="Pásmo"
        T_DONE="Hotovo. Menu je Super, skratky Super+K.\nPekný deň s tučniakom."; KBDEF="sk" ;;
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
  kb=$(printf '%s\nsk\ncz\nus\nde\npl\nhu\nua\nfr\nes\nit\n' "$KBDEF" | awk '!seen[$0]++' | zenity --width=560 --height=420 --list --title="$T_KB" --column="$T_LAYOUT" 2>/dev/null)
  [ -n "$kb" ] && hyprctl keyword input:kb_layout "$kb" >/dev/null 2>&1 && \
    sed -i "s|kb_layout = .*|kb_layout = $kb|" "$HOME/.config/hypr/hyprland.conf" 2>/dev/null
  tz=$(printf 'Europe/Bratislava\nEurope/Prague\nEurope/Vienna\nEurope/Berlin\nEurope/Warsaw\nEurope/Budapest\nEurope/Kyiv\nEurope/Paris\nEurope/Madrid\nEurope/Rome\nUTC\n' | zenity --width=560 --height=420 --list --title="$T_TZ" --column="$T_ZONE" 2>/dev/null)
  [ -n "$tz" ] && timedatectl set-timezone "$tz" 2>/dev/null || true
  zenity --width=560 --height=300 --info --title="tucniaK." --text="$T_DONE" 2>/dev/null
else
  notify-send "tucniaK." "Vitaj! Menu Super, skratky Super+K" 2>/dev/null || true
fi
: > "$FLAG"
