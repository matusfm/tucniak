#!/bin/sh
# SPDX-License-Identifier: MIT
# Copyright (c) 2026-2027 Matúš Kačmár
# tucniaK. user config migration, run as the user after a package update.
# Copies the shipped skel configs into the home directory and preserves
# the user's own choices: wallpaper, language, user menu items, monitor
# setup, display scale and theme.
#
# User edits are protected by a three-way check. The hashes of the skel
# files shipped by the last migration live in
# ~/.config/tucniak/skel-manifest.sha256. A config that differs from
# both the last shipped version and the new shipped version counts as
# user-modified: it is kept as is, the new shipped version is saved
# next to it as <file>.tucniak-new, and the file is listed in the log
# and in a desktop notification. Scripts, desktop files and shipped
# images always update, because desktop fixes live there. Every file
# that is overwritten is backed up first, with a manifest.
#
# No set -e: one bad file must not stop the rest of the migration.
# Failures are collected, logged, and make the script exit nonzero at
# the end; the package postinst logs that and still exits 0, so a
# failed migration never blocks dpkg or apt.
set -u

SKEL="${TUCNIAK_SKEL:-/etc/skel}"
VERSION="${1:-unknown}"
BACKUP="$HOME/config-backups/tucniak-$VERSION"
OLD_MANIFEST="$HOME/.config/tucniak/skel-manifest.sha256"
PRESERVE_DIR=$(mktemp -d) || exit 1
trap 'rm -rf "$PRESERVE_DIR"' EXIT

if [ ! -d "$SKEL" ]; then
    echo "tucniaK. migration: skel directory $SKEL not found" >&2
    exit 1
fi
if ! mkdir -p "$BACKUP"; then
    echo "tucniaK. migration: cannot create backup directory $BACKUP" >&2
    exit 1
fi
LOG="$BACKUP/migration.log"

FAILURES=0
for list in overwritten preserved new-files failed; do
    : > "$PRESERVE_DIR/$list"
done
NEW_MANIFEST="$PRESERVE_DIR/skel-manifest.sha256"
: > "$NEW_MANIFEST"

log() {
    printf '%s\n' "$*"
    printf '%s\n' "$*" >> "$LOG" 2>/dev/null || true
}

record_manifest() {
    # $1 = sha256, $2 = path relative to home
    printf '%s  %s\n' "$1" "$2" >> "$NEW_MANIFEST"
}

old_shipped_hash() {
    # Print the hash the last migration shipped for $1, empty if none.
    [ -f "$OLD_MANIFEST" ] || return 0
    awk -v p="$1" 'substr($0, 67) == p { print substr($0, 1, 64); exit }' \
        "$OLD_MANIFEST" 2>/dev/null || true
}

log "tucniaK. $VERSION config migration, $(date '+%Y-%m-%d %H:%M:%S')"
log "Backups and this log: $BACKUP"

# Preserve user choices before touching anything.
for f in .config/tucniak/current-wallpaper .config/tucniak/lang \
         .config/tucniak/menu-user.txt .config/tucniak/theme \
         .config/kanshi/config; do
    if [ -f "$HOME/$f" ]; then
        mkdir -p "$PRESERVE_DIR/$(dirname "$f")"
        cp -a "$HOME/$f" "$PRESERVE_DIR/$f" || \
            log "tucniaK. migration: could not preserve $f"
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

