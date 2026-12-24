<p align="center">
  <img src="assets/tucniaK-logo-final.png" alt="tucniaK. logo" width="220">
</p>

# tucniaK.

Debian 13 stable with Hyprland, put together as a building kit for people
who know Debian and want a modern tiling desktop without moving to Arch
or sid. 27 European languages from the first boot: you pick the language in
the wizard, along with locale, keyboard and timezone.

It is a live distribution: try it from a USB stick without installing
and without writing to your disk, install it with Calamares if you like
it, or try it in a virtual machine.

Web and ISO download: https://kacmar.online/tucniak
GitHub: https://github.com/matusfm/tucniak
IRC: #tucniak on Libera.Chat (irc.libera.chat) in English, and #tucniak on irc.kacmar.online in Slovak, if you want a little time machine.
AI agents and automation: exact installation steps are in `AGENTS.md`.

![tucniaK. desktop](assets/tucniaK-desktop-final.png)

![tucniaK. menu](assets/tucniaK-1.2-menu.png)

## What is inside

- Debian 13 (trixie) including contrib, non-free and non-free-firmware,
  wifi and microcode firmware, Hyprland from trixie-backports
- Top bar (waybar) with the penguin as the menu button, workspaces,
  a caffeine toggle before the date showing on or off, clock and icon
  modules: wifi, volume, CPU, RAM, updates, bluetooth, battery,
  brightness and power
- Bottom dock and a full Omarchy and Armbian style category menu
  (Apps, Learn, Trigger, Style, Setup, Install including packages,
  web apps, AI agents, gaming and Docker, Remove, Update, System),
  searchable by typing, in 27 European languages, Super+M
- Brave Origin as the default browser, VSCodium, neovim, foot terminal,
  Thunar file manager, fuzzel launcher, swaync notifications, awww
  wallpapers, pwvucontrol volume. Deliberately no LibreOffice,
  to keep the system light; it is one menu click away.
- apK.y shop: curated catalogue, individual app choice, a category
  never installs as a whole, European services and all APT packages,
  simulation and confirmation before install, system tools for updates,
  printer and scanner, firmware, backup, Windows migration, codecs,
  fonts and fingerprint
- 27 European languages: language choice at first boot and in Setup,
  menu, welcome and cheat sheet in the chosen language
- Optional European services bundle: Vivaldi, Proton, Tuta, Collabora
  Office, Organic Maps, Element, Joplin, Mullvad VPN, DeepL, Mistral
  Le Chat, Qobuz, Deezer, Mastodon, PeerTube and more, installed only
  on click, service by service
- 8 themes, ufw firewall on from the first boot, encrypted disk by
  default in the installer, no-trace mode in the boot menu, Tor Browser
  as an optional app, clipboard cleared on lock
- greetd with tuigreet, hyprlock (Super+L, lock after 5 minutes idle),
  hypridle, screenshots (Print, Super+Shift+S), clipboard history
  (Super+Shift+V), polkit agent, gnome-keyring
- Bluetooth, GUI network and sound settings, media keys, PDF, images
  and archives, Papirus icons, Bibata cursor, fastfetch
- Plymouth boot splash with the logo and ten wallpapers, Mätové bodky
  by default
- Calamares installer with its own branding

## Keyboard shortcuts

| Shortcut | Action |
| --- | --- |
| Super+Return | terminal (foot) |
| Super+Space | app launcher (fuzzel) |
| Super+M | tucniaK. menu |
| Super+K | shortcut cheat sheet |
| Super+B | browser (Brave Origin) |
| Super+E | file manager (Thunar) |
| Super+C | VSCodium |
| Super+Q | close window |
| Super+F | fullscreen |
| Super+V | floating window |
| Super+L | lock screen |
| Super+1 to 5 | workspace |
| Super+Shift+1 to 5 | move window to workspace |
| Double-click desktop | wallpaper picker, like Omarchy |
| Print | screenshot of the whole screen |
| Super+Shift+S | screenshot of a selection |
| Super+Shift+V | clipboard history |

## Download

