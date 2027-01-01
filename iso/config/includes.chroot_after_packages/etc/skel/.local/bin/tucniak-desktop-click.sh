#!/usr/bin/env python3
# SPDX-License-Identifier: MIT
# Copyright (c) 2026-2027 Matúš Kačmár
# tucniaK. dvojklik na prázdnu plochu: ľavý otvorí výber pozadia,
# pravý výber farebnej témy. Argument je left alebo right.
# Hyprland toto volá pri každom kliknutí (bindn, klik sa nepožerie,
# okná ho dostanú normálne). Tu sa len sleduje, či išlo o dvojklik
# na prázdne miesto plochy: nie do okna, nie do lišty ani docku.
import json
import os
import subprocess
import sys
import time

DOUBLE_CLICK_SECONDS = 0.45
DOUBLE_CLICK_PIXELS = 12


def hyprctl(*args):
    try:
        out = subprocess.run(
            ["hyprctl", *args, "-j"], capture_output=True, text=True, timeout=3
        )
        return json.loads(out.stdout)
    except Exception:
        return None


def inside(x, y, rect_x, rect_y, width, height):
    return rect_x <= x < rect_x + width and rect_y <= y < rect_y + height


def is_empty_desktop(x, y):
    # vrstvy nad pozadím (lišta, dock, menu, notifikácie) nie sú plocha,
    # vrstva 0 je samotné pozadie od awww
    layers = hyprctl("layers") or {}
    for monitor in layers.values():
        for level, surfaces in (monitor.get("levels") or {}).items():
            if level == "0":
                continue
            for surface in surfaces or []:
                if inside(x, y, surface["x"], surface["y"], surface["w"], surface["h"]):
                    return False

    # okná na viditeľných pracovných plochách, pripnuté okná sú vidieť všade
    visible_workspaces = set()
    for monitor in hyprctl("monitors") or []:
        active = (monitor.get("activeWorkspace") or {}).get("id")
        if active:
            visible_workspaces.add(active)
        special = (monitor.get("specialWorkspace") or {}).get("id")
        if special:
            visible_workspaces.add(special)

    for client in hyprctl("clients") or []:
        if not client.get("mapped") or client.get("hidden"):
            continue
        workspace = (client.get("workspace") or {}).get("id")
        if not client.get("pinned") and workspace not in visible_workspaces:
            continue
        at = client.get("at") or [0, 0]
        size = client.get("size") or [0, 0]
        if inside(x, y, at[0], at[1], size[0], size[1]):
            return False
    return True


def picker_running():
    result = subprocess.run(
        ["pgrep", "-f", "tucniak-(wallpaper|theme)-picker"], capture_output=True
    )
    return result.returncode == 0


def main():
    # ručný test bez klikania: tucniak-desktop-click.sh --dry-run X Y
    if len(sys.argv) == 4 and sys.argv[1] == "--dry-run":
        x, y = int(sys.argv[2]), int(sys.argv[3])
        print("plocha" if is_empty_desktop(x, y) else "nie plocha")
        return

    button = sys.argv[1] if len(sys.argv) > 1 else "left"
    cursor = hyprctl("cursorpos")
    if not cursor:
        return
    x, y = cursor["x"], cursor["y"]
    now = time.time()
    desktop = is_empty_desktop(x, y)

    runtime = os.environ.get("XDG_RUNTIME_DIR") or "/tmp"
    state_path = os.path.join(runtime, f"tucniak-desktop-click-{button}.json")
    previous = {}
    try:
        with open(state_path) as handle:
            previous = json.load(handle)
    except Exception:
        previous = {}

    is_double = (
        desktop
        and previous.get("desktop")
        and now - previous.get("time", 0) <= DOUBLE_CLICK_SECONDS
        and abs(x - previous.get("x", -9999)) <= DOUBLE_CLICK_PIXELS
        and abs(y - previous.get("y", -9999)) <= DOUBLE_CLICK_PIXELS
    )

    if is_double:
        try:
            os.unlink(state_path)
        except OSError:
            pass
        if not picker_running():
            picker_name = ("tucniak-theme-picker.sh" if button == "right"
                           else "tucniak-wallpaper-picker.sh")
            picker = os.path.expanduser(f"~/.local/bin/{picker_name}")
            # chyby pickeru do logu, nie do prázdna, inak neviditeľná
            # vrstva nad plochou vyzerá ako pokazený dvojklik
            log_path = os.path.join(runtime, f"{picker_name}.log")
            try:
                log = open(log_path, "ab")
            except OSError:
                log = subprocess.DEVNULL
            subprocess.Popen([picker], stdout=log, stderr=log)
        return

    try:
        with open(state_path, "w") as handle:
            json.dump({"time": now, "x": x, "y": y, "desktop": desktop}, handle)
    except OSError:
        pass


if __name__ == "__main__":
    main()
