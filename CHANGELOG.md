# tucniaK. changelog

## 1.1 (working version, unreleased)

### Changed
- The default browser is Brave Origin instead of classic Brave: a minimalist black version without Rewards, wallet and AI features, free on Linux. Super+B, the dock and web apps use Origin.

### New
- New logo: a rectangle penguin with rounded corners and white feet, deployed in the top bar, dock, lock screen, boot splash and wallpapers with the logo.
- One Omarchy-style menu: typing searches the Learn, Trigger, Style, Setup, Install, Update and System categories and all applications at once (Super+M or click the penguin).
- The top bar has battery, bluetooth, brightness and a pending updates indicator.
- Keyboard shortcut cheat sheet on Super+K.
- Night light via hyprsunset, a toggle in the Style menu and on Super+Shift+N.
- Emoji picker on Super+Ctrl+E, the chosen emoji is copied to the clipboard.
- Web apps: a page as a standalone app from the Install menu, YouTube, GitHub and Bluesky by default.
- Whole-system themes in the Style menu: Navy and mint, Light, Tokyo Night and Warm, changing the bar, dock, menu, terminal, window borders and wallpaper.
- Welcome at first login with shortcuts and a What's new item in the Learn menu.
- Package installation from the Install menu with apt search.
- AI agents in the Install menu as in Omarchy: Claude Code, Codex and Gemini CLI via their official installers and ChatGPT and Claude web apps, installed only on user click.
- The top bar has its own style C icons, white with mint detail, instead of the net, vol, cpu, ram, power, upd and bt texts; battery and brightness have icons too and show only on hardware that has them.
- The menu completed in full following Omarchy and Armbian: Remove category, do not disturb, idle lock, bar, transparency and gaps toggles, screen recording and OCR, Setup monitors, input, default apps, firewall and config editing, Install subcategories TUI, Docker, development, gaming, browser and editor, Update firmware, time, password and config migration, reminders, pomodoro, LocalSend, transcoding and speed test, Style font, bar, rounding, blur and screensaver, Learn manual, wiki and cheat sheets, suspend and hibernate, direct submenu shortcuts and user custom items in ~/.config/tucniak/menu-user.txt.
- Four new themes: Gruvbox, Catppuccin, Nord and Dracula, eight in total.
- Graphical first-boot wizard: language, wifi, keyboard and timezone after first login.
- English language: choice at first boot and in Setup, menu, welcome and cheat sheet in Slovak and English.
- Security: ufw firewall on by default, encrypted disk by default in the installer, no-trace live boot mode, Tor Browser as an optional app, clipboard cleared on lock.
- Planned: system snapshots and encrypted root in the installer, enabled only after install-to-disk testing.

## 1.0 (19 December 2026)

- First release: Debian 13, Hyprland, Brave, Nautilus, VS Code, neovim, dock, menu, ten wallpapers, Slovak environment.
