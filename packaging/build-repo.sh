#!/bin/sh
# Assemble the apt repository tree for files.kacmar.online/tucniak/apt
# Usage: ./packaging/build-repo.sh [repo-dir]
# Expects dist/*.deb plus the killer app debs in ../killer-debs.
# Signing the Release file happens where the private key lives (optiplex).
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
echo "Repository assembled in $REPO, Release still needs signing."
find "$REPO" -type f | sort
