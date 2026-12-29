# tucniaK. help and known issues

This page collects the practical answers that do not fit on the download
page: hardware requirements, what to do when an update breaks, how to
protect an encrypted disk against a forgotten passphrase, and the known
issues of the current release (1.5.3). The Slovak page is
https://kacmar.online/tucniak, the English page is
https://kacmar.online/tucniak/en. For questions, join #tucniak on
Libera.Chat (English) or on irc.kacmar.online (Slovak), or open an issue
at https://github.com/matusfm/tucniak/issues. See also `SUPPORT.md` and
`SECURITY.md` in this repository.

## Hardware requirements

- 64-bit x86 computer (amd64). There is no ARM or 32-bit build.
- 4 GB RAM minimum, 8 GB recommended. The live system runs from RAM, so
  more memory also makes trying it from USB smoother.
- 25 GB free disk space minimum for an installation, more if you keep
  snapshots, Flatpak apps or large files. The ISO itself is about
  3.3 GB; the USB stick for it needs at least 8 GB.
- UEFI or legacy BIOS both boot. Secure Boot is supported through the
  signed Debian shim; you do not have to turn it off.
- Graphics that work with the free drivers in Debian 13 (Intel, AMD and
  most virtual machines) work out of the box. NVIDIA cards run on the
  free nouveau driver by default; the proprietary driver is offered in
  the Setup menu when the hardware is detected. With Secure Boot on, a
  proprietary kernel module must be signed through MOK enrolment or the
  machine will refuse to load it, so follow the prompts and reboot when
  asked.
- Wifi and ethernet firmware from Debian non-free-firmware is included.
  Very new hardware may need a newer kernel than Debian 13 stable ships.
- In a virtual machine give it at least 2 vCPU, 4 GB RAM, a 25 GB disk,
  UEFI firmware and virtio graphics.

Testing so far covers a small number of physical laptops and virtual
machines. NVIDIA and AMD discrete graphics, HiDPI scaling, multi-monitor
setups beyond basic kanshi profiles and dual boot on a shared EFI system
partition are not covered by regular testing yet; reports are welcome.

## Installing, dual boot and encryption

The installer (Calamares) offers an encrypted disk (LUKS) and it is
recommended, especially on laptops. Read the passphrase warning below
before you choose one.

Dual boot with Windows or another Linux works when each system has its
own partition. Two cautions:

- Secure Boot in tucniaK. uses the Debian shim and the EFI directory
  named `debian`, which the signed Debian GRUB requires. A real Debian
  installed on the same EFI system partition can collide with that
  directory.
- If Windows uses BitLocker, suspend it or keep the recovery key ready
  before resizing partitions, and turn off Windows fast startup so the
  NTFS partition is fully closed.

## LUKS: passphrase, recovery key and header backup

An encrypted disk has no back door. If you forget the passphrase, or the
LUKS header at the start of the partition is damaged, the data is gone.
Three things protect you, and it is worth doing the first two right
after installation.

### Choose a passphrase you can type at boot

GRUB asks for the passphrase before the system starts, with a US
keyboard layout. A passphrase with digits or symbols typed on a Slovak
(or other national) keyboard during installation may not be typeable at
that prompt, because the keys produce different characters. A passphrase
of letters without diacritics is recommended. If you are already locked
out by this, try typing the passphrase as if the keyboard were US: for
example the digit row and punctuation move around between layouts.

### Add a recovery passphrase in a second key slot

tucniaK. has a built-in tool for this: `tucniak-luks-recovery`, also
in Settings under Privacy and security and in the Super+M menu. It
generates a recovery key, adds it to another slot of every LUKS
partition including swap, backs up the headers, and verifies the key.
The first-boot wizard offers it after an encrypted install. Details
are in `docs/luks-recovery.md`. The manual way:

LUKS supports several passphrases for the same disk. Add a second,
long recovery passphrase and store it on paper or in a password manager
outside the encrypted disk:

```sh
# Find the encrypted partition first (TYPE=crypto_LUKS)
lsblk -f
sudo cryptsetup luksAddKey /dev/sdXN
```

