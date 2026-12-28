# tucniaK. zmeny

## Pripravuje sa

- Oprava inštalátora: odstránenie Calamares už neodstráni KDE Connect a balíček tucniak s ním. kio6, kded6 a kwallet6 zostávajú nainštalované, lebo kdeconnect od nich tvrdo závisí; poznámka z 1.5, že ich potreboval len Calamares, bola nesprávna.
- Secure Boot: nainštalovaný systém teraz vždy dostane shim a podpísaný Debian GRUB, aj keď sa inštaluje s vypnutým Secure Bootom, takže po jeho zapnutí systém stále nabootuje. EFI záznam sa volá debian, tak to podpísaný Debian GRUB vyžaduje.
- SSH server zostáva po inštalácii vypnutý, ako bolo rozhodnuté v 1.5, a zapína sa z menu Nastavenia. Inštalátor ho už nezapína poza chrbát používateľa. Firewall povoľuje SSH len cez Tailscale.
- Opravená čerstvá offline inštalácia: dock a predvolená tapeta Polárna žiara fungujú hneď po inštalácii, bez čakania na prvú aktualizáciu. Inštalátor pri odstraňovaní svojej ikony kazil dock.json a časť súborov v ISO mohla mať oprávnenia 660, takže ich používateľ nevedel čítať. Build ISO teraz nahlas zlyhá, ak je niektorý dodávaný súbor nečitateľný.
- Režim bez stôp už sám neotvára inštalátor a pripojené USB disky nemountuje automaticky na zápis. Text v menu teraz jasne hovorí, čo režim nerobí: nešifruje sieťovú prevádzku, nezapína Tor, nemaže RAM pri vypnutí a nezakrýva stopy v sieti, u poskytovateľa internetu ani vo firmvéri počítača.

- Audit nekonzistentností opravený celý: menu len Super+M, predvolené aplikácie Thunar, imv, Evince a Mousepad vrátane PDF, textu a archívov, Loupe, Seahorse, notification-daemon, htop a vim-tiny preč, nastavenia na jednom mieste v menu a duplicity skryté z launchera, hodiny bežia v jednej kópii, tri workspaces všade, skratky emoji a nočného svetla fungujú, odhlásenie len z menu Systém, kanshi je jediný zdroj displejov, téma sa zapisuje aj do gsettings, SSH server je predvolene vypnutý a zapína sa v menu Nastavenia, ModemManager a avahi predvolene vypnuté, portály majú portals.conf, snímky idú do Obrázky/Snímky a nahrávky do Videá, indikátory majú ikonky v štýle lišty.
- Inšpirácie z macOS, ktoré Omarchy nemá: Quick Look medzerníkom v Thunare (obrázky, prvá strana PDF a text bez otvárania aplikácie), hot corners (ľavý horný roh menu, pravý horný zámok, dolné rohy prepínajú plochu), Mission Control prehľad plôch a okien na Super+Tab alebo F3, náhľad snímky v rohu s Otvoriť a Upraviť a gestá touchpadu tromi prstami (vodorovne prepína plochu, hore otvorí prehľad).
- Hover indikátory v hornej lište pred dátumom, ako v Omarchy: caffeine, nerušiť, nočné svetlo a nahrávanie obrazovky. Aktívne svietia stále, neaktívne sa ukážu pri prejdení myšou, klik prepína. Používajú tie isté mechanizmy ako menu Prepínače a Akcie, žiadne duplicity. Nočné svetlo funguje cez Hyprland screen shader, položka v menu predtým volala chýbajúci skript.
- Tray ikonky vpravo sú schované v hover zásuvke, sieť, zvuk, batéria a napájanie zostávajú viditeľné. Stav batérie je v lište.
- Naľavo v hornej lište je len logo tučniaka a tri workspaces, bez nápisu tucniaK.
- Dvojbodka v hodinách hornej lišty bliká pol sekundy viditeľná a pol sekundy neviditeľná, jeden blik za sekundu. Dátum zostáva mätový, čas biely, názov dňa nasleduje zvolený jazyk.

