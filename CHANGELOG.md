# tucniaK. changes

This file is the single source of the changelog. The copy installed in
the system at `/usr/share/tucniak/CHANGELOG.en.md` is generated from it
at package build time, the Slovak `/usr/share/tucniak/CHANGELOG.md`
mirrors it section by section, and the website changelog and GitHub
release notes are taken from it. Edit here first, then mirror.

## 1.6.1 (1 January 2027)

Fix release with a new ISO, no new features. The 1.6 ISO could not
finish an installation: the installer mount configuration dropped
the Debian extra mounts, so the target system had no /proc and the
bootloader step failed. 1.6.1 restores them. Existing 1.6 installs
are not affected and update through apt as usual.

- Installer fix: the Calamares mount configuration again carries
  the Debian extra mounts for /proc, /sys, /dev, /run and EFI
  variables beside the btrfs subvolume layout, so the bootloader
  installs and the installed system boots.
- License housekeeping: SPDX headers in the own scripts and apps,
  copyright years updated, and the package now ships
  `/usr/share/doc/tucniak/copyright` with the MIT license.

## 1.6 (1 January 2027)

- tucniaK. 1.6 joins the two projects into one: tucniaciK. is
  tucniaK. without a GUI, and apps made for tucniaciK. also land
  in the full tucniaK. The prompt eye below comes from that merger.
- Mullvad Browser joins Brave Origin as the second browser; Brave
  Origin stays the default. Geary is the mail app, Bitwarden
  replaces KeePassXC for passwords (existing KeePassXC data is
  not deleted), Aeri plays music without an account or ads, and
  Signal is in the dock.
- The terminal prompt becomes the living eye from tucniaciK.:
  `|°>` with a white pipe, a breathing mint eye and a pink beak,
  no dollar sign. The eye breathes red after a failed command,
  pulses pink in the top right corner while a long command runs,
  sits still in the corner while a command waits for input, blinks
  once when a long command finishes, and breathes orange when the
  disk is nearly full or the battery is low and not charging. It
  never draws over full-screen programs. `TUCNIAK_PROMPT=still`
  keeps the eye without animation, `TUCNIAK_PROMPT=plain` gives a
  plain `|>`, and `NO_COLOR` turns colours off. Existing installs
  get the prompt through the usual config migration; removing the
  prompt line from `.bash_aliases` afterwards is respected.
- Fastfetch keys take the mint colour of the eye; the tucniaK.
  logo and modules stay as they are.

## 1.5.6 (30 December 2026)

Package-only update, no new ISO. The current ISO stays 1.5.3; a
fresh 1.5.3 install pulls this package on its first update.

- Colour themes replace the dark and light switch. Right
  double-click on the desktop opens a carousel of ten themes:
  tucniaK. in its own navy, mint and ice white stays the default,
  joined by Tokyo Night, Catppuccin, Gruvbox, Nord, Everforest,
  Rosé Pine, Matte Black, Hackerman and the light Flexoki Light.
  A theme recolours the bar, dock, menu, terminal, notifications,
  lock screen and GTK apps, and each theme sets its own default wallpaper. The tucniaK.
  theme keeps its 23 wallpapers, the other themes get one
  generated wallpaper each in the spirit of the palette.
- Nastavenia (Settings) gains a complete Bluetooth panel: scan for
  devices, pair with the pairing code shown right in the window,
  connect, disconnect, trust and forget devices, without leaving
  the settings app for a terminal.

## 1.5.5 (30 December 2026)

Package-only fix update, no new ISO. The current ISO stays 1.5.3; a
fresh 1.5.3 install pulls this package on its first update.

- Fixes the 1.5.4 update failing on existing installs: the package
  shipped `/etc/greetd/config.toml`, a file owned by the greetd
  package, and dpkg refused to overwrite it, so the update stopped
  with an error. The greetd config now ships inside the package
  under `/usr/share/tucniak/greetd/` and is installed by the package
  postinst, keeping a backup of the previous config as
  `/etc/greetd/config.toml.tucniak-backup`. The live-session
  autologin section from the ISO tree is stripped and never lands
  on an installed system. If your 1.5.4 update failed this way, run
  `sudo dpkg --configure -a` once to finish the interrupted
  packages, then update again; do not force-overwrite.
- A build guard now fails the package build if it ever ships
  `/etc/greetd/config.toml` or a live autologin section again.

## 1.5.4 (29 December 2026)

