#!/usr/bin/env python3
# SPDX-License-Identifier: MIT
# Copyright (c) 2026-2027 Matúš Kačmár
"""apK.y prototyp pre tucniaK. 1.5. PySide6, namornicka modra a matova,
biele K v logu. Cita katalog, nainstalovane APT a Flatpak, aktualizacie,
jazyk systemu (27 jazykov), ikony z temy, velkost z APT a Flatpak,
odhad RAM z katalogu. Simulacia a potvrdenie pred instalaciou."""
import json, os, re, shutil, subprocess, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import tucniak_system as sysmod
import apky_i18n, catalog_sign
from PySide6.QtCore import (Qt, QSize, QProcess, QProcessEnvironment,
    qInstallMessageHandler)
from PySide6.QtGui import QIcon, QPixmap, QPainter, QColor, QFont
from PySide6.QtWidgets import (QApplication, QMainWindow, QWidget, QVBoxLayout,
    QHBoxLayout, QLabel, QLineEdit, QListWidget, QListWidgetItem, QPushButton,
    QTextEdit, QMessageBox, QSplitter, QFileDialog, QInputDialog,
    QDialog, QProgressBar)

NAVY = "#071A2B"; NAVY2 = "#0D2A42"; MINT = "#7FE0B0"; WHITE = "#EEF5F7"; GREY = "#9FB3C0"
HERE = os.path.dirname(os.path.abspath(__file__))

KEYS = ("recommended european office creation games dev comm system installed "
        "updates allapt search install remove category source packages download "
        "disk ram state is_installed not_installed sim_note language free_disk "
        "total_ram staff_pick estimate unknown no_updates simulation webapp_note").split()