- Dvojklik na prázdnu plochu otvorí výber pozadia, ako v Omarchy: carousel z desiatich obrázkov pozadí, nie textový zoznam. Šípky, koliesko myši alebo klik carousel posúvajú a pozadie sa ukazuje naživo, Enter alebo klik na stredný obrázok voľbu uloží aj po reštarte, Esc vráti pôvodné pozadie.
- Plasma System Settings sa už neukazuje v menu ani v spúšťači. Prišlo ako závislosť, v tucniaK. nemá žiadne moduly a otváralo sa prázdne. Menu rešpektuje OnlyShowIn/NotShowIn, skutočné nastavenia zostávajú v menu Nastavenia.
- Pozostatky KDE a Plasmy prešli celým auditom. Reťaz bola Calamares, ktorý cez libkf6parts6 potrebuje kio6, a kio6 odporúča systemsettings, ktoré odporúča démona Plasma aktivít. Balíčky systemsettings, plasma-activities-bin a kactivitymanagerd sú teraz blokované apt pinmi pri stavbe obrazu aj v nainštalovanom systéme, vyhodené v build hooku a inštalátor ich odstraňuje spolu s kio6, kded6 a kwallet6, ktoré potreboval len Calamares. Knižnice KDE Frameworks, na ktorých stoja Calamares a apK.y, zostávajú.
- Menu otvára len Super+M. Samotný Super ho už neotvorí.
- Hodiny v hornej lište: dátum je mätový, čas biely ako počasie. Názov dňa nasleduje zvolený jazyk, locale hodín sa nastavuje výslovne a prepínač jazyka ho aktualizuje.
- Písmo v hornej lište je o dva stupne väčšie.

## 1.4 (24. decembra 2026)

- apK.y obchod integrovaný: kurátorovaný katalóg s výberom jednotlivých appiek (kategória sa nikdy neinštaluje celá), európske služby, všetky APT balíčky, nainštalovaný stav a aktualizácie na jednom mieste, simulácia a potvrdenie pred každou inštaláciou. Systémové nástroje: grafické aktualizácie, tlačiareň a skener, fwupd firmware, restic záloha domovského priečinka s plánovaním a obnovou, prechod z Windows vrátane NTFS a BitLockeru, kodeky a fonty, odtlačok prsta. Podpísaný katalóg zdieľaný s menu a textovým apK.y. voxtype lokálne diktovanie ako voliteľná položka.

## 1.3 (23. december 2026)

- Nové jazyky: čeština, nemčina, poľština, maďarčina, ukrajinčina, francúzština, španielčina, taliančina, holandčina, portugalčina, rumunčina, chorvátčina, slovinčina, bulharčina, srbčina, gréčtina, švédčina, dánčina, fínčina, nórčina, litovčina, lotyština, estónčina, írčina a maltčina. To sú všetky jazyky z európskeho zoznamu, spolu so slovenčinou a angličtinou 27. Menu, privítanie, ťahák, sprievodca prvým bootom, locale aj klávesnica.
- Voliteľný balíček Európske služby v menu Balíčky: Vivaldi, Proton Mail, Proton Drive, Tuta, Collabora Office, Organic Maps, OsmAnd, Element, Threema, Joplin, Proton Pass, Proton VPN, Mullvad VPN, DeepL, Le Chat, Qobuz, Deezer, Mastodon a PeerTube. Nič sa neinštaluje samo, vyberáš si po jednej službe.

- Inštalátor predvolene ponúka časové pásmo podľa zvoleného jazyka, nie America/New_York, a sprievodca prvým bootom ho dáva na prvé miesto.
- Malé extras: kalkulačka, hodiny a kalendár, počasie v hornej lište bez účtu a kľúča, archívy a kompresia a torrent klient, všetko v menu Aplikácie vo všetkých jazykoch.
- Predvolená téma a pozadie majú v systéme slovenské názvy: Námornícka modrá a mätová a Mätové bodky.
- Okno inštalátora pláva, tlačidlá Summary už nie sú skryté mimo tiling, a Hyprland guiutils varovanie je preč.

## 1.2 (21. december 2026)