Package-only fix update, no new ISO. The current ISO stays 1.5.3; a
fresh 1.5.3 install pulls this package on its first update. Fixes
from the 29 December 2026 audit.

- New Nastavenia (Settings) app, stage 1: one window with 18
  sections, search, live status panels and wrappers around the
  existing tools, in Slovak and English. It has its own icon in the
  dock and a menu entry; existing installs get the dock icon through
  the update migration, once, so removing it later is respected.
- LUKS recovery: the new `tucniak-luks-recovery` tool creates a
  recovery key in a second LUKS slot and a header backup, the
  first-boot wizard offers it on encrypted installs, and it is in
  Nastavenia (Privacy and security) and the menu. The key is letters
  and dashes only, so it can be typed in GRUB with a US layout.
- The update package now delivers the whole system tree (configs,
  scripts, icons, apK.y, Nastavenia, snapshot scripts, greetd and
  Plymouth configs) except the Calamares installer and live-session
  files. Before, part of the tree never reached existing installs,
  including an apt snapshot hook whose script was missing. Package
  dependencies now match what the delivered files need.
- Config migration protects user edits with a three-way check: a
  config you changed is kept, the new shipped version is saved next
  to it as `<file>.tucniak-new`, and everything overwritten, kept,
  added or failed is listed in a manifest, the migration log and a
  desktop notification. A failed migration for one user no longer
  blocks dpkg or apt.
- App categories never install a whole bundle: the menu categories
  open apK.y to pick apps one by one, and the remaining direct
  installs (European services, Docker, Steam, Tor Browser, AI
  agents, firmware, hardware drivers, the IRC client) show a
  simulation and ask for confirmation first.
- Caffeine tells the truth: it is a state file now, not "hypridle is
  not running", and a crashed hypridle is restarted instead of
  silently leaving the screen unlocked forever.
- The apt repository Release file carries Valid-Until (90 days), so
  apt refuses a stale replayed repository.
- Btrfs is not the installer default: the sources are back to ext4
  as the default filesystem until snapshots pass a VM prototype with
  a broken update and a rollback. This reaches the ISO only at the
  next major release; the 1.5.3 ISO already installs ext4 by
  default. Choosing Btrfs manually in the installer still sets up
  the subvolume layout and snapper snapshots before updates, and
  snapper and btrfs-progs are now in the package list and the update
  package dependencies.
- Aeri (music without an account or ads) is pinned in the ISO
  sources with a verified checksum, but the package does not deliver
  it yet, so existing installs do not get a dead launcher. It arrives
  with the next ISO.
- Documentation: new `docs/help.md` with hardware requirements, help
  and known issues, LUKS recovery and what to do when an update
  breaks. New `SECURITY.md` and `SUPPORT.md`. README and AGENTS.md
  corrected where they still described the old bottom dock, five
  workspaces and the 1.4 state, and the versions list now includes
  the package-only 1.5.1 and 1.5.2. ISO source version strings are
  synced to 1.5.3.
- Changelog unified to one source (this file) with the Slovak system
  copy mirroring it; the 1.5 entry no longer claims Vicinae, Voxtype
  and Pika Backup shipped, they are not part of the release.

## 1.5.3 (28 December 2026)

- Fix release with both a new ISO and an update package, an exception to the package-only minor rule, because these faults happen during installation and a package alone cannot help a fresh install. No new features.

- Installer fix: removing Calamares no longer removes KDE Connect and the tucniak package with it. kio6, kded6 and kwallet6 stay installed because kdeconnect hard-depends on them; the 1.5 note claiming only Calamares needed them was wrong.
- Secure Boot: the installed system now always gets shim and the signed Debian GRUB, even when installed with Secure Boot off, so turning Secure Boot on later still boots. Secure Boot uses the Debian shim and the EFI directory debian, which the signed Debian GRUB requires; dual boot with a real Debian on the same ESP can collide.
- SSH server stays off after installation, as decided in 1.5, and is turned on from the Settings menu. The installer no longer enables it behind the user's back. The firewall allows SSH only over Tailscale.
- Fixed fresh offline installs: the dock and the default Polárna žiara wallpaper work right after installation, without waiting for the first update. The installer corrupted dock.json while removing its own icon, and some files in the ISO could ship with mode 660, unreadable for the user. The ISO build now fails loudly if any shipped file is unreadable.
- No-trace mode no longer auto-opens the installer and no longer automounts plugged-in USB drives read-write. The menu text now says plainly what the mode does not do: it does not encrypt network traffic, does not turn on Tor, does not wipe RAM at shutdown, and does not hide traces on the network, at your internet provider, or in the computer firmware.

