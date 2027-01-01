#!/usr/bin/env python3
# SPDX-License-Identifier: MIT
# Copyright (c) 2026-2027 Matúš Kačmár
"""Systemove nastroje tucniaK. 1.5.3 pre apK.y prototyp.

Detekcia je len na citanie: nic sa neinstaluje, nemaze ani nemeni,
kym pouzivatel v apK.y nepotvrdi akciu. Texty su zatial slovensky,
ako popisy katalogu. Bez em dash, farby riesi apky.py.
"""
import glob, json, os, shutil, subprocess

HOME = os.path.expanduser("~")
BACKUP_CONF = os.path.join(HOME, ".config", "tucniak", "backup.json")
BACKUP_PW = os.path.join(HOME, ".config", "tucniak", "backup-password")
BACKUP_SCRIPT = os.path.join(HOME, ".local", "bin", "tucniak-backup.sh")
SYSTEMD_USER = os.path.join(HOME, ".config", "systemd", "user")


def run(cmd, timeout=10, env=None):
    try:
        r = subprocess.run(cmd, capture_output=True, text=True,
                           timeout=timeout, env=env)
        return (r.stdout or "") + (r.stderr or "")
    except Exception as e:
        return f"({e})"


def pkg_installed(name):
    out = run(["dpkg-query", "-W", "-f=${Status}", name], timeout=5)
    return "install ok installed" in out


def pkgs_state(names):
    return {n: pkg_installed(n) for n in names}


def missing(state):
    return [n for n, ok in state.items() if not ok]


def fmt_pkgs(state):
    return "\n".join(("✓ " if ok else "✗ ") + n for n, ok in state.items())


def install_each(state):
    """Jedno tlacidlo na kazdy chybajuci balik. Nic sa neinstaluje
    hromadne, pouzivatel si vybera jednotlivo, ako v katalogu."""
    return [(f"Nainštalovať: {n}", "install_pkgs", [n])
            for n in missing(state)]


# --- jednotlive kontroly: vracaju (stav, detail, akcie) ---
# akcia = (popis tlacidla, id akcie, data)

def check_printer():
    state = pkgs_state(["cups", "cups-client", "sane-utils", "simple-scan",
                        "system-config-printer"])
    printers = run(["lpstat", "-p", "-d"], timeout=8).strip() \
        if shutil.which("lpstat") else ""
    scanners = run(["scanimage", "-L"], timeout=5).strip() \
        if shutil.which("scanimage") else ""
    if "timed out" in scanners:
        scanners = "kontrola skenera vypršala, skener sa nenašiel"
    cups = run(["systemctl", "is-active", "cups"], timeout=5).strip()
    found_p = any(l.lower().startswith("printer ") for l in printers.splitlines())
    found_s = "device `" in scanners or scanners.lower().startswith("device ")
    status = (f"tlačiarne: {'nájdené' if found_p else 'žiadna'}, "
              f"skener: {'nájdený' if found_s else 'žiadny'}, CUPS: {cups or 'neznáme'}")
    detail = (f"Tlačiarne (lpstat):\n{printers or 'žiadna tlačiareň nie je nastavená'}\n\n"
              f"Skenery (scanimage -L):\n{scanners or 'žiadny skener sa nenašiel'}\n\n"
              f"Služba CUPS: {cups or 'neznáme'}\n\nBalíčky:\n{fmt_pkgs(state)}\n\n"
              "Sprievodca: pripoj tlačiareň cez USB alebo Wi-Fi, potom ju pridaj "
              "v CUPS rozhraní. Väčšina moderných tlačiarní funguje bez ovládača "
              "cez IPP Everywhere. Skener otestuješ v aplikácii Simple Scan.")
    actions = [("Otvoriť CUPS (localhost:631)", "open_url", "http://localhost:631")]
    if shutil.which("system-config-printer"):
        actions.append(("Nastavenie tlačiarní", "run", ["system-config-printer"]))
    if shutil.which("simple-scan"):
        actions.append(("Otvoriť skener", "run", ["simple-scan"]))
    actions += install_each(state)
    return status, detail, actions