# Rozhranie v 27 jazykoch tucniaK., poradie hodnot podla KEYS.
# Preklady nevidel rodeny hovoriaci, chybajuci pada na anglictinu.
STR = {
 "sk": "Odporúčané|Európske služby|Kancelária|Tvorba|Hry|Vývoj|Komunikácia|Systém|Nainštalované|Aktualizácie|Všetky APT balíčky|Hľadať v katalógu aj v APT...|Nainštalovať|Odstrániť|Kategória|Zdroj|Balíčky|Stiahnutie|Na disku|RAM|Stav|nainštalované|nenainštalované|Pred inštaláciou vždy simulácia a potvrdenie.|jazyk|voľné miesto|RAM počítača|výber redakcie|odhad|neznáme|Žiadne aktualizácie.|Simulácia|Web appka sa vytvorí ako desktop súbor, bez inštalácie balíčka.",
 "en": "Recommended|European services|Office|Creation|Games|Development|Communication|System|Installed|Updates|All APT packages|Search the catalogue and APT...|Install|Remove|Category|Source|Packages|Download|On disk|RAM|State|installed|not installed|Simulation and confirmation before every install.|language|free space|computer RAM|staff pick|estimate|unknown|No updates.|Simulation|The web app is created as a desktop file, no package install.",
 "cs": "Doporučené|Evropské služby|Kancelář|Tvorba|Hry|Vývoj|Komunikace|Systém|Nainstalované|Aktualizace|Všechny APT balíčky|Hledat v katalogu i v APT...|Nainstalovat|Odstranit|Kategorie|Zdroj|Balíčky|Stažení|Na disku|RAM|Stav|nainstalováno|nenainstalováno|Před instalací vždy simulace a potvrzení.|jazyk|volné místo|RAM počítače|výběr redakce|odhad|neznámé|Žádné aktualizace.|Simulace|Webová aplikace se vytvoří jako desktop soubor, bez instalace balíčku.",
 "de": "Empfohlen|Europäische Dienste|Büro|Kreativ|Spiele|Entwicklung|Kommunikation|System|Installiert|Aktualisierungen|Alle APT-Pakete|Katalog und APT durchsuchen...|Installieren|Entfernen|Kategorie|Quelle|Pakete|Download|Auf der Platte|RAM|Status|installiert|nicht installiert|Vor jeder Installation Simulation und Bestätigung.|Sprache|freier Platz|RAM des Rechners|Redaktionstipp|Schätzung|unbekannt|Keine Aktualisierungen.|Simulation|Die Web-App wird als Desktop-Datei erstellt, ohne Paketinstallation.",
 "pl": "Polecane|Europejskie usługi|Biuro|Twórczość|Gry|Programowanie|Komunikacja|System|Zainstalowane|Aktualizacje|Wszystkie pakiety APT|Szukaj w katalogu i APT...|Zainstaluj|Usuń|Kategoria|Źródło|Pakiety|Pobieranie|Na dysku|RAM|Stan|zainstalowane|niezainstalowane|Przed instalacją zawsze symulacja i potwierdzenie.|język|wolne miejsce|RAM komputera|wybór redakcji|szacunek|nieznane|Brak aktualizacji.|Symulacja|Webowa aplikacja powstanie jako plik desktop, bez instalacji pakietu.",
 "hu": "Ajánlott|Európai szolgáltatások|Iroda|Alkotás|Játékok|Fejlesztés|Kommunikáció|Rendszer|Telepítve|Frissítések|Összes APT csomag|Keresés a katalógusban és APT-ben...|Telepítés|Eltávolítás|Kategória|Forrás|Csomagok|Letöltés|Lemezen|RAM|Állapot|telepítve|nincs telepítve|Telepítés előtt mindig szimuláció és megerősítés.|nyelv|szabad hely|a gép RAM-ja|szerkesztői választás|becslés|ismeretlen|Nincs frissítés.|Szimuláció|A webalkalmazás desktop fájlként jön létre, csomagtelepítés nélkül.",
 "uk": "Рекомендоване|Європейські служби|Офіс|Творчість|Ігри|Розробка|Спілкування|Система|Встановлене|Оновлення|Усі пакети APT|Шукати в каталозі та APT...|Встановити|Видалити|Категорія|Джерело|Пакети|Завантаження|На диску|RAM|Стан|встановлено|не встановлено|Перед встановленням завжди симуляція і підтвердження.|мова|вільне місце|RAM комп'ютера|вибір редакції|оцінка|невідомо|Немає оновлень.|Симуляція|Вебзастосунок створюється як desktop файл, без встановлення пакета.",
 "fr": "Recommandés|Services européens|Bureau|Création|Jeux|Développement|Communication|Système|Installés|Mises à jour|Tous les paquets APT|Chercher dans le catalogue et APT...|Installer|Supprimer|Catégorie|Source|Paquets|Téléchargement|Sur le disque|RAM|État|installé|non installé|Simulation et confirmation avant chaque installation.|langue|espace libre|RAM de l'ordinateur|choix de la rédaction|estimation|inconnu|Aucune mise à jour.|Simulation|L'application web est créée comme fichier desktop, sans installer de paquet.",
 "es": "Recomendados|Servicios europeos|Oficina|Creación|Juegos|Desarrollo|Comunicación|Sistema|Instalados|Actualizaciones|Todos los paquetes APT|Buscar en el catálogo y APT...|Instalar|Eliminar|Categoría|Fuente|Paquetes|Descarga|En disco|RAM|Estado|instalado|no instalado|Simulación y confirmación antes de cada instalación.|idioma|espacio libre|RAM del ordenador|elección de la redacción|estimación|desconocido|Sin actualizaciones.|Simulación|La aplicación web se crea como archivo desktop, sin instalar paquetes.",
 "it": "Consigliati|Servizi europei|Ufficio|Creatività|Giochi|Sviluppo|Comunicazione|Sistema|Installati|Aggiornamenti|Tutti i pacchetti APT|Cerca nel catalogo e APT...|Installa|Rimuovi|Categoria|Fonte|Pacchetti|Download|Su disco|RAM|Stato|installato|non installato|Simulazione e conferma prima di ogni installazione.|lingua|spazio libero|RAM del computer|scelta della redazione|stima|sconosciuto|Nessun aggiornamento.|Simulazione|L'app web viene creata come file desktop, senza installare pacchetti.",
 "nl": "Aanbevolen|Europese diensten|Kantoor|Creatief|Spellen|Ontwikkeling|Communicatie|Systeem|Geïnstalleerd|Updates|Alle APT-pakketten|Zoek in catalogus en APT...|Installeren|Verwijderen|Categorie|Bron|Pakketten|Download|Op schijf|RAM|Status|geïnstalleerd|niet geïnstalleerd|Simulatie en bevestiging voor elke installatie.|taal|vrije ruimte|RAM van de computer|redactiekeuze|schatting|onbekend|Geen updates.|Simulatie|De webapp wordt als desktopbestand gemaakt, zonder pakketinstallatie.",
 "pt": "Recomendados|Serviços europeus|Escritório|Criação|Jogos|Desenvolvimento|Comunicação|Sistema|Instalados|Atualizações|Todos os pacotes APT|Procurar no catálogo e APT...|Instalar|Remover|Categoria|Fonte|Pacotes|Transferência|Em disco|RAM|Estado|instalado|não instalado|Simulação e confirmação antes de cada instalação.|idioma|espaço livre|RAM do computador|escolha da redação|estimativa|desconhecido|Sem atualizações.|Simulação|A aplicação web é criada como ficheiro desktop, sem instalar pacotes.",
 "ro": "Recomandate|Servicii europene|Birou|Creație|Jocuri|Dezvoltare|Comunicare|Sistem|Instalate|Actualizări|Toate pachetele APT|Caută în catalog și APT...|Instalează|Elimină|Categorie|Sursă|Pachete|Descărcare|Pe disc|RAM|Stare|instalat|neinstalat|Simulare și confirmare înainte de fiecare instalare.|limbă|spațiu liber|RAM-ul calculatorului|alegerea redacției|estimare|necunoscut|Nicio actualizare.|Simulare|Aplicația web se creează ca fișier desktop, fără instalare de pachete.",
 "hr": "Preporučeno|Europske usluge|Ured|Stvaranje|Igre|Razvoj|Komunikacija|Sustav|Instalirano|Ažuriranja|Svi APT paketi|Traži u katalogu i APT-u...|Instaliraj|Ukloni|Kategorija|Izvor|Paketi|Preuzimanje|Na disku|RAM|Stanje|instalirano|nije instalirano|Simulacija i potvrda prije svake instalacije.|jezik|slobodan prostor|RAM računala|izbor uredništva|procjena|nepoznato|Nema ažuriranja.|Simulacija|Web aplikacija nastaje kao desktop datoteka, bez instalacije paketa.",
 "sl": "Priporočeno|Evropske storitve|Pisarna|Ustvarjanje|Igre|Razvoj|Komunikacija|Sistem|Nameščeno|Posodobitve|Vsi paketi APT|Išči v katalogu in APT...|Namesti|Odstrani|Kategorija|Vir|Paketi|Prenos|Na disku|RAM|Stanje|nameščeno|ni nameščeno|Simulacija in potrditev pred vsako namestitvijo.|jezik|prost prostor|RAM računalnika|izbor uredništva|ocena|neznano|Ni posodobitev.|Simulacija|Spletna aplikacija nastane kot datoteka desktop, brez namestitve paketa.",
 "bg": "Препоръчани|Европейски услуги|Офис|Творчество|Игри|Разработка|Комуникация|Система|Инсталирани|Актуализации|Всички APT пакети|Търси в каталога и APT...|Инсталирай|Премахни|Категория|Източник|Пакети|Изтегляне|На диска|RAM|Състояние|инсталирано|не е инсталирано|Симулация и потвърждение преди всяка инсталация.|език|свободно място|RAM на компютъра|избор на редакцията|оценка|неизвестно|Няма актуализации.|Симулация|Уеб приложението се създава като desktop файл, без инсталиране на пакет.",
 "sr": "Preporučeno|Evropske usluge|Kancelarija|Stvaranje|Igre|Razvoj|Komunikacija|Sistem|Instalirano|Ažuriranja|Svi APT paketi|Traži u katalogu i APT-u...|Instaliraj|Ukloni|Kategorija|Izvor|Paketi|Preuzimanje|Na disku|RAM|Stanje|instalirano|nije instalirano|Simulacija i potvrda pre svake instalacije.|jezik|slobodan prostor|RAM računara|izbor uredništva|procena|nepoznato|Nema ažuriranja.|Simulacija|Web aplikacija nastaje kao desktop datoteka, bez instalacije paketa.",
 "el": "Προτεινόμενα|Ευρωπαϊκές υπηρεσίες|Γραφείο|Δημιουργία|Παιχνίδια|Ανάπτυξη|Επικοινωνία|Σύστημα|Εγκατεστημένα|Ενημερώσεις|Όλα τα πακέτα APT|Αναζήτηση στον κατάλογο και APT...|Εγκατάσταση|Αφαίρεση|Κατηγορία|Πηγή|Πακέτα|Λήψη|Στον δίσκο|RAM|Κατάσταση|εγκατεστημένο|μη εγκατεστημένο|Προσομοίωση και επιβεβαίωση πριν από κάθε εγκατάσταση.|γλώσσα|ελεύθερος χώρος|RAM υπολογιστή|επιλογή σύνταξης|εκτίμηση|άγνωστο|Καμία ενημέρωση.|Προσομοίωση|Η εφαρμογή web δημιουργείται ως αρχείο desktop, χωρίς εγκατάσταση πακέτου.",
 "sv": "Rekommenderat|Europeiska tjänster|Kontor|Skapande|Spel|Utveckling|Kommunikation|System|Installerat|Uppdateringar|Alla APT-paket|Sök i katalogen och APT...|Installera|Ta bort|Kategori|Källa|Paket|Nedladdning|På disk|RAM|Status|installerat|inte installerat|Simulering och bekräftelse före varje installation.|språk|ledigt utrymme|datorns RAM|redaktionens val|uppskattning|okänt|Inga uppdateringar.|Simulering|Webbappen skapas som en desktopfil, utan paketinstallation.",
 "da": "Anbefalet|Europæiske tjenester|Kontor|Skabelse|Spil|Udvikling|Kommunikation|System|Installeret|Opdateringer|Alle APT-pakker|Søg i kataloget og APT...|Installer|Fjern|Kategori|Kilde|Pakker|Download|På disk|RAM|Status|installeret|ikke installeret|Simulering og bekræftelse før hver installation.|sprog|ledig plads|computerens RAM|redaktionens valg|skøn|ukendt|Ingen opdateringer.|Simulering|Webappen oprettes som en desktopfil, uden pakkeinstallation.",
 "fi": "Suositellut|Eurooppalaiset palvelut|Toimisto|Luominen|Pelit|Kehitys|Viestintä|Järjestelmä|Asennetut|Päivitykset|Kaikki APT-paketit|Hae luettelosta ja APT:sta...|Asenna|Poista|Luokka|Lähde|Paketit|Lataus|Levylle|RAM|Tila|asennettu|ei asennettu|Simulointi ja vahvistus ennen jokaista asennusta.|kieli|vapaa tila|tietokoneen RAM|toimituksen valinta|arvio|tuntematon|Ei päivityksiä.|Simulointi|Verkkosovellus luodaan desktop-tiedostona, ilman paketin asennusta.",
 "nb": "Anbefalt|Europeiske tjenester|Kontor|Skaping|Spill|Utvikling|Kommunikasjon|System|Installert|Oppdateringer|Alle APT-pakker|Søk i katalogen og APT...|Installer|Fjern|Kategori|Kilde|Pakker|Nedlasting|På disk|RAM|Status|installert|ikke installert|Simulering og bekreftelse før hver installasjon.|språk|ledig plass|datamaskinens RAM|redaksjonens valg|anslag|ukjent|Ingen oppdateringer.|Simulering|Nettappen opprettes som en desktopfil, uten pakkeinstallasjon.",
 "lt": "Rekomenduojama|Europos paslaugos|Biuras|Kūryba|Žaidimai|Programavimas|Komunikacija|Sistema|Įdiegta|Atnaujinimai|Visi APT paketai|Ieškoti kataloge ir APT...|Įdiegti|Pašalinti|Kategorija|Šaltinis|Paketai|Atsisiuntimas|Diske|RAM|Būsena|įdiegta|neįdiegta|Simuliacija ir patvirtinimas prieš kiekvieną diegimą.|kalba|laisva vieta|kompiuterio RAM|redakcijos pasirinkimas|įvertis|nežinoma|Atnaujinimų nėra.|Simuliacija|Žiniatinklio programa sukuriama kaip desktop failas, be paketo diegimo.",
 "lv": "Ieteicamie|Eiropas pakalpojumi|Birojs|Radošums|Spēles|Izstrāde|Saziņa|Sistēma|Instalētie|Atjauninājumi|Visas APT pakotnes|Meklēt katalogā un APT...|Instalēt|Noņemt|Kategorija|Avots|Pakotnes|Lejupielāde|Diskā|RAM|Stāvoklis|instalēts|nav instalēts|Simulācija un apstiprinājums pirms katras instalēšanas.|valoda|brīva vieta|datora RAM|redakcijas izvēle|novērtējums|nezināms|Nav atjauninājumu.|Simulācija|Tīmekļa lietotne tiek izveidota kā desktop fails, bez pakotnes instalēšanas.",
 "et": "Soovitatud|Euroopa teenused|Kontor|Looming|Mängud|Arendus|Suhtlus|Süsteem|Installitud|Uuendused|Kõik APT-paketid|Otsi kataloogist ja APT-st...|Installi|Eemalda|Kategooria|Allikas|Paketid|Allalaadimine|Kettal|RAM|Olek|installitud|installimata|Simulatsioon ja kinnitus enne iga installimist.|keel|vaba ruum|arvuti RAM|toimetuse valik|hinnang|teadmata|Uuendusi pole.|Simulatsioon|Veebirakendus luuakse desktop-failina, ilma paketti installimata.",
 "ga": "Molta|Seirbhísí Eorpacha|Oifig|Cruthú|Cluichí|Forbairt|Cumarsáid|Córas|Suiteáilte|Nuashonruithe|Gach pacáiste APT|Cuardaigh sa chatalóg agus APT...|Suiteáil|Bain|Catagóir|Foinse|Pacáistí|Íoslódáil|Ar dhiosca|RAM|Stádas|suiteáilte|gan suiteáil|Insamhladh agus deimhniú roimh gach suiteáil.|teanga|spás saor|RAM an ríomhaire|rogha na heagarthóireachta|meastachán|anaithnid|Gan nuashonruithe.|Insamhladh|Cruthaítear an aip ghréasáin mar chomhad desktop, gan pacáiste a shuiteáil.",
 "mt": "Rakkomandati|Servizzi Ewropej|Uffiċċju|Ħolqien|Logħob|Żvilupp|Komunikazzjoni|Sistema|Installati|Aġġornamenti|Il-pakketti APT kollha|Fittex fil-katalgu u APT...|Installa|Neħħi|Kategorija|Sors|Pakketti|Niżżil|Fuq id-diska|RAM|Stat|installat|mhux installat|Simulazzjoni u konferma qabel kull installazzjoni.|lingwa|spazju ħieles|RAM tal-kompjuter|għażla tar-redazzjoni|stima|mhux magħruf|Ebda aġġornament.|Simulazzjoni|L-app tal-web tinħoloq bħala fajl desktop, mingħajr installazzjoni ta' pakkett.",
}
CAT_KEY = {"Kancelária":"office","Tvorba":"creation","Hry":"games","Vývoj":"dev",
           "Komunikácia":"comm","Systém":"system","Európske služby":"european","APT":"allapt"}