cd "$SKEL" || exit 1
find .config .local .bash_aliases -type f 2>/dev/null > "$PRESERVE_DIR/file-list" || true
while IFS= read -r f; do
    case "$f" in *.bak*|*~) continue ;; esac
    src="$SKEL/$f"
    dst="$HOME/$f"
    src_hash=$(sha256sum "$src" 2>/dev/null | cut -d' ' -f1)
    if [ -z "$src_hash" ]; then
        log "tucniaK. migration: cannot read shipped file $f"
        FAILURES=$((FAILURES + 1))
        printf '%s\n' "$f" >> "$PRESERVE_DIR/failed"
        continue
    fi

    # Something is in the way that is not a regular file (a directory,
    # a broken symlink). Never copy into or over it blindly.
    if [ -e "$dst" ] && [ ! -f "$dst" ]; then
        log "tucniaK. migration: $f exists but is not a regular file, skipping"
        FAILURES=$((FAILURES + 1))
        printf '%s\n' "$f" >> "$PRESERVE_DIR/failed"
        continue
    fi

    # Already up to date.
    if [ -f "$dst" ] && cmp -s "$src" "$dst" 2>/dev/null; then
        rm -f "$dst.tucniak-new"
        record_manifest "$src_hash" "$f"
        continue
    fi

    # New file the user does not have yet.
    if [ ! -f "$dst" ]; then
        if mkdir -p "$(dirname "$dst")" && cp -a "$src" "$dst"; then
            printf '%s\n' "$f" >> "$PRESERVE_DIR/new-files"
            record_manifest "$src_hash" "$f"
        else
            log "tucniaK. migration: could not copy new file $f"
            FAILURES=$((FAILURES + 1))
            printf '%s\n' "$f" >> "$PRESERVE_DIR/failed"
        fi
        continue
    fi

    # The user's own choice files are preserved and restored as a
    # whole above and below; never overwrite them or leave a
    # .tucniak-new next to them.
    case "$f" in
        .config/tucniak/current-wallpaper|.config/tucniak/lang|\
        .config/tucniak/menu-user.txt|.config/tucniak/theme|\
        .config/kanshi/config)
            record_manifest "$src_hash" "$f"
            continue ;;
    esac

    # The file exists and differs. Decide: safe to overwrite, or keep
    # the user's version? Scripts, desktop files and shipped images
    # always update. A config updates only when it is still exactly
    # the version the last migration shipped (the user never edited
    # it). Anything else, including files from before this manifest
    # existed, counts as user-modified and is kept.
    dst_hash=$(sha256sum "$dst" 2>/dev/null | cut -d' ' -f1)
    mandatory=0
    case "$f" in
        .local/bin/*|.config/waybar/*.sh|.local/share/applications/*|\
        *.png|*.jpg|*.svg)
            mandatory=1 ;;
    esac
    old_hash=$(old_shipped_hash "$f")
    if [ "$mandatory" -eq 1 ] || \
       { [ -n "$old_hash" ] && [ "$dst_hash" = "$old_hash" ]; }; then
        if ! mkdir -p "$BACKUP/$(dirname "$f")" || ! cp -a "$dst" "$BACKUP/$f"; then
            log "tucniaK. migration: could not back up $f, keeping it unchanged"
            FAILURES=$((FAILURES + 1))
            printf '%s\n' "$f" >> "$PRESERVE_DIR/failed"
            record_manifest "$dst_hash" "$f"
            continue
        fi
        if ! mkdir -p "$(dirname "$dst")" || ! cp -a "$src" "$dst"; then
            log "tucniaK. migration: could not copy $f (backup in $BACKUP/$f)"
            FAILURES=$((FAILURES + 1))
            printf '%s\n' "$f" >> "$PRESERVE_DIR/failed"
            record_manifest "$dst_hash" "$f"
            continue
        fi
        rm -f "$dst.tucniak-new"
        printf '%s\n' "$f" >> "$PRESERVE_DIR/overwritten"
        record_manifest "$src_hash" "$f"
    else
        if cp -a "$src" "$dst.tucniak-new"; then
            printf '%s\n' "$f" >> "$PRESERVE_DIR/preserved"
            record_manifest "$src_hash" "$f"
        else
            log "tucniaK. migration: could not save $f.tucniak-new"
            FAILURES=$((FAILURES + 1))
            printf '%s\n' "$f" >> "$PRESERVE_DIR/failed"
            record_manifest "$dst_hash" "$f"
        fi
    fi
done < "$PRESERVE_DIR/file-list"

# Restore preserved choices.
for f in .config/tucniak/current-wallpaper .config/tucniak/lang \
         .config/tucniak/menu-user.txt .config/tucniak/theme \
         .config/kanshi/config; do
    if [ -f "$PRESERVE_DIR/$f" ]; then
        mkdir -p "$HOME/$(dirname "$f")"
        cp -a "$PRESERVE_DIR/$f" "$HOME/$f" || \
            log "tucniaK. migration: could not restore $f"
    fi
done
if [ -s "$PRESERVE_DIR/monitor-lines" ] && [ -f "$HOME/.config/hypr/hyprland.conf" ]; then
    grep -v '^monitor=' "$HOME/.config/hypr/hyprland.conf" > "$PRESERVE_DIR/hyprland.rest" || true
    cat "$PRESERVE_DIR/monitor-lines" "$PRESERVE_DIR/hyprland.rest" > "$HOME/.config/hypr/hyprland.conf" || \
        log "tucniaK. migration: could not restore monitor lines"
fi
if [ -s "$PRESERVE_DIR/clock-locale" ] && [ -f "$HOME/.config/waybar/config" ]; then
    # Restore only the locale value, not the whole line: replacing the
    # line would silently revert other shipped changes on it.
    LOCALE_VAL=$(sed -n 's/.*"locale"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' \
        "$PRESERVE_DIR/clock-locale" | head -n 1)
    if [ -n "$LOCALE_VAL" ]; then
        sed -i "s|\(\"locale\"[[:space:]]*:[[:space:]]*\"\)[^\"]*\"|\1$LOCALE_VAL\"|" \
            "$HOME/.config/waybar/config" || true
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

# Settings belongs in the dock. A dock.json the user edited (or one
# from before the manifest existed) is kept by the three-way check
# above, so insert the icon explicitly when it is missing, backing
# the file up first. Once only: a marker file records that this
# migration ran, so a user who later removes the icon on purpose
# does not get it back at every update.
if [ -f "$HOME/.config/waybar/dock.json" ] && \
   [ ! -f "$HOME/.config/tucniak/dock-nastavenia-added" ] && \
   ! grep -q 'image#nastavenia' "$HOME/.config/waybar/dock.json"; then
    mkdir -p "$BACKUP/.config/waybar" 2>/dev/null || true
    cp -a "$HOME/.config/waybar/dock.json" \
        "$BACKUP/.config/waybar/dock.json" 2>/dev/null || true
    python3 - "$HOME/.config/waybar/dock.json" <<'PYEOF' || true
import json, sys, collections
p = sys.argv[1]
d = json.load(open(p), object_pairs_hook=collections.OrderedDict)
mods = d.get("modules-left")
if isinstance(mods, list) and "image#nastavenia" not in mods:
    if "image#installer" in mods:
        mods.insert(mods.index("image#installer"), "image#nastavenia")
    else:
        mods.append("image#nastavenia")
if "image#nastavenia" not in d:
    d["image#nastavenia"] = {
        "exec": "printf '%s\\n%s' '/usr/share/tucniak/icons/nastavenia.svg' 'Nastavenia'",
        "size": 36,
        "on-click": "tucniak-nastavenia",
        "tooltip": True,
    }
json.dump(d, open(p, "w"), indent=2, ensure_ascii=False)
PYEOF
    log "Dock: added the Settings (Nastavenia) icon, backup in $BACKUP/.config/waybar/dock.json"
fi
mkdir -p "$HOME/.config/tucniak" 2>/dev/null || true
: > "$HOME/.config/tucniak/dock-nastavenia-added" 2>/dev/null || true

# Prompt eye |°> from tucniaciK. The prompt file itself arrives
# through the skel copy above, but a .bash_aliases the user edited is
# kept by the three-way check, so add the sourcing line explicitly
# when it is missing, backing the file up first. Once only: a marker
# file records that this ran, so removing the line later on purpose
# is respected and the eye does not come back at every update.
if [ -f "$HOME/.bash_aliases" ] && \
   [ ! -f "$HOME/.config/tucniak/prompt-eye-added" ] && \
   ! grep -q 'tucniak/prompt.sh' "$HOME/.bash_aliases"; then
    mkdir -p "$BACKUP" 2>/dev/null || true
    cp -a "$HOME/.bash_aliases" "$BACKUP/.bash_aliases" 2>/dev/null || true
    cat >> "$HOME/.bash_aliases" <<'EOF'

# Prompt oko |°> z tucniaciK. Vypnutie animacie:
# TUCNIAK_PROMPT=still, bez oka: TUCNIAK_PROMPT=plain.
case $- in
*i*)
  [ -r "$HOME/.config/tucniak/prompt.sh" ] && . "$HOME/.config/tucniak/prompt.sh"
  ;;
esac
EOF
    log "Prompt eye: added the prompt.sh line to .bash_aliases, backup in $BACKUP/.bash_aliases"
fi
mkdir -p "$HOME/.config/tucniak" 2>/dev/null || true
: > "$HOME/.config/tucniak/prompt-eye-added" 2>/dev/null || true

# Re-apply the user's theme over the shipped dark configs.
if [ -f "$HOME/.config/tucniak/theme" ] && \
   [ -x "$HOME/.local/bin/tucniak-theme.sh" ]; then
    "$HOME/.local/bin/tucniak-theme.sh" \
        "$(cat "$HOME/.config/tucniak/theme")" --no-restart || true
fi

# Record what this migration shipped, for the next three-way check.
mkdir -p "$HOME/.config/tucniak" || true
cp -a "$NEW_MANIFEST" "$OLD_MANIFEST" || \
    log "tucniaK. migration: could not save $OLD_MANIFEST"
printf '%s\n' "$VERSION" > "$HOME/.config/tucniak/version" || true

# Manifest of this run, next to the backups it describes.
{
    printf 'tucniaK. %s config migration, %s\n' "$VERSION" "$(date '+%Y-%m-%d %H:%M:%S')"
    printf '\nOverwritten files (previous version backed up at the same path under %s):\n' "$BACKUP"
    cat "$PRESERVE_DIR/overwritten"
    printf '\nKept with your changes (new shipped version saved as <file>.tucniak-new):\n'
    cat "$PRESERVE_DIR/preserved"
    printf '\nNew files copied:\n'
    cat "$PRESERVE_DIR/new-files"
    printf '\nFailed files:\n'
    cat "$PRESERVE_DIR/failed"
} >> "$BACKUP/MANIFEST.txt" 2>/dev/null || true

count() { wc -l < "$PRESERVE_DIR/$1" | tr -d ' '; }
N_OVER=$(count overwritten)
N_KEPT=$(count preserved)
N_NEW=$(count new-files)

if [ "$N_OVER" -gt 0 ]; then
    log "Overwritten (backed up in $BACKUP):"
    while IFS= read -r f; do log "  $f"; done < "$PRESERVE_DIR/overwritten"
fi
if [ "$N_KEPT" -gt 0 ]; then
    log "Kept with your changes, new version saved as <file>.tucniak-new:"
    while IFS= read -r f; do log "  $f"; done < "$PRESERVE_DIR/preserved"
    log "Review the .tucniak-new files and merge what you want to keep."
fi
if [ "$N_NEW" -gt 0 ]; then
    log "New files copied:"
    while IFS= read -r f; do log "  $f"; done < "$PRESERVE_DIR/new-files"
fi
log "tucniaK. $VERSION: $N_OVER overwritten, $N_KEPT kept, $N_NEW new, $FAILURES failed. Log and backups: $BACKUP"

# Tell the user on the desktop when something changed under them.
# postinst runs without a session bus, so fall back to the user's
# runtime bus socket when there is one.
if [ "$N_OVER" -gt 0 ] || [ "$N_KEPT" -gt 0 ] || [ "$FAILURES" -gt 0 ]; then
    if command -v notify-send >/dev/null 2>&1; then
        if [ -z "${DBUS_SESSION_BUS_ADDRESS:-}" ] && \
           [ -S "/run/user/$(id -u)/bus" ]; then
            DBUS_SESSION_BUS_ADDRESS="unix:path=/run/user/$(id -u)/bus"
            export DBUS_SESSION_BUS_ADDRESS
        fi
        if [ -n "${DBUS_SESSION_BUS_ADDRESS:-}" ]; then
            notify-send "tucniaK. $VERSION" \
                "Configs: $N_OVER updated (backups in ~/config-backups/tucniak-$VERSION), $N_KEPT kept with your changes (.tucniak-new next to them), $FAILURES failed. Details: ~/config-backups/tucniak-$VERSION/migration.log" \
                2>/dev/null || true
        fi
    fi
fi

if [ "$FAILURES" -ne 0 ]; then
    log "Failed files:"
    while IFS= read -r f; do log "  $f"; done < "$PRESERVE_DIR/failed"
    exit 1
fi
exit 0
