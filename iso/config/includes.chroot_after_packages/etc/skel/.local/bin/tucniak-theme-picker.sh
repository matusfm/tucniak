#!/usr/bin/env python3
# SPDX-License-Identifier: MIT
# Copyright (c) 2026-2027 Matúš Kačmár
# tucniaK. výber témy, otvorí sa pravým dvojklikom na prázdnu plochu.
# Farebné témy namiesto dark a light, zoznam dáva tucniak-theme.sh.
# Carousel ako pri pozadiach:
# šípky alebo klik prepínajú a téma sa hneď ukazuje naživo na lište,
# docku, menu aj termináli, Enter alebo klik na stred voľbu uloží,
# Esc vráti pôvodnú tému.
import math
import os
import subprocess
import sys

import gi

gi.require_version("Gtk", "3.0")
gi.require_version("Gdk", "3.0")
gi.require_version("GtkLayerShell", "0.1")
from gi.repository import Gdk, GLib, Gtk, GtkLayerShell  # noqa: E402

HOME = os.path.expanduser("~")
THEME_SCRIPT = os.path.join(HOME, ".local", "bin", "tucniak-theme.sh")
def load_entries():
    entries = []
    try:
        out = subprocess.run([THEME_SCRIPT, "--list"], capture_output=True,
                             text=True, timeout=5)
        for line in out.stdout.splitlines():
            parts = line.split("\t")
            if len(parts) == 5:
                entries.append(tuple(parts))
    except Exception:
        pass
    return entries or [("tucniak", "tucniaK.", "071A2B", "EEF5F7", "7FE0B0")]


ENTRIES = load_entries()

def hexrgb(value):
    return tuple(int(value[i:i + 2], 16) / 255 for i in (0, 2, 4))


def current_theme():
    try:
        out = subprocess.run([THEME_SCRIPT], capture_output=True,
                             text=True, timeout=5)
        value = out.stdout.strip()
        return value if value in [e[0] for e in ENTRIES] else ENTRIES[0][0]
    except Exception:
        return ENTRIES[0][0]


def apply_theme(theme):
    subprocess.run([THEME_SCRIPT, theme],
                   stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)