def check_fwupd():
    state = pkgs_state(["fwupd"])
    if not shutil.which("fwupdmgr"):
        return ("fwupd nie je nainštalovaný",
                "fwupd aktualizuje firmware cez LVFS, napríklad BIOS, SSD "
                "a dokovacie stanice, bez Windows.\n\nBalíčky:\n" + fmt_pkgs(state),
                [("Nainštalovať fwupd", "install_pkgs", ["fwupd"])])
    ver_lines = run(["fwupdmgr", "--version"], timeout=8).splitlines()
    ver = next((l.split()[-1] for l in ver_lines
                if "org.freedesktop.fwupd" in l), "")
    devices = run(["fwupdmgr", "get-devices"], timeout=15).strip()
    updates = run(["fwupdmgr", "get-updates"], timeout=15).strip()
    has_upd = "new version:" in updates.lower()
    status = f"fwupd {ver}, aktualizácie: {'sú' if has_upd else 'žiadne známe'}"
    detail = (f"Zariadenia:\n{devices[:2500] or 'žiadne podporované zariadenie'}\n\n"
              f"Aktualizácie firmvéru:\n{updates[:1500] or 'žiadne'}\n\n"
              "Poznámka: kontrola používa stiahnuté metadáta LVFS. Pred "
              "aktualizáciou BIOSu pripoj notebook na nabíjačku.")
    actions = [("Obnoviť metadáta LVFS", "terminal", ["fwupdmgr", "refresh", "--force"])]
    if has_upd:
        actions.append(("Aktualizovať firmware", "terminal", ["fwupdmgr", "update"]))
    return status, detail, actions


def backup_repo():
    try:
        return json.load(open(BACKUP_CONF)).get("repo", "")
    except Exception:
        return ""


def backup_schedule():
    """(enabled, next) systemd user timera, len na citanie."""
    if not shutil.which("systemctl"):
        return "", ""
    enabled = run(["systemctl", "--user", "is-enabled",
                   "tucniak-backup.timer"], timeout=5).strip()
    if enabled not in ("enabled", "disabled", "static"):
        enabled = ""
    nxt = ""
    out = run(["systemctl", "--user", "list-timers", "--no-legend",
               "tucniak-backup.timer"], timeout=5).strip()
    if out and "tucniak-backup" in out:
        nxt = out.split("tucniak-backup")[0].strip()[-40:]
    return enabled, nxt


def write_backup_schedule(period):
    """period daily|weekly. Zapise skript a systemd user timer.
    Heslo sa cita zo suboru s pravami 600, nikdy nie z argumentov."""
    os.makedirs(os.path.dirname(BACKUP_SCRIPT), exist_ok=True)
    os.makedirs(SYSTEMD_USER, exist_ok=True)
    with open(BACKUP_SCRIPT, "w") as f:
        f.write("#!/bin/sh\n"
                "# tucniaK. zaloha domovskeho priecinka, generuje apK.y\n"
                "set -eu\n"
                f"REPO=$(python3 -c \"import json;print(json.load(open('{BACKUP_CONF}'))['repo'])\")\n"
                f"export RESTIC_PASSWORD_FILE='{BACKUP_PW}'\n"
                "restic -r \"$REPO\" backup \"$HOME\" "
                "--exclude \"$HOME/.cache\" "
                "--exclude \"$HOME/.local/share/Trash\"\n"
                "restic -r \"$REPO\" forget --keep-daily 7 "
                "--keep-weekly 4 --keep-monthly 6 --prune\n")
    os.chmod(BACKUP_SCRIPT, 0o755)
    cal = "daily" if period == "daily" else "weekly"
    with open(os.path.join(SYSTEMD_USER, "tucniak-backup.service"), "w") as f:
        f.write("[Unit]\nDescription=tucniaK. zaloha domovskeho priecinka\n\n"
                "[Service]\nType=oneshot\n"
                f"ExecStart={BACKUP_SCRIPT}\nNice=10\nIOSchedulingClass=idle\n")
    with open(os.path.join(SYSTEMD_USER, "tucniak-backup.timer"), "w") as f:
        f.write("[Unit]\nDescription=tucniaK. planovana zaloha\n\n"
                f"[Timer]\nOnCalendar={cal}\nPersistent=true\n"
                "RandomizedDelaySec=30min\n\n[Install]\nWantedBy=timers.target\n")
    run(["systemctl", "--user", "daemon-reload"], timeout=10)
    return run(["systemctl", "--user", "enable", "--now",
                "tucniak-backup.timer"], timeout=15)


