#!/bin/sh
# SPDX-License-Identifier: MIT
# Copyright (c) 2026-2027 Matúš Kačmár
# Assemble the apt repository tree for files.kacmar.online/tucniak/apt
# Usage: ./packaging/build-repo.sh [repo-dir]
# Expects dist/*.deb plus the killer app debs in ../killer-debs.
# Signing the Release file happens where the private key lives (optiplex).
# The Release file carries Valid-Until (default 90 days, override with
# TUCNIAK_REPO_VALID_DAYS): apt then refuses a stale replayed repository.
# The price is operational: re-sign and republish before it expires,
# even when nothing changed, or clients stop updating. See
# docs/gpg-zaloha.md.
set -eu

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
REPO="${1:-$ROOT/dist/repo}"
POOL="$REPO/pool/main"
mkdir -p "$POOL/t/tucniak" "$POOL/s/satty" "$POOL/l/localsend" "$POOL/p/piper-tts"
mkdir -p "$REPO/dists/trixie/main/binary-amd64"

cp "$ROOT"/dist/tucniak_*_amd64.deb "$POOL/t/tucniak/"
cp "$ROOT/../killer-debs/satty_"*_amd64.deb "$POOL/s/satty/"
cp "$ROOT/../killer-debs/LocalSend-"*-linux-x86-64.deb "$POOL/l/localsend/localsend_1.19.1+66_amd64.deb"
cp "$ROOT/../killer-debs/piper-tts_"*_amd64.deb "$POOL/p/piper-tts/"
cp "$ROOT/tucniak-public.asc" "$REPO/tucniak-public.asc"
cp "$ROOT/packaging/tucniak-repo-bootstrap.sh" "$REPO/bootstrap.sh"

cd "$REPO"
dpkg-scanpackages --arch amd64 pool/main > dists/trixie/main/binary-amd64/Packages
gzip -9kf dists/trixie/main/binary-amd64/Packages

cat > /tmp/tucniak-apt-ftparchive.conf <<EOF
APT::FTPArchive::Release {
  Origin "tucniaK.";
  Label "tucniaK.";
  Suite "trixie";
  Codename "trixie";
  Architectures "amd64";
  Components "main";
  Description "tucniaK. update repository";
};
EOF
apt-ftparchive -c /tmp/tucniak-apt-ftparchive.conf release dists/trixie > dists/trixie/Release
# Valid-Until goes in before signing; the signature covers it.
valid_days=${TUCNIAK_REPO_VALID_DAYS:-90}
valid_until=$(date -u -d "+$valid_days days" '+%a, %d %b %Y %H:%M:%S UTC')
printf 'Valid-Until: %s\n' "$valid_until" >> dists/trixie/Release
echo "Repository assembled in $REPO, Release still needs signing."
echo "Valid-Until: $valid_until (re-sign and republish before then)"
find "$REPO" -type f | sort