class Carousel(Gtk.Window):
    def __init__(self):
        super().__init__()
        self.original = current_theme()
        self.index = [e[0] for e in ENTRIES].index(self.original)
        self.position = float(self.index)
        self.target = float(self.index)
        self.rects = []
        self.confirmed = False

        GtkLayerShell.init_for_window(self)
        GtkLayerShell.set_layer(self, GtkLayerShell.Layer.OVERLAY)
        GtkLayerShell.set_namespace(self, "tucniak-theme-picker")
        for edge in (GtkLayerShell.Edge.TOP, GtkLayerShell.Edge.BOTTOM,
                     GtkLayerShell.Edge.LEFT, GtkLayerShell.Edge.RIGHT):
            GtkLayerShell.set_anchor(self, edge, True)
        GtkLayerShell.set_keyboard_mode(
            self, GtkLayerShell.KeyboardMode.EXCLUSIVE)
        visual = self.get_screen().get_rgba_visual()
        if visual is not None:
            self.set_visual(visual)
        self.set_app_paintable(True)
        self.area = Gtk.DrawingArea()
        self.area.add_events(Gdk.EventMask.BUTTON_PRESS_MASK
                             | Gdk.EventMask.SCROLL_MASK
                             | Gdk.EventMask.KEY_PRESS_MASK)
        self.area.set_can_focus(True)
        self.area.connect("draw", self.on_draw)
        self.area.connect("button-press-event", self.on_click)
        self.area.connect("scroll-event", self.on_scroll)
        self.add(self.area)
        self.connect("key-press-event", self.on_key)
        self.connect("destroy", Gtk.main_quit)
        GLib.timeout_add(16, self.on_tick)

    def move(self, step):
        new = (self.index + step) % len(ENTRIES)
        if new == self.index:
            return
        self.index = new
        if abs(new - self.position) > 1.5:
            self.position = float(new)
        self.target = float(new)
        apply_theme(ENTRIES[self.index][0])  # živý náhľad
        self.area.queue_draw()

    def confirm(self):
        apply_theme(ENTRIES[self.index][0])
        self.confirmed = True
        self.destroy()

    def cancel(self):
        if not self.confirmed:
            apply_theme(self.original)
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
                    self.move(1 if index > self.index else -1)
                return True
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

    def on_draw(self, widget, cr):
        width = widget.get_allocated_width()
        height = widget.get_allocated_height()
        # stmavenie podľa aktuálnej témy, plocha presvitá okolo
        backdrop = hexrgb(ENTRIES[self.index][2])
        cr.set_source_rgba(*backdrop, 0.72)
        cr.paint()
        center_x, center_y = width / 2, height / 2
        base_w = min(width * 0.42, 720)
        spacing = base_w * 0.72
        self.rects = []
        order = sorted(range(len(ENTRIES)), key=lambda i: -abs(i - self.position))
        for index in order:
            delta = index - self.position
            if abs(delta) > 2.2:
                continue
            scale = 1.0 / (1.0 + abs(delta) * 0.42)
            w = base_w * scale
            h = w * 9 / 16
            x = center_x + delta * spacing - w / 2
            y = center_y - h / 2
            alpha = max(0.35, 1.0 - abs(delta) * 0.35)
            self._draw_card(cr, ENTRIES[index][0], x, y, w, h, alpha,
                            selected=abs(delta) < 0.5)
            self.rects.append((x, y, w, h, index))
        label_color = hexrgb(ENTRIES[self.index][3])
        hint_color = hexrgb(ENTRIES[self.index][4])
        self._text(cr, ENTRIES[self.index][1], center_x,
                   center_y + base_w * 9 / 32 + 64, 30, label_color, bold=True)
        self._text(cr, "<  >        Enter        Esc", center_x,
                   height - 56, 20, hint_color)
        dots_y = center_y + base_w * 9 / 32 + 104
        for i in range(len(ENTRIES)):
            cr.set_source_rgba(*(hint_color if i == self.index else label_color),
                               1.0 if i == self.index else 0.35)
            cr.arc(center_x + (i - (len(ENTRIES) - 1) / 2) * 26, dots_y,
                   5 if i == self.index else 3.5, 0, 2 * math.pi)
            cr.fill()
        return False

    def _draw_card(self, cr, theme, x, y, w, h, alpha, selected):
        entry = next(e for e in ENTRIES if e[0] == theme)
        bg = hexrgb(entry[2])
        fg = hexrgb(entry[3])
        accent = hexrgb(entry[4])
        cr.save()
        self._rounded(cr, x, y, w, h, 18)
        cr.clip()
        cr.set_source_rgba(*bg, alpha)
        cr.paint()
        # maketa lišty hore, terminálu v strede a docku dole
        cr.set_source_rgba(*accent, alpha)
        cr.rectangle(x, y, w, h * 0.09)
        cr.fill()
        cr.set_source_rgba(*fg, alpha)
        cr.rectangle(x + w * 0.08, y + h * 0.22, w * 0.55, h * 0.045)
        cr.rectangle(x + w * 0.08, y + h * 0.33, w * 0.38, h * 0.045)
        cr.fill()
        cr.set_source_rgba(*accent, alpha)
        cr.rectangle(x + w * 0.08, y + h * 0.44, w * 0.24, h * 0.045)
        cr.fill()
        dock_w, dock_h = w * 0.52, h * 0.13
        dock_x, dock_y = x + (w - dock_w) / 2, y + h - dock_h - h * 0.06
        self._rounded(cr, dock_x, dock_y, dock_w, dock_h, dock_h / 3)
        cr.set_source_rgba(*fg, 0.16 * alpha)
        cr.fill_preserve()
        cr.set_source_rgba(*accent, alpha)
        cr.set_line_width(2)
        cr.stroke()
        for i in range(5):
            cx = dock_x + dock_w * (0.14 + i * 0.18)
            cr.set_source_rgba(*(accent if i == 0 else fg), alpha)
            cr.arc(cx, dock_y + dock_h / 2, dock_h * 0.24, 0, 2 * math.pi)
            cr.fill()
        cr.restore()
        cr.save()
        self._rounded(cr, x, y, w, h, 18)
        if selected:
            cr.set_source_rgba(*accent, 1.0)
            cr.set_line_width(4)
        else:
            cr.set_source_rgba(*fg, 0.35 * alpha)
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
        cr.select_font_face("Sans", 0, 1 if bold else 0)
        cr.set_font_size(size)
        extents = cr.text_extents(text)
        cr.move_to(center_x - extents.width / 2, y)
        cr.show_text(text)


def main():
    # ručný test bez klikania: --apply <téma>
    if len(sys.argv) == 3 and sys.argv[1] == "--apply":
        if sys.argv[2] in [e[0] for e in ENTRIES]:
            apply_theme(sys.argv[2])
            return 0
        return 1
    window = Carousel()
    window.show_all()
    window.area.grab_focus()
    Gtk.main()
    return 0


if __name__ == "__main__":
    sys.exit(main())
