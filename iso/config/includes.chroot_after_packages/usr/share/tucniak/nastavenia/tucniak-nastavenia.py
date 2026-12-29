#!/usr/bin/env python3
"""Nastavenia tucniaK. etapa 1: jedno okno, 18 sekcii vlavo, hladanie,
obaly na existujuce nastroje a panely so zivym stavom. PySide6 ako apK.y.
Spustenie do sekcie: tucniak-nastavenia --sekcia siet
Jazyk: ~/.config/tucniak/lang, --lang=sk|en, predvolene slovencina."""
import os, shutil, socket, subprocess, sys
from PySide6.QtCore import Qt
from PySide6.QtGui import QIcon, QPixmap
from PySide6.QtWidgets import (QApplication, QMainWindow, QWidget, QVBoxLayout,
    QHBoxLayout, QLabel, QLineEdit, QListWidget, QListWidgetItem, QPushButton,
    QScrollArea, QSlider, QCheckBox, QMessageBox, QComboBox, QGridLayout)

NAVY="#071A2B"; NAVY2="#0D2A42"; MINT="#7FE0B0"; PINK="#FF8FB2"; WHITE="#EEF5F7"; GREY="#9FB3C0"
HOME=os.path.expanduser("~")
def lang():
    for a in sys.argv:
        if a.startswith("--lang="): return a[7:][:2]
    p=os.path.join(HOME,".config/tucniak/lang")
    if os.path.exists(p):
        v=open(p).read().strip()[:2]
        if v: return v
    return "sk"
LANG=lang() if lang() in ("sk","en") else "en"
def T(sk,en): return sk if LANG=="sk" else en
def run(cmd,timeout=8):
    try: return subprocess.run(cmd,capture_output=True,text=True,timeout=timeout).stdout.strip()
    except Exception: return ""
def which(c):
    return shutil.which(c) or (os.path.join(HOME,".local/bin",c) if os.access(os.path.join(HOME,".local/bin",c),os.X_OK) else None)

# id, nazov sk, en, ikona tema
SECTIONS=[
 ("siet","Sieť a internet","Network and internet","network-wireless"),
 ("bluetooth","Bluetooth","Bluetooth","bluetooth"),
 ("displej","Displej","Display","video-display"),
 ("zvuk","Zvuk","Sound","audio-volume-high"),
 ("vzhlad","Vzhľad","Appearance","preferences-desktop-theme"),
 ("napajanie","Napájanie a batéria","Power and battery","battery"),
 ("klavesnica","Klávesnica, myš a touchpad","Keyboard, mouse and touchpad","input-keyboard"),
 ("jazyk-cas","Jazyk a čas","Language and time","preferences-desktop-locale"),
 ("pouzivatelia","Používatelia a heslo","Users and password","system-users"),
 ("predvolene","Predvolené aplikácie","Default applications","preferences-desktop-default-applications"),
 ("oznamenia","Oznámenia","Notifications","preferences-desktop-notification"),
 ("sukromie","Súkromie a bezpečnosť","Privacy and security","preferences-system-privacy"),
 ("aktualizacie","Aktualizácie","Updates","system-software-update"),
 ("tlaciaren","Tlačiareň a skener","Printer and scanner","printer"),
 ("disky","Disky a USB","Disks and USB","drive-harddisk"),
 ("hardver","Hardvér","Hardware","computer"),
 ("pristupnost","Prístupnosť","Accessibility","preferences-desktop-accessibility"),
 ("o-systeme","O systéme","About","help-about"),
]