Replace `/dev/sdXN` with your encrypted partition. It asks for the
current passphrase, then for the new one. Check which slots are in use
with `sudo cryptsetup luksDump /dev/sdXN`. Test the recovery passphrase
at the next reboot before you rely on it.

### Back up the LUKS header

A header backup lets you recover from header damage (a stray write at
the start of the partition). Keep the backup file outside the encrypted
disk, because it contains key material protected by your passphrase:

```sh
sudo cryptsetup luksHeaderBackup /dev/sdXN \
  --header-backup-file ~/luks-header-backup.img
```

Copy that file to another device. Restore, only if the header is really
damaged, with `cryptsetup luksHeaderRestore`. A header backup does not
help with a forgotten passphrase; the recovery passphrase above is for
that.

## When an update breaks

Updates arrive as normal apt packages, and the top bar badge only
offers them; nothing installs itself. If an update goes wrong:

1. Do not turn the machine off in the middle of apt or dpkg work. Let it
   finish or fail on its own first.
2. If apt stopped with an error, run in a terminal:

   ```sh
   sudo dpkg --configure -a
   sudo apt --fix-broken install
   sudo apt update && sudo apt full-upgrade
   ```

3. If the desktop does not start but the machine boots, switch to a text
   console with Ctrl+Alt+F3, log in, and run the same commands. Check
   `journalctl -b -p err` for the failing service.
4. Config migration during a tucniaK. package update backs up every
   overwritten user file to `~/config-backups/` before writing, so a
   desktop setting that changed unexpectedly can be restored from there.
5. If the machine does not boot at all, boot the tucniaK. live USB,
   unlock the disk if it is encrypted, mount the installed system and
   repair it in a chroot, or at least copy your files off before
   reinstalling. Your home directory is separate from the system
   configs, and reinstalling does not have to mean losing data if you
   back it up first.

Pre-update snapshots exist only on installations where Btrfs and
snapper were set up; the default installation is ext4 without
snapshots, so the steps above and a backup of your home directory are
the safety net. A backup you have never restored is a hope, not a
backup: keep one copy of important files outside the machine.

## Known issues in 1.5.3

- The Dictation entry in the dock and the Backup indicator in the top
  bar are placeholders: Voxtype (dictation) and Pika Backup are not
  installed and not decided yet. The entries are in place, the tools
  behind them are not part of the release.
- The 27 European languages cover the menu, welcome screen, cheat
  sheet, first boot wizard, locale and keyboard. Parts of the desktop
  itself (some bar and dock labels, notifications, lock screen) are
  still Slovak, and translations other than Slovak and English have not
  been checked by native speakers. Corrections are welcome.
- The light theme does not cover every application yet; some Qt apps,
  notifications and the lock screen can stay dark.
- There are three workspaces (Super+1 to Super+3), not five.
- No mail client, calendar or music player is installed by default.
  They are one apK.y or menu install away; the default set stays light
  on purpose.
- The Print key opens screenshot annotation (Satty), it is not a plain
  screenshot. Shift+Print does OCR/QR capture.
- The SSH server is off after installation and is turned on from the
  Setup menu. The firewall allows SSH only over Tailscale.
- Secure Boot uses the EFI directory `debian`; see the dual boot note
  above.
- Older ISO downloads are removed when a new release replaces them.
  Only the current ISO and, for DistroWatch, 1.2 stay online. Existing
  installations update through the apt repository and do not need the
  old ISO.
- The bootstrap command that adds the apt repository to pre-1.5
  installations is a `curl | sudo sh` one-liner. The signing key
  fingerprint is published on the website and in this repository
  (`tucniak-public.asc`), so you can verify what you added afterwards
  with `apt-key`/`gpg` against fingerprint
  `918A 895A 0220 E14C CE3D 79B5 CE7F 41BD 2216 B315`.

## Getting help

- IRC: #tucniak on Libera.Chat (English), #tucniak on
  irc.kacmar.online (Slovak).
- Issues: https://github.com/matusfm/tucniak/issues, with the version,
  live USB or installed, hardware (graphics and wifi) and what you did.
- Security problems: see `SECURITY.md`, please do not open a public
  issue first.