- Menu po stlačení Super je prepracované podľa Omarchy a Armbianu: prvá obrazovka ukazuje desať kategórií s ikonami, písanie stále hľadá vo všetkých položkách. Väčšie písmo, užší panel a jemnejší výber. Menu otvára aj samotný Super, Super+M funguje ďalej.
- fastfetch ukazuje logo tučniaka tucniaK.
- Setup deteguje hardvér: ovládač NVIDIA, kodeky a čítačka odtlačkov sa ponúknu, keď sú prítomné, a majitelia Lenovo ThinkPad dostanú thinkfan na tichý ventilátor.
- mpv a imv sú predvolené aplikácie na video a obrázky, screenshoty sa dajú anotovať cez swappy.
- Upozornenie na slabú batériu pri 20 a 10 percentách, jednotné nastavenia v menu Setup vrátane prístupnosti.
- Voliteľné balíčky aplikácií vo welcome a menu: kancelária (LibreOffice alebo OnlyOffice), tvorba, hry, vývoj, komunikácia a virtualizácia, inštalujú sa len po kliknutí a veľkosti sa ukážu vopred.
- Voliteľný IRC klient Halloy s prednastavenými kanálmi #tucniak na irc.kacmar.online (slovensky) a Libera.Chat (anglicky). Prvý štart sa spýta na nick a ukáže návod na registráciu nicku v oboch sieťach.
- Moderné CLI nástroje sú predinštalované: ripgrep, fd, bat, eza, fzf, zoxide, btop, ncdu, jq a httpie. Slovenčina je doplnená v menu, privítaní aj notifikáciách.

## 1.1.2 (21. december 2026)

Opravné vydanie po teste inštalácie na fyzickom hardvéri: po reboote nabehol GRUB bez configu.

- Opravený boot po inštalácii: EFI bootloader-id bez bodky na konci, GRUB sa na konci inštalácie znova nainštaluje a config sa vygeneruje a overí.
- Calamares slideshow je celé tmavé navy, nie biele okolo loga.
- Grafický výber wifi z hornej lišty a menu namiesto textového nmtui.
- Tailscale a SSH server sú predinštalované a zapnuté, prihlásenie do tailnetu je na používateľovi.

## 1.1.1 (21. december 2026)

Opravné vydanie po teste na fyzickom hardvéri. Inštalácia z 1.1 padala, 1.1.1 ju opravuje.

- Opravený pád Calamares inštalácie (shellprocess: premenná v sed príkaze mýlila Calamares).
- Inštalátor má ikonu v docku a na ploche live systému a spúšťa sa sám po štarte live systému. Na prvej obrazovke je vysvetlené tlačidlo Exit: kto chce len vyskúšať, klikne Exit a live systém beží ďalej.
- sudo calamares aj ikona inštalátora fungujú na Waylande (wrapper s QT_QPA_PLATFORM=wayland).
- Calamares má tmavé navy pozadie namiesto bieleho.
- Boot menu má tucniaK. branding a názvy namiesto Debian helmy (GRUB aj syslinux).
- Pozadie Mint bodky sa v live systéme naozaj nastaví, nie len tmavé navy.
- Obrazovka sa v live systéme a počas inštalácie nezamyká. Ručný zámok Super+L v live systéme odomkne heslo tucniak.
- Sprievodca prvého bootu beží v menšom plávajúcom okne, nie maximalizovaný, a v live systéme sa nespúšťa.
- Super+M menu a Super+K cheat sheet naozaj fungujú.


## 1.1 (20. december 2026)

### Zmenené
- Predvolené aplikácie vymenené za ľahšie: Thunar namiesto Nautilusa, foot namiesto kitty, VSCodium namiesto VS Code, fuzzel namiesto wofi, swaync namiesto mako, awww namiesto swaybg a pwvucontrol namiesto pavucontrol. Skratky Super+E, Super+Enter a Super+C, dock aj menu používajú nové appky.
- Predvolený prehliadač je Brave Origin namiesto klasického Brave: minimalistická čierna verzia bez Rewards, peňaženky a AI funkcií, na Linuxe zadarmo. Super+B, dock aj web appky používajú Origin.