def remove_backup_schedule():
    out = run(["systemctl", "--user", "disable", "--now",
               "tucniak-backup.timer"], timeout=15)
    for name in ("tucniak-backup.timer", "tucniak-backup.service"):
        try:
            os.remove(os.path.join(SYSTEMD_USER, name))
        except OSError:
            pass
    run(["systemctl", "--user", "daemon-reload"], timeout=10)
    return out


def check_backup():
    state = pkgs_state(["restic"])
    repo = backup_repo()
    repo_ok = bool(repo) and os.path.isdir(os.path.join(repo, "snapshots"))
    sched, nxt = backup_schedule()
    last = ""
    if repo_ok:
        snaps = glob.glob(os.path.join(repo, "snapshots", "*"))
        if snaps:
            import time
            last = time.strftime("%Y-%m-%d %H:%M",
                                 time.localtime(max(os.path.getmtime(s) for s in snaps)))
    if not shutil.which("restic"):
        status = "restic nie je nainštalovaný"
    elif repo_ok:
        status = f"repozitár nastavený, posledná záloha: {last or 'žiadna'}"
    else:
        status = "záloha ešte nie je nastavená"
    detail = (f"Repozitár: {repo or 'nenastavený'}\nPosledná záloha: {last or 'žiadna'}\n"
              f"Plánovanie: {sched or 'vypnuté'}"
              + (f", ďalší beh: {nxt}" if nxt else "") + "\n\n"
              f"Balíčky:\n{fmt_pkgs(state)}\n\n"
              "Zálohuje sa domovský priečinok bez cache a koša, šifrovane "
              "cez restic. Repozitár patrí na externý disk alebo iný počítač, "
              "nie na ten istý disk. Heslo repozitára si zapíš, bez neho sa "
              "záloha nedá obnoviť. Plánovanie beží cez systemd user timer, "
              "heslo sa číta zo súboru s právami 600. Obnova kopíruje do "
              "nového priečinka Obnova-z-zalohy, nič neprepisuje.")
    actions = []
    if missing(state):
        actions.append(("Nainštalovať restic", "install_pkgs", ["restic"]))
    if shutil.which("restic"):
        actions.append(("Nastaviť repozitár...", "restic_init", None))
    if repo_ok and shutil.which("restic"):
        actions.append(("Zálohovať teraz (skúšobný beh)", "restic_dry", repo))
        actions.append(("Zálohovať teraz", "restic_backup", repo))
        actions.append(("Obnoviť zo zálohy...", "restic_restore", repo))
        if sched == "enabled":
            actions.append(("Vypnúť plánovanie", "backup_unschedule", None))
        else:
            actions.append(("Plánovať denne", "backup_schedule", "daily"))
            actions.append(("Plánovať týždenne", "backup_schedule", "weekly"))
    return status, detail, actions


def windows_partitions():
    parts = []
    try:
        data = json.loads(run(["lsblk", "-J", "-o",
                               "NAME,FSTYPE,SIZE,MOUNTPOINT,LABEL"], timeout=8))
    except Exception:
        return parts
    def walk(devs):
        for d in devs or []:
            if (d.get("fstype") or "").lower() in ("ntfs", "ntfs3",
                                                   "bitlocker"):
                parts.append(d)
            walk(d.get("children"))
    walk(data.get("blockdevices"))
    return parts


