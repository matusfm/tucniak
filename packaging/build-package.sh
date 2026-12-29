#!/bin/sh
# Build the tucniaK. update package (.deb) from the ISO source tree.
# Usage: ./packaging/build-package.sh [version] [output-dir]
# The package carries the whole includes.chroot_after_packages tree
# (desktop configs, scripts, icons, apK.y, Nastavenia, snapshot scripts,
# greetd and Plymouth configs) except the Calamares installer and live
# session files listed below, and depends on the killer default apps.
# Installing it migrates every user's configs, preserving wallpaper,
# language, menu items and display scale.
set -eu

VERSION="${1:-1.5}"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
OUT="${2:-$ROOT/dist}"
INC="$ROOT/iso/config/includes.chroot_after_packages"
STAGE=$(mktemp -d)
trap 'rm -rf "$STAGE"' EXIT
PKG="$STAGE/tucniak_${VERSION}_amd64"
mkdir -p "$PKG/DEBIAN" "$OUT"

# Whole system tree: skel configs for new users and the migration, apt
# hooks and preferences, OpenSnitch rules, greetd, Plymouth theme, apK.y,
# Nastavenia, snapshot scripts, icons, wallpapers and launchers. Copying
# only part of the tree shipped an apt snapshot hook whose script was
# missing, and left Nastavenia, greetd and Plymouth undelivered.
cp -a "$INC/." "$PKG/"

# Explicit exclusions: the Calamares installer and live-session files
# belong to the ISO only and must not land on installed systems.
# etc/skel/.local/bin/tucniak-live.sh stays: hyprland.conf execs it and
# it exits immediately when not booted live.
rm -rf "$PKG/etc/calamares" \
       "$PKG/usr/lib/live" \
       "$PKG/usr/local/bin/calamares" \
       "$PKG/usr/local/bin/tucniak-installer" \
       "$PKG/usr/share/applications/calamares-install-debian.desktop" \
       "$PKG/usr/share/applications/install-tucniak.desktop" \
       "$PKG/usr/share/applications/ytm-rs.desktop"
# ytm-rs.desktop is excluded on purpose: the Aeri binary is fetched by
# the ISO build hook, the package cannot deliver it yet, and shipping
# the launcher alone would give existing installs a dead icon. Aeri
# arrives with the next ISO.

# Never ship editor backups or Python bytecode caches.
find "$PKG" -type d -name '__pycache__' -prune -exec rm -rf {} +
find "$PKG" -name '*.bak*' -delete
find "$PKG" -name '*.pyc' -delete

# The apt snapshot hook must never call a file the package lacks.
if grep -qs 'tucniak-snapshot-pre' "$PKG/etc/apt/apt.conf.d/80tucniak-snapshot" \
   && [ ! -f "$PKG/usr/local/bin/tucniak-snapshot-pre" ]; then
    echo "apt snapshot hook shipped without /usr/local/bin/tucniak-snapshot-pre" >&2
    exit 1
fi
# Fail the build if installer or live files slip back in.
if find "$PKG" \( -path '*/calamares*' -o -path '*/usr/lib/live*' \
       -o -name 'install-tucniak.desktop' \) | grep -q .; then
    echo "Calamares or live files in package:" >&2
    find "$PKG" \( -path '*/calamares*' -o -path '*/usr/lib/live*' \
       -o -name 'install-tucniak.desktop' \) >&2
    exit 1
fi

mkdir -p "$PKG/usr/lib/tucniak"
cp "$ROOT/CHANGELOG.md" "$PKG/usr/share/tucniak/CHANGELOG.en.md"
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
Depends: waybar, foot, fastfetch, fuzzel, thunar, sway-notification-center, playerctl, keepassxc-full, easyeffects, opensnitch, kdeconnect, zbar-tools, tesseract-ocr, satty, localsend, piper-tts, snapper, btrfs-progs, python3-pyside6.qtwidgets, greetd, plymouth, cryptsetup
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
# Config migration must never block dpkg or apt. A failed migration
# for one user is logged and reported, but this script always exits
# 0: a half-configured package blocks every later update, a config
# that migrates on the next version does not.
if [ "\$1" = "configure" ]; then
    for home in /home/*; do
        [ -d "\$home/.config" ] || continue
        user=\$(basename "\$home")
        id "\$user" >/dev/null 2>&1 || continue
        if ! runuser -u "\$user" -- /usr/lib/tucniak/migrate-user.sh "$VERSION"; then
            echo "tucniaK. $VERSION: config migration failed for user \$user, details in \$home/config-backups/tucniak-$VERSION/migration.log" >&2
            echo "\$(date '+%Y-%m-%d %H:%M:%S') tucniaK. $VERSION: config migration failed for user \$user" >> /var/log/tucniak-migration.log 2>/dev/null || true
        fi
    done
    # Refresh the top bar updates badge right away.
    pkill -RTMIN+8 -x waybar 2>/dev/null || true
fi
exit 0
EOF
chmod 0755 "$PKG/DEBIAN/postinst"

# Normalise ownership and permissions. Every shipped file must be
# readable by normal users: source files can arrive with mode 660, and
# unreadable skel, icons or wallpapers break migration and the desktop.
find "$PKG" -type d -exec chmod 0755 {} +
find "$PKG/etc/skel/.local/bin" "$PKG/usr/local/bin" -type f -exec chmod 0755 {} +
find "$PKG" -type f -name '*.sh' -exec chmod 0755 {} +
chmod -R a+rX,go-w "$PKG"
chmod 0644 "$PKG/DEBIAN/control" "$PKG/usr/share/keyrings/tucniak-archive-keyring.gpg" "$PKG/etc/apt/sources.list.d/tucniak.sources"
chmod 0755 "$PKG/DEBIAN/postinst"
# Fail the build instead of shipping unreadable files again.
if find "$PKG" -type f ! -perm -004 | grep -q .; then
    echo "Unreadable files in package:" >&2
    find "$PKG" -type f ! -perm -004 >&2
    exit 1
fi

dpkg-deb --root-owner-group --build "$PKG" "$OUT/tucniak_${VERSION}_amd64.deb"
echo "Built $OUT/tucniak_${VERSION}_amd64.deb"
