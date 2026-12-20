# AGENTS.md: Installing tucniaK.

Instructions for AI agents (and humans) asked to install tucniaK. from
https://github.com/matusfm/tucniak or https://kacmar.online/tucniak

tucniaK. is a live Linux distribution: Debian 13 stable + Hyprland,
Slovak and English. It can be tried live from USB without installing,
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

Current release: 1.1 (20 December 2026). Version 1.0 stays downloadable
for a few more days at the same place. Always check
https://kacmar.online/tucniak for the current version, size and SHA256
before downloading.

```sh
curl -LO https://files.kacmar.online/tucniak/tucniaK-1.1-amd64.iso
curl -LO https://files.kacmar.online/tucniak/tucniaK-1.1-amd64.iso.sha256
sha256sum -c tucniaK-1.1-amd64.iso.sha256
```

Expected SHA256 for 1.1:
`5c35694566c7707292eac72dd74b40334e2fa7206961e20a6696840d74aaeb63`
ISO size: 3 155 410 944 bytes (about 3.0 GB).
Previous release 1.0 (19 December 2026), still downloadable for a few
more days: https://files.kacmar.online/tucniak/tucniaK-1.0-amd64.iso
SHA256 `8a5fe281be788f47872fc906939733a448b89aeb798911db67a233c398afca9d`.

GPG signature (the `.asc` file is published next to the ISO):

```sh
curl -LO https://files.kacmar.online/tucniak/tucniaK-1.1-amd64.iso.asc
curl -LO https://files.kacmar.online/tucniak/tucniak-public.asc
gpg --import tucniak-public.asc
gpg --fingerprint tucniak@kacmar.online
gpg --verify tucniaK-1.1-amd64.iso.asc tucniaK-1.1-amd64.iso
```

The fingerprint must be
`918A 895A 0220 E14C CE3D 79B5 CE7F 41BD 2216 B315`
(key `tucniaK <tucniak@kacmar.online>`; the same public key is in this
repository as `tucniak-public.asc`). A warning that the key is not
certified with a trusted signature is normal on first import; the
fingerprint match is what matters. The signature must say Good signature.

A torrent with a web seed is published next to the ISO as
`tucniaK-1.1-amd64.iso.torrent`:
https://files.kacmar.online/tucniak/tucniaK-1.1-amd64.iso.torrent
Magnet: `magnet:?xt=urn:btih:23168d410d15ffe3cd8af9d59614d2e9ba6a755a&dn=tucniaK-1.1-amd64.iso`

### Write to USB

Confirm the USB device with the user first (`lsblk`, check size/model).
Writing destroys everything on that device.

```sh
lsblk
sudo dd if=tucniaK-1.1-amd64.iso of=/dev/sdX bs=4M status=progress conv=fsync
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
5. In Calamares choose language (Slovenčina / English), keyboard,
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
  -cdrom tucniaK-1.1-amd64.iso -boot d
```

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
sudo ./build.sh 1.1
```

This runs `lb build` in `iso/` and produces
`tucniaK-1.1-amd64.iso` plus a `.sha256` file in the repository root.
Boot-test the ISO in a VM before writing it to USB.

## Option C: Configs on an existing Debian / update 1.0 to 1.1

`tucniak-update.sh` in this repository brings the 1.1 menu, themes,
icons and configs to an existing tucniaK. 1.0 installation without
reinstalling. It backs up every overwritten file to
`~/config-backups/`, is idempotent, and never overwrites user menu
items or the chosen wallpaper.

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

## What is inside (1.1)

- Debian 13 stable, Hyprland from trixie-backports, greetd + tuigreet
- Brave Origin browser, Thunar file manager, foot terminal, VSCodium,
  neovim, fuzzel launcher, swaync notifications, awww wallpapers,
  pwvucontrol volume
- Waybar top bar with penguin menu button and icon modules (wifi,
  volume, CPU, RAM, updates, bluetooth, battery, brightness), bottom dock
- Omarchy/Armbian-style menu (Super+M): Apps, Learn, Trigger, Style,
  Setup, Install (packages, web apps, AI agents, gaming, Docker),
  Remove, Update, System; searchable, Slovak and English
- 8 themes, 10 wallpapers, Plymouth splash, hyprlock/hypridle,
  screenshots, clipboard history (cleared on lock), night light
- Slovak and English: language choice in the first-boot wizard and in
  Setup, locale, keyboard and menu switch together
- Security: ufw firewall on by default, encrypted disk offered by
  default in the installer, no-trace live boot option, Tor Browser as
  an optional install from the menu
- Deliberately no LibreOffice and no mpv, to stay light; both are one
  menu install away

Key shortcuts: Super+Return terminal, Super+Space launcher, Super+M
menu, Super+K shortcut cheat sheet, Super+B browser, Super+E files,
Super+C editor, Super+Q close window, Super+L lock.

## Links

- Web, download, checksum, changelog: https://kacmar.online/tucniak
- Repository: https://github.com/matusfm/tucniak
- ISO files: https://files.kacmar.online/tucniak/
- Changelog: `CHANGELOG.md` in this repo, `/usr/share/tucniak/CHANGELOG.md`
  in the installed system