- The installer icon no longer stays in the dock after installation, and the update migration removes it from existing installs too.
- LUKS passphrase warning in the live session, the installer slideshow, the changelog and on the page: a passphrase with digits or symbols typed on a Slovak keyboard may not be typeable in GRUB, which uses a US layout. A passphrase of letters without diacritics is recommended.
- The fastfetch penguin feet are symmetric now.

## 1.5.2 (26 December 2026)

- Package-only update, no new ISO. The dock moves to a vertical bar on the left, always visible with no autohide and no animations, sharing one frame with the top bar. Both bars are 44 px, the tucniaK. logo sits at the top of the left bar and opens the menu, workspaces start at the left of the top bar. The app set is unchanged.
- New foot terminal icon: the underscore cursor first on the left, then the footprint in the shape of the original foot logo, in navy and mint with a mint frame.
- Network activity triangles before the power button in the top bar: upload above, download below, mint when active, dim when idle, red when the connection is lost. The tooltip shows the interface and the speeds.
- The top bar date shows only the date, no abbreviated weekday.
- Every new foot terminal runs fastfetch once, then checks for pending updates and prints a hint with the upgrade command. Nothing installs automatically, the choice stays with the user. Disable with TUCNIAK_NO_FASTFETCH=1, or only the update check with TUCNIAK_NO_UPDATE_CHECK=1.

## 1.5.1 (25 December 2026)

- Package-only fix, no new ISO. The 1.5 package shipped some files with mode 660, so normal users could not read parts of skel, the dock icons, wallpapers and menu translations, and config migration stopped at the first unreadable file while apt still reported success. The package build now makes every shipped file readable with chmod a+rX and fails if any file is still unreadable. Migration continues past a single bad file, reports every failed file and exits nonzero, and the package postinst no longer hides migration errors.

## 1.5 (25 December 2026)

- Polárna žiara (northern lights) is the default wallpaper from 1.5, on the desktop and the lock screen. Existing installs keep their chosen wallpaper.
- Two themes only, dark and light, no others. Right double-click on the empty desktop opens a theme carousel like the wallpaper one: arrows or a click switch between Tmavá (dark, navy and mint) and Svetlá (light, the same palette flipped to light contrasting colours), the top bar, dock, menu and terminal preview live, Enter saves, Esc restores. The six extra menu themes that called a missing script are gone.
- Final two wallpapers chosen from proposals: Jazero (lake) and Cesta (road), in the double-click carousel and the Style menu. Twenty-three wallpapers in total, the set is closed.

- Two more wallpapers chosen from proposals: Oblúky (arcs) and Lomy (facets), in the double-click carousel and the Style menu. Twenty-one wallpapers in total.
- Three more wallpapers chosen from proposals: Maják (lighthouse), Les v hmle (forest in fog) and Ľadovec a mesiac (glacier and moon), in the double-click carousel and the Style menu. Nineteen wallpapers in total.

- Four more wallpapers chosen from proposals: Polárna žiara (northern lights), Hory a slnko (mountains and sun), Stopy v snehu (footprints in snow) and Signál (signal), in the double-click carousel and the Style menu. Sixteen wallpapers in total.
- Two new wallpapers chosen from proposals: Mätové vlny (mint waves) and Tučniak na ľade (penguin on ice), in the double-click carousel and the Style menu. Twelve wallpapers in total.

