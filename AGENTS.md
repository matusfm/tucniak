# AGENTS.md: Installing tucniaK.

Instructions for AI agents (and humans) asked to install tucniaK. from
https://github.com/matusfm/tucniak or https://kacmar.online/tucniak

tucniaK. is a live Linux distribution: Debian 13 stable + Hyprland,
27 European languages. It can be tried live from USB without installing,
installed to disk with the Calamares installer, run in a virtual machine,
built from this repository, or applied as configs on an existing Debian.

## Safety rules, read first

- Never wipe, partition or overwrite a disk or USB device without the
  user explicitly confirming the exact target device. Show the device
  name, size and model (for example from `lsblk`) and wait for confirmation.
- Verify the ISO checksum, and the GPG signature when available, before
  writing it anywhere. Stop if verification fails.
- Do not install to the disk the live system is running from.
- Ask before anything destructive. Everything else below is safe to run.

## Option A: Download the ISO and install (recommended)

Current release: 1.5.6 (30 December 2026), a package-only update, no new ISO: ten colour themes replace the dark and light switch, complete Bluetooth panel in Nastavenia. The current ISO is 1.5.3 and a fresh install pulls the 1.5.6 package on its first update. Always check
https://kacmar.online/tucniak for the current version, size and SHA256
before downloading.

```sh
curl -LO https://files.kacmar.online/tucniak/tucniaK-1.5.3-amd64.iso
curl -LO https://files.kacmar.online/tucniak/tucniaK-1.5.3-amd64.iso.sha256
sha256sum -c tucniaK-1.5.3-amd64.iso.sha256
```

Expected SHA256 for 1.5.3:
`722c46a6b9751824a8e3d12a8fe9c841a4f76286ed950041807faf28c2e92e8f`
ISO size: 3 519 774 720 bytes (about 3.3 GB).

GPG signature (the `.asc` file is published next to the ISO):

```sh
curl -LO https://files.kacmar.online/tucniak/tucniaK-1.5.3-amd64.iso.asc
curl -LO https://files.kacmar.online/tucniak/tucniak-public.asc
gpg --import tucniak-public.asc
gpg --fingerprint tucniak@kacmar.online
gpg --verify tucniaK-1.5.3-amd64.iso.asc tucniaK-1.5.3-amd64.iso
```

The fingerprint must be
`918A 895A 0220 E14C CE3D 79B5 CE7F 41BD 2216 B315`
(key `tucniaK <tucniak@kacmar.online>`; the same public key is in this
repository as `tucniak-public.asc`). A warning that the key is not
certified with a trusted signature is normal on first import; the
fingerprint match is what matters. The signature must say Good signature.

A torrent with a web seed is published next to the ISO as
`tucniaK-1.5.3-amd64.iso.torrent`:
https://files.kacmar.online/tucniak/tucniaK-1.5.3-amd64.iso.torrent
Magnet: `magnet:?xt=urn:btih:300f4b52fcf1c7ec414c25f618a4439d2f80cffd&dn=tucniaK-1.5.3-amd64.iso`

### Write to USB

Confirm the USB device with the user first (`lsblk`, check size/model).
Writing destroys everything on that device.

```sh
lsblk
sudo dd if=tucniaK-1.5.3-amd64.iso of=/dev/sdX bs=4M status=progress conv=fsync
sync
```

Replace `/dev/sdX` with the confirmed USB device, never a partition
(`/dev/sdX1` is wrong). Alternatives: balenaEtcher, Rufus (DD image mode),
Ventoy (copy the ISO file onto the Ventoy drive).

### Boot live and install

1. Boot the target computer from the USB (UEFI or BIOS both work).
2. GRUB menu: choose the live entry to try tucniaK. without installing
   and without writing to disk. The boot menu also offers a no-trace mode.
3. The live desktop logs in automatically as user `tucniak`
   (password `tucniak` if a lock screen asks).
4. To install, click "Inštalovať tucniaK." / "Install tucniaK." on the
   desktop. This starts Calamares.
5. In Calamares choose one of 27 European languages, keyboard,
   timezone, disk and user account. Encrypted disk (LUKS) is offered
   and recommended. Confirm the target disk with the user before the
   final install step; Calamares erases the chosen partition/disk.
6. After installation reboot and remove the USB. First login runs a
   short wizard: language, wifi, keyboard, timezone.

### Virtual machine

The ISO boots in VirtualBox and QEMU/KVM. Give it at least 2 vCPU,
4 GB RAM, 25 GB disk, UEFI firmware and virtio graphics. Example:

```sh
qemu-system-x86_64 -enable-kvm -m 4096 -smp 4 \
  -cdrom tucniaK-1.5.3-amd64.iso -boot d
```

### Update an existing installation before 1.5

Add the signed tucniaK. apt repository once and install the current
`tucniak` package:

```sh
curl -fsSL https://files.kacmar.online/tucniak/apt/bootstrap.sh | sudo sh
```

Future versions then arrive through apt and the top bar updates badge.
New 1.5.3 ISO installs have the repository from the start.

## Option B: Build the ISO from this repository