The current release is 1.4 (24 December 2026): the apK.y shop with
individual app choice, system tools, 27 European languages and an
optional European services bundle. The release page and
checksum are at https://kacmar.online/tucniak
ISO: https://files.kacmar.online/tucniak/tucniaK-1.4-amd64.iso
(3,312,156,672 bytes, about 3.1 GB)
SHA256: `cf9b83cb8dd1ba81cbc6d6a993dc75647a6ca5ba201c7ee5cf2b7a366589947f`
Checksum file, GPG signature and torrent are next to the ISO:
`tucniaK-1.4-amd64.iso.sha256`, `tucniaK-1.4-amd64.iso.asc` and
`tucniaK-1.4-amd64.iso.torrent` in
https://files.kacmar.online/tucniak/
Magnet: `magnet:?xt=urn:btih:bd2d4bc6c5beb31b804f61d4e1ed379c20032da7&dn=tucniaK-1.4-amd64.iso`
Write it to USB with balenaEtcher, Ventoy or `dd`, boot it live without
installing, and install from the installer icon in the dock (Calamares also starts by itself in the live system; click Exit / Zrušiť to just try it, live lock password is tucniak). Verify the
ISO signature with the public key `tucniak-public.asc` in this
repository, fingerprint
`918A 895A 0220 E14C CE3D 79B5 CE7F 41BD 2216 B315`.
An existing 1.0 installation is updated by `./tucniak-update.sh`
(run `--dry-run` first). The exact procedure for humans and AI agents
is in `AGENTS.md`.

## Repository layout

- `iso/config/` is the complete live-build configuration the ISO is
  built from: package lists, hooks, Calamares branding, greetd and the
  skel with desktop configs (Hyprland, waybar, dock, menu, themes,
  wallpapers). The prototype VM configs and the ISO skel are the same
  source, so what runs in the prototype goes into the ISO.
- `build.sh` builds the ISO on Debian with live-build installed.
- `assets/` logo, screenshots and the logo script.
- `CHANGELOG.md` changes between versions; the changelog is also in
  the installed system at `/usr/share/tucniak/CHANGELOG.md`.

## Building the ISO

You need Debian 13, root and the `live-build` package. Some packages
are not in Debian and live-build takes them as local .deb files from
`iso/config/packages.chroot/`, so they are not in the repository
(they are large and downloadable):

- `brave-origin_amd64.deb` and `brave-keyring_all.deb` from the Brave
  apt repository (address in `iso/config/archives/brave.list.chroot`)
- `codium_amd64.deb` from the VSCodium apt repository
  (address in `iso/config/archives/vscodium.list.chroot`)
- `awww_amd64.deb` and `pwvucontrol_amd64.deb`, built from source;
  `tailscale_amd64.deb` from the Tailscale apt repository (address in
  `iso/config/archives/tailscale.list.chroot`)
  (not in Debian)

Mind the suffix: live-build silently skips local packages without the
`_amd64.deb` or `_all.deb` suffix, and they are then missing in the ISO.

Then:

```sh
sudo ./build.sh 1.4
```

The script checks the .deb packages, runs `lb build` in `iso/` and
renames the result to `tucniaK-<version>-amd64.iso` with a SHA256
checksum.

## Versions

- 1.4 was released on 24 December 2026: apK.y shop and system tools,
  signed catalogue shared with the menu and the text apK.y, voxtype
  local dictation as an optional item.
- 1.3 was released on 23 December 2026: 27 European languages,
  optional European services bundle, installer timezone by language,
  weather in the top bar, calculator, clock, archives and torrent
  client, LUKS install and boot verified in a virtual machine.
- 1.2 was released on 21 December 2026: Super menu with
  categories and icons, Super alone opens the menu, fastfetch logo,
  hardware detection, thinkfan, mpv and imv, low battery warnings,
  optional bundles and Halloy IRC with preset channels.
- 1.1.2 was released on 21 December 2026: fixes GRUB not booting
  after installation, fully navy installer slideshow, graphical wifi
  picker, Tailscale and SSH server preinstalled.
- 1.1.1 was released on 21 December 2026: fixes the Calamares install
  crash found on physical hardware, installer autostart and dock icon,
  dark Calamares, tucniaK. boot menu, Mint dots wallpaper in the live
  system, no screen lock during installation, live lock password tucniak.
- 1.1 was released on 20 December 2026: Brave Origin, Thunar, foot,
  VSCodium, fuzzel, swaync, icon bar, full menu, English and security
  features. Changes are tracked in `CHANGELOG.md`.
- 1.0 was released on 19 December 2026.

## Author

Author: Matúš Kačmár, https://kacmar.online

## License

tucniaK. is put together from Debian and free software; every package
has its own license. The configs and scripts in this repository can be
used and modified freely.
