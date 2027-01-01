#!/usr/bin/env python3
# SPDX-License-Identifier: MIT
# Copyright (c) 2026-2027 Matúš Kačmár
"""Podpis a overenie zdielaneho apK.y katalogu.

Jeden katalog pre graficke apK.y, menu tucniaK. a textove apK.y
v pinK.vin. Podpis je GPG detached catalog.json.asc, verejny kluc
apky-catalog.pub.asc. Produkcny kluc ma byt tucniaK. podpisovy kluc
na optiplexe, prototypovy kluc sa generuje lokalne a sukromna cast
zostava mimo katalogu v ~/.config/tucniak/apky-signing.
"""
import hashlib, json, os, shutil, subprocess, sys, tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
CATALOG = os.path.join(HERE, "catalog.json")
SIG = CATALOG + ".asc"
PUB = os.path.join(HERE, "apky-catalog.pub.asc")
KEY_HOME = os.path.expanduser("~/.config/tucniak/apky-signing")


def catalog_hash():
    return hashlib.sha256(open(CATALOG, "rb").read()).hexdigest()


def verify():
    """True/False/None (None = chyba podpisu alebo kluca)."""
    if not (os.path.exists(SIG) and os.path.exists(PUB)
            and shutil.which("gpg")):
        return None
    with tempfile.TemporaryDirectory() as home:
        os.chmod(home, 0o700)
        env = dict(os.environ, GNUPGHOME=home)
        imp = subprocess.run(["gpg", "--batch", "--import", PUB],
                             capture_output=True, text=True, env=env)
        if imp.returncode != 0:
            return None
        r = subprocess.run(["gpg", "--batch", "--verify", SIG, CATALOG],
                           capture_output=True, text=True, env=env)
        return r.returncode == 0


def ensure_key():
    os.makedirs(KEY_HOME, mode=0o700, exist_ok=True)
    os.chmod(KEY_HOME, 0o700)
    env = dict(os.environ, GNUPGHOME=KEY_HOME)
    keys = subprocess.run(["gpg", "--batch", "--list-secret-keys",
                           "--with-colons"], capture_output=True,
                          text=True, env=env).stdout
    if "sec:" not in keys:
        batch = ("%no-protection\nKey-Type: eddsa\nKey-Curve: ed25519\n"
                 "Name-Real: apK.y catalog (prototype)\n"
                 "Name-Email: apky@kacmar.online\nExpire-Date: 0\n%commit\n")
        r = subprocess.run(["gpg", "--batch", "--gen-key"], input=batch,
                           capture_output=True, text=True, env=env)
        if r.returncode != 0:
            raise SystemExit("gen-key zlyhal: " + r.stderr[-500:])
    pub = subprocess.run(["gpg", "--batch", "--armor", "--export",
                          "apky@kacmar.online"], capture_output=True,
                         text=True, env=env).stdout
    open(PUB, "w").write(pub)
    return env


def sign():
    env = ensure_key()
    if os.path.exists(SIG):
        os.remove(SIG)
    r = subprocess.run(["gpg", "--batch", "--yes", "--pinentry-mode",
                        "loopback", "--armor", "--detach-sign",
                        "-u", "apky@kacmar.online", "-o", SIG, CATALOG],
                       capture_output=True, text=True, env=env)
    if r.returncode != 0:
        raise SystemExit("podpis zlyhal: " + r.stderr[-500:])
    meta = {"catalog": "catalog.json", "sha256": catalog_hash(),
            "signature": "catalog.json.asc",
            "public_key": "apky-catalog.pub.asc",
            "consumers": ["apky.py (graficke)", "menu tucniaK.",
                          "apky-text.py (pinK.vin)"]}
    json.dump(meta, open(os.path.join(HERE, "catalog-meta.json"), "w"),
              ensure_ascii=False, indent=1)
    print("podpisane, sha256", meta["sha256"])


if __name__ == "__main__":
    if len(sys.argv) > 1 and sys.argv[1] == "sign":
        sign()
    else:
        print("overenie:", verify(), "sha256", catalog_hash())
