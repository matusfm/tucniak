<p align="center">
  <img src="assets/tucniaK-logo-final.png" alt="tucniaK. logo" width="220">
</p>

# tucniaK.

Debian 13 stable s Hyprlandom, poskladaný ako stavebnica pre ľudí, ktorí
Debian poznajú a chcú moderný tiling desktop bez toho, aby museli ísť na
Arch alebo sid. Slovenské prostredie od prvého bootu: locale, klávesnica,
časové pásmo Europe/Bratislava a slovenské priečinky.

Web a stiahnutie ISO: https://kacmar.online/tucniak

![tucniaK. desktop](assets/tucniaK-desktop-final.png)

## Čo je vnútri

- Debian 13 (trixie) vrátane contrib, non-free a non-free-firmware,
  wifi a microcode firmware, Hyprland z trixie-backports
- Horná lišta (waybar) s tučniakom ako tlačidlom menu, pracovné plochy,
  hodiny, sieť, zvuk, CPU, RAM a vypínanie
- Spodný dock a kategóriové menu na spôsob Omarchy a Armbianu
  (Aplikácie, Vzhľad, Nastavenia, Inštalovať, Aktualizovať, O tucniaK.,
  Systém)
- Brave ako predvolený prehliadač, VS Code, neovim, kitty terminál,
  Nautilus ako správca súborov. Zámerne bez LibreOffice a mpv, nech je
  systém ľahký.
- greetd s tuigreet, hyprlock (Super+L, zámok po 5 minútach nečinnosti),
  hypridle, screenshoty (Print, Super+Shift+S), história schránky
  (Super+Shift+V), polkit agent, gnome-keyring
- Bluetooth, GUI nastavenie siete a zvuku, mediálne klávesy, PDF, obrázky
  a archívy, Papirus ikony, Bibata kurzor, fastfetch
- Plymouth boot splash s logom a desať pozadí, predvolené Mint bodky
- Inštalátor Calamares s vlastným brandingom

## Klávesové skratky

| Skratka | Akcia |
| --- | --- |
| Super+Return | terminál (kitty) |
| Super+Space | spúšťač aplikácií |
| Super+B | prehliadač |
| Super+E | správca súborov |
| Super+C | VS Code |
| Super+Q | zavrieť okno |
| Super+F | celá obrazovka |
| Super+V | plávajúce okno |
| Super+L | zamknúť obrazovku |
| Super+1 až 5 | pracovná plocha |
| Super+Shift+1 až 5 | presun okna na plochu |
| Print | screenshot celej obrazovky |
| Super+Shift+S | screenshot výberu |
| Super+Shift+V | história schránky |

## Stiahnutie

Aktuálne vydanie a checksum sú na https://kacmar.online/tucniak
ISO sa zapisuje na USB napríklad cez balenaEtcher, Ventoy alebo `dd`.

## Štruktúra repozitára

- `iso/config/` je kompletná live-build konfigurácia, z ktorej sa ISO
  stavia: package listy, hooky, Calamares branding, greetd a skel
  s configmi desktopu (Hyprland, waybar, dock, menu, témy, pozadia).
  Configy prototypovej VM a skel v ISO sú ten istý zdroj, takže čo beží
  v prototype, to ide do ISO.
- `build.sh` postaví ISO na Debiane s nainštalovaným live-build.
- `assets/` logo, screenshot a skript na výrobu loga.
- `CHANGELOG.md` zmeny medzi verziami, rovnaký text je aj v systéme
  v `/usr/share/tucniak/CHANGELOG.md`.

## Stavba ISO

Treba Debian 13, root a balík `live-build`. Dva balíky nie sú v Debiane
a live-build ich berie ako lokálne .deb z `iso/config/packages.chroot/`,
preto v repozitári nie sú (sú veľké a dajú sa stiahnuť):

- `brave-origin_amd64.deb` a `brave-keyring_all.deb` z Brave apt repozitára
  (adresa je v `iso/config/archives/brave.list.chroot`)
- `codium_amd64.deb` z VSCodium apt repozitára
  (adresa je v `iso/config/archives/vscodium.list.chroot`)

Pozor na príponu: live-build lokálne balíky bez prípony `_amd64.deb`
respektíve `_all.deb` ticho preskočí a v ISO potom chýbajú.

Potom:

```sh
sudo ./build.sh 1.1
```

Skript skontroluje .deb balíky, spustí `lb build` v `iso/` a výsledok
premenuje na `tucniaK-<verzia>-amd64.iso` aj so SHA256 checksumom.

## Verzie

- 1.0 vyšla 19. decembra 2026, ISO má 3,0 GB a je na stiahnutie na webe.
- 1.1 je pracovná verzia, zmeny priebežne v `CHANGELOG.md`.

## Licencia

tucniaK. je poskladaný z Debianu a slobodného softvéru, každý balík má
vlastnú licenciu. Configy a skripty v tomto repozitári môžeš používať
a upravovať voľne.
