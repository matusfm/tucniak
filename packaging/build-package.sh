#!/bin/sh
# Build the tucniaK. update package (.deb) from the ISO source tree.
# Usage: ./packaging/build-package.sh [version] [output-dir]
# The package carries the desktop configs, scripts, icons and apK.y, and
# depends on the killer default apps. Installing it migrates every user's
# configs, preserving wallpaper, language, menu items and display scale.
set -eu

VERSION="${1:-1.5}"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
OUT="${2:-$ROOT/dist}"
INC="$ROOT/iso/config/includes.chroot_after_packages"
STAGE=$(mktemp -d)
trap 'rm -rf "$STAGE"' EXIT
PKG="$STAGE/tucniak_${VERSION}_amd64"
mkdir -p "$PKG/DEBIAN" "$OUT"

# Desktop configs for new users and for the migration.
mkdir -p "$PKG/etc"
cp -a "$INC/etc/skel" "$PKG/etc/skel"
find "$PKG/etc/skel" -name '*.bak*' -delete
cp -a "$INC/etc/apt" "$PKG/etc/apt"
mkdir -p "$PKG/etc/opensnitchd"
cp -a "$INC/etc/opensnitchd/rules" "$PKG/etc/opensnitchd/rules"

# Shared data, apK.y and icons.
mkdir -p "$PKG/usr/share" "$PKG/usr/local/bin" "$PKG/usr/lib/tucniak"
cp -a "$INC/usr/share/tucniak" "$PKG/usr/share/tucniak"
cp -a "$INC/usr/share/backgrounds" "$PKG/usr/share/backgrounds"
mkdir -p "$PKG/usr/share/applications"
cp -a "$INC/usr/share/applications/apky.desktop" "$PKG/usr/share/applications/"
cp -a "$INC/usr/local/bin/apky" "$INC/usr/local/bin/apky-text" "$PKG/usr/local/bin/"
cp "$ROOT/CHANGELOG.md" "$PKG/usr/share/tucniak/CHANGELOG.md"
printf '%s\n' "$VERSION" > "$PKG/usr/share/tucniak/version"
install -m 0755 "$ROOT/packaging/tucniak-migrate-user.sh" "$PKG/usr/lib/tucniak/migrate-user.sh"

# Update repository, so future versions arrive through apt and the
# top bar updates badge. The key is the tucniaK. release signing key.
mkdir -p "$PKG/usr/share/keyrings" "$PKG/etc/apt/sources.list.d"
gpg --dearmor < "$ROOT/tucniak-public.asc" > "$PKG/usr/share/keyrings/tucniak-archive-keyring.gpg"
cat > "$PKG/etc/apt/sources.list.d/tucniak.sources" <<'EOF'
Types: deb
URIs: https://files.kacmar.online/tucniak/apt
Suites: trixie
Components: main
Signed-By: /usr/share/keyrings/tucniak-archive-keyring.gpg
EOF

cat > "$PKG/DEBIAN/control" <<EOF
Package: tucniak
Version: $VERSION
Architecture: amd64
Maintainer: tucniaK. <tucniak@kacmar.online>
Depends: waybar, foot, fuzzel, thunar, sway-notification-center, playerctl, keepassxc-full, easyeffects, opensnitch, kdeconnect, zbar-tools, tesseract-ocr, satty, localsend, piper-tts
Section: metapackages
Priority: optional
Homepage: https://kacmar.online/tucniak
Description: tucniaK. desktop configs and default apps
 Debian 13 plus Hyprland stavebnica: menu, top bar, dock, themes,
 wallpapers, apK.y shop and the killer default apps (Satty screenshot
 annotation, OCR and QR capture, LocalSend, KDE Connect, KeePassXC,
 EasyEffects, OpenSnitch, Piper read-aloud). Installing a new version
 migrates user configs and preserves wallpaper, language, user menu
 items and display scale.
EOF

cat > "$PKG/DEBIAN/postinst" <<EOF
#!/bin/sh
set -e
if [ "\$1" = "configure" ]; then
    for home in /home/*; do
        [ -d "\$home/.config" ] || continue
        user=\$(basename "\$home")
        id "\$user" >/dev/null 2>&1 || continue
        runuser -u "\$user" -- /usr/lib/tucniak/migrate-user.sh "$VERSION" || true
    done
    # Refresh the top bar updates badge right away.
    pkill -RTMIN+8 -x waybar 2>/dev/null || true
fi
exit 0
EOF
chmod 0755 "$PKG/DEBIAN/postinst"

# Normalise ownership and permissions.
find "$PKG" -type d -exec chmod 0755 {} +
find "$PKG/etc/skel/.local/bin" "$PKG/usr/local/bin" -type f -exec chmod 0755 {} +
find "$PKG" -type f -name '*.sh' -exec chmod 0755 {} +
chmod 0644 "$PKG/usr/share/keyrings/tucniak-archive-keyring.gpg" "$PKG/etc/apt/sources.list.d/tucniak.sources"

dpkg-deb --root-owner-group --build "$PKG" "$OUT/tucniak_${VERSION}_amd64.deb"
echo "Built $OUT/tucniak_${VERSION}_amd64.deb"
