#!/usr/bin/env python3
# SPDX-License-Identifier: MIT
# Copyright (c) 2026-2027 Matúš Kačmár
# tucniaK. témy: namiesto prepínania dark a light sa prepínajú celé
# farebné témy. Základná téma tucniak je v typických farbách:
# námornícka modrá, mätová, ľadová biela a ružová na varovania.
# Ostatné palety sú požičané otvorené schémy. Téma je päť farieb
# (pozadie, povrch, text, akcent, varovanie) plus odvodené odtiene,
# z nich sa generujú farby pre lištu, dock, menu, terminál,
# oznámenia, zámok aj GTK. Prepína sa na mieste v existujúcich
# configoch, osobné nastavenia zostanú.
# Použitie:
#   tucniak-theme.sh <téma> [--no-restart]
#   tucniak-theme.sh            vypíše aktuálnu tému
#   tucniak-theme.sh --list     zoznam tém pre picker
import os
import subprocess
import sys

HOME = os.path.expanduser("~")
STATE = os.path.join(HOME, ".config", "tucniak", "theme")
WALL_STATE = os.path.join(HOME, ".config", "tucniak", "current-wallpaper")
WALL_CACHE = os.path.join(HOME, ".cache", "tucniak", "themes")

# názov, pozadie, povrch, text, akcent, varovanie, žltá, ružová,
# tlmená, výber, svetlá?
THEMES = {
    "tucniak": ("tucniaK.", "071A2B", "0B2438", "EEF5F7", "7FE0B0",
                "FF8A8A", "FFCF87", "FF7BAC", "8FB3C7", "175C40", False),
    "tokyo-night": ("Tokyo Night", "1A1B26", "24283B", "C0CAF5", "7AA2F7",
                    "F7768E", "E0AF68", "BB9AF7", "565F89", "364A82", False),
    "catppuccin": ("Catppuccin", "1E1E2E", "313244", "CDD6F4", "89B4FA",
                   "F38BA8", "F9E2AF", "F5C2E7", "6C7086", "45475A", False),
    "gruvbox": ("Gruvbox", "282828", "3C3836", "EBDBB2", "8EC07C",
                "FB4934", "FABD2F", "D3869B", "928374", "504945", False),
    "nord": ("Nord", "2E3440", "3B4252", "ECEFF4", "88C0D0",
             "D08770", "EBCB8B", "B48EAD", "4C566A", "434C5E", False),
    "everforest": ("Everforest", "2D353B", "343F44", "D3C6AA", "A7C080",
                   "E67E80", "DBBC7F", "D699B6", "859289", "475258", False),
    "rose-pine": ("Rosé Pine", "191724", "1F1D2E", "E0DEF4", "9CCFD8",
                  "EB6F92", "F6C177", "EBBCBA", "6E6A86", "26233A", False),
    "matte-black": ("Matte Black", "121212", "1E1E1E", "EDEDED", "E68E0D",
                    "E05D44", "F2C14E", "D96C85", "8A8A8A", "2A2A2A", False),
    "hackerman": ("Hackerman", "0A0F0A", "122112", "B6FFB6", "00FF41",
                  "FF3131", "E8FF47", "FF71CE", "4E7A4E", "1B3A1B", False),
    "flexoki-light": ("Flexoki Light", "FFFCF0", "F2F0E5", "100F0F",
                      "205EA6", "AF3029", "AD8301", "A02F6F", "6F6E69",
                      "E6E4D9", True),
}
ALIASES = {"dark": "tucniak", "navy-mint": "tucniak", "tmava": "tucniak",
           "light": "flexoki-light", "svetla": "flexoki-light"}

FILES = [
    ".config/waybar/style.css",
    ".config/waybar/dock.css",
    ".config/foot/foot.ini",
    ".config/fuzzel/fuzzel.ini",
    ".config/gtk-3.0/settings.ini",
    ".config/gtk-4.0/settings.ini",
    ".config/swaync/style.css",
    ".config/hypr/hyprland.conf",
]


def rgb(hexcolor):
    return tuple(int(hexcolor[i:i + 2], 16) for i in (0, 2, 4))


def rgba(hexcolor, alpha):
    r, g, b = rgb(hexcolor)
    return f"rgba({r},{g},{b},{alpha})"


def slots(theme):
    """Všetky farebné reťazce, ktoré sa v configoch vyskytujú,
    v rovnakom poradí pre každú tému."""
    (_name, bg, surface, text, accent, warn, yellow, pink,
     muted, selection, light) = THEMES[theme]
    return [
        rgba(bg, "0.94"), rgba(bg, "0.92"),
        rgba(accent, "0.35"), rgba(accent, "0.45"), rgba(accent, "0.65"),
        rgba(accent, "0.22"), rgba(accent, "0.18"),
        rgba(text, "0.35"), rgba(text, "0.45"),
        "#" + bg, "#" + text, "#" + text.lower(), "#" + bg.lower(),
        "#" + accent.lower(), "#" + warn.lower(), "#" + yellow.lower(),
        "#" + pink.lower(),
        "background=" + bg.lower(), "foreground=" + text.lower(),
        "selection-background=" + accent.lower(),
        "selection-foreground=" + bg.lower(),
        "background=" + surface.lower() + "f2",
        "text=" + text.lower() + "ff", "match=" + accent.lower() + "ff",
        "selection=" + selection.lower() + "f2",
        "selection-text=" + text.lower() + "ff",
        "border=" + accent.lower() + "80", "prompt=" + accent.lower() + "ff",
        "placeholder=" + muted.lower() + "ff",
        "icon-theme=" + ("Papirus" if light else "Papirus-Dark"),
        "gtk-theme-name=" + ("Adwaita" if light else "Adwaita-dark"),
        "gtk-icon-theme-name=" + ("Papirus" if light else "Papirus-Dark"),
        "gtk-application-prefer-dark-theme=" + ("0" if light else "1"),
        "rgba(" + accent.lower() + "ee)", "rgba(" + bg.lower() + "cc)",
        "rgba(" + bg.lower() + "ff)",
    ]


