#!/bin/sh
# SPDX-License-Identifier: MIT
# Copyright (c) 2026-2027 Matúš Kačmár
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
       "$PKG/usr/share/applications/install-tucniak.desktop"
# ytm-rs.desktop ships since 1.6: the Aeri binary arrives through the
# ISO hook on fresh installs and through tucniak-default-apps.service
# on upgraded installs, pinned version and hash in both places.

# /etc/greetd/config.toml belongs to the greetd package. Shipping it
# in tucniak makes dpkg refuse the upgrade with an overwrite error
# (seen on 1.5.4, 2026-12-30). Ship our copy under /usr/share and let
# postinst install it, keeping a backup of whatever was there.
mkdir -p "$PKG/usr/share/tucniak/greetd"
# The ISO copy carries an initial_session autologin for the live user.
# That must never land on an installed system, so strip the section.
sed '/^\[initial_session\]/,$d' "$PKG/etc/greetd/config.toml" \
    > "$PKG/usr/share/tucniak/greetd/config.toml"
rm "$PKG/etc/greetd/config.toml"
if grep -qs 'initial_session' "$PKG/usr/share/tucniak/greetd/config.toml"; then
    echo "greetd config for installed systems still has initial_session" >&2
    exit 1
fi
rmdir "$PKG/etc/greetd" 2>/dev/null || true
if [ -e "$PKG/etc/greetd/config.toml" ]; then
    echo "Package must not ship /etc/greetd/config.toml, greetd owns it" >&2
    exit 1
fi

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
mkdir -p "$PKG/usr/share/doc/tucniak"
install -m 0644 "$ROOT/packaging/copyright" "$PKG/usr/share/doc/tucniak/copyright"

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
Depends: waybar, foot, fastfetch, fuzzel, thunar, sway-notification-center, playerctl, geary, easyeffects, opensnitch, kdeconnect, zbar-tools, tesseract-ocr, satty, localsend, piper-tts, snapper, btrfs-progs, python3-pyside6.qtwidgets, greetd, plymouth, cryptsetup, curl
Recommends: mullvad-browser, signal-desktop
Section: metapackages
Priority: optional
Homepage: https://kacmar.online/tucniak
Description: tucniaK. desktop configs and default apps
 Debian 13 plus Hyprland stavebnica: menu, top bar, dock, themes,
 wallpapers, apK.y shop and the killer default apps (Satty screenshot
 annotation, OCR and QR capture, LocalSend, KDE Connect, Geary,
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
    # Install the tucniaK. greetd config. The file in /etc belongs to
    # the greetd package, so it cannot ship in this package; copy it
    # here instead and keep one backup of the previous config.
    if [ -f /usr/share/tucniak/greetd/config.toml ]; then
        mkdir -p /etc/greetd
        if [ -f /etc/greetd/config.toml ] \
           && ! cmp -s /etc/greetd/config.toml /usr/share/tucniak/greetd/config.toml \
           && [ ! -f /etc/greetd/config.toml.tucniak-backup ]; then
            cp -a /etc/greetd/config.toml /etc/greetd/config.toml.tucniak-backup
        fi
        install -m 0644 /usr/share/tucniak/greetd/config.toml /etc/greetd/config.toml
    fi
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
    # 1.6 default apps that apt cannot depend on before their
    # repositories exist here: install whatever is missing in the
    # background, the service disables itself when done.
    if ! command -v mullvad-browser >/dev/null 2>&1 \
       || ! command -v signal-desktop >/dev/null 2>&1 \
       || ! command -v bitwarden >/dev/null 2>&1 \
       || ! command -v ytm-rs >/dev/null 2>&1; then
        systemctl daemon-reload >/dev/null 2>&1 || true
        systemctl enable --now --no-block tucniak-default-apps.service >/dev/null 2>&1 || true
    fi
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
