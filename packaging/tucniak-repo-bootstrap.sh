#!/bin/sh
# SPDX-License-Identifier: MIT
# Copyright (c) 2026-2027 Matúš Kačmár
# tucniaK. update repository bootstrap for installs before 1.5.
# Adds the signed apt repository at files.kacmar.online, then installs the
# current tucniaK. package. Future versions arrive through apt and the
# top bar updates badge.
# Usage: curl -fsSL https://files.kacmar.online/tucniak/apt/bootstrap.sh | sudo sh
set -eu

KEY_URL="https://files.kacmar.online/tucniak/apt/tucniak-public.asc"
FINGERPRINT="918A895A0220E14CCE3D79B5CE7F41BD2216B315"
KEYRING="/usr/share/keyrings/tucniak-archive-keyring.gpg"

if [ "$(id -u)" -ne 0 ]; then
    echo "Run with sudo: curl -fsSL https://files.kacmar.online/tucniak/apt/bootstrap.sh | sudo sh" >&2
    exit 1
fi

TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT
curl -fsSL "$KEY_URL" -o "$TMP/tucniak-public.asc"

# Verify the signing key fingerprint before trusting it.
ACTUAL=$(gpg --show-keys --with-colons "$TMP/tucniak-public.asc" | awk -F: '$1=="fpr"{print $10; exit}')
if [ "$ACTUAL" != "$FINGERPRINT" ]; then
    echo "Key fingerprint mismatch: $ACTUAL" >&2
    echo "Expected: $FINGERPRINT" >&2
    exit 1
fi

mkdir -p /usr/share/keyrings /etc/apt/sources.list.d
gpg --dearmor < "$TMP/tucniak-public.asc" > "$KEYRING"
cat > /etc/apt/sources.list.d/tucniak.sources <<'EOF'
Types: deb
URIs: https://files.kacmar.online/tucniak/apt
Suites: trixie
Components: main
Signed-By: /usr/share/keyrings/tucniak-archive-keyring.gpg
EOF

apt-get update
apt-get install -y tucniak
echo "tucniaK. update repository added and the current package installed."
echo "Future versions will show in the top bar updates badge."
