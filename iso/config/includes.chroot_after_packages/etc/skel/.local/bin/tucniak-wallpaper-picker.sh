#!/usr/bin/env python3
# SPDX-License-Identifier: MIT
# Copyright (c) 2026-2027 Matúš Kačmár
# tucniaK. výber pozadia, otvorí sa dvojklikom
# na prázdnu plochu. Obrázky, nie text: šípky alebo klik posúvajú carousel,
# pozadie sa hneď ukazuje naživo, Enter alebo klik na stred voľbu uloží,
# Esc vráti pôvodné pozadie. 23 tapiet témy tucniaK. a po jednom
# predvolenom pozadí ostatných farebných tém.
import math
import os
import subprocess
import sys

import gi

gi.require_version("Gtk", "3.0")
gi.require_version("Gdk", "3.0")
gi.require_version("GtkLayerShell", "0.1")
from gi.repository import Gdk, GdkPixbuf, GLib, Gtk, GtkLayerShell  # noqa: E402

HOME = os.path.expanduser("~")
WALLDIR = os.path.join(HOME, "Pictures", "wallpapers")
if not os.path.isfile(os.path.join(WALLDIR, "wallpaper-2-bodky.png")):
    WALLDIR = "/usr/share/backgrounds/tucniak"
CURRENT_FILE = os.path.join(HOME, ".config", "tucniak", "current-wallpaper")

# slovenský názov a súbor, presne ako v menu Vzhľad
ENTRIES = [
    ("Mätové bodky", "wallpaper-2-bodky.png"),
    ("Vlny", "wallpaper-5-vlny.png"),
    ("Horizont", "wallpaper-7-horizont.png"),
    ("Kruhy", "wallpaper-8-kruhy.png"),
    ("Šachovnica", "wallpaper-15-sachovnica.png"),
    ("Hory", "wallpaper-11-hory.png"),
    ("Konfety", "wallpaper-14-konfety.png"),
    ("Dážď", "wallpaper-18-dazd.png"),
    ("Nápis", "wallpaper-19-napis.png"),
    ("Schody", "wallpaper-22-schody.png"),
    ("Mätové vlny", "wallpaper-23-matove-vlny.jpg"),
    ("Tučniak na ľade", "wallpaper-24-tucniak-na-lade.jpg"),
    ("Polárna žiara", "wallpaper-25-polarna-ziara.jpg"),
    ("Hory a slnko", "wallpaper-26-hory-a-slnko.jpg"),
    ("Stopy v snehu", "wallpaper-27-stopy-v-snehu.jpg"),
    ("Signál", "wallpaper-28-signal.jpg"),
    ("Maják", "wallpaper-29-majak.jpg"),
    ("Les v hmle", "wallpaper-30-les-v-hmle.jpg"),
    ("Ľadovec a mesiac", "wallpaper-31-ladovec-a-mesiac.jpg"),
    ("Oblúky", "wallpaper-32-obluky.jpg"),
    ("Lomy", "wallpaper-33-lomy.jpg"),
    ("Jazero", "wallpaper-34-jazero.jpg"),
    ("Cesta", "wallpaper-35-cesta.jpg"),
    ("Tokyo Night", "theme-tokyo-night.jpg"),
    ("Catppuccin", "theme-catppuccin.jpg"),
    ("Gruvbox", "theme-gruvbox.jpg"),
    ("Nord", "theme-nord.jpg"),
    ("Everforest", "theme-everforest.jpg"),
    ("Rosé Pine", "theme-rose-pine.jpg"),
    ("Matte Black", "theme-matte-black.jpg"),
    ("Hackerman", "theme-hackerman.jpg"),
    ("Flexoki Light", "theme-flexoki-light.jpg"),
]

NAVY = (7 / 255, 26 / 255, 43 / 255)
MINT = (127 / 255, 224 / 255, 176 / 255)
WHITE = (238 / 255, 245 / 255, 247 / 255)


def translated_names():
    """Názvy v zvolenom jazyku zo slovníka menu, ako v tucniak-menu.sh."""
    try:
        with open(os.path.join(HOME, ".config", "tucniak", "lang")) as handle:
            lang = handle.read().strip() or "sk"
    except OSError:
        lang = "sk"
    if lang == "sk":
        return [name for name, _ in ENTRIES]
    dictionary = {}
    for path in (
        os.path.join(HOME, ".local", "share", "tucniak", f"menu-{lang}.tsv"),
        f"/usr/share/tucniak/menu-{lang}.tsv",
    ):
        try:
            with open(path, encoding="utf-8") as handle:
                for line in handle:
                    parts = line.rstrip("\n").split("\t")
                    if len(parts) == 2 and not parts[0].startswith("#"):
                        dictionary[parts[0]] = parts[1]
            break
        except OSError:
            continue
    names = []
    for name, _ in ENTRIES:
        label = dictionary.get(f"Vzhľad: pozadie {name}", name)
        # "Style: wallpaper Waves" -> "Waves", ako v starom pickeri
        if ": " in label:
            label = label.split(": ", 1)[1]
            label = label.split(" ", 1)[1] if " " in label else label
        names.append(label)
    return names