# stará svetlá téma pred prototypom, aby sa dalo prepnúť aj z nej
LEGACY_LIGHT = [
    "rgba(238,245,247,0.94)", "rgba(238,245,247,0.92)",
    "rgba(11,110,79,0.35)", "rgba(11,110,79,0.45)",
    "rgba(11,110,79,0.65)", "rgba(11,110,79,0.16)",
    "rgba(11,110,79,0.14)", "rgba(7,26,43,0.40)", "rgba(7,26,43,0.50)",
    "#EEF5F7", "#071A2B", "#071a2b", "#eef5f7",
    "#0b6e4f", "#c0392b", "#9a6200", "#c2185b",
    "background=eef5f7", "foreground=071a2b",
    "selection-background=0b6e4f", "selection-foreground=eef5f7",
    "background=eef5f7f2", "text=071a2bff", "match=0b6e4fff",
    "selection=bfe8d4f2", "selection-text=071a2bff",
    "border=0b6e4f80", "prompt=0b6e4fff", "placeholder=4a6b7cff",
    "icon-theme=Papirus", "gtk-theme-name=Adwaita",
    "gtk-icon-theme-name=Papirus", "gtk-application-prefer-dark-theme=0",
    "rgba(0b6e4fee)", "rgba(eef5f7cc)", "rgba(eef5f7ff)",
]


def current():
    try:
        with open(STATE) as handle:
            value = handle.read().strip()
    except OSError:
        return "tucniak"
    if value in THEMES:
        return value
    return ALIASES.get(value, "tucniak")


def swap(text, theme):
    """Nahradí farby ktorejkoľvek známej témy farbami cieľovej.
    Dlhšie reťazce prvé, zástupné značky proti zamotaniu."""
    target = slots(theme)
    sources = [slots(name) for name in THEMES] + [LEGACY_LIGHT]
    pairs = []
    for source in sources:
        for i, value in enumerate(source):
            pairs.append((value, i))
    pairs.sort(key=lambda p: -len(p[0]))
    seen = set()
    for value, i in pairs:
        if value in seen:
            continue
        seen.add(value)
        text = text.replace(value, f"\x00{i}\x00")
    for i, value in enumerate(target):
        text = text.replace(f"\x00{i}\x00", value)
    return text


# predvolené pozadie témy: tucniaK. má svojich 23 tapiet a ako
# predvolenú Polárnu žiaru, ostatné témy po jednom vlastnom pozadí
DEFAULT_WALLPAPER = {
    "tucniak": "wallpaper-25-polarna-ziara.jpg",
}


def set_default_wallpaper(theme):
    name = DEFAULT_WALLPAPER.get(theme, f"theme-{theme}.jpg")
    for cand in (os.path.join(HOME, "Pictures", "wallpapers", name),
                 os.path.join("/usr/share/backgrounds/tucniak", name)):
        if os.path.isfile(cand):
            target = cand
            break
    else:
        return
    os.makedirs(os.path.dirname(WALL_STATE), exist_ok=True)
    with open(WALL_STATE, "w") as handle:
        handle.write(target + "\n")
    subprocess.run(["awww", "img", target, "--transition-type", "none"],
                   stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)


def apply(theme, restart=True):
    for rel in FILES:
        path = os.path.join(HOME, rel)
        try:
            with open(path, encoding="utf-8") as handle:
                text = handle.read()
        except OSError:
            continue
        new = swap(text, theme)
        if new != text:
            with open(path, "w", encoding="utf-8") as handle:
                handle.write(new)
    os.makedirs(os.path.dirname(STATE), exist_ok=True)
    with open(STATE, "w") as handle:
        handle.write(theme + "\n")
    subprocess.run(
        [os.path.join(HOME, ".local", "bin", "tucniak-gsettings.sh")],
        stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    set_default_wallpaper(theme)
    if restart:
        subprocess.run(["pkill", "-x", "waybar"],
                       stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        subprocess.run(["pkill", "-x", "swaync"],
                       stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        subprocess.Popen(
            "sleep 0.6; waybar >/dev/null 2>&1 & "
            "waybar -c \"$HOME/.config/waybar/dock.json\" "
            "-s \"$HOME/.config/waybar/dock.css\" >/dev/null 2>&1 & "
            "swaync >/dev/null 2>&1 & hyprctl reload >/dev/null 2>&1",
            shell=True)


def main():
    args = [a for a in sys.argv[1:] if a != "--no-restart"]
    restart = "--no-restart" not in sys.argv
    if args and args[0] == "--list":
        for key, value in THEMES.items():
            print("\t".join([key, value[0], value[1], value[3], value[4]]))
        return 0
    if not args:
        print(current())
        return 0
    theme = ALIASES.get(args[0], args[0])
    if theme not in THEMES:
        print("neznáma téma, možnosti: " + ", ".join(THEMES),
              file=sys.stderr)
        return 1
    apply(theme, restart=restart)
    return 0


if __name__ == "__main__":
    sys.exit(main())