def windows_users():
    users = []
    roots = ["/media/*/*/Users", "/run/media/*/*/Users", "/mnt/*/Users"]
    for pat in roots:
        for users_dir in glob.glob(pat):
            for name in sorted(os.listdir(users_dir)):
                if name.lower() in ("public", "default", "default user", "all users"):
                    continue
                path = os.path.join(users_dir, name)
                if os.path.isdir(path):
                    folders = [f for f in ("Documents", "Pictures", "Desktop",
                                           "Downloads", "Music", "Videos")
                               if os.path.isdir(os.path.join(path, f))]
                    users.append((path, folders))
    return users


def check_windows():
    parts = windows_partitions()
    users = windows_users()
    status = (f"NTFS oddiely: {len(parts)}, nájdení Windows používatelia: {len(users)}")
    lines = ["Oddiely Windows (NTFS):"]
    if parts:
        for p in parts:
            lines.append(f"  {p.get('name')}  {p.get('size','')}  "
                         f"{p.get('label') or ''}  pripojené: {p.get('mountpoint') or 'nie'}")
    else:
        lines.append("  žiadny NTFS oddiel sa nenašiel")
    lines.append("\nPoužívateľské priečinky:")
    if users:
        for path, folders in users:
            lines.append(f"  {path}: {', '.join(folders) or 'bez známych priečinkov'}")
    else:
        lines.append("  žiadne, oddiel pravdepodobne nie je pripojený")
    lines.append("\nSprievodca: pripoj oddiel Windows tlačidlom nižšie "
                 "len na čítanie, potom import skopíruje Dokumenty, "
                 "Obrázky, Plochu, Stiahnuté, Hudbu a Videá do priečinka "
                 "Import-z-Windows. Nič sa nemaže a Windows zostáva "
                 "nedotknutý. Ak je disk šifrovaný cez BitLocker, treba "
                 "48-miestny obnovovací kľúč, odomyká sa cez cryptsetup "
                 "bitlk a pripája len na čítanie.")
    actions = [("Otvoriť správcu súborov", "run", ["xdg-open", HOME])]
    for p in parts:
        dev = "/dev/" + (p.get("name") or "")
        if (p.get("fstype") or "").lower() == "bitlocker" \
                and not p.get("mountpoint"):
            actions.append((f"Odomknúť BitLocker {dev}...",
                            "bitlocker_unlock", dev))
        elif not p.get("mountpoint"):
            actions.append((f"Pripojiť {dev} len na čítanie",
                            "mount_ntfs", dev))
    if users:
        actions.append(("Importovať súbory z Windows...", "windows_import", users[0][0]))
    return status, "\n".join(lines), actions


CODEC_PKGS = ["ffmpeg", "gstreamer1.0-plugins-good", "gstreamer1.0-plugins-bad",
              "gstreamer1.0-plugins-ugly", "gstreamer1.0-libav",
              "fonts-noto-core", "fonts-liberation", "fonts-dejavu-core"]


def check_codecs():
    state = pkgs_state(CODEC_PKGS)
    fonts = run(["fc-list", ":", "family"], timeout=8)
    families = len({l.strip() for l in fonts.splitlines() if l.strip()}) \
        if fonts and "not found" not in fonts else 0
    miss = missing(state)
    status = f"fontov: {families} rodín, chýbajúce balíčky: {len(miss)}"
    detail = (f"Rodín fontov v systéme: {families}\n\nKodeky a fonty:\n{fmt_pkgs(state)}\n\n"
              "Kontrola pokrýva prehrávanie videa a zvuku cez GStreamer a "
              "ffmpeg a základné fonty vrátane náhrad za Arial a Times. "
              "Fonty Microsoftu (ttf-mscorefonts-installer) sú voliteľné "
              "kvôli licencii, inštalujú sa len na výslovnú žiadosť.")
    actions = install_each(state)
    actions.append(("Pridať fonty Microsoftu (voliteľné)", "install_pkgs",
                    ["ttf-mscorefonts-installer"]))
    return status, detail, actions