Requirements: Debian 13, root, package `live-build`, network access,
several GB of free disk. The build downloads Debian packages and takes
a while; tell the user before starting a long build.

```sh
git clone https://github.com/matusfm/tucniak.git
cd tucniak
sudo apt install live-build
```

Three packages are not in Debian and must be placed as local .deb files
in `iso/config/packages.chroot/` (they are not in git). The file name
suffix is mandatory: live-build silently skips local packages without
`_amd64.deb` / `_all.deb`, and the ISO then lacks the browser/editor.

- `brave-origin_amd64.deb` and `brave-keyring_all.deb` from the Brave
  apt repository (see `iso/config/archives/brave.list.chroot`)
- `codium_amd64.deb` from the VSCodium apt repository
  (see `iso/config/archives/vscodium.list.chroot`)

How to fetch them on a Debian machine:

```sh
# Brave Origin: add the repo from iso/config/archives/brave.list.chroot
# plus its keyring, then:
apt download brave-origin brave-keyring
# VSCodium: add the repo from iso/config/archives/vscodium.list.chroot
# plus its keyring, then:
apt download codium
# Rename to exactly:
#   brave-origin_amd64.deb  brave-keyring_all.deb  codium_amd64.deb
# and move them into iso/config/packages.chroot/
```

Note: `awww` and `pwvucontrol` are built from source by the maintainer
and shipped as local .deb files in the official ISO; a from-scratch
build without them still works, wallpaper and volume GUI then fall back
to what the package list provides. Check `iso/config/package-lists/`
for the exact package set.

Then build:

```sh
sudo ./build.sh 1.5.3
```

This runs `lb build` in `iso/` and produces
`tucniaK-1.5.3-amd64.iso` plus a `.sha256` file in the repository root.
Boot-test the ISO in a VM before writing it to USB.

## Option C: Configs on an existing Debian / legacy update 1.0 to 1.1

Current installations update through the apt repository above, not
through a script. `tucniak-update.sh` in this repository is legacy: it
only brings the 1.1 menu, themes, icons and configs to an existing
tucniaK. 1.0 installation without reinstalling, and its payload is the
1.1 state. Do not present it as the current update path. It backs up
every overwritten file to `~/config-backups/`, is idempotent, and never
overwrites user menu items or the chosen wallpaper.

```sh
./tucniak-update.sh --dry-run        # show what would change
./tucniak-update.sh --install-deps   # update and install missing packages
```

Run as the normal user, not root; it asks for sudo only for
`/usr/share/tucniak`. Log out and back in afterwards.

On a plain Debian 13 without tucniaK., the full desktop is the ISO
route (Option A/B). The configs themselves live in
`iso/config/includes.chroot_after_packages/etc/skel/` in this repo and
can be copied into a home directory manually, but the required
packages (Hyprland from trixie-backports, waybar, foot, fuzzel,
swaync, Thunar, Brave Origin, VSCodium and the rest of
`iso/config/package-lists/`) must be installed first.

## What is inside (1.5.6 package, 1.5.3 ISO)

- Debian 13 stable, Hyprland from trixie-backports, greetd + tuigreet
- Brave Origin browser, Thunar file manager, foot terminal, VSCodium,
  neovim, fuzzel launcher, swaync notifications, awww wallpapers,
  pwvucontrol volume
- Waybar top bar with penguin menu button and icon modules (wifi,
  volume, CPU, RAM, updates, bluetooth, battery, brightness), vertical
  dock bar on the left, three workspaces (Super+1 to Super+3)
- Omarchy/Armbian-style menu (Super+M): Apps, Learn, Trigger, Style,
  Setup, Install (packages, web apps, AI agents, gaming, Docker),
  Remove, Update, System; searchable, 27 European languages
- 10 colour themes replacing the dark/light switch, each with its own default wallpaper, tucniaK. theme keeps 23 wallpapers, Plymouth splash, hyprlock/hypridle,
  screenshots, clipboard history (cleared on lock), night light
- 27 European languages: language choice in the first-boot wizard and
  in Setup, locale, keyboard, timezone and menu switch together
- Optional European services bundle, installed only on click, service
  by service; weather in the top bar without an account or key
- Security: ufw firewall on by default, encrypted disk offered by
  default in the installer, no-trace live boot option, Tor Browser as
  an optional install from the menu
- Deliberately no LibreOffice, to stay light; it is one menu install
  away

Key shortcuts: Super+Return terminal, Super+Space launcher, Super+M
menu, Super+K shortcut cheat sheet, Super+B browser, Super+E files,
Super+C editor, Super+Q close window, Super+L lock.

## Links

- Web, download, checksum, changelog: https://kacmar.online/tucniak
- Repository: https://github.com/matusfm/tucniak
- ISO files: https://files.kacmar.online/tucniak/
- Changelog: `CHANGELOG.md` in this repo is the single source;
  Slovak and English copies are in the installed system at
  `/usr/share/tucniak/CHANGELOG.md` and `CHANGELOG.en.md`
- Help, known issues, LUKS recovery, broken update: `docs/help.md`
