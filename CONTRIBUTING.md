# Contributing

tucniaK. is Debian 13 with Hyprland, put together as a building kit.
English and Slovak are both welcome, in issues and in pull requests.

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
  shows up in the next ISO and in the `tucniak-update.sh` payload.
- Menu texts exist in Slovak and English; a new item needs both
  languages (the `menu-en.tsv` dictionary).
- Before submitting, test at least script syntax (`sh -n`) and, if you
  change the Hyprland config, `hyprctl configerrors` in a running system.
- One change, one commit, message in English or Slovak.

## Building the ISO

The procedure is in README.md and AGENTS.md. Local .deb packages
(Brave Origin, VSCodium) do not belong in git; they are downloaded
at build time.

---

# Prispievanie

tucniaK. je Debian 13 s Hyprlandom, poskladaný ako stavebnica.
Angličtina aj slovenčina sú vítané, v issues aj v pull requestoch.

## Hlásenie chýb

Otvor issue zo šablóny Bug report a napíš:

- verziu tucniaK. (napríklad 1.0 alebo 1.1) a či beží z live USB,
  z nainštalovaného disku alebo vo virtuálke
- hardvér, hlavne grafiku a wifi, ak ide o hardvérový problém
- čo si urobil, čo si čakal a čo sa stalo namiesto toho
- screenshot alebo výpis z terminálu, ak to pomôže

## Návrhy

Otvor issue zo šablóny Feature request. tucniaK. má zostať ľahký, takže
návrh, ktorý pridáva veľkú appku natvrdo, má väčšiu šancu ako voliteľná
položka v menu Install.

## Pull requesty

- Configy desktopu sú v `iso/config/includes.chroot_after_packages/etc/skel/`,
  zmena tam sa prejaví v ďalšom ISO aj v `tucniak-update.sh` payloade.
- Menu texty existujú po slovensky aj anglicky, nová položka potrebuje
  oba jazyky (slovník `menu-en.tsv`).
- Pred odoslaním otestuj aspoň syntax skriptov (`sh -n`) a ak meníš
  Hyprland config, aj `hyprctl configerrors` v bežiacom systéme.
- Jedna zmena, jeden commit, správa po anglicky alebo slovensky.

## Stavba ISO

Postup je v README.sk.md a v AGENTS.md. Lokálne .deb balíky
(Brave Origin, VSCodium) do gitu nepatria, sťahujú sa pri stavbe.
