#!/bin/sh
# SPDX-License-Identifier: MIT
# Copyright (c) 2026-2027 Matúš Kačmár
# Stavba tucniaK. ISO cez live-build.
# Použitie: sudo ./build.sh [verzia]   (predvolene 1.2)
set -eu

VERSION="${1:-1.2}"
ROOT="$(cd "$(dirname "$0")" && pwd)"
ISO_DIR="$ROOT/iso"
PKG_DIR="$ISO_DIR/config/packages.chroot"

if [ "$(id -u)" -ne 0 ]; then
    echo "live-build potrebuje root, spusti cez sudo." >&2
    exit 1
fi

if ! command -v lb >/dev/null 2>&1; then
    echo "Chýba live-build. Nainštaluj: apt install live-build" >&2
    exit 1
fi

# Lokálne .deb balíky mimo Debianu. Prípona _amd64.deb / _all.deb je
# povinná, bez nej live-build balík ticho preskočí.
missing=0
for deb in brave-origin_amd64.deb brave-keyring_all.deb codium_amd64.deb awww_amd64.deb pwvucontrol_amd64.deb tailscale_amd64.deb localsend_amd64.deb satty_amd64.deb piper-tts_amd64.deb tucniak_amd64.deb bitwarden_amd64.deb mullvad-browser_amd64.deb signal-desktop_amd64.deb; do
    if [ ! -f "$PKG_DIR/$deb" ]; then
        echo "Chýba $PKG_DIR/$deb" >&2
        missing=1
    fi
done
if [ "$missing" -ne 0 ]; then
    echo "Stiahni ich z apt repozitárov v iso/config/archives/*.list.chroot," >&2
    echo "napríklad apt download brave-origin codium, a premenuj na názvy vyššie." >&2
    exit 1
fi

cd "$ISO_DIR"
lb clean --purge || true
lb build

OUT="$ROOT/tucniaK-$VERSION-amd64.iso"
mv -f live-image-amd64.hybrid.iso "$OUT"
cd "$ROOT"
sha256sum "$(basename "$OUT")" > "$(basename "$OUT").sha256"
echo "Hotovo: $OUT"
cat "$(basename "$OUT").sha256"
