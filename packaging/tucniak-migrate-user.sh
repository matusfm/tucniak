#!/bin/sh
# tucniaK. user config migration, run as the user after a package update.
# Copies the shipped skel configs into the home directory, backs up every
# file it overwrites, and preserves the user's own choices: wallpaper,
# language, user menu items, monitor setup, display scale and theme.
set -eu

SKEL=/etc/skel
VERSION="${1:-unknown}"
BACKUP="$HOME/config-backups/tucniak-$VERSION"
PRESERVE_DIR=$(mktemp -d)
trap 'rm -rf "$PRESERVE_DIR"' EXIT

# Preserve user choices before overwriting.
for f in .config/tucniak/current-wallpaper .config/tucniak/lang \
         .config/tucniak/menu-user.txt .config/tucniak/theme \
         .config/kanshi/config; do
    if [ -f "$HOME/$f" ]; then
        mkdir -p "$PRESERVE_DIR/$(dirname "$f")"
        cp -a "$HOME/$f" "$PRESERVE_DIR/$f"
    fi
done
# Preserve monitor lines (display scale) from hyprland.conf.
if [ -f "$HOME/.config/hypr/hyprland.conf" ]; then
    grep '^monitor=' "$HOME/.config/hypr/hyprland.conf" > "$PRESERVE_DIR/monitor-lines" || true
fi
# Preserve the clock locale line the language switcher wrote.
if [ -f "$HOME/.config/waybar/config" ]; then
    grep '"locale"' "$HOME/.config/waybar/config" > "$PRESERVE_DIR/clock-locale" || true
fi

# Copy shipped configs, backing up anything that differs.
cd "$SKEL"
find .config .local .bash_aliases -type f 2>/dev/null | while read -r f; do
    case "$f" in *.bak*|*~) continue ;; esac
    src="$SKEL/$f"
    dst="$HOME/$f"
    if [ -f "$dst" ] && cmp -s "$src" "$dst"; then
        continue
    fi
    if [ -f "$dst" ]; then
        mkdir -p "$BACKUP/$(dirname "$f")"
        cp -a "$dst" "$BACKUP/$f"
    fi
    mkdir -p "$(dirname "$dst")"
    cp -a "$src" "$dst"
done

# Restore preserved choices.
for f in .config/tucniak/current-wallpaper .config/tucniak/lang \
         .config/tucniak/menu-user.txt .config/tucniak/theme \
         .config/kanshi/config; do
    if [ -f "$PRESERVE_DIR/$f" ]; then
        mkdir -p "$HOME/$(dirname "$f")"
        cp -a "$PRESERVE_DIR/$f" "$HOME/$f"
    fi
done
if [ -s "$PRESERVE_DIR/monitor-lines" ] && [ -f "$HOME/.config/hypr/hyprland.conf" ]; then
    grep -v '^monitor=' "$HOME/.config/hypr/hyprland.conf" > "$PRESERVE_DIR/hyprland.rest" || true
    cat "$PRESERVE_DIR/monitor-lines" "$PRESERVE_DIR/hyprland.rest" > "$HOME/.config/hypr/hyprland.conf"
fi
if [ -s "$PRESERVE_DIR/clock-locale" ] && [ -f "$HOME/.config/waybar/config" ]; then
    LOCALE_LINE=$(cat "$PRESERVE_DIR/clock-locale")
    # Replace the shipped locale line with the user's, if both exist.
    if grep -q '"locale"' "$HOME/.config/waybar/config"; then
        sed -i "s|.*\"locale\".*|$LOCALE_LINE|" "$HOME/.config/waybar/config"
    fi
fi

# Re-apply the user's theme over the shipped dark configs.
if [ -f "$HOME/.config/tucniak/theme" ] && \
   [ -x "$HOME/.local/bin/tucniak-theme.sh" ]; then
    "$HOME/.local/bin/tucniak-theme.sh" \
        "$(cat "$HOME/.config/tucniak/theme")" --no-restart || true
fi

mkdir -p "$HOME/.config/tucniak"
printf '%s\n' "$VERSION" > "$HOME/.config/tucniak/version"
echo "tucniaK. $VERSION: configs updated, backups in $BACKUP"
