# tucniaK. release and update rules

Decided 2026-12-25.

## Versioning

- Big releases get a new ISO: 1.5, 1.6, 1.7 and so on.
- Minor updates are package only: 1.5.1, 1.5.2, 1.6.1 and so on. No new ISO.
- Exception decided 2026-12-28: a minor fix release also gets a new ISO when the faults happen during installation and a package alone cannot help a fresh install. 1.5.3 is such a fix release, with no new features.
- A fresh ISO install pulls the newest packages on first update, so an
  ISO 1.6 install reaches 1.6.1 through the update badge.
- 2.0 means a new base, for example Debian 14, a new installer or a
  fundamental desktop change. A package alone is not enough there.

## Update package

- One package named `tucniak`, version equal to the release version.
- Repository at https://files.kacmar.online/tucniak/apt on R2, signed
  with the tucniaK. key. Packages are small, R2 is enough.
- Users before 1.5 add the repository once with the bootstrap command
  published on the website and GitHub. New ISO installs have it from
  the start.
- Updates are offered in the bar badge and install only after the user
  confirms. Nothing installs itself silently.

## Guardrails for the known weak points

1. ISO freshness. A new ISO is built at every big release. If a big
   release slips, the ISO is refreshed anyway so a fresh install does
   not pull months of packages at once.
2. Repository backup. The repository is mirrored to B2 archive after
   every publish, so an R2 outage does not stop updates. The signing
   key fingerprint is published on the website and in this repository.
3. Config migration. The package backs up every overwritten user file
   to `~/config-backups/` before writing, and preserves the user's own
   choices: wallpaper, language, keyboard, display scaling, kanshi
   profiles and user menu items. A migration that cannot preserve a
   file leaves it alone and says so in the changelog.

## Who proposes what, and when

Snowie watches the unreleased changes continuously and proposes:

- a minor package update when fixes and small improvements have piled
  up, roughly weekly at most, sooner for a broken default;
- a big release with a new ISO when a headline feature lands or the
  base changes;
- a refreshed ISO when the current one is more than about two months
  behind the packages.

Matus decides. Nothing is published without his command.
