#!/bin/sh
# tucniaK. user config migration, run as the user after a package update.
# Copies the shipped skel configs into the home directory, backs up every
# file it overwrites, and preserves the user's own choices: wallpaper,
# language, user menu items, monitor setup, display scale and theme.
set -eu

SKEL="${TUCNIAK_SKEL:-/etc/skel}"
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

# Copy shipped configs, backing up anything that differs. One bad file
# must not stop the rest of the migration, but failures are reported
# and make the script exit nonzero at the end.
FAILURES=0
FAILED_LIST="$PRESERVE_DIR/failed-files"
: > "$FAILED_LIST"
cd "$SKEL"
find .config .local .bash_aliases -type f 2>/dev/null > "$PRESERVE_DIR/file-list" || true
while IFS= read -r f; do
    case "$f" in *.bak*|*~) continue ;; esac
    src="$SKEL/$f"
    dst="$HOME/$f"
    if [ -f "$dst" ] && cmp -s "$src" "$dst" 2>/dev/null; then
        continue
    fi
    if [ -f "$dst" ]; then
        if ! mkdir -p "$BACKUP/$(dirname "$f")" || ! cp -a "$dst" "$BACKUP/$f"; then
            echo "tucniaK. migration: could not back up $f" >&2
            FAILURES=$((FAILURES + 1))
            printf '%s\n' "$f" >> "$FAILED_LIST"
            continue
        fi
    fi
    if ! mkdir -p "$(dirname "$dst")" || ! cp -a "$src" "$dst"; then
        echo "tucniaK. migration: could not copy $f" >&2
        FAILURES=$((FAILURES + 1))
        printf '%s\n' "$f" >> "$FAILED_LIST"
        continue
    fi
done < "$PRESERVE_DIR/file-list"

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

# The shipped dock carries the installer icon for the live session.
# On an installed system the installer is gone, so drop the icon
# instead of resurrecting a dead button after every update.
if [ ! -x /usr/local/bin/tucniak-installer ] && \
   [ -f "$HOME/.config/waybar/dock.json" ]; then
    python3 -c 'import json,sys; p=sys.argv[1]; d=json.load(open(p)); d={k:([m for m in v if m!="image#installer"] if isinstance(v,list) else v) for k,v in d.items() if k!="image#installer"}; json.dump(d,open(p,"w"),indent=2)' \
        "$HOME/.config/waybar/dock.json" || true
fi

# Re-apply the user's theme over the shipped dark configs.
if [ -f "$HOME/.config/tucniak/theme" ] && \
   [ -x "$HOME/.local/bin/tucniak-theme.sh" ]; then
    "$HOME/.local/bin/tucniak-theme.sh" \
        "$(cat "$HOME/.config/tucniak/theme")" --no-restart || true
fi

mkdir -p "$HOME/.config/tucniak"
printf '%s\n' "$VERSION" > "$HOME/.config/tucniak/version"
if [ "$FAILURES" -ne 0 ]; then
    echo "tucniaK. $VERSION: migration finished with $FAILURES failed file(s):" >&2
    cat "$FAILED_LIST" >&2
    echo "Backups of overwritten files are in $BACKUP" >&2
    exit 1
fi
echo "tucniaK. $VERSION: configs updated, backups in $BACKUP"
