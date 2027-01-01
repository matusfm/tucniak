#!/bin/sh
# SPDX-License-Identifier: MIT
# Copyright (c) 2026-2027 Matúš Kačmár
# tucniaK. jazyk: sk en cs de pl hu uk fr es it nl pt ro hr sl bg sr el sv da fi nb lt lv et ga mt
# Použitie: tucniak-lang.sh [get|set KOD|select|list]
# Nastavenie: ~/.config/tucniak/lang, locale cez environment.d a hyprland env,
# klávesnica kb_layout v hyprland.conf aj naživo cez hyprctl.
LANGFILE="$HOME/.config/tucniak/lang"
mkdir -p "$HOME/.config/tucniak"

# kód|natívny názov|locale|klávesnica|LANGUAGE|časové pásmo
lang_table() {
  cat <<'EOF'
sk|Slovenčina|sk_SK.UTF-8|sk|sk_SK:sk|Europe/Bratislava
en|English|en_US.UTF-8|us|en_US:en|Europe/London
cs|Čeština|cs_CZ.UTF-8|cz|cs_CZ:cs|Europe/Prague
de|Deutsch|de_DE.UTF-8|de|de_DE:de|Europe/Berlin
pl|Polski|pl_PL.UTF-8|pl|pl_PL:pl|Europe/Warsaw
hu|Magyar|hu_HU.UTF-8|hu|hu_HU:hu|Europe/Budapest
uk|Українська|uk_UA.UTF-8|ua|uk_UA:uk|Europe/Kyiv
fr|Français|fr_FR.UTF-8|fr|fr_FR:fr|Europe/Paris
es|Español|es_ES.UTF-8|es|es_ES:es|Europe/Madrid
it|Italiano|it_IT.UTF-8|it|it_IT:it|Europe/Rome
nl|Nederlands|nl_NL.UTF-8|nl|nl_NL:nl|Europe/Amsterdam
pt|Português|pt_PT.UTF-8|pt|pt_PT:pt|Europe/Lisbon
ro|Română|ro_RO.UTF-8|ro|ro_RO:ro|Europe/Bucharest
hr|Hrvatski|hr_HR.UTF-8|hr|hr_HR:hr|Europe/Zagreb
sl|Slovenščina|sl_SI.UTF-8|si|sl_SI:sl|Europe/Ljubljana
bg|Български|bg_BG.UTF-8|bg|bg_BG:bg|Europe/Sofia
sr|Srpski|sr_RS.UTF-8@latin|rs|sr_RS:sr|Europe/Belgrade
el|Ελληνικά|el_GR.UTF-8|gr|el_GR:el|Europe/Athens
sv|Svenska|sv_SE.UTF-8|se|sv_SE:sv|Europe/Stockholm
da|Dansk|da_DK.UTF-8|dk|da_DK:da|Europe/Copenhagen
fi|Suomi|fi_FI.UTF-8|fi|fi_FI:fi|Europe/Helsinki
nb|Norsk bokmål|nb_NO.UTF-8|no|nb_NO:nb|Europe/Oslo
lt|Lietuvių|lt_LT.UTF-8|lt|lt_LT:lt|Europe/Vilnius
lv|Latviešu|lv_LV.UTF-8|lv|lv_LV:lv|Europe/Riga
et|Eesti|et_EE.UTF-8|ee|et_EE:et|Europe/Tallinn
ga|Gaeilge|ga_IE.UTF-8|ie|ga_IE:ga|Europe/Dublin
mt|Malti|mt_MT.UTF-8|mt|mt_MT:mt|Europe/Malta
EOF
}

get_lang() {
  l=$(cat "$LANGFILE" 2>/dev/null)
  if lang_table | cut -d'|' -f1 | grep -qx "$l"; then echo "$l"; else echo sk; fi
}

