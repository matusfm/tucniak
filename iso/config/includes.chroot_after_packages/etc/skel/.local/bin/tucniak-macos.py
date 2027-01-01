#!/usr/bin/env python3
# SPDX-License-Identifier: MIT
# Copyright (c) 2026-2027 Matúš Kačmár
# macOS-inspired helpers for tucniaK.: Quick Look, hot corners,
# Mission Control overview and the screenshot corner preview.
# One small GTK program, no extra tools: images, PDF first page and
# text are previewed with what the system already ships.
import gi, json, mimetypes, os, subprocess, sys, tempfile, time
gi.require_version("Gtk", "3.0")
gi.require_version("Gdk", "3.0")
gi.require_version("GtkLayerShell", "0.1")
from gi.repository import Gtk, Gdk, GdkPixbuf, GLib, GtkLayerShell

NAVY = "#071A2B"; MINT = "#7FE0B0"; PINK = "#FF7BAC"; WHITE = "#EEF5F7"
CSS = f"""
window {{ background-color: {NAVY}; color: {WHITE}; }}
label {{ color: {WHITE}; }}
.title {{ font-size: 16px; font-weight: bold; color: {MINT}; }}
.sub {{ color: #b9cdd6; font-size: 12px; }}
button {{ background-color: #12314a; color: {WHITE}; border: 1px solid {MINT};
          border-radius: 8px; padding: 6px 14px; }}
button:hover {{ background-color: #1a425f; }}
.card {{ background-color: #0d2739; border: 1px solid #1f4a63;
         border-radius: 12px; padding: 14px; }}
.card:hover {{ border-color: {MINT}; }}
.ws {{ font-size: 20px; font-weight: bold; color: {PINK}; }}
textview, textview text {{ background-color: #0d2739; color: {WHITE}; }}
.corner {{ background-color: transparent; }}
"""

def style():
    p = Gtk.CssProvider(); p.load_from_data(CSS.encode())
    Gtk.StyleContext.add_provider_for_screen(
        Gdk.Screen.get_default(), p, Gtk.STYLE_PROVIDER_PRIORITY_APPLICATION)

def lang():
    try:
        return open(os.path.expanduser("~/.config/tucniak/lang")).read().strip()
    except Exception:
        return "sk"

def tr(sk, en):
    return en if lang() == "en" else sk

def hypr(*args):
    env = dict(os.environ)
    try:
        sig = os.listdir(os.path.join(env.get("XDG_RUNTIME_DIR", ""), "hypr"))[0]
        env["HYPRLAND_INSTANCE_SIGNATURE"] = sig
    except Exception:
        pass
    return subprocess.run(["hyprctl", *args], capture_output=True, text=True, env=env)

# ---------------------------------------------------------------- Quick Look
def quicklook(path):
    style()
    win = Gtk.Window(title="Quick Look")
    win.set_default_size(760, 560)
    win.set_position(Gtk.WindowPosition.CENTER)
    box = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=10)
    box.set_margin_top(14); box.set_margin_bottom(14)
    box.set_margin_start(16); box.set_margin_end(16)
    name = Gtk.Label(label=os.path.basename(path), xalign=0)
    name.get_style_context().add_class("title")
    mime = mimetypes.guess_type(path)[0] or ""
    try:
        size = os.path.getsize(path)
        sub = Gtk.Label(label=f"{mime or tr('súbor','file')}  ·  {size/1024:.0f} kB", xalign=0)
    except Exception:
        sub = Gtk.Label(label=mime, xalign=0)
    sub.get_style_context().add_class("sub")
    box.pack_start(name, False, False, 0)
    box.pack_start(sub, False, False, 0)
    scroll = Gtk.ScrolledWindow(); scroll.set_vexpand(True)
    content = None
    tmp = None
    try:
        if mime.startswith("image/"):
            pb = GdkPixbuf.Pixbuf.new_from_file_at_scale(path, 720, 420, True)
            content = Gtk.Image.new_from_pixbuf(pb)
        elif mime == "application/pdf":
            tmp = tempfile.mkdtemp()
            subprocess.run(["pdftoppm", "-png", "-f", "1", "-l", "1", "-r", "110",
                            path, os.path.join(tmp, "page")],
                           capture_output=True, timeout=20)
            pages = sorted(os.listdir(tmp))
            if pages:
                pb = GdkPixbuf.Pixbuf.new_from_file_at_scale(
                    os.path.join(tmp, pages[0]), 720, 420, True)
                content = Gtk.Image.new_from_pixbuf(pb)
        if content is None:
            if os.path.isdir(path):
                text = "\n".join(sorted(os.listdir(path))[:200])
            else:
                with open(path, "rb") as f:
                    text = f.read(20000).decode("utf-8", "replace")
            tv = Gtk.TextView(); tv.set_editable(False); tv.set_monospace(True)
            tv.set_wrap_mode(Gtk.WrapMode.WORD_CHAR)
            tv.get_buffer().set_text(text)
            content = tv
    except Exception as e:
        content = Gtk.Label(label=str(e))
    scroll.add(content)
    box.pack_start(scroll, True, True, 0)
    row = Gtk.Box(spacing=8)
    openb = Gtk.Button(label=tr("Otvoriť", "Open"))
    openb.connect("clicked", lambda *_: (subprocess.Popen(["xdg-open", path]),
                                          Gtk.main_quit()))
    closeb = Gtk.Button(label=tr("Zavrieť", "Close"))
    closeb.connect("clicked", lambda *_: Gtk.main_quit())
    row.pack_end(closeb, False, False, 0)
    row.pack_end(openb, False, False, 0)
    box.pack_start(row, False, False, 0)
    win.add(box)
    win.connect("destroy", Gtk.main_quit)
    def keys(_w, ev):
        if ev.keyval in (Gdk.KEY_Escape, Gdk.KEY_space):
            Gtk.main_quit(); return True
        return False
    win.connect("key-press-event", keys)
    win.show_all()
    Gtk.main()