- Update package and repository: the `tucniak` package (1.5) carries the desktop configs, scripts, icons and apK.y and depends on the killer default apps. It is served from the signed apt repository at files.kacmar.online/tucniak/apt, so existing installs get new versions through apt and the top bar updates badge instead of a new ISO. Installing a new version migrates user configs and preserves wallpaper, language, user menu items, display scale and theme. Existing installs before 1.5 add the repository once with the bootstrap command on the tucniaK. page.
- The wallpaper carousel opens visibly again on double-click. python3-gi-cairo is now an explicit package, because the consistency audit removed Loupe and its orphaned dependencies took the Cairo converter with them, so the picker opened as an invisible layer that blocked the desktop. Clicking outside the carousel now cancels it, and picker errors go to a runtime log instead of vanishing.
- The top bar updates badge refreshes every 60 seconds and immediately after every apt install, upgrade or update, through an apt hook that signals Waybar. It previously refreshed only once an hour, so the count stayed stale after updating.
- The LocalSend dock icon keeps the original logo shape, recoloured in shades of tucniaK. navy and mint to match the other dock icons.
- The foot terminal opens with a larger default font, JetBrains Mono 14 instead of 11.
- Dock cleanup: the Phone pin is now LocalSend with its normal icon and name, Backup is no longer pinned in the dock (the backup feature stays in the menu and the top bar indicator), the KeePassXC dock icon keeps its shape in tucniaK. colours, navy and mint, and the Brave Origin lion stays the typical lion, recoloured navy and mint.
- Thunar gets a dock icon in tucniaK. colours, a mint and white folder inside a mint rounded square on navy, matching the foot and VSCodium icons. Every dock icon now shows its app name on hover.
- VSCodium gets a dock icon in tucniaK. colours, mint and white code brackets inside a mint rounded square on navy, matching the foot icon.
- The foot terminal gets its own dock icon in tucniaK. colours: a bare footprint like the original foot logo inside a mint rounded square on navy, with the underscore cursor in the bottom right corner.
- Killer default apps: Satty annotation on Print and OCR/QR capture on Shift+Print, fuzzel launcher, LocalSend and KDE Connect as one Phone feature, KeePassXC-full, EasyEffects microphone preset, OpenSnitch with a pre-seeded allowlist, and Piper read-aloud with the voice downloaded on demand. LocalSend, KeePassXC and Dictation are pinned in the dock. Dictation, phone, backup, microphone and firewall show as status indicators in the top bar hover group, active ones stay visible. Vicinae, Voxtype and Pika Backup are not part of the 1.5 release: the Dictation and Backup entries and indicators are in place, but Voxtype and Pika are not installed and whether to adopt them is still to be decided, and Vicinae is only planned, with fuzzel as the shipped launcher. An earlier wording of this note wrongly listed all three as shipped default apps.
- Consistency audit fixed end to end: menu on Super+M only, default apps Thunar, imv, Evince and Mousepad including PDF, text and archives, Loupe, Seahorse, notification-daemon, htop and vim-tiny removed, settings in one place in the menu with duplicates hidden from the launcher, the clock runs in a single copy, three workspaces everywhere, emoji and night light shortcuts work, logout only from the System menu, kanshi is the single source for displays, the theme is also written to gsettings, the SSH server is off by default and enabled from the Setup menu, ModemManager and avahi are off by default, portals have a portals.conf, screenshots go to Obrázky/Snímky and recordings to Videá, indicators use icons in the bar style.
- macOS-inspired touches Omarchy does not have: Quick Look with space in Thunar (images, PDF first page and text without opening the app), hot corners (top left menu, top right lock, bottom corners switch workspace), Mission Control overview of workspaces and windows on Super+Tab or F3, a screenshot thumbnail in the corner with Open and Edit, and three-finger touchpad gestures (horizontal switches workspace, up opens the overview).
- Hover indicators in the top bar before the date, like Omarchy: caffeine, do not disturb, night light and screen recording. Active ones stay visible, inactive ones reveal when the mouse passes over them, clicking toggles. They use the same mechanisms as the Toggle and Trigger menus, no duplicates. Night light now works through a Hyprland screen shader, the menu entry previously called a missing script.
- The tray icons on the right hide in a hover drawer, network, sound, battery and power stay visible. Battery level is in the bar.
- Left side of the top bar is just the penguin logo and three workspaces, no tucniaK. wordmark.
- The colon in the top bar clock blinks half a second visible and half a second invisible, one blink per second. Date stays mint, time stays white, the weekday follows the chosen language.

- Double-clicking the empty desktop opens the wallpaper picker, like Omarchy: a carousel of the ten wallpaper images, not a text list. Arrow keys, mouse wheel or a click move the carousel and the wallpaper previews live behind it, Enter or a click on the centre image confirms and saves the choice across restarts, Esc brings the original wallpaper back. Clicks in windows, the top bar and the dock behave as before.
- Plasma System Settings no longer shows in the menu or the launcher. It arrived as a dependency, has no modules in tucniaK. and opened empty with "no items match the search". The menu now respects OnlyShowIn/NotShowIn and hides the Plasma settings entries; real setup stays in the Setup menu.
- KDE/Plasma leftovers audited end to end. The chain was Calamares, which needs kio6 through libkf6parts6, and kio6 recommends systemsettings, which recommends the Plasma activities daemon. systemsettings, plasma-activities-bin and kactivitymanagerd are now blocked by apt pins in the image build and on the installed system, purged in the build hook, and removed by the installer together with kio6, kded6 and kwallet6, which only Calamares needed. The KDE Frameworks libraries Calamares and apK.y rely on stay.
- The menu opens with Super+M only. Pressing Super alone no longer opens it.
- Top bar clock: the date is mint, the time is white like the weather. The weekday now follows the chosen language, the Waybar clock locale is set explicitly and updated by the language switcher, it no longer stays in English.
- Top bar text is two sizes larger.

