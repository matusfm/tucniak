# Contributing

tucniaK. is Debian 13 with Hyprland, put together as a building kit.
Please write issues and pull requests in English.

## Bug reports

Open an issue from the Bug report template and include:

- the tucniaK. version (for example 1.0 or 1.1) and whether it runs
  from live USB, from an installed disk or in a virtual machine
- your hardware, mainly graphics and wifi, for hardware problems
- what you did, what you expected and what happened instead
- a screenshot or terminal output, if it helps

## Feature requests

Open an issue from the Feature request template. tucniaK. should stay
light, so a suggestion that adds a large app by default has a better
chance as an optional item in the Install menu.

## Pull requests

- Desktop configs live in
  `iso/config/includes.chroot_after_packages/etc/skel/`; a change there
  shows up in the next ISO and in the `tucniak` update package.
  (`tucniak-update.sh` is legacy, 1.0 to 1.1 only.)
- Menu texts exist in 27 European languages in the `menu-*.tsv`
  dictionaries; a new item needs at least Slovak and English, the rest
  can follow. Translations other than Slovak and English have not been
  checked by native speakers, corrections are very welcome.
- User-visible changes go into the Unreleased section of
  `CHANGELOG.md`, the single changelog source, and are mirrored into
  the Slovak system copy
  `iso/config/includes.chroot_after_packages/usr/share/tucniak/CHANGELOG.md`.
  Repository documentation is English; Slovak user texts live on the
  website and in the installed system.
- Before submitting, test at least script syntax (`sh -n`) and, if you
  change the Hyprland config, `hyprctl configerrors` in a running system.
- One change, one commit, message in English.

## Building the ISO

The procedure is in README.md and AGENTS.md. Local .deb packages
(Brave Origin, VSCodium) do not belong in git; they are downloaded
at build time.