# ---------------------------------------------------------------- hot corners
def hotcorners():
    style()
    actions = {
        (True, True):  [os.path.expanduser("~/.local/bin/tucniak-menu.sh")],
        (False, True): ["hyprlock"],
        (True, False): ["hyprctl", "dispatch", "workspace", "e-1"],
        (False, False): ["hyprctl", "dispatch", "workspace", "e+1"],
    }
    last = [0.0]
    for (left, top), cmd in actions.items():
        win = Gtk.Window()
        win.get_style_context().add_class("corner")
        GtkLayerShell.init_for_window(win)
        GtkLayerShell.set_layer(win, GtkLayerShell.Layer.OVERLAY)
        GtkLayerShell.set_anchor(win, GtkLayerShell.Edge.LEFT if left
                                 else GtkLayerShell.Edge.RIGHT, True)
        GtkLayerShell.set_anchor(win, GtkLayerShell.Edge.TOP if top
                                 else GtkLayerShell.Edge.BOTTOM, True)
        GtkLayerShell.set_exclusive_zone(win, -1)
        win.set_default_size(4, 4)
        area = Gtk.EventBox(); area.set_size_request(4, 4)
        win.add(area)
        state = {}
        def enter(_w, _e, cmd=cmd, state=state):
            def fire():
                if state.get("in") and time.time() - last[0] > 1.2:
                    last[0] = time.time()
                    if cmd[0] == "hyprctl":
                        hypr(*cmd[1:])
                    else:
                        subprocess.Popen(cmd)
                return False
            state["in"] = True
            GLib.timeout_add(350, fire)
            return False
        def leave(_w, _e, state=state):
            state["in"] = False
            return False
        area.connect("enter-notify-event", enter)
        area.connect("leave-notify-event", leave)
        win.show_all()
    Gtk.main()