## 1.4 (24 December 2026)

- apK.y shop integrated: curated catalogue with individual app choice (a category never installs as a whole), European services, all APT packages, installed state and updates in one place, simulation and confirmation before every install. System tools: graphical updates, printer and scanner, fwupd firmware, restic home backup with scheduling and restore, migration from Windows including NTFS and BitLocker, codecs and fonts, fingerprint. Signed catalogue shared with the menu and the text apK.y. voxtype local dictation as an optional item.

## 1.3 (23 December 2026)

- New languages: Czech, German, Polish, Hungarian, Ukrainian, French, Spanish, Italian, Dutch, Portuguese, Romanian, Croatian, Slovenian, Bulgarian, Serbian, Greek, Swedish, Danish, Finnish, Norwegian, Lithuanian, Latvian, Estonian, Irish and Maltese. That is every language on the European list, 27 in total with Slovak and English. Menu, welcome, cheat sheet, first boot wizard, locale and keyboard.
- Optional European services bundle in the Bundles menu: Vivaldi, Proton Mail, Proton Drive, Tuta, Collabora Office, Organic Maps, OsmAnd, Element, Threema, Joplin, Proton Pass, Proton VPN, Mullvad VPN, DeepL, Le Chat, Qobuz, Deezer, Mastodon and PeerTube. Nothing installs on its own, you pick service by service.

- The installer now defaults to the time zone of the chosen language instead of America/New_York, and the first boot wizard lists it first.
- Small extras: calculator, clock and calendar, weather in the top bar without an account or key, archives and compression, and a torrent client, all in the Apps menu in every language.
- The default theme and wallpaper have Slovak names in the system: Námornícka modrá a mätová and Mätové bodky.
- The installer window floats, so the Summary buttons are never hidden outside tiling, and the Hyprland guiutils warning is gone.

## 1.2 (21 December 2026)

- The Super menu was redesigned after Omarchy and Armbian: the first screen shows ten categories with icons, typing still searches every item. Larger type, a narrower panel and a softer selection. Pressing Super alone opens the menu, Super+M still works.
- fastfetch shows the tucniaK. penguin logo.
- Setup detects hardware: NVIDIA driver, codecs and fingerprint reader are offered when present, and Lenovo ThinkPad owners get thinkfan for a quiet fan.
- mpv and imv are the default video and image apps, screenshots can be annotated with swappy.
- Low battery warnings at 20 and 10 percent, unified Settings in the Setup menu including accessibility.
- Optional app bundles in the welcome screen and menu: office (LibreOffice or OnlyOffice), creation, games, development, communication and virtualisation, installed only on click with sizes shown first.
- Optional Halloy IRC client with the #tucniak channels preset on irc.kacmar.online (Slovak) and Libera.Chat (English). The first start asks for a nick and shows a nick registration guide for both networks.
- Modern CLI essentials are preinstalled: ripgrep, fd, bat, eza, fzf, zoxide, btop, ncdu, jq and httpie. Slovak localization was completed across the menu, welcome screen and notifications.

## 1.1.2 (21 December 2026)

Fix release after testing on physical hardware. 1.1.1 installed, but after reboot GRUB dropped to a prompt without a config.

- Fixed booting after installation: the EFI bootloader id no longer contains a trailing dot (tucniak instead of tucniaK.), GRUB is reinstalled at the end of the installation, its config is generated and verified before the installer finishes. Tested with a full install to disk in a virtual machine, including reboot from disk.
- The Calamares slideshow during installation is fully dark navy, no white frame around the logo.
- Graphical wifi picker from the top bar and the menu instead of the nmtui text interface.
- Tailscale and the SSH server are preinstalled and enabled. Joining your tailnet is up to you: tailscale up. SSH host keys are generated during installation.

## 1.1.1 (21 December 2026)

Fix release after testing on physical hardware. Installing from 1.1 crashed, 1.1.1 fixes it.