def awww(path):
    result = subprocess.run(
        ["awww", "img", path, "--transition-type", "fade",
         "--transition-duration", "0.6"],
        stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL,
    )
    if result.returncode != 0:
        subprocess.Popen(
            ["awww-daemon"], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL
        )
        GLib.timeout_add(
            700,
            lambda: subprocess.run(
                ["awww", "img", path],
                stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL,
            ) and False,
        )


class Carousel(Gtk.Window):
    def __init__(self):
        super().__init__()
        self.names = translated_names()
        self.paths = [os.path.join(WALLDIR, f) for _, f in ENTRIES]
        self.original = self._original_path()
        base = os.path.basename(self.original)
        self.index = next(
            (i for i, (_, f) in enumerate(ENTRIES) if f == base), 0
        )
        self.position = float(self.index)  # animovaná poloha carouselu
        self.target = float(self.index)
        self.rects = []  # (x, y, w, h, index) nakreslených obrázkov
        self.confirmed = False
        self.pixbufs = {}
        self._load_pixbufs()

        GtkLayerShell.init_for_window(self)
        GtkLayerShell.set_layer(self, GtkLayerShell.Layer.OVERLAY)
        GtkLayerShell.set_namespace(self, "tucniak-wallpaper-picker")
        for edge in (
            GtkLayerShell.Edge.TOP, GtkLayerShell.Edge.BOTTOM,
            GtkLayerShell.Edge.LEFT, GtkLayerShell.Edge.RIGHT,
        ):
            GtkLayerShell.set_anchor(self, edge, True)
        GtkLayerShell.set_keyboard_mode(
            self, GtkLayerShell.KeyboardMode.EXCLUSIVE
        )

        screen = self.get_screen()
        visual = screen.get_rgba_visual()
        if visual is not None:
            self.set_visual(visual)
        self.set_app_paintable(True)

        self.area = Gtk.DrawingArea()
        self.area.add_events(
            Gdk.EventMask.BUTTON_PRESS_MASK
            | Gdk.EventMask.SCROLL_MASK
            | Gdk.EventMask.KEY_PRESS_MASK
        )
        self.area.set_can_focus(True)
        self.area.connect("draw", self.on_draw)
        self.area.connect("button-press-event", self.on_click)
        self.area.connect("scroll-event", self.on_scroll)
        self.add(self.area)
        self.connect("key-press-event", self.on_key)
        self.connect("destroy", Gtk.main_quit)
        GLib.timeout_add(16, self.on_tick)

    def _original_path(self):
        try:
            with open(CURRENT_FILE) as handle:
                path = handle.read().strip()
            if os.path.isfile(path):
                return path
        except OSError:
            pass
        return os.path.join(WALLDIR, "wallpaper-25-polarna-ziara.jpg")

    def _load_pixbufs(self):
        # náhľady vopred, orezané na 16:9, nech carousel neposkakuje
        for path in self.paths:
            try:
                pix = GdkPixbuf.Pixbuf.new_from_file_at_scale(path, 960, 960, True)
                width, height = pix.get_width(), pix.get_height()
                crop_h = int(width * 9 / 16)
                if crop_h <= height:
                    pix = pix.new_subpixbuf(0, (height - crop_h) // 2, width, crop_h)
                self.pixbufs[path] = pix
            except Exception:
                self.pixbufs[path] = None

    # --- ovládanie -----------------------------------------------------
    def move(self, step):
        self.index = (self.index + step) % len(ENTRIES)
        # cieľ posúvame bez skoku cez koniec, carousel sa točí dokola
        self.target += step
        awww(self.paths[self.index])  # živý náhľad na ploche
        self.area.queue_draw()

    def confirm(self):
        path = self.paths[self.index]
        os.makedirs(os.path.dirname(CURRENT_FILE), exist_ok=True)
        with open(CURRENT_FILE, "w") as handle:
            handle.write(path + "\n")
        awww(path)
        self.confirmed = True
        self.destroy()

    def cancel(self):
        if not self.confirmed:
            awww(self.original)
        self.destroy()

    def on_key(self, _widget, event):
        key = Gdk.keyval_name(event.keyval)
        if key in ("Right", "l", "Tab"):
            self.move(1)
        elif key in ("Left", "h", "ISO_Left_Tab"):
            self.move(-1)
        elif key in ("Return", "KP_Enter", "space"):
            self.confirm()
        elif key in ("Escape", "q"):
            self.cancel()
        return True

    def on_click(self, _widget, event):
        for x, y, w, h, index in reversed(self.rects):
            if x <= event.x < x + w and y <= event.y < y + h:
                if index == self.index:
                    self.confirm()
                else:
                    # klik na suseda posunie carousel k nemu
                    step = (index - self.index) % len(ENTRIES)
                    if step > len(ENTRIES) // 2:
                        step -= len(ENTRIES)
                    self.move(step)
                return True
        # klik mimo carouselu výber zruší a vráti pôvodné pozadie,
        # nech vrstva nikdy nezostane visieť nad plochou
        self.cancel()
        return True

    def on_scroll(self, _widget, event):
        if event.direction == Gdk.ScrollDirection.DOWN:
            self.move(1)
        elif event.direction == Gdk.ScrollDirection.UP:
            self.move(-1)
        return True

    def on_tick(self):
        if abs(self.target - self.position) > 0.001:
            self.position += (self.target - self.position) * 0.22
            if abs(self.target - self.position) <= 0.001:
                self.position = self.target
            self.area.queue_draw()
        return True

    # --- kreslenie -----------------------------------------------------
    def on_draw(self, widget, cr):
        width = widget.get_allocated_width()
        height = widget.get_allocated_height()
        # stmavenie, živý náhľad pozadia presvitá okolo carouselu
        cr.set_source_rgba(*NAVY, 0.72)
        cr.paint()

        center_x, center_y = width / 2, height / 2
        base_w = min(width * 0.42, 720)
        spacing = base_w * 0.72
        self.rects = []

        # najvzdialenejšie obrázky prvé, stredný navrchu
        order = sorted(range(-3, 4), key=lambda d: -abs(d - (self.position - round(self.position))))
        for offset in order:
            virtual = round(self.position) + offset
            delta = virtual - self.position
            if abs(delta) > 3.2:
                continue
            index = virtual % len(ENTRIES)
            scale = 1.0 / (1.0 + abs(delta) * 0.42)
            w = base_w * scale
            h = w * 9 / 16
            x = center_x + delta * spacing - w / 2
            y = center_y - h / 2
            alpha = max(0.25, 1.0 - abs(delta) * 0.28)
            self._draw_image(cr, self.paths[index], x, y, w, h, alpha,
                             selected=abs(delta) < 0.5)
            self.rects.append((x, y, w, h, index))

        # názov zvoleného pozadia pod carouselom
        self._text(cr, self.names[self.index], center_x,
                   center_y + base_w * 9 / 32 + 64, 30, WHITE, bold=True)
        self._text(cr, "<  >        Enter        Esc", center_x,
                   height - 56, 20, MINT)
        # bodky, kde v carouseli sme
        dots_y = center_y + base_w * 9 / 32 + 104
        start_x = center_x - (len(ENTRIES) - 1) * 13
        for i in range(len(ENTRIES)):
            cr.set_source_rgba(*(MINT if i == self.index else WHITE),
                               1.0 if i == self.index else 0.35)
            cr.arc(start_x + i * 26, dots_y, 5 if i == self.index else 3.5,
                   0, 2 * math.pi)
            cr.fill()
        return False

    def _draw_image(self, cr, path, x, y, w, h, alpha, selected):
        radius = 18
        cr.save()
        self._rounded(cr, x, y, w, h, radius)
        cr.clip()
        pix = self.pixbufs.get(path)
        if pix is not None:
            cr.save()
            cr.translate(x, y)
            cr.scale(w / pix.get_width(), h / pix.get_height())
            Gdk.cairo_set_source_pixbuf(cr, pix, 0, 0)
            cr.paint_with_alpha(alpha)
            cr.restore()
        else:
            cr.set_source_rgba(*NAVY, alpha)
            cr.paint()
        cr.restore()
        # rámik, stredný mätový a hrubší
        cr.save()
        self._rounded(cr, x, y, w, h, radius)
        if selected:
            cr.set_source_rgba(*MINT, 1.0)
            cr.set_line_width(4)
        else:
            cr.set_source_rgba(*WHITE, 0.35 * alpha)
            cr.set_line_width(1.5)
        cr.stroke()
        cr.restore()

    @staticmethod
    def _rounded(cr, x, y, w, h, r):
        cr.new_sub_path()
        cr.arc(x + w - r, y + r, r, -math.pi / 2, 0)
        cr.arc(x + w - r, y + h - r, r, 0, math.pi / 2)
        cr.arc(x + r, y + h - r, r, math.pi / 2, math.pi)
        cr.arc(x + r, y + r, r, math.pi, 3 * math.pi / 2)
        cr.close_path()

    @staticmethod
    def _text(cr, text, center_x, y, size, color, bold=False):
        cr.set_source_rgba(*color, 1.0)
        cr.select_font_face(
            "Sans", 0, 1 if bold else 0  # cairo FONT_SLANT_NORMAL, WEIGHT_BOLD
        )
        cr.set_font_size(size)
        extents = cr.text_extents(text)
        cr.move_to(center_x - extents.width / 2, y)
        cr.show_text(text)


def main():
    # ručný test bez klikania: --apply Vlny uloží a nastaví pozadie
    if len(sys.argv) == 3 and sys.argv[1] == "--apply":
        for name, filename in ENTRIES:
            if name == sys.argv[2]:
                path = os.path.join(WALLDIR, filename)
                os.makedirs(os.path.dirname(CURRENT_FILE), exist_ok=True)
                with open(CURRENT_FILE, "w") as handle:
                    handle.write(path + "\n")
                awww(path)
                return 0
        return 1
    window = Carousel()
    window.show_all()
    window.area.grab_focus()
    Gtk.main()
    return 0


if __name__ == "__main__":
    sys.exit(main())
