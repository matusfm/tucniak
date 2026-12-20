<p align="center">
  <img src="assets/tucniaK-logo-final.png" alt="tucniaK. logo" width="220">
</p>

# tucniaK.

[English](README.md) | **Slovenčina**

Debian 13 stable s Hyprlandom, poskladaný ako stavebnica pre ľudí, ktorí
Debian poznajú a chcú moderný tiling desktop bez toho, aby museli ísť na
Arch alebo sid. Slovenské aj anglické prostredie od prvého bootu: jazyk
si vyberieš v sprievodcovi, locale, klávesnica, časové pásmo
Europe/Bratislava a slovenské priečinky.

Je to live distribúcia: nanečisto si ju vyskúšaš z USB bez inštalácie
a bez zápisu na disk, ak chceš, nainštaluješ cez Calamares, alebo
vyskúšaš vo virtuálke.

Web a stiahnutie ISO: https://kacmar.online/tucniak
GitHub: https://github.com/matusfm/tucniak
AI agenti a automatizácia: presné kroky inštalácie sú v `AGENTS.md`.

![tucniaK. desktop](assets/tucniaK-desktop-final.png)

## Čo je vnútri

- Debian 13 (trixie) vrátane contrib, non-free a non-free-firmware,
  wifi a microcode firmware, Hyprland z trixie-backports
- Horná lišta (waybar) s tučniakom ako tlačidlom menu, pracovné plochy,
  hodiny a ikonkové moduly: wifi, hlasitosť, CPU, RAM, aktualizácie,
  bluetooth, batéria, jas a vypínanie
- Spodný dock a celé kategóriové menu na spôsob Omarchy a Armbianu
  (Aplikácie, Learn, Trigger, Style, Setup, Install vrátane balíkov,
  web appiek, AI agentov, gamingu a Dockeru, Remove, Update, Systém),
  hľadateľné písaním, slovensky aj anglicky, Super+M
- Brave Origin ako predvolený prehliadač, VSCodium, neovim, foot
  terminál, Thunar ako správca súborov, fuzzel spúšťač, swaync
  notifikácie, awww pozadia, pwvucontrol zvuk. Zámerne bez LibreOffice
  a mpv, nech je systém ľahký, obe sú na jeden klik v menu.
- Slovenčina a angličtina: voľba jazyka pri prvom boote aj v Setup,
  menu, privítanie a cheat sheet v oboch jazykoch
- 8 tém, firewall ufw zapnutý od prvého bootu, šifrovaný disk
  predvolene v inštalátore, režim bez stôp v boot menu, Tor Browser
  ako voliteľná appka, mazanie schránky pri zamknutí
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
| Super+Return | terminál (foot) |
| Super+Space | spúšťač aplikácií (fuzzel) |
| Super+M | menu tucniaK. |
| Super+K | cheat sheet skratiek |
| Super+B | prehliadač (Brave Origin) |
| Super+E | správca súborov (Thunar) |
| Super+C | VSCodium |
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
ISO: https://files.kacmar.online/tucniak/tucniaK-1.0-amd64.iso
zapíše sa na USB napríklad cez balenaEtcher, Ventoy alebo `dd`,
nabootuje live bez inštalácie a nainštaluje cez ikonu na ploche
(Calamares). Podpis ISO sa overí verejným kľúčom `tucniak-public.asc`
v tomto repozitári, fingerprint
`918A 895A 0220 E14C CE3D 79B5 CE7F 41BD 2216 B315`.
Existujúcu inštaláciu 1.0 aktualizuje `./tucniak-update.sh`
(najprv `--dry-run`). Presný postup pre ľudí aj AI agentov je
v `AGENTS.md`.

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
- 1.1 je pracovná verzia: Brave Origin, Thunar, foot, VSCodium,
  fuzzel, swaync, ikonková lišta, celé menu, angličtina a bezpečnostné
  veci. Zmeny priebežne v `CHANGELOG.md`, ISO 1.1 ešte nie je vonku.

## Autor

Autor: Matúš Kačmár, https://kacmar.online

## Licencia

tucniaK. je poskladaný z Debianu a slobodného softvéru, každý balík má
vlastnú licenciu. Configy a skripty v tomto repozitári môžeš používať
a upravovať voľne.
