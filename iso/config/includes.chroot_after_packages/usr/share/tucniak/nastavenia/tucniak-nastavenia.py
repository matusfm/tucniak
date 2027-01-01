#!/usr/bin/env python3
# SPDX-License-Identifier: MIT
# Copyright (c) 2026-2027 Matúš Kačmár
"""Nastavenia tucniaK. etapa 1: jedno okno, 18 sekcii vlavo, hladanie,
obaly na existujuce nastroje a panely so zivym stavom. PySide6 ako apK.y.
Spustenie do sekcie: tucniak-nastavenia --sekcia siet
Jazyk: ~/.config/tucniak/lang, --lang=sk|en, predvolene slovencina."""
import os, shutil, socket, subprocess, sys, threading
from PySide6.QtCore import Qt, QThread, Signal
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

class BtWorker(QThread):
    """BlueZ cez D-Bus vo vlastnom vlakne s GLib sluckou. Agent
    KeyboardDisplay: parovaci kod sa signalom posle do okna okamzite,
    takze ho pouzivatel vidi na obrazovke a stihne zadat na klavesnici."""
    devices_changed=Signal(object)   # list dictov
    adapter_changed=Signal(object)   # dict powered/scanning/ok
    passkey=Signal(str,str,int)      # mac, kod, zadanych cislic
    status=Signal(str)
    confirm=Signal(str,str)          # mac, kod na potvrdenie

    def __init__(self):
        super().__init__()
        self.loop=None; self.bus=None; self.adapter=None; self.agent=None
        self._confirm_event=threading.Event(); self._confirm_result=False
        self._scan_timer=None; self._pending=[]

    # volane z UI vlakna, vykona sa v GLib slucke
    def _call(self,fn,*args):
        try:
            from gi.repository import GLib
            if self.loop: GLib.idle_add(fn,*args); return
        except Exception: pass
        self._pending.append((fn,args))
    def scan(self,on=True): self._call(self._scan,on)
    def power(self,on): self._call(self._power,on)
    def pair(self,mac): self._call(self._pair,mac)
    def bt_connect(self,mac): self._call(self._connect,mac,True)
    def bt_disconnect(self,mac): self._call(self._connect,mac,False)
    def set_trusted(self,mac,on): self._call(self._set_trusted,mac,on)
    def forget(self,mac): self._call(self._forget,mac)
    def refresh(self): self._call(self._refresh)
    def answer_confirm(self,ok):
        self._confirm_result=ok; self._confirm_event.set()
    def stop(self):
        def _stop():
            try:
                if self.adapter: self.adapter.StopDiscovery()
            except Exception: pass
            try:
                mgr=self.bus.get_object("org.bluez","/org/bluez")
                import dbus
                dbus.Interface(mgr,"org.bluez.AgentManager1").UnregisterAgent("/tucniak/agent")
            except Exception: pass
            if self.loop: self.loop.quit()
            return False
        self._call(_stop)

    def run(self):
        try:
            import dbus, dbus.service
            from dbus.mainloop.glib import DBusGMainLoop
            from gi.repository import GLib
        except Exception as e:
            self.status.emit(T(f"Chýba python3-dbus: {e}",f"python3-dbus missing: {e}")); return
        DBusGMainLoop(set_as_default=True)
        self.bus=dbus.SystemBus()
        worker=self
        class Agent(dbus.service.Object):
            @dbus.service.method("org.bluez.Agent1",in_signature="",out_signature="")
            def Release(self): pass
            @dbus.service.method("org.bluez.Agent1",in_signature="ouq",out_signature="")
            def DisplayPasskey(self,device,passkey,entered):
                worker.passkey.emit(worker._mac_of(device),f"{int(passkey):06d}",int(entered))
            @dbus.service.method("org.bluez.Agent1",in_signature="os",out_signature="")
            def DisplayPinCode(self,device,pincode):
                worker.passkey.emit(worker._mac_of(device),str(pincode),0)
            @dbus.service.method("org.bluez.Agent1",in_signature="ou",out_signature="")
            def RequestConfirmation(self,device,passkey):
                worker._confirm_event.clear(); worker._confirm_result=False
                worker.confirm.emit(worker._mac_of(device),f"{int(passkey):06d}")
                if not worker._confirm_event.wait(25) or not worker._confirm_result:
                    raise dbus.exceptions.DBusException("org.bluez.Error.Rejected")
            @dbus.service.method("org.bluez.Agent1",in_signature="o",out_signature="")
            def RequestAuthorization(self,device):
                worker._confirm_event.clear(); worker._confirm_result=False
                worker.confirm.emit(worker._mac_of(device),"")
                if not worker._confirm_event.wait(25) or not worker._confirm_result:
                    raise dbus.exceptions.DBusException("org.bluez.Error.Rejected")
            @dbus.service.method("org.bluez.Agent1",in_signature="os",out_signature="")
            def AuthorizeService(self,device,uuid): pass
            @dbus.service.method("org.bluez.Agent1",in_signature="o",out_signature="s")
            def RequestPinCode(self,device):
                raise dbus.exceptions.DBusException("org.bluez.Error.Rejected")
            @dbus.service.method("org.bluez.Agent1",in_signature="o",out_signature="u")
            def RequestPasskey(self,device):
                raise dbus.exceptions.DBusException("org.bluez.Error.Rejected")
            @dbus.service.method("org.bluez.Agent1",in_signature="",out_signature="")
            def Cancel(self):
                worker._confirm_result=False; worker._confirm_event.set()
                worker.status.emit(T("Párovanie zrušené.","Pairing cancelled."))
        try:
            self.agent=Agent(self.bus,"/tucniak/agent")
            mgr=dbus.Interface(self.bus.get_object("org.bluez","/org/bluez"),
                               "org.bluez.AgentManager1")
            try: mgr.RegisterAgent("/tucniak/agent","KeyboardDisplay")
            except Exception: pass
            try: mgr.RequestDefaultAgent("/tucniak/agent")
            except Exception: pass
        except Exception as e:
            self.status.emit(T(f"Agent sa nezaregistroval: {e}",f"Agent registration failed: {e}"))
        # zmeny zariadeni
        def on_props(iface,changed,invalidated,path=None):
            if iface in ("org.bluez.Device1","org.bluez.Adapter1"): self._refresh()
        self.bus.add_signal_receiver(on_props,dbus_interface="org.freedesktop.DBus.Properties",
            signal_name="PropertiesChanged",path_keyword="path")
        self.bus.add_signal_receiver(lambda *a,**k:self._refresh(),
            dbus_interface="org.freedesktop.DBus.ObjectManager",signal_name="InterfacesAdded")
        self.bus.add_signal_receiver(lambda *a,**k:self._refresh(),
            dbus_interface="org.freedesktop.DBus.ObjectManager",signal_name="InterfacesRemoved")
        self.loop=GLib.MainLoop()
        for fn,args in self._pending: GLib.idle_add(fn,*args)
        self._pending=[]
        GLib.idle_add(self._refresh)
        self.loop.run()

    def _objects(self):
        import dbus
        mgr=dbus.Interface(self.bus.get_object("org.bluez","/"),
                           "org.freedesktop.DBus.ObjectManager")
        return mgr.GetManagedObjects()
    def _mac_of(self,path):
        try:
            import dbus
            props=dbus.Interface(self.bus.get_object("org.bluez",path),
                                 "org.freedesktop.DBus.Properties")
            return str(props.Get("org.bluez.Device1","Address"))
        except Exception: return str(path)
    def _device_path(self,mac):
        for path,ifaces in self._objects().items():
            dev=ifaces.get("org.bluez.Device1")
            if dev and str(dev.get("Address","")).upper()==mac.upper(): return path
        return None
    def _refresh(self):
        try: objects=self._objects()
        except Exception as e:
            self.adapter_changed.emit({"ok":False,"powered":False,"scanning":False})
            self.status.emit(T(f"Bluetooth služba neodpovedá: {e}",
                               f"Bluetooth service not responding: {e}")); return False
        adapter={"ok":False,"powered":False,"scanning":False}; devices=[]
        import dbus
        for path,ifaces in objects.items():
            ad=ifaces.get("org.bluez.Adapter1")
            if ad:
                adapter={"ok":True,"powered":bool(ad.get("Powered",False)),
                         "scanning":bool(ad.get("Discovering",False))}
                self.adapter=dbus.Interface(self.bus.get_object("org.bluez",path),
                                            "org.bluez.Adapter1")
                self._adapter_path=path
            dev=ifaces.get("org.bluez.Device1")
            if dev:
                devices.append({
                    "mac":str(dev.get("Address","")),
                    "name":str(dev.get("Alias") or dev.get("Name") or ""),
                    "bonded":bool(dev.get("Bonded",dev.get("Paired",False))),
                    "connected":bool(dev.get("Connected",False)),
                    "trusted":bool(dev.get("Trusted",False)),
                    "rssi":int(dev["RSSI"]) if "RSSI" in dev else None,
                    "icon":str(dev.get("Icon","")),
                })
        devices.sort(key=lambda d:(not d["bonded"],not d["connected"],
                                   not d["name"],d["name"].lower()))
        self.adapter_changed.emit(adapter); self.devices_changed.emit(devices)
        return False
    def _scan(self,on):
        try:
            if not self.adapter: self._refresh()
            if on:
                self.adapter.StartDiscovery()
                self.status.emit(T("Hľadám zariadenia, daj zariadenie do párovacieho režimu.",
                                   "Scanning, put the device in pairing mode."))
                from gi.repository import GLib
                if self._scan_timer: GLib.source_remove(self._scan_timer)
                self._scan_timer=GLib.timeout_add_seconds(60,lambda:self._scan(False))
            else:
                self.adapter.StopDiscovery()
                self.status.emit(T("Hľadanie zastavené.","Scan stopped."))
        except Exception as e:
            self.status.emit(T(f"Hľadanie zlyhalo: {e}",f"Scan failed: {e}"))
        self._refresh(); return False
    def _power(self,on):
        try:
            import dbus
            if not getattr(self,"_adapter_path",None): self._refresh()
            props=dbus.Interface(self.bus.get_object("org.bluez",self._adapter_path),
                                 "org.freedesktop.DBus.Properties")
            props.Set("org.bluez.Adapter1","Powered",dbus.Boolean(on))
        except Exception as e:
            self.status.emit(T(f"Prepnutie Bluetooth zlyhalo: {e}",f"Bluetooth power failed: {e}"))
        self._refresh(); return False
    def _pair(self,mac):
        path=self._device_path(mac)
        if not path:
            self.status.emit(T("Zariadenie sa nenašlo, spusti hľadanie.",
                               "Device not found, start a scan.")); return False
        import dbus
        dev=dbus.Interface(self.bus.get_object("org.bluez",path),"org.bluez.Device1")
        self.status.emit(T("Párujem, kód sa zobrazí v tomto okne.",
                           "Pairing, the code will appear in this window."))
        def ok():
            self.status.emit(T("Spárované. Pripojeno a nastavená dôvera.",
                               "Paired. Connecting and trusting."))
            self._set_trusted(mac,True); self._connect(mac,True); self._refresh()
        def err(e):
            self.status.emit(T(f"Párovanie zlyhalo: {e.get_dbus_message() if hasattr(e,'get_dbus_message') else e}",
                               f"Pairing failed: {e}"))
            self._refresh()
        try: dev.Pair(reply_handler=ok,error_handler=err,timeout=90)
        except Exception as e: err(e)
        return False
    def _connect(self,mac,on):
        path=self._device_path(mac)
        if not path: return False
        import dbus
        dev=dbus.Interface(self.bus.get_object("org.bluez",path),"org.bluez.Device1")
        def ok(): self._refresh()
        def err(e):
            self.status.emit(T(f"{'Pripojenie' if on else 'Odpojenie'} zlyhalo: {e}",
                               f"{'Connect' if on else 'Disconnect'} failed: {e}"))
            self._refresh()
        try:
            (dev.Connect if on else dev.Disconnect)(reply_handler=ok,error_handler=err,timeout=30)
        except Exception as e: err(e)
        return False
    def _set_trusted(self,mac,on):
        path=self._device_path(mac)
        if not path: return False
        try:
            import dbus
            props=dbus.Interface(self.bus.get_object("org.bluez",path),
                                 "org.freedesktop.DBus.Properties")
            props.Set("org.bluez.Device1","Trusted",dbus.Boolean(on))
        except Exception as e:
            self.status.emit(T(f"Dôvera sa nenastavila: {e}",f"Trust failed: {e}"))
        self._refresh(); return False
    def _forget(self,mac):
        path=self._device_path(mac)
        if not path or not self.adapter: return False
        def ok():
            self.status.emit(T("Zariadenie zabudnuté.","Device forgotten.")); self._refresh()
        def err(e):
            self.status.emit(T(f"Zabudnutie zlyhalo: {e}",f"Forget failed: {e}")); self._refresh()
        try: self.adapter.RemoveDevice(path,reply_handler=ok,error_handler=err,timeout=30)
        except Exception as e: err(e)
        return False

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
        self.bt_worker=None; self.bt_list=None; self.bt_status=None
        self.bt_passkey=None; self.bt_scan_btn=None; self.bt_power_btn=None
        self.list.setCurrentRow(idx)

    def closeEvent(self,event):
        if self.bt_worker:
            self.bt_worker.stop(); self.bt_worker.wait(3000)
        super().closeEvent(event)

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
    def _bt_ensure(self):
        if self.bt_worker is None:
            self.bt_worker=BtWorker()
            self.bt_worker.devices_changed.connect(self._bt_devices)
            self.bt_worker.adapter_changed.connect(self._bt_adapter)
            self.bt_worker.passkey.connect(self._bt_passkey)
            self.bt_worker.status.connect(self._bt_status)
            self.bt_worker.confirm.connect(self._bt_confirm)
            self.bt_worker.start()
        return self.bt_worker
    def _bt_status(self,text):
        if self.bt_status is not None:
            try: self.bt_status.setText(text)
            except RuntimeError: pass
    def _bt_adapter(self,adapter):
        if self.bt_scan_btn is not None:
            try:
                self.bt_scan_btn.setText(T("Zastaviť","Stop scan") if adapter.get("scanning")
                                         else T("Hľadať","Scan"))
                self.bt_scan_btn.setProperty("scanning",bool(adapter.get("scanning")))
            except RuntimeError: pass
        if self.bt_power_btn is not None:
            try:
                self.bt_power_btn.setText(T("Vypnúť","Turn off")
                    if adapter.get("powered") else T("Zapnúť","Turn on"))
                self.bt_power_btn.setProperty("powered",bool(adapter.get("powered")))
            except RuntimeError: pass
    def _bt_passkey(self,mac,code,entered):
        if self.bt_passkey is None: return
        try:
            dots="●"*entered+"○"*max(0,len(code)-entered)
            self.bt_passkey.setText(
                T(f"Kód na zadanie na zariadení {mac}:\n{code}\n{dots}\n"
                  "Napíš kód na klávesnici a stlač Enter.",
                  f"Code to type on device {mac}:\n{code}\n{dots}\n"
                  "Type the code on the keyboard and press Enter."))
            self.bt_passkey.show()
        except RuntimeError: pass
    def _bt_confirm(self,mac,code):
        text=(T(f"Zariadenie {mac} žiada potvrdenie kódu {code}. Súhlasí?",
                f"Device {mac} asks to confirm code {code}. Does it match?")
              if code else T(f"Zariadenie {mac} sa chce pripojiť. Povoliť?",
                             f"Device {mac} wants to connect. Allow?"))
        ok=QMessageBox.question(self,"Bluetooth",text)==QMessageBox.Yes
        if self.bt_worker: self.bt_worker.answer_confirm(ok)
    def _bt_devices(self,devices):
        self._bt_status(T(f"Zariadení: {len(devices)}",f"Devices: {len(devices)}"))
        if self.bt_list is None: return
        try:
            def clear(layout):
                while layout.count():
                    item=layout.takeAt(0)
                    if item.widget(): item.widget().deleteLater()
                    elif item.layout(): clear(item.layout())
            clear(self.bt_list)
            if not devices:
                self.bt_list.addWidget(QLabel(T(
                    "Žiadne zariadenia. Klikni na Hľadať zariadenia a daj zariadenie do párovacieho režimu.",
                    "No devices. Click Scan and put the device in pairing mode.")))
                return
            worker=self.bt_worker
            for d in devices:
                mac=d["mac"]; name=d["name"] or mac
                state=[]
                if d["bonded"]: state.append(T("spárované","paired"))
                if d["connected"]: state.append(T("pripojené","connected"))
                if d["trusted"]: state.append(T("dôveryhodné","trusted"))
                if d["rssi"] is not None: state.append(f"{d['rssi']} dBm")
                h=QVBoxLayout()
                label=QLabel(f"{name}\n{mac}"+(f"  ·  {', '.join(state)}" if state else ""))
                label.setWordWrap(True); h.addWidget(label)
                brow=QHBoxLayout(); h.addLayout(brow)
                def btn(text,fn):
                    b=QPushButton(text); b.clicked.connect(fn); brow.addWidget(b); return b
                if not d["bonded"]:
                    btn(T("Spárovať","Pair"),lambda _,m=mac:worker.pair(m))
                if d["connected"]:
                    btn(T("Odpojiť","Disconnect"),lambda _,m=mac:worker.bt_disconnect(m))
                elif d["bonded"]:
                    btn(T("Pripojiť","Connect"),lambda _,m=mac:worker.bt_connect(m))
                btn(T("Bez dôvery","Untrust") if d["trusted"] else T("Dôverovať","Trust"),
                    lambda _,m=mac,t=d["trusted"]:worker.set_trusted(m,not t))
                btn(T("Zabudnúť","Forget"),lambda _,m=mac,n=name:self._bt_forget(m,n))
                self.bt_list.addLayout(h)
        except RuntimeError:
            pass
    def _bt_forget(self,mac,name):
        if QMessageBox.question(self,"Bluetooth",
                T(f"Zabudnúť zariadenie {name} ({mac})?",
                  f"Forget device {name} ({mac})?"))==QMessageBox.Yes:
            self.bt_worker.forget(mac)
    def sec_bluetooth(self):
        w,v=self.page("Bluetooth")
        st=run(["systemctl","is-active","bluetooth"])
        self.card(v,T(f"Služba Bluetooth: {st or 'neznáma'}",f"Bluetooth service: {st or 'unknown'}"))
        worker=self._bt_ensure()
        self.bt_status=self.card(v,T("Načítavam zariadenia...","Loading devices..."))
        self.bt_passkey=QLabel(""); self.bt_passkey.setWordWrap(True)
        self.bt_passkey.setStyleSheet(
            f"background:{NAVY2};border:2px solid {MINT};border-radius:10px;"
            f"padding:16px;color:{MINT};font-size:28px;font-weight:bold")
        self.bt_passkey.hide(); v.addWidget(self.bt_passkey)
        h=QHBoxLayout()
        self.bt_scan_btn=QPushButton(T("Hľadať","Scan"))
        self.bt_scan_btn.clicked.connect(
            lambda:worker.scan(not self.bt_scan_btn.property("scanning")))
        h.addWidget(self.bt_scan_btn)
        refresh=QPushButton(T("Obnoviť","Refresh"))
        refresh.clicked.connect(worker.refresh); h.addWidget(refresh)
        self.bt_power_btn=QPushButton(T("Vypnúť","Turn off"))
        self.bt_power_btn.clicked.connect(
            lambda:worker.power(not self.bt_power_btn.property("powered")))
        h.addWidget(self.bt_power_btn); v.addLayout(h)
        self.card(v,T("Párovanie: daj zariadenie do párovacieho režimu, klikni na "
                      "Hľadať, potom pri zariadení na Spárovať. "
                      "Kód sa zobrazí veľkým písmom v tomto okne, napíš ho na "
                      "klávesnici a stlač Enter.",
                      "Pairing: put the device in pairing mode, click Scan, "
                      "then Pair next to the device. The code appears in large "
                      "type in this window, type it on the keyboard and press Enter."))
        self.bt_list=QVBoxLayout(); v.addLayout(self.bt_list)
        worker.refresh()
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
    os.environ.setdefault("QT_NO_GLIB","1")
    app=QApplication(sys.argv)
    app.setApplicationName("tucniak-nastavenia")
    win=Win(section); win.show()
    return app.exec()
if __name__=="__main__":
    sys.exit(main())
