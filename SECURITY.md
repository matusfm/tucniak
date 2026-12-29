# Security policy

tucniaK. is Debian 13 stable with a Hyprland desktop. Most security
fixes come from Debian itself through normal apt updates; the tucniaK.
package and ISO add configs, scripts and a small signed apt repository.

## Reporting a problem

If you find a security problem in tucniaK. itself (the installer setup,
the update package, the apt repository, default services or configs),
please do not open a public issue first. Contact the maintainer through
https://kacmar.online or #tucniak on irc.kacmar.online / Libera.Chat
and ask for a private channel. Problems in Debian packages belong to
Debian: https://www.debian.org/security/

## Verifying downloads

- The ISO has a SHA256 checksum and a GPG signature next to it at
  https://files.kacmar.online/tucniak/. Verify both before writing to
  USB; the exact commands are in `AGENTS.md`.
- The signing key is `tucniaK <tucniak@kacmar.online>`, fingerprint
  `918A 895A 0220 E14C CE3D 79B5 CE7F 41BD 2216 B315`. The public key is
  in this repository as `tucniak-public.asc` and on the website, so the
  fingerprint can be checked from two independent places.
- The apt repository at files.kacmar.online/tucniak/apt is signed with
  the same key. Pre-1.5 installations add it with a bootstrap script;
  check the installed key against the fingerprint above afterwards.

## Defaults worth knowing

- The SSH server is off after installation; enabling it is a menu
  choice, and the firewall allows SSH only over Tailscale.
- ufw is on from the first boot.
- Disk encryption (LUKS) is offered by the installer. There is no
  recovery back door; see the LUKS section in `docs/help.md`.
- Updates are offered in the top bar badge and install only after the
  user confirms.