set_lang() {
  row=$(lang_table | awk -F'|' -v c="$1" '$1==c')
  [ -n "$row" ] || row=$(lang_table | head -1)
  code=$(printf '%s' "$row" | cut -d'|' -f1)
  loc=$(printf '%s' "$row" | cut -d'|' -f3)
  kb=$(printf '%s' "$row" | cut -d'|' -f4)
  lng=$(printf '%s' "$row" | cut -d'|' -f5)
  echo "$code" > "$LANGFILE"
  mkdir -p "$HOME/.config/environment.d"
  printf 'LANG=%s\nLANGUAGE=%s\n' "$loc" "$lng" > "$HOME/.config/environment.d/10-tucniak-lang.conf"
  conf="$HOME/.config/hypr/hyprland.conf"
  if [ -f "$conf" ]; then
    if grep -q '^env = LANG,' "$conf"; then
      sed -i "s|^env = LANG,.*|env = LANG,$loc|" "$conf"
    else
      sed -i "1i env = LANG,$loc" "$conf"
    fi
    sed -i "s|kb_layout = .*|kb_layout = $kb|" "$conf"
  fi
  hyprctl keyword input:kb_layout "$kb" >/dev/null 2>&1 || true
  # Waybar clock si locale z LANG neberie, deň v týždni by zostal po anglicky.
  # Locale hodín preto prepíšeme priamo v konfigurácii hornej lišty.
  wconf="$HOME/.config/waybar/config"
  if [ -f "$wconf" ]; then
    if grep -q '"locale":' "$wconf"; then
      sed -i "s|\"locale\": \"[^\"]*\"|\"locale\": \"$loc\"|" "$wconf"
    else
      sed -i "s|\"clock\": {|\"clock\": {\n    \"locale\": \"$loc\",|" "$wconf"
    fi
  fi
  # swaync popisky podľa jazyka
  case "$code" in
    sk) n_title="Notifikácie"; n_clear="Vymazať všetko"; n_dnd="Nerušiť" ;;
    cs) n_title="Oznámení"; n_clear="Vymazat vše"; n_dnd="Nerušit" ;;
    de) n_title="Benachrichtigungen"; n_clear="Alle löschen"; n_dnd="Nicht stören" ;;
    pl) n_title="Powiadomienia"; n_clear="Wyczyść wszystko"; n_dnd="Nie przeszkadzać" ;;
    hu) n_title="Értesítések"; n_clear="Összes törlése"; n_dnd="Ne zavarj" ;;
    uk) n_title="Сповіщення"; n_clear="Очистити все"; n_dnd="Не турбувати" ;;
    fr) n_title="Notifications"; n_clear="Tout effacer"; n_dnd="Ne pas déranger" ;;
    es) n_title="Notificaciones"; n_clear="Borrar todo"; n_dnd="No molestar" ;;
    it) n_title="Notifiche"; n_clear="Cancella tutto"; n_dnd="Non disturbare" ;;
    nl) n_title="Meldingen"; n_clear="Alles wissen"; n_dnd="Niet storen" ;;
    pt) n_title="Notificações"; n_clear="Limpar tudo"; n_dnd="Não incomodar" ;;
    ro) n_title="Notificări"; n_clear="Șterge tot"; n_dnd="Nu deranja" ;;
    hr) n_title="Obavijesti"; n_clear="Obriši sve"; n_dnd="Ne ometaj" ;;
    sl) n_title="Obvestila"; n_clear="Počisti vse"; n_dnd="Ne moti" ;;
    bg) n_title="Известия"; n_clear="Изчисти всички"; n_dnd="Не безпокой" ;;
    sr) n_title="Obaveštenja"; n_clear="Obriši sve"; n_dnd="Ne uznemiravaj" ;;
    el) n_title="Ειδοποιήσεις"; n_clear="Εκκαθάριση όλων"; n_dnd="Μην ενοχλείτε" ;;
    sv) n_title="Aviseringar"; n_clear="Rensa alla"; n_dnd="Stör ej" ;;
    da) n_title="Notifikationer"; n_clear="Ryd alle"; n_dnd="Forstyr ikke" ;;
    fi) n_title="Ilmoitukset"; n_clear="Tyhjennä kaikki"; n_dnd="Älä häiritse" ;;
    nb) n_title="Varsler"; n_clear="Fjern alle"; n_dnd="Ikke forstyrr" ;;
    lt) n_title="Pranešimai"; n_clear="Išvalyti visus"; n_dnd="Netrukdyti" ;;
    lv) n_title="Paziņojumi"; n_clear="Notīrīt visus"; n_dnd="Netraucēt" ;;
    et) n_title="Teavitused"; n_clear="Kustuta kõik"; n_dnd="Mitte segada" ;;
    ga) n_title="Fógraí"; n_clear="Glan gach rud"; n_dnd="Ná cuir isteach" ;;
    mt) n_title="Notifiki"; n_clear="Ħassar kollox"; n_dnd="Tiddisturbax" ;;
    *)  n_title="Notifications"; n_clear="Clear All"; n_dnd="Do Not Disturb" ;;
  esac
  mkdir -p "$HOME/.config/swaync"
  printf '{"positionX":"right","positionY":"top","widgets":["title","dnd","notifications"],"widget-config":{"title":{"text":"%s","clear-all-button":true,"button-text":"%s"},"dnd":{"text":"%s"}}}\n' \
    "$n_title" "$n_clear" "$n_dnd" > "$HOME/.config/swaync/config.json"
  swaync-client --reload-config >/dev/null 2>&1 || true
  if command -v localectl >/dev/null 2>&1; then
    sudo -n localectl set-locale "LANG=$loc" >/dev/null 2>&1 || true
  fi
  case "$code" in
    sk) msg="Jazyk nastavený na slovenčinu. Pre celé locale sa odhlás a prihlás znova." ;;
    cs) msg="Jazyk nastaven na češtinu. Pro celé locale se odhlaste a přihlaste znovu." ;;
    de) msg="Sprache auf Deutsch eingestellt. Für die volle Locale ab- und wieder anmelden." ;;
    pl) msg="Język ustawiony na polski. Aby zastosować pełne locale, wyloguj się i zaloguj ponownie." ;;
    hu) msg="A nyelv magyarra állítva. A teljes locale-hoz jelentkezz ki és be újra." ;;
    uk) msg="Мову встановлено на українську. Для повної локалі вийдіть і увійдіть знову." ;;
    fr) msg="Langue définie sur le français. Déconnectez-vous et reconnectez-vous pour la locale complète." ;;
    es) msg="Idioma configurado en español. Cierra sesión y vuelve a entrar para la configuración regional completa." ;;
    it) msg="Lingua impostata su italiano. Esci e rientra per la locale completa." ;;
    nl) msg="Taal ingesteld op Nederlands. Meld je af en weer aan voor de volledige locale." ;;
    pt) msg="Idioma definido para Português. Termine sessão e volte a entrar para aplicar toda a locale." ;;
    ro) msg="Limba a fost setată la Română. Deconectează-te și conectează-te din nou pentru locale complet." ;;
    hr) msg="Jezik je postavljen na hrvatski. Odjavi se i ponovno prijavi za cijeli locale." ;;
    sl) msg="Jezik je nastavljen na slovenščino. Za celotno lokalizacijo se odjavite in znova prijavite." ;;
    bg) msg="Езикът е зададен на български. Излезте и влезте отново за пълната локализация." ;;
    sr) msg="Jezik je podešen na srpski. Odjavite se i ponovo se prijavite za ceo lokal." ;;
    el) msg="Η γλώσσα ορίστηκε σε ελληνικά. Αποσυνδεθείτε και συνδεθείτε ξανά για το πλήρες locale." ;;
    sv) msg="Språket är inställt på svenska. Logga ut och in igen för fullständig locale." ;;
    da) msg="Sproget er indstillet til dansk. Log ud og ind igen for fuld locale." ;;
    fi) msg="Kieli on asetettu suomeksi. Kirjaudu ulos ja takaisin sisään, jotta koko locale tulee käyttöön." ;;
    nb) msg="Språket er satt til norsk bokmål. Logg ut og inn igjen for full locale." ;;
    lt) msg="Kalba nustatyta į lietuvių. Norėdami taikyti visą lokalę, atsijunkite ir prisijunkite iš naujo." ;;
    lv) msg="Valoda iestatīta uz latviešu. Lai piemērotu pilnu lokāli, izrakstieties un piesakieties no jauna." ;;
    et) msg="Keel seatud eesti keelele. Täieliku locale jaoks logi välja ja uuesti sisse." ;;
    ga) msg="Tá an teanga socraithe go Gaeilge. Logáil amach agus isteach arís le haghaidh an locale iomlán." ;;
    mt) msg="Il-lingwa ġiet issettjata għall-Malti. Oħroġ u erġa' idħol għal-locale sħiħ." ;;
    *)  msg="Language set to English. Log out and back in for the full locale." ;;
  esac
  notify-send "tucniaK." "$msg" 2>/dev/null || true
}

case "${1:-get}" in
  get) get_lang ;;
  list) lang_table ;;
  set) set_lang "$2" ;;
  select)
    names=$(lang_table | cut -d'|' -f2)
    if command -v zenity >/dev/null 2>&1; then
      choice=$(printf '%s\n' "$names" | zenity --width=560 --height=420 --list --title="tucniaK. jazyk / language" --column="Jazyk / Language" 2>/dev/null)
    elif command -v fuzzel >/dev/null 2>&1; then
      choice=$(printf '%s\n' "$names" | fuzzel --dmenu --prompt "Jazyk / Language: " --width 40 --lines 27)
    else
      choice=""
    fi
    code=$(lang_table | awk -F'|' -v n="$choice" '$2==n {print $1}')
    [ -n "$code" ] && set_lang "$code"
    ;;
  *) echo "Použitie: $0 [get|set KOD|select|list]" >&2; exit 1 ;;
esac
