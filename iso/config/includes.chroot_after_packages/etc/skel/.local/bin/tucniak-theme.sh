#!/usr/bin/env python3
# tucniaK. téma: len dve, dark a light. Žiadne ďalšie témy.
# Dark je námornícka modrá a mätová, light je tá istá paleta otočená
# do svetlých kontrastných farieb: ľadovo biele pozadie, námornícky
# text, tmavá mätová ako akcent, aby bol čitateľný aj na svetlom.
# Prepína farby na mieste v existujúcich configoch, takže veľkosť
# písma a ostatné osobné nastavenia zostanú. Použitie:
#   tucniak-theme.sh dark|light [--no-restart]
#   tucniak-theme.sh            vypíše aktuálnu tému
import os
import subprocess
import sys

HOME = os.path.expanduser("~")
STATE = os.path.join(HOME, ".config", "tucniak", "theme")

# dvojice farieb dark a light, nahrádzajú sa cez zástupné značky,
# aby sa farby pri prepnutí tam a späť nezamotali
PAIRS = [
    # lišta a dock, pozadie a text
    ("rgba(7,26,43,0.94)", "rgba(238,245,247,0.94)"),
    ("rgba(7,26,43,0.92)", "rgba(238,245,247,0.92)"),
    ("rgba(127,224,176,0.35)", "rgba(11,110,79,0.35)"),
    ("rgba(127,224,176,0.45)", "rgba(11,110,79,0.45)"),
    ("rgba(127,224,176,0.65)", "rgba(11,110,79,0.65)"),
    ("rgba(127,224,176,0.22)", "rgba(11,110,79,0.16)"),
    ("rgba(127,224,176,0.18)", "rgba(11,110,79,0.14)"),
    ("rgba(238,245,247,0.35)", "rgba(7,26,43,0.40)"),
    ("rgba(238,245,247,0.45)", "rgba(7,26,43,0.50)"),
    ("#071A2B", "#EEF5F7"),
    ("#EEF5F7", "#071A2B"),
    ("#eef5f7", "#071a2b"),
    ("#7fe0b0", "#0b6e4f"),
    ("#ff8a8a", "#c0392b"),
    ("#ffcf87", "#9a6200"),
    ("#ff7bac", "#c2185b"),
    # foot terminál
    ("background=071a2b", "background=eef5f7"),
    ("foreground=eef5f7", "foreground=071a2b"),
    ("selection-background=7fe0b0", "selection-background=0b6e4f"),
    ("selection-foreground=071a2b", "selection-foreground=eef5f7"),
    # fuzzel menu
    ("background=0b2438f2", "background=eef5f7f2"),
    ("text=eef5f7ff", "text=071a2bff"),
    ("match=7fe0b0ff", "match=0b6e4fff"),
    ("selection=175c40f2", "selection=bfe8d4f2"),
    ("selection-text=eef5f7ff", "selection-text=071a2bff"),
    ("border=7fe0b080", "border=0b6e4f80"),
    ("prompt=7fe0b0ff", "prompt=0b6e4fff"),
    ("placeholder=8fb3c7ff", "placeholder=4a6b7cff"),
    ("icon-theme=Papirus-Dark", "icon-theme=Papirus"),
    # GTK aplikácie
    ("gtk-theme-name=Adwaita-dark", "gtk-theme-name=Adwaita"),
    ("gtk-icon-theme-name=Papirus-Dark", "gtk-icon-theme-name=Papirus"),
    ("gtk-application-prefer-dark-theme=1",
     "gtk-application-prefer-dark-theme=0"),
]

FILES = [
    ".config/waybar/style.css",
    ".config/waybar/dock.css",
    ".config/foot/foot.ini",
    ".config/fuzzel/fuzzel.ini",
    ".config/gtk-3.0/settings.ini",
    ".config/gtk-4.0/settings.ini",
]


def current():
    try:
        with open(STATE) as handle:
            value = handle.read().strip()
        return value if value in ("dark", "light") else "dark"
    except OSError:
        return "dark"


def swap(text, to_light):
    text = text.replace(
        "button.active { background: #7fe0b0; color: #071a2b",
        "button.active { background: #7fe0b0; color: #071A2B")
    # dlhšie reťazce prvé, nech background=eef5f7 nezožerie eef5f7f2
    order = sorted(range(len(PAIRS)),
                   key=lambda i: -max(len(PAIRS[i][0]), len(PAIRS[i][1])))
    for i in order:
        dark, light = PAIRS[i]
        src = dark if to_light else light
        text = text.replace(src, f"\x00{i}\x00")
    for i, (dark, light) in enumerate(PAIRS):
        dst = light if to_light else dark
        text = text.replace(f"\x00{i}\x00", dst)
    return text


def apply(theme, restart=True):
    to_light = theme == "light"
    for rel in FILES:
        path = os.path.join(HOME, rel)
        try:
            with open(path, encoding="utf-8") as handle:
                text = handle.read()
        except OSError:
            continue
        new = swap(text, to_light)
        if new != text:
            with open(path, "w", encoding="utf-8") as handle:
                handle.write(new)
    os.makedirs(os.path.dirname(STATE), exist_ok=True)
    with open(STATE, "w") as handle:
        handle.write(theme + "\n")
    # gsettings podľa gtk settings.ini, jeden zdroj pravdy
    subprocess.run(
        [os.path.join(HOME, ".local", "bin", "tucniak-gsettings.sh")],
        stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL,
    )
    if restart:
        subprocess.run(["pkill", "-x", "waybar"],
                       stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        subprocess.Popen(
            "sleep 0.6; waybar >/dev/null 2>&1 & "
            "waybar -c \"$HOME/.config/waybar/dock.json\" "
            "-s \"$HOME/.config/waybar/dock.css\" >/dev/null 2>&1 &",
            shell=True,
        )


def main():
    args = [a for a in sys.argv[1:] if a != "--no-restart"]
    restart = "--no-restart" not in sys.argv
    if not args:
        print(current())
        return 0
    theme = {"dark": "dark", "navy-mint": "dark", "tmava": "dark",
             "light": "light", "svetla": "light"}.get(args[0])
    if theme is None:
        print("len dark alebo light", file=sys.stderr)
        return 1
    apply(theme, restart=restart)
    return 0


if __name__ == "__main__":
    sys.exit(main())