- Fixed the Calamares install crash (shellprocess: a variable in a sed command confused Calamares).
- The installer has an icon in the live dock and on the live desktop and starts by itself after the live system boots. The first screen explains the Exit button: to just try tucniaK., click Exit and the live system keeps running.
- sudo calamares and the installer icon work on Wayland (wrapper with QT_QPA_PLATFORM=wayland).
- Calamares uses a dark navy background instead of white.
- The boot menu uses tucniaK. branding and names instead of the Debian helmet (GRUB and syslinux).
- The Mint dots wallpaper is actually set in the live system, not just dark navy.
- The screen does not lock in the live system or during installation. The manual Super+L lock in the live system opens with password tucniak.
- The first boot wizard runs in a smaller floating window, not maximized, and does not run in the live system.
- Super+M menu and Super+K cheat sheet actually work.


## 1.1 (20 December 2026)

### Changed
- Default applications replaced with lighter ones: Thunar instead of Nautilus, foot instead of kitty, VSCodium instead of VS Code, fuzzel instead of wofi, swaync instead of mako, awww instead of swaybg and pwvucontrol instead of pavucontrol. Super+E, Super+Enter and Super+C, the dock and the menu use the new apps.
- Default browser is Brave Origin instead of regular Brave: the minimalist black version without Rewards, wallet and AI features, free on Linux. Super+B, the dock and web apps use Origin.

### New
- English language: choose Slovenčina or English in the first boot wizard, switch anytime in Setup: language. The choice sets the locale, keyboard (sk/us), menu texts, welcome screen, shortcut cheat sheet and changelog headings. Slovak remains the default.
- New logo: rectangle penguin with rounded corners and white feet, in the top bar, dock, lock screen, boot splash and wallpapers with the logo.
- One Omarchy style menu: typing searches Learn, Trigger, Style, Setup, Install, Update, System and all applications at once (Super+M or click the penguin).
- Top bar has battery, bluetooth, brightness and a pending updates indicator.
- Keyboard shortcut cheat sheet on Super+K.
- Night light via hyprsunset, toggle in the Style menu and on Super+Shift+N.
- Emoji picker on Super+Ctrl+E, the chosen emoji is copied to the clipboard.
- Web apps: a page as its own app from the Install menu, YouTube, GitHub and Bluesky by default.
- Whole system themes in the Style menu: Navy and mint, Light, Tokyo Night, Warm, Gruvbox, Catppuccin, Nord and Dracula, eight in total.
- Welcome screen on first login with shortcuts and a What's new item in the Learn menu.
- Package installation from the Install menu with apt search.
- AI agents in the Install menu like in Omarchy: Claude Code, Codex and Gemini CLI via official installers and ChatGPT and Claude web apps, installed only when the user clicks.
- Top bar has its own style C icons, white with mint detail, instead of net, vol, cpu, ram, power, upd and bt texts; battery and brightness have icons too and show only on hardware that has them.
- Menu completed after Omarchy and Armbian: Remove category, toggles for do not disturb, idle lock, bar, transparency and gaps, screen recording and OCR, Setup monitors, input, default applications, firewall and config editing, Install subcategories TUI, Docker, development, gaming, browser and editor, Update firmware, time, password and config migration, reminders, pomodoro, LocalSend, transcoding and speed test, Style font, bar, rounding, blur and screensaver, Learn manual, wiki and cheat sheets, suspend and hibernate, direct shortcuts into submenus and user custom items in ~/.config/tucniak/menu-user.txt.
- Graphical first boot wizard: language, wifi, keyboard and time zone after first login.
- Planned: system snapshots, enabled only after testing installation to disk.
- Tails inspired security: no-trace mode in the live ISO GRUB menu (system only in RAM, no disk writes, no swap, no persistence), Tor Browser as an optional app in the Install menu, clipboard history wiped on lock and every 5 minutes, ufw firewall on by default from first boot and LUKS encrypted disk on by default in the installer.
- Fixes from simulated users: printer and scanner (CUPS, sane-airscan, Simple Scan), Bluetooth audio plugin for headphones, NTFS and exFAT USB drives from Windows, USB automount via udiskie, monitor profiles via kanshi, laptop power via power-profiles-daemon, calculator and graphical text editor, Flatpak with Flathub for optional apps, Spotify and Netflix web apps, office, multimedia and Windows apps via Bottles menu items, printer and power in Setup and explanations in Learn. Install gaming now enables the 32-bit architecture for Steam.

## 1.0 (19 December 2026)

- First release: Debian 13, Hyprland, Brave, Nautilus, VS Code, neovim, dock, menu, ten wallpapers, Slovak environment.
