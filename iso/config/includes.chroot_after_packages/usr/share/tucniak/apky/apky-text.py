#!/usr/bin/env python3
# SPDX-License-Identifier: MIT
# Copyright (c) 2026-2027 Matúš Kačmár
"""Textove apK.y pre pinK.vin, ten isty podpisany katalog.

Pouzitie: apky-text.py [list|search TEXT|show ID|menu]
Len na citanie, instalaciu robi zakladny system po potvrdeni.
"""
import json, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import catalog_sign

HERE = os.path.dirname(os.path.abspath(__file__))


def load():
    ok = catalog_sign.verify()
    if ok is False:
        print("VAROVANIE: podpis katalogu nesedi", file=sys.stderr)
    elif ok is None:
        print("poznamka: katalog bez overitelneho podpisu", file=sys.stderr)
    return json.load(open(os.path.join(HERE, "catalog.json")))["items"]


def line(it):
    star = " *" if it.get("staff_pick") else ""
    return f"{it['id']:<28} {it['name']}{star}  [{it['category']}, {it['source']}]"


def main(argv):
    items = load()
    cmd = argv[1] if len(argv) > 1 else "list"
    if cmd == "list":
        for it in items:
            print(line(it))
    elif cmd == "search" and len(argv) > 2:
        q = argv[2].lower()
        for it in items:
            if q in (it["name"] + it["desc"] + it["category"]).lower():
                print(line(it))
    elif cmd == "show" and len(argv) > 2:
        for it in items:
            if it["id"] == argv[2]:
                print(it["name"]); print(it["desc"])
                print("kategoria:", it["category"], "| zdroj:", it["source"])
                print("balicky:", ", ".join(it["packages"]))
                if it.get("ram_mb"):
                    print("RAM odhad:", it["ram_mb"], "MB")
                return 0
        print("nenajdene:", argv[2]); return 1
    elif cmd == "menu":
        # Fragment pre menu tucniaK.: nazov, kategoria, zdroj, balicky.
        for it in items:
            print("\t".join([it["name"], it["category"], it["source"],
                             ",".join(it["packages"])]))
    else:
        print(__doc__); return 2
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
