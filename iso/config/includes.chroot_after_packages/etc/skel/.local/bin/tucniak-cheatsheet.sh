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
