#!/bin/sh
# SPDX-License-Identifier: MIT
# Copyright (c) 2026-2027 Matúš Kačmár
# tucniaK. 1.6 default apps for existing installs upgraded from 1.5.6.
# The ISO ships Mullvad Browser, Signal, Bitwarden and Aeri directly.
# An apt upgrade cannot depend on them before the Mullvad and Signal
# repositories exist on the machine, so the tucniak package ships the
# repositories and keys and this oneshot installs whatever is missing
# after the upgrade, then disables itself. Pinned versions and hashes
# for the two apps without an apt repository.
set -eu
export DEBIAN_FRONTEND=noninteractive
APT="apt-get -o DPkg::Lock::Timeout=600"

need_apt=""
command -v mullvad-browser >/dev/null 2>&1 || need_apt="$need_apt mullvad-browser"
command -v signal-desktop >/dev/null 2>&1 || need_apt="$need_apt signal-desktop"
command -v geary >/dev/null 2>&1 || need_apt="$need_apt geary"

if [ -n "$need_apt" ]; then
    $APT update
    # shellcheck disable=SC2086
    $APT install -y $need_apt
fi

# Bitwarden 2026.11.2, official .deb, no auto-update. Updates arrive
# with tucniaK. releases.
if ! command -v bitwarden >/dev/null 2>&1; then
    tmp=$(mktemp -d)
    trap 'rm -rf "$tmp"' EXIT
    curl -fsSL -o "$tmp/bitwarden_amd64.deb" \
        "https://vault.bitwarden.com/download/?app=desktop&platform=linux&variant=deb"
    echo "8b74ca4a30f2e2c0def160140484bd674179e9fcaca59c4c1bd6e36d9bce814d  $tmp/bitwarden_amd64.deb" \
        | sha256sum -c -
    $APT install -y "$tmp/bitwarden_amd64.deb"
fi

# Aeri 0.5.0, same pinned tarball as the ISO hook.
if ! command -v ytm-rs >/dev/null 2>&1; then
    tmp=$(mktemp -d)
    trap 'rm -rf "$tmp"' EXIT
    curl -fsSL -o "$tmp/aeri.tar.gz" \
        "https://github.com/grapedjuice/ytm-rs/releases/download/v0.5.0/aeri-0.5.0-linux-x86_64.tar.gz"
    echo "ccee2959a54a803d774c87cee8655be80e479fe407aed4d67bf4ae3761ee0988  $tmp/aeri.tar.gz" \
        | sha256sum -c -
    tar -xzf "$tmp/aeri.tar.gz" -C "$tmp"
    bin=$(find "$tmp" -name ytm-rs -type f | head -n 1)
    install -Dm755 "$bin" /usr/lib/aeri/ytm-rs
    ln -sf /usr/lib/aeri/ytm-rs /usr/local/bin/ytm-rs
fi

# Aeri runtime libraries on upgraded installs.
$APT install -y libwebkit2gtk-4.1-0 libgtk-3-0t64 libasound2t64 \
    libxkbcommon-x11-0 gstreamer1.0-plugins-good desktop-file-utils || true

systemctl disable tucniak-default-apps.service >/dev/null 2>&1 || true
echo "tucniaK. default apps present"