def run(cmd, timeout=60):
    try:
        return subprocess.run(cmd, capture_output=True, text=True, timeout=timeout).stdout
    except Exception:
        return ""

def installed_apt():
    return set(run(["dpkg-query", "-W", "-f=${Package}\n"]).split())

def installed_flatpak():
    if not shutil.which("flatpak"):
        return set()
    return set(run(["flatpak", "list", "--app", "--columns=application"]).split())

def webapps():
    d = os.path.expanduser("~/.local/share/applications"); names = set()
    if os.path.isdir(d):
        for f in os.listdir(d):
            if f.endswith(".desktop"):
                try:
                    for line in open(os.path.join(d, f), encoding="utf-8", errors="ignore"):
                        if line.startswith("Name="):
                            names.add(line[5:].strip())
                except OSError:
                    pass
    return names

def updates():
    apt = [l for l in run(["apt", "list", "--upgradable"]).splitlines() if "/" in l]
    fp = []
    if shutil.which("flatpak"):
        fp = [l for l in run(["flatpak", "remote-ls", "--updates"]).splitlines() if l.strip()]
    return apt, fp

def language():
    for a in sys.argv:
        if a.startswith("--lang="):
            return a[7:][:2]
    if os.environ.get("APKY_LANG"):
        return os.environ["APKY_LANG"][:2]
    p = os.path.expanduser("~/.config/tucniak/lang")
    if os.path.exists(p):
        return open(p).read().strip()[:2] or "sk"
    return (os.environ.get("LANG", "sk")[:2] or "sk")

def fmt_mb(mb):
    if mb is None:
        return None
    if mb >= 1024:
        return f"{mb/1024:.1f} GB"
    return f"{mb:.0f} MB"