# ---------------------------------------------------------------- Mission Control
def mission():
    style()
    clients = []
    try:
        clients = json.loads(hypr("clients", "-j").stdout or "[]")
    except Exception:
        pass
    win = Gtk.Window(title="Mission Control")
    GtkLayerShell.init_for_window(win)
    GtkLayerShell.set_layer(win, GtkLayerShell.Layer.OVERLAY)
    for edge in (GtkLayerShell.Edge.TOP, GtkLayerShell.Edge.BOTTOM,
                 GtkLayerShell.Edge.LEFT, GtkLayerShell.Edge.RIGHT):
        GtkLayerShell.set_anchor(win, edge, True)
    GtkLayerShell.set_keyboard_mode(win, GtkLayerShell.KeyboardMode.EXCLUSIVE)
    box = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=16)
    box.set_margin_top(40); box.set_margin_bottom(40)
    box.set_margin_start(60); box.set_margin_end(60)
    head = Gtk.Label(label=tr("Pracovné plochy a okná", "Workspaces and windows"))
    head.get_style_context().add_class("title")
    box.pack_start(head, False, False, 0)
    by_ws = {}
    for c in clients:
        if c.get("mapped", True):
            by_ws.setdefault(c.get("workspace", {}).get("id", 1), []).append(c)
    for ws in (1, 2, 3):
        row = Gtk.Box(spacing=12)
        btn = Gtk.Button(label=str(ws))
        btn.get_style_context().add_class("ws")
        def go_ws(_b, ws=ws):
            hypr("dispatch", "workspace", str(ws)); Gtk.main_quit()
        btn.connect("clicked", go_ws)
        row.pack_start(btn, False, False, 0)
        wins = by_ws.get(ws, [])
        if not wins:
            row.pack_start(Gtk.Label(label=tr("prázdna plocha", "empty workspace")),
                           False, False, 0)
        for c in wins:
            card = Gtk.Button()
            inner = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=4)
            t = Gtk.Label(label=(c.get("title") or c.get("class") or "")[:48], xalign=0)
            s = Gtk.Label(label=c.get("class", ""), xalign=0)
            s.get_style_context().add_class("sub")
            inner.pack_start(t, False, False, 0)
            inner.pack_start(s, False, False, 0)
            card.add(inner)
            card.get_style_context().add_class("card")
            def go_win(_b, addr=c.get("address")):
                hypr("dispatch", "focuswindow", f"address:{addr}")
                Gtk.main_quit()
            card.connect("clicked", go_win)
            row.pack_start(card, False, False, 0)
        box.pack_start(row, False, False, 0)
    hint = Gtk.Label(label=tr("Klikni na okno alebo plochu, Esc zavrie",
                              "Click a window or workspace, Esc closes"))
    hint.get_style_context().add_class("sub")
    box.pack_end(hint, False, False, 0)
    win.add(box)
    win.connect("key-press-event",
                lambda _w, e: Gtk.main_quit() if e.keyval == Gdk.KEY_Escape else None)
    win.show_all()
    Gtk.main()

# ---------------------------------------------------------------- screenshot preview
def shotpreview(path):
    style()
    win = Gtk.Window(title="tucniaK.")
    GtkLayerShell.init_for_window(win)
    GtkLayerShell.set_layer(win, GtkLayerShell.Layer.OVERLAY)
    GtkLayerShell.set_anchor(win, GtkLayerShell.Edge.RIGHT, True)
    GtkLayerShell.set_anchor(win, GtkLayerShell.Edge.BOTTOM, True)
    GtkLayerShell.set_margin(win, GtkLayerShell.Edge.RIGHT, 18)
    GtkLayerShell.set_margin(win, GtkLayerShell.Edge.BOTTOM, 100)
    GtkLayerShell.set_exclusive_zone(win, -1)
    box = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=8)
    box.set_margin_top(10); box.set_margin_bottom(10)
    box.set_margin_start(10); box.set_margin_end(10)
    try:
        pb = GdkPixbuf.Pixbuf.new_from_file_at_scale(path, 300, 190, True)
        img = Gtk.Image.new_from_pixbuf(pb)
        click = Gtk.EventBox(); click.add(img)
        click.connect("button-press-event",
                      lambda *_: (subprocess.Popen(["xdg-open", path]),
                                  Gtk.main_quit()))
        box.pack_start(click, False, False, 0)
    except Exception:
        pass
    row = Gtk.Box(spacing=8)
    openb = Gtk.Button(label=tr("Otvoriť", "Open"))
    openb.connect("clicked", lambda *_: (subprocess.Popen(["xdg-open", path]),
                                          Gtk.main_quit()))
    editb = Gtk.Button(label=tr("Upraviť", "Edit"))
    def edit(*_):
        subprocess.Popen(["swappy", "-f", path, "-o", path])
        Gtk.main_quit()
    editb.connect("clicked", edit)
    row.pack_start(openb, True, True, 0)
    row.pack_start(editb, True, True, 0)
    box.pack_start(row, False, False, 0)
    win.add(box)
    win.show_all()
    GLib.timeout_add_seconds(6, lambda: (Gtk.main_quit(), False)[1])
    Gtk.main()

if __name__ == "__main__":
    cmd = sys.argv[1] if len(sys.argv) > 1 else ""
    if cmd == "quicklook" and len(sys.argv) > 2:
        quicklook(sys.argv[2])
    elif cmd == "hotcorners":
        hotcorners()
    elif cmd == "mission":
        mission()
    elif cmd == "shotpreview" and len(sys.argv) > 2:
        shotpreview(sys.argv[2])
    else:
        print("usage: tucniak-macos.py quicklook FILE | hotcorners | mission | shotpreview FILE")
        sys.exit(2)