### Nové
- Angličtina: voľba Slovenčina alebo English v prvom boot sprievodcovi, prepnutie kedykoľvek v Setup: jazyk. Voľba nastaví locale, klávesnicu (sk/us), texty menu, privítanie, cheat sheet skratiek a nadpisy changelogu (CHANGELOG.en.md). Slovenčina zostáva predvolená.
- Nové logo: rectangle tučniak so zaoblenými rohmi a bielymi nohami, nasadené v hornej lište, docku, zámku obrazovky, boot splash a pozadiach s logom.
- Jedno menu na spôsob Omarchy: písanie hľadá v kategóriách Learn, Trigger, Style, Setup, Install, Update, System aj vo všetkých aplikáciách naraz (Super+M alebo klik na tučniaka).
- Horná lišta má batériu, bluetooth, jas a indikátor čakajúcich aktualizácií.
- Cheat sheet klávesových skratiek na Super+K.
- Night light cez hyprsunset, prepínač v menu Style a na Super+Shift+N.
- Emoji picker na Super+Ctrl+E, vybrané emoji sa skopíruje do schránky.

- Web appky: stránka ako samostatná appka z menu Install, predvolené YouTube, GitHub a Bluesky.
- Témy celého systému v menu Style: Navy a mint, Svetlá, Tokyo Night a Teplá, menia lištu, dock, menu, terminál, okraje okien aj pozadie.
- Privítanie pri prvom prihlásení so skratkami a položka Čo je nové v menu Learn.
- Inštalácia balíkov z menu Install s vyhľadávaním v apt.
- AI agenti v menu Install ako v Omarchy: Claude Code, Codex a Gemini CLI cez oficiálne inštalátory a web appky ChatGPT a Claude, inštaluje sa až na klik používateľa.

- Horná lišta má vlastné ikonky v štýle C, biele s mint detailom, namiesto textov net, vol, cpu, ram, power, upd a bt; batéria a jas majú ikonku tiež a zobrazujú sa len na hardvéri, ktorý ich má.

- Menu doplnené celé podľa Omarchy a Armbianu: kategória Remove, prepínače nerušiť, idle zámok, lišta, priehľadnosť a medzery, nahrávanie obrazovky a OCR, Setup monitory, vstup, predvolené aplikácie, firewall a editácia configov, Install podkategórie TUI, Docker, vývoj, gaming, prehliadač a editor, Update firmware, čas, heslo a migrácia configov, pripomienky, pomodoro, LocalSend, transkódovanie a speed test, Style font, lišta, zaoblenie, blur a screensaver, Learn manuál, wiki a cheat sheety, suspend a hibernate, priame skratky do podmenu a vlastné položky používateľa v ~/.config/tucniak/menu-user.txt.
- Štyri nové témy: Gruvbox, Catppuccin, Nord a Dracula, spolu osem.
- Grafický prvý boot sprievodca: wifi, klávesnica a časové pásmo po prvom prihlásení.
- Plánované: snapshoty systému, zapnú sa až po otestovaní inštalácie na disk.
- Bezpečnosť inšpirovaná Tails: režim bez stôp v GRUB menu live ISO (systém len v RAM, bez zápisu na disk, bez swapu a persistence), Tor Browser ako voliteľná appka v menu Install, história schránky sa maže pri zamknutí a každých 5 minút, firewall ufw je predvolene zapnutý od prvého bootu a šifrovaný disk LUKS je v inštalátore predvolene zapnutý.

- Opravy zo simulácie používateľov: tlačiareň a skener (CUPS, sane-airscan, Simple Scan), Bluetooth audio plugin pre slúchadlá, NTFS a exFAT USB kľúče z Windowsu, automatické pripájanie USB cez udiskie, profily monitorov cez kanshi, napájanie notebooku cez power-profiles-daemon, kalkulačka a grafický textový editor, Flatpak s Flathubom pre voliteľné appky, web appky Spotify a Netflix, menu položky kancelária, multimédiá, Windows aplikácie cez Bottles, tlačiareň a napájanie v Setup a vysvetlenia v Learn. Install gaming teraz zapne aj 32-bit architektúru pre Steam.

## 1.0 (19. december 2026)

- Prvé vydanie: Debian 13, Hyprland, Brave, Nautilus, VS Code, neovim, dock, menu, desať pozadí, slovenské prostredie.