def check_fingerprint():
    state = pkgs_state(["fprintd", "libpam-fprintd"])
    user = os.environ.get("USER", "")
    enrolled = run(["fprintd-list", user], timeout=8).strip() \
        if shutil.which("fprintd-list") and user else ""
    usb = [l for l in run(["lsusb"], timeout=5).splitlines()
           if any(k in l.lower() for k in ("fingerprint", "biometric", "validity",
                                           "synaptics", "goodix", "elan"))]
    has = any(k in enrolled.lower() for k in
              ("right-", "left-", "finger:", "- #")) \
        and "no devices" not in enrolled.lower()
    status = (f"čítačka: {'možno nájdená' if usb else 'nenájdená v USB'}, "
              f"odtlačok: {'zapísaný' if has else 'nezapísaný alebo neznámy'}")
    detail = (f"USB zariadenia:\n" + ("\n".join(usb) if usb else "  žiadna známa čítačka")
              + f"\n\nZapísané odtlačky ({user}):\n{enrolled or 'neznáme, fprintd chýba'}"
              + f"\n\nBalíčky:\n{fmt_pkgs(state)}\n\n"
              "Odtlačok slúži na odomknutie a sudo cez PAM. Heslo zostáva "
              "zálohou, po reštarte a po viacerých neúspešných pokusoch ho "
              "systém stále vypýta. Zapnutie PAM je vedomý krok, prototyp "
              "ho sám nerobí.")
    actions = install_each(state)
    if shutil.which("fprintd-enroll"):
        actions.append(("Zapísať odtlačok", "terminal", ["fprintd-enroll"]))
        actions.append(("Otestovať odtlačok", "terminal", ["fprintd-verify"]))
    return status, detail, actions


def check_updates():
    apt = [l for l in run(["apt", "list", "--upgradable"], timeout=20).splitlines()
           if "/" in l]
    fp = []
    if shutil.which("flatpak"):
        fp = [l for l in run(["flatpak", "remote-ls", "--updates"],
                             timeout=20).splitlines() if l.strip()]
    status = f"APT: {len(apt)}, Flatpak: {len(fp)}"
    detail = ("Aktualizácie APT:\n" + ("\n".join(apt) if apt else "  žiadne")
              + "\n\nAktualizácie Flatpak:\n" + ("\n".join(fp) if fp else "  žiadne")
              + "\n\nPred aktualizáciou sa ukáže simulácia a systém si "
                "vypýta heslo. Jadro a ovládače môžu chcieť reštart.")
    actions = []
    if apt or fp:
        actions.append(("Aktualizovať všetko...", "updates_all", (apt, fp)))
    return status, detail, actions


TOOLS = [
    {"id": "updates", "name": "Grafické aktualizácie", "icon": "system-software-update",
     "desc": "Aktualizácie APT a Flatpak na jednom mieste, so simuláciou pred potvrdením.",
     "check": check_updates},
    {"id": "printer", "name": "Tlačiareň a skener", "icon": "printer",
     "desc": "Sprievodca tlačiarňou a skenerom cez CUPS a SANE, IPP Everywhere bez ovládačov.",
     "check": check_printer},
    {"id": "fwupd", "name": "Firmware (fwupd)", "icon": "system-software-install",
     "desc": "Aktualizácie BIOSu a firmvéru cez LVFS, bez Windows.",
     "check": check_fwupd},
    {"id": "backup", "name": "Záloha domovského priečinka", "icon": "drive-harddisk",
     "desc": "Šifrovaná záloha cez restic na externý disk alebo iný počítač.",
     "check": check_backup},
    {"id": "windows", "name": "Prechod z Windows", "icon": "computer",
     "desc": "Import dokumentov a fotiek z oddielu Windows, bez mazania a bez zásahu do Windows.",
     "check": check_windows},
    {"id": "codecs", "name": "Kodeky a fonty", "icon": "multimedia-player",
     "desc": "Kontrola prehrávania videa a zvuku a základných fontov.",
     "check": check_codecs},
    {"id": "fingerprint", "name": "Odtlačok prsta", "icon": "auth-fingerprint",
     "desc": "Zapísanie a test odtlačku cez fprintd, heslo zostáva zálohou.",
     "check": check_fingerprint},
]