def apt_sizes(packages):
    """Stiahnutie a disk v MB vratane zavislosti: simulacia apt-get -s
    vypise balicky na instalaciu, velkosti sa scitaju z apt-cache show.
    Metabalicek sam o sebe by klamal, napriklad libreoffice ma 0 MB."""
    sim = run(["apt-get", "-s", "install"] + packages, timeout=60)
    todo = re.findall(r"^Inst (\S+)", sim, re.M)
    if not todo:
        todo = packages
    dl = disk = 0.0; found = False
    for pkg in todo:
        out = run(["apt-cache", "show", pkg], timeout=15)
        stanza = out.split("\n\n")[0]
        m = re.search(r"^Size: (\d+)", stanza, re.M)
        i = re.search(r"^Installed-Size: (\d+)", stanza, re.M)
        if m:
            dl += int(m.group(1)) / 1e6; found = True
        if i:
            disk += int(i.group(1)) / 1024; found = True
    return (dl, disk) if found else (None, None)

def find_icon_file(name):
    if not name:
        return None
    import glob
    for pat in (f"/usr/share/icons/*/48x48/apps/{name}.*",
                f"/usr/share/icons/*/apps/48/{name}.*",
                f"/usr/share/icons/*/64x64/apps/{name}.*",
                f"/usr/share/icons/*/128x128/apps/{name}.*",
                f"/usr/share/icons/hicolor/*/apps/{name}.*",
                f"/usr/share/pixmaps/{name}.*"):
        hits = [h for h in glob.glob(pat) if not h.endswith(".xpm")]
        if hits:
            return sorted(hits)[0]
    return None

def flatpak_sizes(appid):
    if not shutil.which("flatpak"):
        return None, None
    out = run(["flatpak", "remote-info", "flathub", appid], timeout=30)
    def grab(label):
        m = re.search(label + r":\s*([\d.,]+)\s*(kB|MB|GB)", out)
        if not m:
            return None
        v = float(m.group(1).replace(",", "."))
        return v * {"kB": 0.001, "MB": 1, "GB": 1024}[m.group(2)]
    return grab("Download"), grab("Installed")

def system_ram_gb():
    try:
        for line in open("/proc/meminfo"):
            if line.startswith("MemTotal:"):
                return int(line.split()[1]) / 1048576
    except OSError:
        pass
    return None

def letter_icon(name):
    pm = QPixmap(64, 64); pm.fill(Qt.transparent)
    p = QPainter(pm); p.setRenderHint(QPainter.Antialiasing)
    p.setBrush(QColor(MINT)); p.setPen(Qt.NoPen)
    p.drawEllipse(4, 4, 56, 56)
    p.setPen(QColor(NAVY)); f = QFont(); f.setPixelSize(32); f.setBold(True); p.setFont(f)
    p.drawText(pm.rect(), Qt.AlignCenter, (name[:1] or "?").upper())
    p.end()
    return QIcon(pm)

AID_BTN = {"open_url":"open_cups","install_pkgs":"install_missing",
 "restic_init":"repo_setup","restic_dry":"backup_dry",
 "restic_backup":"backup_now","restic_restore":"backup_restore",
 "backup_unschedule":"backup_unschedule","windows_import":"windows_import",
 "mount_ntfs":"mount_ntfs","bitlocker_unlock":"unlock_bitlocker",
 "updates_all":"update_all"}


class ProgressDialog(QDialog):
    """Priebeh akcie v okne namiesto terminalu. Vystup sa streamuje,
    restic --json percent_done riadi pas, inak neurcity pas."""
    def __init__(self, parent, title, lang="sk"):
        super().__init__(parent)
        self.lang = lang
        self.setWindowTitle(title)
        self.resize(720, 460)
        lay = QVBoxLayout(self)
        self.bar = QProgressBar(); self.bar.setRange(0, 0)
        self.log = QTextEdit(); self.log.setReadOnly(True)
        row = QHBoxLayout()
        self.cancel_btn = QPushButton(apky_i18n.ui(lang, "cancel"))
        self.close_btn = QPushButton(apky_i18n.ui(lang, "close"))
        self.close_btn.setEnabled(False)
        row.addStretch(); row.addWidget(self.cancel_btn)
        row.addWidget(self.close_btn)
        lay.addWidget(self.bar); lay.addWidget(self.log); lay.addLayout(row)
        self.proc = QProcess(self)
        self.proc.setProcessChannelMode(QProcess.MergedChannels)
        self.proc.readyReadStandardOutput.connect(self._read)
        self.proc.finished.connect(self._finished)
        self.cancel_btn.clicked.connect(self.proc.kill)
        self.close_btn.clicked.connect(self.accept)
        self.exit_code = None

    def start(self, cmd, env=None):
        self.log.append("$ " + " ".join(cmd))
        if env:
            qenv = QProcessEnvironment.systemEnvironment()
            for k, v in env.items():
                qenv.insert(k, v)
            self.proc.setProcessEnvironment(qenv)
        self.proc.start(cmd[0], cmd[1:])
        return self.exec()

    def _read(self):
        text = bytes(self.proc.readAllStandardOutput()).decode(
            "utf-8", "replace")
        for line in text.splitlines():
            m = re.search(r'"percent_done":\s*([0-9.]+)', line)
            if m:
                self.bar.setRange(0, 100)
                self.bar.setValue(int(float(m.group(1)) * 100))
                continue
            if line.strip().startswith("{"):
                continue
            self.log.append(line)

    def _finished(self, code, _status):
        self.exit_code = code
        self.bar.setRange(0, 100)
        self.bar.setValue(100 if code == 0 else 0)
        self.log.append(apky_i18n.ui(self.lang, "done")
                        + f" (exit {code})")
        self.cancel_btn.setEnabled(False)
        self.close_btn.setEnabled(True)


