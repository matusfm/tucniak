#!/bin/sh
# Cheat sheet skratiek, vyhľadávateľný. Jazyk podľa ~/.config/tucniak/lang.
L=$(cat "$HOME/.config/tucniak/lang" 2>/dev/null || echo sk)
case "$L" in
cs) PROMPT="Zkratky"; cat <<'EOF' ;;
Super+Enter  terminál (foot)
Super+Space  spouštěč aplikací
Super  menu tucniaK.
Super+K  tento tahák
Super+B  Brave Origin
Super+E  soubory (Thunar)
Super+C  VSCodium
Super+Q  zavřít okno
Super+F  celá obrazovka
Super+V  plovoucí okno
Super+Shift+V  historie schránky
Super+Ctrl+E  výběr emoji
Super+Shift+N  noční světlo
Super+L  zamknout obrazovku
Super+1..5  pracovní plochy
Super+Shift+1..5  přesunout okno na plochu
Super+šipky  přesun fokusu
Print  snímek celé obrazovky
Super+Shift+S  snímek výběru
Super+Shift+E  odhlásit
Super+myš levá  přesun okna
Super+myš pravá  změna velikosti okna
EOF
de) PROMPT="Kürzel"; cat <<'EOF' ;;
Super+Enter  Terminal (foot)
Super+Space  Anwendungsstarter
Super  tucniaK.-Menü
Super+K  dieser Spickzettel
Super+B  Brave Origin
Super+E  Dateien (Thunar)
Super+C  VSCodium
Super+Q  Fenster schließen
Super+F  Vollbild
Super+V  schwebendes Fenster
Super+Shift+V  Zwischenablage-Verlauf
Super+Ctrl+E  Emoji-Auswahl
Super+Shift+N  Nachtlicht
Super+L  Bildschirm sperren
Super+1..5  Arbeitsflächen
Super+Shift+1..5  Fenster auf Arbeitsfläche verschieben
Super+Pfeile  Fokus verschieben
Print  Screenshot ganzer Bildschirm
Super+Shift+S  Screenshot Bereich
Super+Shift+E  abmelden
Super+linke Maus  Fenster verschieben
Super+rechte Maus  Fenstergröße ändern
EOF
pl) PROMPT="Skróty"; cat <<'EOF' ;;
Super+Enter  terminal (foot)
Super+Space  program uruchamiający aplikacje
Super  menu tucniaK.
Super+K  ta ściąga
Super+B  Brave Origin
Super+E  pliki (Thunar)
Super+C  VSCodium
Super+Q  zamknij okno
Super+F  pełny ekran
Super+V  okno pływające
Super+Shift+V  historia schowka
Super+Ctrl+E  wybór emoji
Super+Shift+N  światło nocne
Super+L  zablokuj ekran
Super+1..5  obszary robocze
Super+Shift+1..5  przenieś okno na obszar
Super+strzałki  przenieś fokus
Print  zrzut całego ekranu
Super+Shift+S  zrzut obszaru
Super+Shift+E  wyloguj
Super+lewy przycisk myszy  przenieś okno
Super+prawy przycisk myszy  zmień rozmiar okna
EOF
hu) PROMPT="Parancsok"; cat <<'EOF' ;;
Super+Enter  terminál (foot)
Super+Space  alkalmazásindító
Super  tucniaK. menü
Super+K  ez a puska
Super+B  Brave Origin
Super+E  fájlok (Thunar)
Super+C  VSCodium
Super+Q  ablak bezárása
Super+F  teljes képernyő
Super+V  lebegő ablak
Super+Shift+V  vágólap előzményei
Super+Ctrl+E  emoji választó
Super+Shift+N  éjszakai fény
Super+L  képernyő zárolása
Super+1..5  munkaterületek
Super+Shift+1..5  ablak áthelyezése munkaterületre
Super+nyilak  fókusz áthelyezése
Print  képernyőkép az egész képernyőről
Super+Shift+S  képernyőkép kijelölésről
Super+Shift+E  kijelentkezés
Super+bal egérgomb  ablak áthelyezése
Super+jobb egérgomb  ablak átméretezése
EOF
uk) PROMPT="Скорочення"; cat <<'EOF' ;;
Super+Enter  термінал (foot)
Super+Space  запускач застосунків
Super  меню tucniaK.
Super+K  ця шпаргалка
Super+B  Brave Origin
Super+E  файли (Thunar)
Super+C  VSCodium
Super+Q  закрити вікно
Super+F  на весь екран
Super+V  плаваюче вікно
Super+Shift+V  історія буфера обміну
Super+Ctrl+E  вибір емодзі
Super+Shift+N  нічне світло
Super+L  заблокувати екран
Super+1..5  робочі області
Super+Shift+1..5  перемістити вікно на область
Super+стрілки  перемістити фокус
Print  знімок усього екрана
Super+Shift+S  знімок області
Super+Shift+E  вийти
Super+ліва кнопка миші  перемістити вікно
Super+права кнопка миші  змінити розмір вікна
EOF
fr) PROMPT="Raccourcis"; cat <<'EOF' ;;
Super+Enter  terminal (foot)
Super+Space  lanceur d'applications
Super  menu tucniaK.
Super+K  cet aide-mémoire
Super+B  Brave Origin
Super+E  fichiers (Thunar)
Super+C  VSCodium
Super+Q  fermer la fenêtre
Super+F  plein écran
Super+V  fenêtre flottante
Super+Shift+V  historique du presse-papiers
Super+Ctrl+E  sélecteur d'emoji
Super+Shift+N  lumière nocturne
Super+L  verrouiller l'écran
Super+1..5  espaces de travail
Super+Shift+1..5  déplacer la fenêtre vers un espace
Super+flèches  déplacer le focus
Print  capture de tout l'écran
Super+Shift+S  capture d'une zone
Super+Shift+E  se déconnecter
Super+clic gauche  déplacer la fenêtre
Super+clic droit  redimensionner la fenêtre
EOF
es) PROMPT="Atajos"; cat <<'EOF' ;;
Super+Enter  terminal (foot)
Super+Space  lanzador de aplicaciones
Super  menú tucniaK.
Super+K  esta chuleta
Super+B  Brave Origin
Super+E  archivos (Thunar)
Super+C  VSCodium
Super+Q  cerrar ventana
Super+F  pantalla completa
Super+V  ventana flotante
Super+Shift+V  historial del portapapeles
Super+Ctrl+E  selector de emoji
Super+Shift+N  luz nocturna
Super+L  bloquear pantalla
Super+1..5  espacios de trabajo
Super+Shift+1..5  mover ventana a un espacio
Super+flechas  mover el foco
Print  captura de toda la pantalla
Super+Shift+S  captura de una zona
Super+Shift+E  cerrar sesión
Super+clic izquierdo  mover ventana
Super+clic derecho  cambiar tamaño de ventana
EOF
it) PROMPT="Scorciatoie"; cat <<'EOF' ;;
Super+Enter  terminale (foot)
Super+Space  avviatore di applicazioni
Super  menu tucniaK.
Super+K  questo promemoria
Super+B  Brave Origin
Super+E  file (Thunar)
Super+C  VSCodium
Super+Q  chiudi finestra
Super+F  schermo intero
Super+V  finestra flottante
Super+Shift+V  cronologia degli appunti
Super+Ctrl+E  selettore emoji
Super+Shift+N  luce notturna
Super+L  blocca schermo
Super+1..5  aree di lavoro
Super+Shift+1..5  sposta finestra su un'area
Super+frecce  sposta il focus
Print  screenshot di tutto lo schermo
Super+Shift+S  screenshot di un'area
Super+Shift+E  esci
Super+clic sinistro  sposta finestra
Super+clic destro  ridimensiona finestra
EOF
nl) PROMPT="Sneltoetsen"; cat <<'EOF' ;;
Super+Enter  terminal (foot)
Super+Space  applicatiestarter
Super  tucniaK.-menu
Super+K  dit spiekbriefje
Super+B  Brave Origin
Super+E  bestanden (Thunar)
Super+C  VSCodium
Super+Q  venster sluiten
Super+F  volledig scherm
Super+V  zwevend venster
Super+Shift+V  klembordgeschiedenis
Super+Ctrl+E  emoji-kiezer
Super+Shift+N  nachtlicht
Super+L  scherm vergrendelen
Super+1..5  werkruimten
Super+Shift+1..5  venster naar werkruimte verplaatsen
Super+pijltjestoetsen  focus verplaatsen
Print  schermafbeelding van heel scherm
Super+Shift+S  schermafbeelding van gebied
Super+Shift+E  afmelden
Super+linkermuisknop  venster verplaatsen
Super+rechtermuisknop  vensterformaat aanpassen
EOF
pt) PROMPT="Atalhos"; cat <<'EOF' ;;
Super+Enter  terminal (foot)
Super+Space  lançador de aplicações
Super  menu do tucniaK.
Super+K  este guia rápido
Super+B  Brave Origin
Super+E  ficheiros (Thunar)
Super+C  VSCodium
Super+Q  fechar janela
Super+F  ecrã inteiro
Super+V  janela flutuante
Super+Shift+V  histórico da área de transferência
Super+Ctrl+E  seletor de emoji
Super+Shift+N  luz noturna
Super+L  bloquear ecrã
Super+1..5  espaços de trabalho
Super+Shift+1..5  mover janela para espaço de trabalho
Super+setas  mover o foco
Print  captura de ecrã inteiro
Super+Shift+S  captura de uma área
Super+Shift+E  terminar sessão
Super+botão esquerdo do rato  mover janela
Super+botão direito do rato  redimensionar janela
EOF
ro) PROMPT="Scurtături"; cat <<'EOF' ;;
Super+Enter  terminal (foot)
Super+Space  lansator de aplicații
Super  meniul tucniaK.
Super+K  acest ghid rapid
Super+B  Brave Origin
Super+E  fișiere (Thunar)
Super+C  VSCodium
Super+Q  închide fereastra
Super+F  ecran complet
Super+V  fereastră flotantă
Super+Shift+V  istoric clipboard
Super+Ctrl+E  selector de emoji
Super+Shift+N  lumină de noapte
Super+L  blochează ecranul
Super+1..5  spații de lucru
Super+Shift+1..5  mută fereastra în spațiul de lucru
Super+săgeți  mută focalizarea
Print  captură de ecran întreagă
Super+Shift+S  captură de ecran a zonei
Super+Shift+E  deconectare
Super+buton stânga mouse  mută fereastra
Super+buton dreapta mouse  redimensionează fereastra
EOF
hr) PROMPT="Prečaci"; cat <<'EOF' ;;
Super+Enter  terminal (foot)
Super+Space  pokretač aplikacija
Super  izbornik tucniaK.
Super+K  ovaj brzi vodič
Super+B  Brave Origin
Super+E  datoteke (Thunar)
Super+C  VSCodium
Super+Q  zatvori prozor
Super+F  cijeli zaslon
Super+V  plutajući prozor
Super+Shift+V  povijest međuspremnika
Super+Ctrl+E  odabir emojija
Super+Shift+N  noćno svjetlo
Super+L  zaključaj zaslon
Super+1..5  radni prostori
Super+Shift+1..5  premjesti prozor na radni prostor
Super+strelice  premjesti fokus
Print  snimka cijelog zaslona
Super+Shift+S  snimka područja zaslona
Super+Shift+E  odjava
Super+lijeva tipka miša  premjesti prozor
Super+desna tipka miša  promijeni veličinu prozora
EOF
sl) PROMPT="Bližnjice"; cat <<'EOF' ;;
Super+Enter  terminal (foot)
Super+Space  zaganjalnik aplikacij
Super  meni tucniaK.
Super+K  ta plonkec
Super+B  Brave Origin
Super+E  datoteke (Thunar)
Super+C  VSCodium
Super+Q  zapri okno
Super+F  celozaslonski način
Super+V  plavajoče okno
Super+Shift+V  zgodovina odložišča
Super+Ctrl+E  izbirnik emojijev
Super+Shift+N  nočna svetloba
Super+L  zakleni zaslon
Super+1..5  delovne površine
Super+Shift+1..5  premakni okno na delovno površino
Super+puščice  premakni fokus
Print  posnetek celotnega zaslona
Super+Shift+S  posnetek območja
Super+Shift+E  odjava
Super+levi klik miške  premakni okno
Super+desni klik miške  spremeni velikost okna
EOF
bg) PROMPT="Клавишни комбинации"; cat <<'EOF' ;;
Super+Enter  терминал (foot)
Super+Space  стартер на приложения
Super  меню tucniaK.
Super+K  този пищов
Super+B  Brave Origin
Super+E  файлове (Thunar)
Super+C  VSCodium
Super+Q  затвори прозореца
Super+F  цял екран
Super+V  плаващ прозорец
Super+Shift+V  история на клипборда
Super+Ctrl+E  избор на емоджи
Super+Shift+N  нощна светлина
Super+L  заключи екрана
Super+1..5  работни пространства
Super+Shift+1..5  премести прозореца в работно пространство
Super+стрелки  премести фокуса
Print  снимка на целия екран
Super+Shift+S  снимка на област
Super+Shift+E  изход
Super+ляв бутон на мишката  премести прозореца
Super+десен бутон на мишката  промени размера на прозореца
EOF
sr) PROMPT="Prečice"; cat <<'EOF' ;;
Super+Enter  terminal (foot)
Super+Space  pokretač aplikacija
Super  meni tucniaK.
Super+K  ovaj podsetnik
Super+B  Brave Origin
Super+E  datoteke (Thunar)
Super+C  VSCodium
Super+Q  zatvori prozor
Super+F  ceo ekran
Super+V  plutajući prozor
Super+Shift+V  istorija ostave
Super+Ctrl+E  birač emodžija
Super+Shift+N  noćno svetlo
Super+L  zaključaj ekran
Super+1..5  radni prostori
Super+Shift+1..5  premesti prozor na radni prostor
Super+strelice  premesti fokus
Print  snimak celog ekrana
Super+Shift+S  snimak područja
Super+Shift+E  odjavi se
Super+levi miš  premesti prozor
Super+desni miš  promeni veličinu prozora
EOF
el) PROMPT="Συντομεύσεις"; cat <<'EOF' ;;
Super+Enter  τερματικό (foot)
Super+Space  εκκινητής εφαρμογών
Super  μενού tucniaK.
Super+K  αυτό το σκονάκι
Super+B  Brave Origin
Super+E  αρχεία (Thunar)
Super+C  VSCodium
Super+Q  κλείσιμο παραθύρου
Super+F  πλήρης οθόνη
Super+V  αιωρούμενο παράθυρο
Super+Shift+V  ιστορικό προχείρου
Super+Ctrl+E  επιλογέας emoji
Super+Shift+N  νυχτερινό φως
Super+L  κλείδωμα οθόνης
Super+1..5  χώροι εργασίας
Super+Shift+1..5  μετακίνηση παραθύρου σε χώρο εργασίας
Super+βέλη  μετακίνηση εστίασης
Print  στιγμιότυπο ολόκληρης οθόνης
Super+Shift+S  στιγμιότυπο περιοχής
Super+Shift+E  αποσύνδεση
Super+αριστερό ποντίκι  μετακίνηση παραθύρου
Super+δεξί ποντίκι  αλλαγή μεγέθους παραθύρου
EOF
en) PROMPT="Shortcuts"; cat <<'EOF' ;;
Super+Enter  terminal (foot)
Super+Space  application launcher
Super  tucniaK. menu
Super+K  this cheat sheet
Super+B  Brave Origin
Super+E  files (Thunar)
Super+C  VSCodium
Super+Q  close window
Super+F  fullscreen
Super+V  floating window
Super+Shift+V  clipboard history
Super+Ctrl+E  emoji picker
Super+Shift+N  night light
Super+L  lock screen
Super+1..5  workspaces
Super+Shift+1..5  move window to workspace
Super+arrows  move focus
Print  screenshot whole screen
Super+Shift+S  screenshot area
Super+Shift+E  log out
Super+left mouse  move window
Super+right mouse  resize window
EOF
*) PROMPT="Skratky"; cat <<'EOF' ;;
Super+Enter  terminál (foot)
Super+Space  spúšťač aplikácií
Super  menu tucniaK.
Super+K  tento ťahák
Super+B  Brave Origin
Super+E  súbory (Thunar)
Super+C  VSCodium
Super+Q  zavrieť okno
Super+F  celá obrazovka
Super+V  plávajúce okno
Super+Shift+V  história schránky
Super+Ctrl+E  výber emoji
Super+Shift+N  nočné svetlo
Super+L  zamknúť obrazovku
Super+1..5  pracovné plochy
Super+Shift+1..5  presunúť okno na plochu
Super+šípky  presun fokusu
Print  snímka celej obrazovky
Super+Shift+S  snímka výberu
Super+Shift+E  odhlásiť
Super+myš ľavá  presun okna
Super+myš pravá  zmena veľkosti okna
EOF
esac | fuzzel --dmenu --prompt "$PROMPT" --width 60 --lines 16 --insensitive >/dev/null