class Win(QMainWindow):
    def __init__(self,section=None):
        super().__init__()
        self.setWindowTitle(T("Nastavenia tucniaK.","tucniaK. Settings"))
        self.resize(980,680)
        self.setStyleSheet(f"""
          QMainWindow,QWidget{{background:{NAVY};color:{WHITE};font-size:14px}}
          QListWidget{{background:{NAVY2};border:none;border-radius:10px;padding:6px}}
          QListWidget::item{{padding:9px 10px;border-radius:8px}}
          QListWidget::item:selected{{background:{MINT};color:{NAVY};font-weight:bold}}
          QLineEdit,QComboBox{{background:{NAVY2};border:1px solid {MINT};border-radius:8px;padding:8px;color:{WHITE}}}
          QPushButton{{background:{NAVY2};border:1px solid {MINT};border-radius:8px;padding:8px 14px;color:{WHITE}}}
          QPushButton:hover{{background:{MINT};color:{NAVY}}}
          QLabel#title{{font-size:24px;font-weight:bold;color:{MINT}}}
          QLabel#card{{background:{NAVY2};border-radius:10px;padding:12px}}
          QLabel#warn{{color:{PINK}}}
          QScrollArea{{border:none}}
          QSlider::groove:horizontal{{height:6px;background:{NAVY2};border-radius:3px}}
          QSlider::handle:horizontal{{background:{MINT};width:18px;border-radius:9px;margin:-6px 0}}
          QCheckBox::indicator{{width:18px;height:18px}}
        """)
        root=QWidget(); lay=QHBoxLayout(root)
        left=QVBoxLayout()
        self.search=QLineEdit(); self.search.setPlaceholderText(T("Hľadať nastavenie...","Search settings..."))
        self.search.textChanged.connect(self.filter)
        self.list=QListWidget()
        for sid,sk,en,icon in SECTIONS:
            it=QListWidgetItem(QIcon.fromTheme(icon),T(sk,en)); it.setData(Qt.UserRole,sid)
            self.list.addItem(it)
        self.list.currentRowChanged.connect(self.show_section)
        left.addWidget(self.search); left.addWidget(self.list)
        lw=QWidget(); lw.setLayout(left); lw.setFixedWidth(290)
        self.scroll=QScrollArea(); self.scroll.setWidgetResizable(True)
        lay.addWidget(lw); lay.addWidget(self.scroll,1)
        self.setCentralWidget(root)
        idx=0
        if section:
            for i,(sid,*_) in enumerate(SECTIONS):
                if sid==section: idx=i
        self.list.setCurrentRow(idx)

    def filter(self,text):
        text=text.lower()
        for i in range(self.list.count()):
            it=self.list.item(i); sid=it.data(Qt.UserRole)
            sec=[s for s in SECTIONS if s[0]==sid][0]
            hay=(sec[1]+" "+sec[2]+" "+sid+" "+KEYWORDS.get(sid,"")).lower()
            it.setHidden(text not in hay)

    # --- stavebne prvky ---
    def page(self,title):
        w=QWidget(); v=QVBoxLayout(w); v.setAlignment(Qt.AlignTop)
        t=QLabel(title); t.setObjectName("title"); v.addWidget(t)
        return w,v
    def card(self,v,text):
        l=QLabel(text); l.setObjectName("card"); l.setWordWrap(True); v.addWidget(l); return l
    def row(self,v,label,btn_text,fn,desc=None):
        h=QHBoxLayout(); l=QLabel(label); l.setWordWrap(True); h.addWidget(l,1)
        b=QPushButton(btn_text); b.clicked.connect(fn); h.addWidget(b); v.addLayout(h)
        if desc:
            d=QLabel(desc); d.setStyleSheet(f"color:{GREY}"); d.setWordWrap(True); v.addWidget(d)
        return b
    def launch(self,cmd,args=None,term=False):
        exe=which(cmd)
        if not exe:
            QMessageBox.warning(self,T("Nástroj chýba","Tool missing"),
                T(f"{cmd} nie je nainštalovaný. Etapa 2 ho doplní alebo nahradí panelom.",
                  f"{cmd} is not installed. Stage 2 will add it or replace it with a panel."))
            return
        try:
            if term:
                subprocess.Popen(["foot","-e",exe]+(args or []),start_new_session=True)
            else:
                subprocess.Popen([exe]+(args or []),start_new_session=True,
                                 stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL)
        except Exception as e:
            QMessageBox.warning(self,T("Nepodarilo sa spustiť","Could not start"),str(e))
    def open_file(self,path):
        path=os.path.expanduser(path)
        if not os.path.exists(path):
            QMessageBox.information(self,T("Súbor neexistuje","File missing"),path); return
        subprocess.Popen(["xdg-open",path],start_new_session=True)
    def config_btn(self,v,path):
        self.row(v,T("Konfiguračný súbor pre pokročilých","Configuration file for advanced users"),
                 T("Otvoriť","Open"),lambda p=path:self.open_file(p),path)

    def show_section(self,row):
        if row<0: return
        sid=self.list.item(row).data(Qt.UserRole)
        fn=getattr(self,"sec_"+sid.replace("-","_"),None)
        w=fn() if fn else self.page(sid)[0]
        self.scroll.setWidget(w)

    # --- sekcie ---
    def sec_siet(self):
        w,v=self.page(T("Sieť a internet","Network and internet"))
        ip=run(["hostname","-I"]).split()
        self.card(v,T(f"Počítač: {socket.gethostname()}\nIP adresa: {ip[0] if ip else 'bez siete'}",
                      f"Computer: {socket.gethostname()}\nIP address: {ip[0] if ip else 'no network'}"))
        self.row(v,"Wi-Fi",T("Otvoriť","Open"),lambda:self.launch("tucniak-wifi.sh"))
        self.row(v,T("Kábel, IP, VPN, hotspot a uložené siete","Wired, IP, VPN, hotspot and saved networks"),
                 T("Otvoriť","Open"),lambda:self.launch("nm-connection-editor"))
        ts=run(["tailscale","status","--self"],timeout=5).splitlines()
        self.card(v,"Tailscale: "+(ts[0] if ts else T("nebeží","not running")))
        self.row(v,"Tailscale",T("Stav v termináli","Status in terminal"),
                 lambda:self.launch("tailscale",["status"],term=True))
        return w
    def sec_bluetooth(self):
        w,v=self.page("Bluetooth")
        st=run(["systemctl","is-active","bluetooth"])
        self.card(v,T(f"Služba Bluetooth: {st or 'neznáma'}",f"Bluetooth service: {st or 'unknown'}"))
        self.row(v,T("Zariadenia a párovanie","Devices and pairing"),T("Otvoriť","Open"),
                 lambda:self.launch("blueman-manager"),
                 T("Ak nástroj chýba, etapa 2 doplní vlastný zoznam nad bluetoothctl.",
                   "If the tool is missing, stage 2 adds a list over bluetoothctl."))
        self.row(v,T("Zapnúť Bluetooth","Turn Bluetooth on"),T("Zapnúť","On"),
                 lambda:self.launch("bluetoothctl",["power","on"],term=True))
        self.row(v,T("Vypnúť Bluetooth","Turn Bluetooth off"),T("Vypnúť","Off"),
                 lambda:self.launch("bluetoothctl",["power","off"],term=True))
        return w
    def sec_displej(self):
        w,v=self.page(T("Displej","Display"))
        self.row(v,T("Monitory, rozlíšenie, škálovanie, usporiadanie","Monitors, resolution, scaling, layout"),
                 T("Otvoriť","Open"),lambda:self.launch("nwg-displays"))
        self.card(v,T("Jas","Brightness"))
        s=QSlider(Qt.Horizontal); s.setRange(5,100)
        cur=run(["brightnessctl","-m"]).split(",")
        try: s.setValue(int(cur[3].strip("%")))
        except Exception: s.setValue(80)
        s.valueChanged.connect(lambda val:subprocess.Popen(["brightnessctl","set",f"{val}%"],
            stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL))
        v.addWidget(s)
        nl=run([os.path.join(HOME,".local/bin/tucniak-nightlight.sh"),"status"])
        self.row(v,T(f"Nočné svetlo: {nl or '?'}",f"Night light: {nl or '?'}"),
                 T("Prepnúť","Toggle"),
                 lambda:(self.launch("tucniak-nightlight.sh"),self.show_section(self.list.currentRow())))
        self.config_btn(v,"~/.config/hypr/hyprland.conf")
        return w
    def sec_zvuk(self):
        w,v=self.page(T("Zvuk","Sound"))
        self.row(v,T("Výstup, vstup a hlasitosti aplikácií","Output, input and app volumes"),
                 T("Otvoriť","Open"),lambda:self.launch("pwvucontrol"))
        self.card(v,T("Hlavná hlasitosť","Main volume"))
        s=QSlider(Qt.Horizontal); s.setRange(0,100)
        out=run(["wpctl","get-volume","@DEFAULT_AUDIO_SINK@"]).split()
        try: s.setValue(int(float(out[1])*100))
        except Exception: s.setValue(50)
        s.valueChanged.connect(lambda val:subprocess.Popen(["wpctl","set-volume","@DEFAULT_AUDIO_SINK@",f"{val}%"],
            stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL))
        v.addWidget(s)
        self.row(v,T("Stlmiť alebo zrušiť stlmenie","Mute or unmute"),T("Prepnúť","Toggle"),
                 lambda:subprocess.Popen(["wpctl","set-mute","@DEFAULT_AUDIO_SINK@","toggle"]))
        self.row(v,T("Mikrofón a EasyEffects","Microphone and EasyEffects"),T("Otvoriť","Open"),
                 lambda:self.launch("easyeffects"))
        return w
    def sec_vzhlad(self):
        w,v=self.page(T("Vzhľad","Appearance"))
        theme=run([os.path.join(HOME,".local/bin/tucniak-theme.sh")]) or "dark"
        self.card(v,T(f"Téma: {theme}. Len dve, tmavá a svetlá.",f"Theme: {theme}. Only two, dark and light."))
        h=QHBoxLayout()
        for name,label in [("dark",T("Tmavá","Dark")),("light",T("Svetlá","Light"))]:
            b=QPushButton(label)
            b.clicked.connect(lambda _,n=name:(self.launch("tucniak-theme.sh",[n]),
                self.show_section(self.list.currentRow())))
            h.addWidget(b)
        v.addLayout(h)
        self.card(v,T("Pozadie plochy, klikni na obrázok","Desktop wallpaper, click an image"))
        grid=QGridLayout(); dirs=[os.path.join(HOME,"Pictures/wallpapers"),"/usr/share/backgrounds/tucniak"]
        files=[]
        for d in dirs:
            if os.path.isdir(d):
                files += [os.path.join(d,f) for f in sorted(os.listdir(d))
                          if f.lower().endswith((".png",".jpg",".jpeg"))]
        seen=set(); uniq=[]
        for f in files:
            if os.path.basename(f) not in seen: seen.add(os.path.basename(f)); uniq.append(f)
        for i,f in enumerate(uniq[:24]):
            b=QPushButton(); pix=QPixmap(f)
            if not pix.isNull():
                b.setIcon(QIcon(pix.scaled(150,94,Qt.KeepAspectRatioByExpanding,Qt.SmoothTransformation)))
                from PySide6.QtCore import QSize; b.setIconSize(QSize(150,94))
            b.setToolTip(os.path.basename(f))
            b.clicked.connect(lambda _,p=f:self.set_wallpaper(p))
            grid.addWidget(b,i//4,i%4)
        if uniq: v.addLayout(grid)
        else: self.card(v,T("Žiadne pozadia sa nenašli.","No wallpapers found."))
        self.row(v,T("Výber pozadia z menu","Wallpaper picker from menu"),T("Otvoriť","Open"),
                 lambda:self.launch("tucniak-wallpaper-picker.sh"))
        self.config_btn(v,"~/.config/waybar/config.jsonc")
        return w
    def set_wallpaper(self,path):
        d=os.path.join(HOME,".config/tucniak"); os.makedirs(d,exist_ok=True)
        open(os.path.join(d,"current-wallpaper"),"w").write(path+"\n")
        self.launch("tucniak-wallpaper.sh")
    def sec_napajanie(self):
        w,v=self.page(T("Napájanie a batéria","Power and battery"))
        bat=run(["upower","-i","/org/freedesktop/UPower/devices/battery_BAT0"])
        lines=[l.strip() for l in bat.splitlines() if any(k in l for k in ("state:","percentage:","capacity:"))]
        self.card(v,"\n".join(lines) if lines else T("Batéria sa nenašla, desktop bez batérie.",
                                                      "No battery found, desktop without a battery."))
        self.row(v,T("Uspať počítač","Suspend"),T("Uspať","Suspend"),
                 lambda:subprocess.Popen(["systemctl","suspend"]))
        self.row(v,T("Zamknúť obrazovku","Lock screen"),T("Zamknúť","Lock"),
                 lambda:self.launch("hyprlock"))
        self.row(v,T("LUKS recovery kľúč a záloha hlavičky","LUKS recovery key and header backup"),
                 T("Vytvoriť","Create"),
                 lambda:self.launch("tucniak-luks-recovery",term=True),
                 T("Záchranný kľúč do ďalšieho LUKS slotu a záloha hlavičky. Bez neho znamená zabudnuté heslo stratu dát. Výsledok skopíruj mimo disk.",
                   "A rescue key in another LUKS slot plus a header backup. Without it, a forgotten passphrase means lost data. Copy the result off the disk."))
        self.config_btn(v,"~/.config/hypr/hypridle.conf")
        return w
    def sec_klavesnica(self):
        w,v=self.page(T("Klávesnica, myš a touchpad","Keyboard, mouse and touchpad"))
        lay=run(["hyprctl","devices"],timeout=5)
        kb=[l.strip() for l in lay.splitlines() if "active keymap" in l]
        self.card(v,"\n".join(kb) if kb else T("Rozloženie sa nepodarilo zistiť.","Layout unknown."))
        self.row(v,T("Klávesové skratky, cheat sheet","Keyboard shortcuts, cheat sheet"),
                 T("Otvoriť","Open"),lambda:self.launch("tucniak-cheatsheet.sh"))
        self.config_btn(v,"~/.config/hypr/hyprland.conf")
        return w
    def sec_jazyk_cas(self):
        w,v=self.page(T("Jazyk a čas","Language and time"))
        tz=run(["timedatectl","show","-p","Timezone","--value"])
        ntp=run(["timedatectl","show","-p","NTP","--value"])
        self.card(v,T(f"Jazyk: {LANG}\nČasové pásmo: {tz}\nAutomatický čas: {ntp}",
                      f"Language: {LANG}\nTime zone: {tz}\nAutomatic time: {ntp}"))
        combo=QComboBox(); combo.addItems(["sk","en"]); combo.setCurrentText(LANG)
        combo.currentTextChanged.connect(self.set_lang); v.addWidget(combo)
        self.row(v,T("Jazyk systému, 27 jazykov","System language, 27 languages"),
                 T("Otvoriť","Open"),lambda:self.launch("tucniak-lang.sh",term=True))
        self.row(v,T("Časové pásmo a dátum","Time zone and date"),T("Otvoriť","Open"),
                 lambda:self.launch("timedatectl",["status"],term=True))
        return w
    def set_lang(self,code):
        d=os.path.join(HOME,".config/tucniak"); os.makedirs(d,exist_ok=True)
        open(os.path.join(d,"lang"),"w").write(code+"\n")
        QMessageBox.information(self,T("Jazyk","Language"),
            T("Jazyk sa prejaví po reštarte Nastavení.","Language applies after restarting Settings."))
    def sec_pouzivatelia(self):
        w,v=self.page(T("Používatelia a heslo","Users and password"))
        self.card(v,T(f"Používateľ: {os.environ.get('USER','?')}\nPočítač: {socket.gethostname()}",
                      f"User: {os.environ.get('USER','?')}\nComputer: {socket.gethostname()}"))
        self.row(v,T("Zmeniť moje heslo","Change my password"),T("Otvoriť","Open"),
                 lambda:self.launch("passwd",term=True))
        return w
    def sec_predvolene(self):
        w,v=self.page(T("Predvolené aplikácie","Default applications"))
        browser=run(["xdg-settings","get","default-web-browser"])
        self.card(v,T(f"Prehliadač: {browser or '?'}",f"Browser: {browser or '?'}"))
        for label,mime in [(T("Obrázky","Images"),"image/png"),(T("Video","Video"),"video/mp4"),
                           (T("Hudba","Music"),"audio/mpeg"),(T("Text","Text"),"text/plain"),
                           ("PDF","application/pdf")]:
            self.card(v,f"{label}: {run(['xdg-mime','query','default',mime]) or '?'}")
        self.row(v,T("Asociácie súborov v Thunare","File associations in Thunar"),
                 T("Otvoriť","Open"),lambda:self.launch("thunar"))
        return w
    def sec_oznamenia(self):
        w,v=self.page(T("Oznámenia","Notifications"))
        dnd=run(["swaync-client","-D"])
        self.card(v,T(f"Nerušiť: {dnd or '?'}",f"Do not disturb: {dnd or '?'}"))
        self.row(v,T("Nerušiť","Do not disturb"),T("Prepnúť","Toggle"),
                 lambda:(subprocess.run(["swaync-client","-d"],capture_output=True),
                         self.show_section(self.list.currentRow())))
        self.row(v,T("Panel oznámení","Notification panel"),T("Otvoriť","Open"),
                 lambda:subprocess.Popen(["swaync-client","-t"]))
        return w
    def sec_sukromie(self):
        w,v=self.page(T("Súkromie a bezpečnosť","Privacy and security"))
        ssh=run(["systemctl","is-active","ssh"]) or run(["systemctl","is-active","sshd"])
        self.card(v,T(f"SSH server: {ssh or 'vypnutý'}",f"SSH server: {ssh or 'off'}"))
        self.row(v,"OpenSnitch",T("Otvoriť","Open"),lambda:self.launch("opensnitch-ui"))
        self.row(v,T("Firewall, stav","Firewall status"),T("Otvoriť","Open"),
                 lambda:self.launch("ufw",["status"],term=True))
        self.row(v,T("Zamknúť obrazovku","Lock screen"),T("Zamknúť","Lock"),
                 lambda:self.launch("hyprlock"))
        return w
    def sec_aktualizacie(self):
        w,v=self.page(T("Aktualizácie","Updates"))
        self.row(v,T("Aktualizácie aplikácií v apK.y","App updates in apK.y"),
                 T("Otvoriť","Open"),lambda:self.launch("apky"))
        self.row(v,T("Systémové aktualizácie v termináli","System updates in terminal"),
                 T("Otvoriť","Open"),
                 lambda:subprocess.Popen(["foot","-e","sh","-c",
                     "apt list --upgradable; echo; read -p 'Enter...'"],start_new_session=True))
        self.row(v,T("Záloha konfigov","Config backup"),T("Spustiť","Run"),
                 lambda:self.launch("tucniak-backup.sh",term=True))
        return w
    def sec_tlaciaren(self):
        w,v=self.page(T("Tlačiareň a skener","Printer and scanner"))
        self.row(v,T("Tlačiarne","Printers"),T("Otvoriť","Open"),
                 lambda:self.launch("system-config-printer"))
        self.row(v,T("Skener","Scanner"),T("Otvoriť","Open"),lambda:self.launch("simple-scan"))
        return w
    def sec_disky(self):
        w,v=self.page(T("Disky a USB","Disks and USB"))
        self.card(v,run(["df","-h","/"]) or "?")
        self.row(v,T("Disky a oddiely","Disks and partitions"),T("Otvoriť","Open"),
                 lambda:self.launch("gnome-disks"),
                 T("Ak nástroj chýba, etapa 2 doplní panel nad lsblk.",
                   "If the tool is missing, stage 2 adds a panel over lsblk."))
        self.row(v,T("Súbory","Files"),T("Otvoriť","Open"),lambda:self.launch("thunar"))
        return w
    def sec_hardver(self):
        w,v=self.page(T("Hardvér","Hardware"))
        self.card(v,run(["sh","-c","lscpu | grep 'Model name'; free -h | head -2; lsblk -d -o NAME,SIZE,MODEL | head -6"]) or "?")
        self.row(v,T("Prehľad hardvéru","Hardware overview"),T("Otvoriť","Open"),
                 lambda:self.launch("tucniak-hardware.sh",term=True))
        return w
    def sec_pristupnost(self):
        w,v=self.page(T("Prístupnosť","Accessibility"))
        self.row(v,T("Veľkosť písma, kontrast, lupa","Font size, contrast, magnifier"),
                 T("Otvoriť","Open"),lambda:self.launch("tucniak-accessibility.sh",term=True))
        return w
    def sec_o_systeme(self):
        w,v=self.page(T("O systéme","About"))
        ver=""
        for p in ("/usr/share/tucniak/VERSION",os.path.join(HOME,".config/tucniak/version")):
            if os.path.exists(p): ver=open(p).read().strip(); break
        osrel=""
        try:
            for l in open("/etc/os-release"):
                if l.startswith("PRETTY_NAME="): osrel=l.split("=",1)[1].strip().strip('"')
        except OSError: pass
        self.card(v,f"tucniaK. {ver}\n{osrel}\nKernel: {run(['uname','-r'])}\n"
                    f"Hyprland: {run(['hyprctl','version'],timeout=5).splitlines()[0] if run(['hyprctl','version'],timeout=5) else '?'}\n"
                    f"{socket.gethostname()}")
        self.row(v,"kacmar.online/tucniak",T("Otvoriť","Open"),
                 lambda:subprocess.Popen(["xdg-open","https://kacmar.online/tucniak"],start_new_session=True))
        return w

KEYWORDS={
 "siet":"wifi siet internet kabel vpn tailscale hotspot ip",
 "bluetooth":"bluetooth parovanie zariadenia",
 "displej":"monitor rozlisenie jas nocne svetlo setric obrazovka",
 "zvuk":"hlasitost mikrofon reproduktor sluchadla",
 "vzhlad":"tema pozadie tapeta lista farby dark light",
 "napajanie":"bateria uspatie zamok vecko vykon",
 "klavesnica":"skratky mys touchpad rozlozenie",
 "jazyk-cas":"jazyk casove pasmo datum cas hodiny",
 "pouzivatelia":"heslo ucet pouzivatel avatar",
 "predvolene":"prehliadac mail subory aplikacie",
 "oznamenia":"nerusit dnd notifikacie",
 "sukromie":"firewall ssh opensnitch bezpecnost zamok luks recovery sifrovanie disk heslo zaloha hlavicky",
 "aktualizacie":"apt update firmware zaloha",
 "tlaciaren":"tlaciaren skener print scan",
 "disky":"usb disk oddiely ulozisko",
 "hardver":"cpu ram ovladace firmware",
 "pristupnost":"pismo kontrast lupa",
 "o-systeme":"verzia tucniak debian about",
}

def main():
    section=None
    args=sys.argv[1:]
    for i,a in enumerate(args):
        if a=="--sekcia" and i+1<len(args): section=args[i+1]
        elif a.startswith("--sekcia="): section=a.split("=",1)[1]
        elif a.startswith("--"): section=a[2:]
    app=QApplication(sys.argv)
    app.setApplicationName("tucniak-nastavenia")
    win=Win(section); win.show()
    return app.exec()
if __name__=="__main__":
    sys.exit(main())