class Apky(QMainWindow):
    def __init__(self):
        super().__init__()
        self.setWindowTitle("apK.y")
        self.resize(1150, 720)
        self.catalog = json.load(open(os.path.join(HERE, "catalog.json")))["items"]
        self.catalog_ok = catalog_sign.verify()
        self.apt = installed_apt(); self.fp = installed_flatpak(); self.web = webapps()
        self.lang = language()
        self.strings = dict(zip(KEYS, STR.get(self.lang, STR["en"]).split("|")))
        self.apt_upd, self.fp_upd = updates()
        self.current = None; self.size_cache = {}; self.icon_cache = {}
        self.tool_cache = {}; self.current_cat = "recommended"
        self.build_ui()
        view = next((a[7:] for a in sys.argv if a.startswith("--view=")),
                    "recommended")
        self.refresh(view if view in self.cat_keys else "recommended")
        sel = next((int(a[9:]) for a in sys.argv if a.startswith("--select=")), 0)
        if self.items.count() and "--select=" in " ".join(sys.argv):
            self.items.setCurrentRow(min(sel, self.items.count() - 1))
        # --check=Krita,Blender predzaskrtne polozky, na screenshot a test.
        for a in sys.argv:
            if a.startswith("--check="):
                wanted = [w.strip().lower() for w in a[8:].split(",")]
                for i in range(self.items.count()):
                    it = self.items.item(i)
                    data = it.data(Qt.UserRole) or {}
                    if any(w in data.get("name", "").lower() for w in wanted):
                        if it.flags() & Qt.ItemIsUserCheckable:
                            it.setCheckState(Qt.Checked)
                self.update_selected_btn()

    def t(self, key):
        return self.strings.get(key, key)

    def selected_label(self, n):
        if self.lang == "sk":
            return f"Nainštalovať vybrané ({n})"
        if self.lang == "cs":
            return f"Nainstalovat vybrané ({n})"
        return f"Install selected ({n})"

    def checked_items(self):
        out = []
        for i in range(self.items.count()):
            it = self.items.item(i)
            data = it.data(Qt.UserRole)
            if (data and it.checkState() == Qt.Checked
                    and not data.get("_tool") and not self.state(data)):
                out.append(data)
        return out

    def update_selected_btn(self):
        if not hasattr(self, "selected_btn"):
            return
        n = len(self.checked_items())
        self.selected_btn.setText(self.selected_label(n))
        self.selected_btn.setEnabled(n > 0)

    def category_intro(self, cat):
        if self.lang == "sk":
            return ("Vyber si appku zo zoznamu, kliknutím sa ukáže detail "
                    "a tlačidlom Nainštalovať sa nainštaluje len tá jedna. "
                    "Alebo si viac appiek zaškrtni a nainštaluj vybrané "
                    "naraz. Celá kategória sa nikdy neinštaluje.")
        if self.lang == "cs":
            return ("Vyber si aplikaci ze seznamu, kliknutím se ukáže detail "
                    "a tlačítkem Nainstalovat se nainstaluje jen ta jedna. "
                    "Nebo si více aplikací zaškrtni a nainstaluj vybrané "
                    "najednou. Celá kategorie se nikdy neinstaluje.")
        return ("Pick an app from the list. Clicking shows its detail and "
                "Install installs only that one. Or tick several apps and "
                "install the selected ones together. A whole category is "
                "never installed.")

    def icon(self, item):
        key = item.get("icon") or item["name"]
        if key not in self.icon_cache:
            ic = QIcon.fromTheme(item.get("icon", ""))
            if ic.isNull() or not ic.availableSizes():
                path = find_icon_file(item.get("icon", ""))
                ic = QIcon(path) if path else letter_icon(item["name"])
            self.icon_cache[key] = ic
        return self.icon_cache[key]

    def state(self, item):
        pkgs = item["packages"]
        if item["source"] == "flatpak":
            return all(p in self.fp for p in pkgs)
        if item["source"] == "webapp":
            return pkgs[0] in self.web
        return all(p in self.apt for p in pkgs)

    def sizes(self, item):
        if item["id"] in self.size_cache:
            return self.size_cache[item["id"]]
        if item["source"] in ("apt", "apt-repo", "deb"):
            dl, disk = apt_sizes(item["packages"])
        elif item["source"] == "flatpak":
            dl, disk = flatpak_sizes(item["packages"][0])
        elif item["source"] == "webapp":
            dl, disk = 0, 0
        else:
            dl, disk = None, None
        self.size_cache[item["id"]] = (dl, disk)
        return dl, disk

    def build_ui(self):
        self.setStyleSheet(f"""
            QMainWindow, QWidget {{ background: {NAVY}; color: {WHITE}; font-size: 15px; }}
            QListWidget {{ background: {NAVY2}; border: none; border-radius: 10px; padding: 6px; }}
            QListWidget::item {{ padding: 8px; border-radius: 6px; }}
            QListWidget::item:selected {{ background: {MINT}; color: {NAVY}; }}
            QLineEdit {{ background: {NAVY2}; border: 1px solid {MINT}; border-radius: 8px; padding: 8px; }}
            QPushButton {{ background: {MINT}; color: {NAVY}; border: none; border-radius: 8px; padding: 10px 18px; font-weight: bold; }}
            QPushButton:disabled {{ background: {GREY}; }}
            QTextEdit {{ background: {NAVY2}; border: none; border-radius: 10px; padding: 10px; }}
        """)
        root = QWidget(); lay = QVBoxLayout(root)
        head = QHBoxLayout()
        # Biele K, zvysok loga matovy, podla Matusa.
        title = QLabel(f'<span style="color:{MINT}">ap</span>'
                       f'<span style="color:{WHITE}">K</span>'
                       f'<span style="color:{MINT}">.y</span>')
        title.setStyleSheet("font-size: 34px; font-weight: bold;")
        ram = system_ram_gb()
        free = shutil.disk_usage(os.path.expanduser("~")).free / 1e9
        sub = QLabel(f"{self.t('language')}: {self.lang}   APT: {len(self.apt)}   "
                     f"Flatpak: {len(self.fp)}   {self.t('updates')}: {len(self.apt_upd) + len(self.fp_upd)}   "
                     f"{self.t('free_disk')}: {free:.0f} GB   "
                     f"{self.t('total_ram')}: {ram:.0f} GB" if ram else "")
        sub.setText(sub.text() + "   " + apky_i18n.ui(
            self.lang, "catalog_verified" if self.catalog_ok
            else "catalog_unverified"))
        sub.setStyleSheet(f"color: {GREY};")
        sub.setWordWrap(True)
        head.addWidget(title); head.addWidget(sub, 1)
        self.search = QLineEdit(); self.search.setPlaceholderText(self.t("search"))
        self.search.setMinimumWidth(230)
        self.search.textChanged.connect(lambda t: self.refresh("search", t))
        head.addWidget(self.search)
        lay.addLayout(head)
        split = QSplitter()
        self.cats = QListWidget()
        self.cat_keys = ["recommended", "european", "office", "creation", "games",
                         "dev", "comm", "system", "tools", "installed", "updates", "allapt"]
        for k in self.cat_keys:
            label = apky_i18n.ui(self.lang, "tools") \
                if k == "tools" else self.t(k)
            it = QListWidgetItem(label); it.setData(Qt.UserRole, k)
            self.cats.addItem(it)
        self.cats.currentItemChanged.connect(
            lambda cur, _p: cur and self.refresh(cur.data(Qt.UserRole)))
        self.items = QListWidget(); self.items.setIconSize(QSize(32, 32))
        self.items.currentItemChanged.connect(self.show_detail)
        self.items.itemChanged.connect(lambda _it: self.update_selected_btn())
        right = QWidget(); rl = QVBoxLayout(right)
        self.detail_head = QLabel(); self.detail_head.setStyleSheet("font-size: 22px; font-weight: bold;")
        self.detail = QTextEdit(); self.detail.setReadOnly(True)
        self.action = QPushButton(self.t("install")); self.action.clicked.connect(self.install)
        # Vyber jednotlivych appiek zaskrtnutim. Kategoria nikdy
        # neinstaluje cely balik, instaluje sa len to, co si vyberies.
        self.selected_btn = QPushButton(self.selected_label(0))
        self.selected_btn.clicked.connect(self.install_selected)
        self.selected_btn.setEnabled(False)
        # Tlacidla nastrojov pod sebou, kazdy balik ma vlastne.
        self.tool_actions = QWidget(); self.tool_actions_lay = QVBoxLayout(self.tool_actions)
        self.tool_actions_lay.setContentsMargins(0, 0, 0, 0)
        rl.addWidget(self.detail_head); rl.addWidget(self.detail)
        rl.addWidget(self.tool_actions); rl.addWidget(self.action)
        rl.addWidget(self.selected_btn)
        split.addWidget(self.cats); split.addWidget(self.items); split.addWidget(right)
        split.setSizes([230, 390, 530])
        lay.addWidget(split)
        self.setCentralWidget(root)

    def clear_tool_actions(self):
        while self.tool_actions_lay.count():
            w = self.tool_actions_lay.takeAt(0).widget()
            if w:
                w.deleteLater()

    def refresh(self, cat, query=""):
        self.current_cat = cat
        self.items.clear(); self.clear_tool_actions()
        self.current = None
        self.update_selected_btn()
        if cat == "tools":
            for tool in sysmod.TOOLS:
                name, desc = apky_i18n.tool_text(self.lang, tool["id"])
                it = QListWidgetItem(self.icon(tool), name)
                it.setData(Qt.UserRole, dict(tool, _tool=True, source="tool",
                                             packages=[], category="Systém",
                                             name=name, desc=desc))
                self.items.addItem(it)
            self.detail_head.setText(apky_i18n.ui(self.lang, "tools"))
            self.detail.setText(apky_i18n.ui(self.lang, "tools_intro"))
            self.action.setEnabled(False); return
        if cat == "updates":
            for l in self.apt_upd + self.fp_upd:
                self.items.addItem(QListWidgetItem(l))
            self.detail_head.setText(self.t("updates"))
            self.detail.setText("\n".join(self.apt_upd + self.fp_upd) or self.t("no_updates"))
            self.current = {"_updates": True, "name": self.t("updates")}
            self.action.setText(apky_i18n.btn(self.lang, "update_all"))
            self.action.setEnabled(bool(self.apt_upd or self.fp_upd)); return
        if cat == "allapt":
            names = sorted(set(run(["apt-cache", "pkgnames"]).split()))
            if query:
                names = [n for n in names if query.lower() in n.lower()]
            for n in names[:2000]:
                mark = "✓ " if n in self.apt else "   "
                it = QListWidgetItem(mark + n)
                it.setData(Qt.UserRole, {"id": n, "name": n, "category": "APT",
                    "source": "apt", "packages": [n], "desc": "", "icon": "package-x-generic"})
                self.items.addItem(it)
            self.detail_head.setText(self.t("allapt"))
            self.detail.setText(f"{len(names)}")
            return
        for item in self.catalog:
            ckey = CAT_KEY.get(item["category"], "")
            if cat == "recommended" and not item.get("curated"):
                continue
            if cat == "installed" and not self.state(item):
                continue
            if cat not in ("recommended", "installed", "search") and ckey != cat:
                continue
            if query and query.lower() not in (item["name"] + item["desc"]).lower():
                continue
            mark = "✓ " if self.state(item) else "   "
            star = " ★" if item.get("staff_pick") else ""
            it = QListWidgetItem(self.icon(item), f"{mark}{item['name']}{star}  ({item['source']})")
            it.setData(Qt.UserRole, item)
            if not self.state(item) and item["source"] in ("apt", "flatpak", "webapp"):
                it.setFlags(it.flags() | Qt.ItemIsUserCheckable)
                it.setCheckState(Qt.Unchecked)
            self.items.addItem(it)
        # Kategoria je vyber, nie instalacia celku.
        self.detail_head.setText(
            self.t(cat) if cat in self.strings
            else {"sk": "Výsledky hľadania", "cs": "Výsledky hledání"}.get(
                self.lang, "Search results"))
        self.detail.setText(self.category_intro(cat))
        self.action.setText(self.t("install"))
        self.action.setEnabled(False)
        self.update_selected_btn()

    def show_detail(self, cur, _prev=None):
        if not cur:
            return
        item = cur.data(Qt.UserRole)
        if not item:
            return
        self.current = item
        self.clear_tool_actions()
        if item.get("_tool"):
            if item["id"] not in self.tool_cache:
                self.tool_cache[item["id"]] = item["check"]()
            status, detail, actions = self.tool_cache[item["id"]]
            self.detail_head.setPixmap(self.icon(item).pixmap(48, 48))
            self.detail.setText(f"{item['name']}\n\n{item['desc']}\n\n"
                                f"{apky_i18n.ui(self.lang, 'status')}: {status}\n\n{detail}")
            for label, aid, data in actions:
                key = AID_BTN.get(aid)
                if aid == "backup_schedule":
                    key = "backup_daily" if data == "daily" else "backup_weekly"
                if aid == "terminal":
                    key = ("refresh_lvfs" if "refresh" in data else
                           "update_firmware" if "fwupdmgr" in data else
                           "enroll" if "enroll" in " ".join(data) else
                           "verify_fp")
                if aid == "run" and "simple-scan" in data:
                    key = "open_scanner"
                elif aid == "run" and "system-config-printer" in data:
                    key = "printer_settings"
                elif aid == "run":
                    key = "open_files"
                if aid == "install_pkgs" and len(data) == 1:
                    # Vzdy jeden balik, nazov je priamo na tlacidle.
                    text = (apky_i18n.btn(self.lang, "install_pkg", label)
                            + ": " + data[0])
                else:
                    text = (apky_i18n.btn(self.lang, key, label)
                            if key else label)
                btn = QPushButton(text)
                btn.clicked.connect(lambda _c=False, a=aid, d=data:
                                    self.tool_action(a, d))
                self.tool_actions_lay.addWidget(btn)
            self.tool_actions_lay.addStretch()
            self.action.setText(apky_i18n.ui(self.lang, "recheck"))
            self.action.setEnabled(True)
            return
        installed = self.state(item)
        dl, disk = self.sizes(item)
        ram = item.get("ram_mb")
        star = f"\n★ {self.t('staff_pick')}" if item.get("staff_pick") else ""
        self.detail_head.setPixmap(self.icon(item).pixmap(48, 48))
        self.detail.setText(
            f"{item['name']}{star}\n\n{item['desc']}\n\n"
            f"{self.t('category')}: {self.t(CAT_KEY.get(item['category'], 'allapt'))}\n"
            f"{self.t('source')}: {item['source']}\n"
            f"{self.t('packages')}: {', '.join(item['packages'])}\n"
            f"{self.t('download')}: {fmt_mb(dl) or self.t('unknown')}\n"
            f"{self.t('disk')}: {fmt_mb(disk) or self.t('unknown')}\n"
            f"{self.t('ram')}: ~{ram} MB ({self.t('estimate')})\n" if ram else
            f"{item['name']}\n\n{item['desc']}\n")
        self.detail.append(
            f"{self.t('state')}: {self.t('is_installed') if installed else self.t('not_installed')}\n\n"
            + (self.t("webapp_note") + "\n\n" if item["source"] == "webapp" else "")
            + self.t("sim_note"))
        self.action.setText(self.t("remove") if installed else self.t("install"))
        self.action.setEnabled(item["source"] in ("apt", "flatpak", "webapp"))

    def confirm(self, title, text):
        box = QMessageBox(self); box.setWindowTitle(title); box.setText(text)
        box.setStandardButtons(QMessageBox.Yes | QMessageBox.No)
        return box.exec() == QMessageBox.Yes

    def run_progress(self, title, cmd, env=None):
        dlg = ProgressDialog(self, title, self.lang)
        dlg.start(cmd, env=env)
        return dlg.exit_code

    def ask_backup_password(self):
        if os.path.exists(sysmod.BACKUP_PW):
            return open(sysmod.BACKUP_PW).read().strip()
        pw, ok = QInputDialog.getText(self, "Heslo zálohy",
                                      "Heslo repozitára:",
                                      QInputDialog.Password)
        return pw if ok and pw else ""

    def tool_action(self, aid, data):
        if aid == "open_url":
            subprocess.Popen(["xdg-open", data]); return
        if aid == "run":
            subprocess.Popen(data); return
        if aid == "terminal":
            term = next((t for t in ("foot", "kgx", "gnome-terminal", "xterm")
                         if shutil.which(t)), None)
            cmd = " ".join(data) + "; echo; echo Hotovo, okno mozes zavriet; read _"
            if term == "foot":
                subprocess.Popen([term, "sh", "-c", cmd])
            elif term:
                subprocess.Popen([term, "-e", "sh", "-c", cmd])
            else:
                QMessageBox.information(self, "apK.y", " ".join(data))
            return
        if aid == "install_pkgs":
            if len(data) != 1:
                QMessageBox.information(
                    self, "apK.y",
                    "Inštaluje sa vždy len jeden balíček, vyber si jednotlivo.")
                return
            sim = run(["apt-get", "-s", "install"] + data)
            if self.confirm(self.t("simulation"),
                            "Nainštalovať: " + ", ".join(data)
                            + "?\n\n" + sim[-2500:]):
                self.run_progress("APT", ["pkexec", "apt-get",
                                          "install", "-y"] + data)
            return
        if aid == "updates_all":
            apt, fp = data
            sim = run(["apt-get", "-s", "upgrade"]) if apt else ""
            if self.confirm(self.t("simulation"),
                            f"Aktualizovať APT ({len(apt)}) a Flatpak ({len(fp)})?"
                            "\n\n" + sim[-2500:]):
                self.run_progress(
                    apky_i18n.btn(self.lang, "update_all"),
                    ["sh", "-c", "pkexec apt-get upgrade -y; "
                     "flatpak update -y 2>/dev/null || true"])
                self.apt_upd, self.fp_upd = updates()
                self.tool_cache.pop("updates", None)
            return
        if aid == "restic_init":
            dest = QFileDialog.getExistingDirectory(
                self, "Priečinok pre repozitár zálohy (externý disk)")
            if not dest:
                return
            repo = os.path.join(dest, "tucniak-restic")
            pw, ok = QInputDialog.getText(
                self, "Heslo zálohy",
                "Nové heslo repozitára, zapíš si ho. Bez neho sa záloha neobnoví:",
                QInputDialog.Password)
            if not ok or not pw:
                return
            env = dict(os.environ, RESTIC_PASSWORD=pw)
            out = sysmod.run(["restic", "-r", repo, "init"], timeout=60, env=env)
            os.makedirs(os.path.dirname(sysmod.BACKUP_CONF), exist_ok=True)
            json.dump({"repo": repo}, open(sysmod.BACKUP_CONF, "w"))
            with open(sysmod.BACKUP_PW, "w") as f:
                f.write(pw)
            os.chmod(sysmod.BACKUP_PW, 0o600)
            self.tool_cache.pop("backup", None)
            QMessageBox.information(self, "apK.y", out[-800:] or "Repozitár vytvorený.")
            return
        if aid in ("restic_dry", "restic_backup"):
            pw = self.ask_backup_password()
            if not pw:
                return
            cmd = ["restic", "-r", data, "backup", os.path.expanduser("~"),
                   "--json",
                   "--exclude", os.path.expanduser("~/.cache"),
                   "--exclude", os.path.expanduser("~/.local/share/Trash")]
            if aid == "restic_dry":
                cmd.append("--dry-run")
            if self.confirm("Záloha", " ".join(cmd)):
                self.run_progress("Záloha", cmd,
                                  env={"RESTIC_PASSWORD": pw})
                self.tool_cache.pop("backup", None)
            return
        if aid == "backup_schedule":
            pw = self.ask_backup_password()
            if not pw:
                return
            if not os.path.exists(sysmod.BACKUP_PW):
                os.makedirs(os.path.dirname(sysmod.BACKUP_PW), exist_ok=True)
                with open(sysmod.BACKUP_PW, "w") as f:
                    f.write(pw)
                os.chmod(sysmod.BACKUP_PW, 0o600)
            if self.confirm("Plánovanie zálohy",
                            f"Zálohovať {'denne' if data == 'daily' else 'týždenne'} "
                            "cez systemd user timer? Staré zálohy sa "
                            "prečistia: 7 denných, 4 týždenné, 6 mesačných."):
                out = sysmod.write_backup_schedule(data)
                self.tool_cache.pop("backup", None)
                QMessageBox.information(self, "apK.y",
                                        out[-600:] or "Timer zapnutý.")
            return
        if aid == "backup_unschedule":
            if self.confirm("Plánovanie zálohy", "Vypnúť plánovanú zálohu?"):
                sysmod.remove_backup_schedule()
                self.tool_cache.pop("backup", None)
            return
        if aid == "restic_restore":
            pw = self.ask_backup_password()
            if not pw:
                return
            env = dict(os.environ, RESTIC_PASSWORD=pw)
            snaps = sysmod.run(["restic", "-r", data, "snapshots",
                                "--json"], timeout=30, env=env)
            try:
                rows = json.loads(snaps[snaps.index("["):])
            except Exception:
                QMessageBox.information(self, "apK.y",
                                        "Snapshoty sa nepodarilo načítať.\n"
                                        + snaps[-600:])
                return
            if not rows:
                QMessageBox.information(self, "apK.y", "Žiadna záloha.")
                return
            labels = [f"{r.get('time','')[:16]}  {r.get('id','')[:8]}"
                      for r in rows]
            choice, ok = QInputDialog.getItem(
                self, "Obnova", "Snapshot:", labels, len(labels) - 1, False)
            if not ok:
                return
            snap = rows[labels.index(choice)]
            import time as _t
            dest = os.path.join(os.path.expanduser("~"), "Obnova-z-zalohy",
                                _t.strftime("%Y%m%d-%H%M%S"))
            cmd = ["restic", "-r", data, "restore", snap["id"],
                   "--target", dest, "--json"]
            if self.confirm("Obnova",
                            "Obnoviť do nového priečinka, nič sa "
                            f"neprepíše:\n{dest}"):
                self.run_progress("Obnova", cmd,
                                  env={"RESTIC_PASSWORD": pw})
            return
        if aid == "mount_ntfs":
            if self.confirm("Pripojiť oddiel",
                            f"Pripojiť {data} len na čítanie?"):
                self.run_progress("NTFS", ["udisksctl", "mount", "-b", data,
                                           "--options", "ro"])
                self.tool_cache.pop("windows", None)
            return
        if aid == "bitlocker_unlock":
            if not shutil.which("cryptsetup"):
                self.tool_action("install_pkgs", ["cryptsetup"])
                return
            key, ok = QInputDialog.getText(
                self, "BitLocker",
                "48-miestny obnovovací kľúč (s pomlčkami alebo bez):",
                QInputDialog.Password)
            if not ok or not key.strip():
                return
            import tempfile
            fd, keyfile = tempfile.mkstemp(prefix="apky-bitlocker-")
            try:
                os.write(fd, key.strip().encode()); os.close(fd)
                os.chmod(keyfile, 0o600)
                name = "tucniak-bitlocker"
                code = self.run_progress(
                    "BitLocker",
                    ["sh", "-c",
                     f"pkexec cryptsetup open --type bitlk --key-file "
                     f"{keyfile} {data} {name} && "
                     f"udisksctl mount -b /dev/mapper/{name} "
                     f"--options ro"])
                if code == 0:
                    self.tool_cache.pop("windows", None)
                    QMessageBox.information(
                        self, "apK.y",
                        "Odomknuté a pripojené len na čítanie. "
                        "Po importe odpoj v správcovi súborov.")
            finally:
                try:
                    os.remove(keyfile)
                except OSError:
                    pass
            return
        if aid == "windows_import":
            dest = os.path.join(os.path.expanduser("~"), "Import-z-Windows")
            if not self.confirm("Prechod z Windows",
                                f"Skopírovať priečinky z {data} do {dest}?\n"
                                "Nič sa nemaže, existujúce súbory sa neprepíšu."):
                return
            copied = 0
            for folder in ("Documents", "Pictures", "Desktop", "Downloads",
                           "Music", "Videos"):
                src = os.path.join(data, folder)
                if os.path.isdir(src):
                    shutil.copytree(src, os.path.join(dest, folder),
                                    dirs_exist_ok=True,
                                    ignore=shutil.ignore_patterns("*.lnk"))
                    copied += 1
            QMessageBox.information(self, "apK.y",
                                    f"Import hotový, priečinkov: {copied}\n{dest}")
            return

    def install_selected(self):
        chosen = self.checked_items()
        if not chosen:
            return
        apt_pkgs = [p for i in chosen if i["source"] == "apt"
                    for p in i["packages"]]
        sim = ""
        if apt_pkgs:
            sim += run(["apt-get", "-s", "install"] + apt_pkgs)[-2500:]
        names = "\n".join(f"- {i['name']} ({i['source']})" for i in chosen)
        if not self.confirm(
                self.t("simulation"),
                f"{self.selected_label(len(chosen))}:\n{names}\n\n{sim}"):
            return
        if apt_pkgs:
            self.run_progress("APT", ["pkexec", "apt-get", "install", "-y"]
                              + apt_pkgs)
        for i in chosen:
            if i["source"] == "flatpak":
                self.run_progress(i["name"], ["flatpak", "install", "-y",
                                               "flathub"] + i["packages"])
            elif i["source"] == "webapp":
                self.webapp_toggle(i, False)
        self.apt = installed_apt(); self.fp = installed_flatpak()
        self.refresh(self.current_cat)

    def install(self):
        item = self.current
        if not item:
            return
        if item.get("_tool"):
            self.tool_cache.pop(item["id"], None)
            row = self.items.currentRow()
            self.refresh("tools"); self.items.setCurrentRow(row)
            return
        if item.get("_updates"):
            self.tool_action("updates_all", (self.apt_upd, self.fp_upd))
            return
        if len(item["packages"]) != 1:
            QMessageBox.information(
                self, "apK.y",
                "Položka má viac balíčkov, inštaluje sa vždy len jedna appka.")
            return
        installed = self.state(item)
        if item["source"] == "webapp":
            sim = self.t("webapp_note") + f"\n{item['name']}  {item.get('url','')}"
            cmd = None
        elif item["source"] == "apt":
            verb = "remove" if installed else "install"
            sim = run(["apt-get", "-s", verb] + item["packages"])
            cmd = ["pkexec", "apt-get", verb, "-y"] + item["packages"]
        elif item["source"] == "flatpak":
            verb = "uninstall" if installed else "install"
            sim = run(["flatpak", verb, "--dry-run", "-y", "flathub"] + item["packages"]) or "(dry-run)"
            cmd = ["flatpak", verb, "-y", "flathub"] + item["packages"]
        else:
            QMessageBox.information(self, "apK.y", item["source"])
            return
        box = QMessageBox(self)
        box.setWindowTitle(self.t("simulation"))
        box.setText(f"{self.t('remove') if installed else self.t('install')} {item['name']}?\n\n{sim[-3000:]}")
        box.setStandardButtons(QMessageBox.Yes | QMessageBox.No)
        if box.exec() != QMessageBox.Yes:
            return
        if item["source"] == "webapp":
            self.webapp_toggle(item, installed)
        elif cmd:
            self.run_progress(item["name"], cmd)
            self.apt = installed_apt(); self.fp = installed_flatpak()

    def webapp_toggle(self, item, installed):
        appdir = os.path.expanduser("~/.local/share/applications")
        os.makedirs(appdir, exist_ok=True)
        slug = re.sub(r"[^a-z0-9]+", "-", item["name"].lower()).strip("-")
        path = os.path.join(appdir, f"tucniak-webapp-{slug}.desktop")
        if installed:
            if os.path.exists(path):
                os.remove(path)
            self.web.discard(item["name"])
        else:
            with open(path, "w", encoding="utf-8") as f:
                f.write("[Desktop Entry]\nType=Application\n"
                        f"Name={item['name']}\nComment=Web appka tucniaK.\n"
                        f"Exec=brave-origin --app={item.get('url','')} --class=tucniak-webapp-{slug}\n"
                        "Icon=brave-origin\nTerminal=false\nCategories=Network;\n"
                        f"StartupWMClass=tucniak-webapp-{slug}\n")
            self.web.add(item["name"])
        self.refresh("recommended")

def _qt_message_handler(mode, context, message):
    # qt6ct darker palette floods the terminal with QPalette warnings
    # on Qt 6.8. apK.y paints its own colours, so drop only those and
    # let every other Qt message through unchanged.
    if "QPalette" in message or "Qt6CTPlatformTheme" in message:
        return
    print(message, file=sys.stderr)

if __name__ == "__main__":
    qInstallMessageHandler(_qt_message_handler)
    app = QApplication([a for a in sys.argv if not a.startswith("--")])
    QIcon.setThemeName(os.environ.get("APKY_ICON_THEME", "breeze"))
    w = Apky(); w.show()
    if "--screenshot" in sys.argv:
        from PySide6.QtCore import QTimer
        out = next((a[18:] for a in sys.argv
                    if a.startswith("--screenshot-file=")), "apky-screenshot.png")
        def shot():
            w.grab().save(out if os.path.isabs(out) else os.path.join(HERE, out))
            app.quit()
        QTimer.singleShot(2500, shot)
    sys.exit(app.exec())
