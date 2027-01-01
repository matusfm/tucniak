# tucniaK. zmeny

Slovenský zrkadlový prepis changelogu. Kanonický zdroj je CHANGELOG.md
v repozitári, anglická kópia v systéme sa z neho generuje pri builde
balíčka, webový changelog a poznámky k vydaniu na GitHube sa berú
z neho. Upravuje sa najprv tam, potom sa zrkadlí sem.

## 1.6.1 (1. januára 2027)

Opravné vydanie s novým ISO, bez nových funkcií. ISO 1.6 nevedelo
dokončiť inštaláciu: konfigurácia mountov v inštalátore vynechala
Debian extra mounty, cieľový systém nemal /proc a krok bootloadera
zlyhal. Verzia 1.6.1 ich vracia. Existujúcich inštalácií 1.6 sa
to netýka a aktualizujú sa cez apt ako zvyčajne.

- Oprava inštalátora: konfigurácia mountov v Calamares znova nesie
  Debian extra mounty pre /proc, /sys, /dev, /run a EFI premenné
  popri btrfs layoute, takže bootloader sa nainštaluje a systém
  po inštalácii nabootuje.
- Licenčné doladenie: SPDX hlavičky vo vlastných skriptoch
  a aplikáciách, aktualizované roky copyrightu a balíček teraz
  nesie `/usr/share/doc/tucniak/copyright` s MIT licenciou.

## 1.6 (1. januára 2027)

- tucniaK. 1.6 spája dva projekty do jedného: tucniaciK. je
  tucniaK. bez GUI a appky pre tucniaciK. idú aj do veľkého
  tucniaK. Prompt oko nižšie pochádza z tohto zlúčenia.
- Mullvad Browser sa pridáva k Brave Origin ako druhý browser;
  Brave Origin zostáva predvolený. Geary je poštová appka,
  Bitwarden nahrádza KeePassXC na heslá (existujúce dáta
  KeePassXC sa nemažú), Aeri hrá hudbu bez účtu a reklám
  a Signal je v docku.
- Prompt terminálu sa mení na živé oko z tucniaciK.: `|°>`
  s bielou rúrou, dýchajúcim mätovým okom a ružovým zobákom, bez
  dolára. Po neúspešnom príkaze oko dýcha načerveno, počas dlhého
  príkazu pulzuje naružovo v pravom hornom rohu, kým príkaz čaká
  na vstup, sedí v rohu nehybne, po skončení dlhého príkazu raz
  žmurkne a pri takmer plnom disku alebo slabej nenabíjanej batérii
  dýcha naoranžovo. Do celoobrazovkových programov nikdy nekreslí.
  `TUCNIAK_PROMPT=still` nechá oko bez animácie,
  `TUCNIAK_PROMPT=plain` dá obyčajné `|>` a `NO_COLOR` vypne
  farby. Existujúce inštalácie dostanú prompt cez bežnú migráciu
  konfigurácií; neskoršie odstránenie riadku promptu z
  `.bash_aliases` sa rešpektuje.
- Kľúče vo fastfetchi dostávajú mätovú farbu oka; logo a moduly
  tucniaK. zostávajú, ako sú.

## 1.5.6 (30. decembra 2026)

Aktualizácia len balíčkom, bez nového ISO. Aktuálne ISO zostáva
1.5.3; čerstvá inštalácia z neho si tento balíček dotiahne pri
prvej aktualizácii.

- Farebné témy nahrádzajú prepínač tmavá a svetlá. Pravý dvojklik
  na plochu otvorí carousel desiatich tém: tucniaK. vo vlastnej
  námorníckej modrej, mätovej a ľadovej bielej zostáva predvolená,
  pridávajú sa Tokyo Night, Catppuccin, Gruvbox, Nord, Everforest,
  Rosé Pine, Matte Black, Hackerman a svetlá Flexoki Light. Téma
  prefarbí lištu, dock, menu, terminál, oznámenia, zámok aj GTK
  aplikácie a každá téma nastaví vlastné predvolené pozadie.
  Téma tucniaK. si drží svojich 23 tapiet, ostatné témy majú
  po jednom generovanom pozadí v duchu palety.
- Nastavenia dostávajú kompletný Bluetooth panel: hľadanie
  zariadení, párovanie s kódom priamo v okne, pripojenie,
  odpojenie, dôvera a zabudnutie zariadení, bez odchodu
  z nastavení do terminálu.

## 1.5.5 (30. decembra 2026)

Opravná aktualizácia len balíčkom, bez nového ISO. Aktuálne ISO
zostáva 1.5.3; čerstvá inštalácia z neho si tento balíček dotiahne
pri prvej aktualizácii.

- Opravuje padanie aktualizácie 1.5.4 na existujúcich
  inštaláciách: balíček obsahoval `/etc/greetd/config.toml`, súbor,
  ktorý patrí balíčku greetd, a dpkg ho odmietol prepísať, takže
  aktualizácia skončila chybou. Konfigurácia greetd je teraz
  v balíčku pod `/usr/share/tucniak/greetd/` a inštaluje ju
  postinst balíčka, pričom pôvodnú konfiguráciu zálohuje ako
  `/etc/greetd/config.toml.tucniak-backup`. Sekcia autologinu live
  session z ISO stromu sa odstraňuje a na nainštalovaný systém sa
  nikdy nedostane. Ak ti aktualizácia 1.5.4 takto padla, spusti raz
  `sudo dpkg --configure -a` na dokončenie prerušených balíčkov
  a potom aktualizuj znova; neforceuj overwrite.
- Build guard teraz zlyhá, ak by balíček znova obsahoval
  `/etc/greetd/config.toml` alebo sekciu live autologinu.

## 1.5.4 (29. decembra 2026)

Opravná aktualizácia len balíčkom, bez nového ISO. Aktuálne ISO
zostáva 1.5.3; čerstvá inštalácia z neho si tento balíček dotiahne
pri prvej aktualizácii. Opravy z auditu 29. decembra 2026.

- Nová aplikácia Nastavenia, etapa 1: jedno okno s 18 sekciami,
  hľadaním, panelmi so živým stavom a obalmi na existujúce nástroje,
  po slovensky aj po anglicky. Má vlastnú ikonku v docku a položku
  v menu; existujúce inštalácie dostanú ikonku v docku cez migráciu
  pri aktualizácii, raz, takže neskoršie odstránenie sa rešpektuje.
- LUKS recovery: nový nástroj `tucniak-luks-recovery` vytvorí
  recovery kľúč do druhého LUKS slotu a zálohu hlavičky, sprievodca
  prvým bootom to na šifrovaných inštaláciách ponúkne a je aj
  v Nastaveniach (Súkromie a bezpečnosť) a v menu. Kľúč je len
  z písmen a pomlčiek, takže sa dá napísať aj v GRUBe s US
  rozložením.
- Aktualizačný balíček teraz doručuje celý systémový strom
  (konfigy, skripty, ikonky, apK.y, Nastavenia, snapshot skripty,
  greetd a Plymouth konfigy) okrem inštalátora Calamares a súborov
  live session. Predtým sa časť stromu k existujúcim inštaláciám
  nikdy nedostala, vrátane apt snapshot hooku, ktorému chýbal
  skript. Závislosti balíčka teraz zodpovedajú tomu, čo doručené
  súbory potrebujú.
- Migrácia konfigov chráni úpravy používateľa trojstrannou
  kontrolou: konfig, ktorý si zmenil, zostáva, nová dodávaná verzia
  sa uloží vedľa neho ako `<súbor>.tucniak-new` a všetko prepísané,
  zachované, pridané aj zlyhané je vypísané v manifeste, v logu
  migrácie a v notifikácii na ploche. Zlyhaná migrácia jedného
  používateľa už neblokuje dpkg ani apt.
- Kategórie aplikácií nikdy neinštalujú celý zväzok: kategórie
  v menu otvárajú apK.y na výber aplikácií po jednej a zvyšné priame
  inštalácie (európske služby, Docker, Steam, Tor Browser, AI
  agenti, firmware, ovládače hardvéru, IRC klient) najprv ukážu
  simuláciu a spýtajú sa na potvrdenie.
- Caffeine hovorí pravdu: je to teraz stavový súbor, nie „hypridle
  nebeží", a spadnutý hypridle sa reštartuje namiesto toho, aby
  obrazovka potichu zostala navždy nezamknutá.
- Release súbor apt repozitára nesie Valid-Until (90 dní), takže
  apt odmietne zastaraný prehratý repozitár.
- Btrfs nie je predvolený v inštalátore: zdroje sú späť na ext4 ako
  predvolenom súborovom systéme, kým snapshoty neprejdú VM
  prototypom s pokazenou aktualizáciou a návratom. Do ISO sa to
  dostane až pri ďalšom major vydaní; ISO 1.5.3 už predvolene
  inštaluje ext4. Ručná voľba Btrfs v inštalátore stále nastaví
  subvolume layout a snapper snapshoty pred aktualizáciami a snapper
  a btrfs-progs sú teraz v zozname balíčkov aj v závislostiach
  aktualizačného balíčka.
- Aeri (hudba bez konta a bez reklám) je pripnutá v zdrojoch ISO
  s overeným kontrolným súčtom, ale balíček ju zatiaľ nedoručuje,
  takže existujúce inštalácie nedostanú mŕtvy spúšťač. Príde
  s ďalším ISO.
- Dokumentácia: nový docs/help.md s hardvérovými požiadavkami,
  pomocou a známymi problémami, LUKS recovery a postupom pri
  pokazenej aktualizácii. Nové SECURITY.md a SUPPORT.md. README
  a AGENTS.md opravené tam, kde ešte opisovali starý dolný dock, päť
  pracovných plôch a stav 1.4, a zoznam verzií už obsahuje aj
  balíčkové 1.5.1 a 1.5.2. Verziové reťazce v zdrojoch ISO sú
  zosynchronizované na 1.5.3.
- Changelog zjednotený na jeden zdroj (CHANGELOG.md v repozitári),
  slovenská kópia v systéme ho zrkadlí; záznam 1.5 už netvrdí, že
  Vicinae, Voxtype a Pika Backup vyšli ako súčasť vydania, nie sú
  jeho súčasťou.

## 1.5.3 (28. decembra 2026)

- Opravné vydanie s novým ISO aj aktualizačným balíčkom, výnimka z pravidla, že minor verzie idú len balíčkom, lebo tieto chyby vznikajú pri inštalácii a samotný balíček čerstvej inštalácii nepomôže. Žiadne nové funkcie.
- Oprava inštalátora: odstránenie Calamares už neodstráni KDE Connect a balíček tucniak s ním. kio6, kded6 a kwallet6 zostávajú nainštalované, lebo kdeconnect od nich tvrdo závisí; poznámka z 1.5, že ich potreboval len Calamares, bola nesprávna.
- Secure Boot: nainštalovaný systém teraz vždy dostane shim a podpísaný Debian GRUB, aj keď sa inštaluje s vypnutým Secure Bootom, takže po jeho zapnutí systém stále nabootuje. Secure Boot používa Debian shim a EFI adresár debian, tak to podpísaný Debian GRUB vyžaduje; dual boot so skutočným Debianom na tom istom ESP môže kolidovať.
- SSH server zostáva po inštalácii vypnutý, ako bolo rozhodnuté v 1.5, a zapína sa z menu Nastavenia. Inštalátor ho už nezapína poza chrbát používateľa. Firewall povoľuje SSH len cez Tailscale.
- Opravená čerstvá offline inštalácia: dock a predvolená tapeta Polárna žiara fungujú hneď po inštalácii, bez čakania na prvú aktualizáciu. Inštalátor pri odstraňovaní svojej ikony kazil dock.json a časť súborov v ISO mohla mať oprávnenia 660, takže ich používateľ nevedel čítať. Build ISO teraz nahlas zlyhá, ak je niektorý dodávaný súbor nečitateľný.
- Režim bez stôp už sám neotvára inštalátor a pripojené USB disky nemountuje automaticky na zápis. Text v menu teraz jasne hovorí, čo režim nerobí: nešifruje sieťovú prevádzku, nezapína Tor, nemaže RAM pri vypnutí a nezakrýva stopy v sieti, u poskytovateľa internetu ani vo firmvéri počítača.
- Ikonka inštalátora po inštalácii v docku nezostáva a migrácia pri aktualizácii ju odstráni aj z existujúcich inštalácií.
- Varovanie o LUKS hesle v live systéme, slideshow inštalátora, changelogu a na stránke: heslo s číslami alebo symbolmi napísané na slovenskej klávesnici sa v GRUBe s US rozložením nemusí dať napísať. Odporúčané je heslo z písmen bez diakritiky.
- Labky tučniaka vo fastfetch sú symetrické.

## 1.5.2 (26. decembra 2026)

- Aktualizácia len balíčkom, bez nového ISO. Dock sa presúva do zvislej lišty naľavo, stále viditeľnej, bez skrývania a bez animácií, so spoločným rámom s hornou lištou. Obe lišty majú 44 px, logo tucniaK. je hore v ľavej lište a otvára menu, workspaces začínajú naľavo v hornej lište. Sada aplikácií sa nemení.
- Nová ikonka terminálu foot: podčiarkovníkový kurzor prvý naľavo, potom stopa v tvare pôvodného loga foot, v námorníckej modrej a mätovej s mätovým rámom.
- Trojuholníky sieťovej aktivity pred tlačidlom napájania v hornej lište: upload hore, download dole, mätové pri aktivite, tlmené v pokoji, červené pri strate spojenia. Tooltip ukazuje rozhranie a rýchlosti.
- Dátum v hornej lište ukazuje len dátum, bez skratky dňa v týždni.
- Každý nový terminál foot raz spustí fastfetch, potom skontroluje čakajúce aktualizácie a vypíše nápovedu s príkazom na aktualizáciu. Nič sa neinštaluje automaticky, voľba zostáva na používateľovi. Vypnutie cez TUCNIAK_NO_FASTFETCH=1, len kontrola aktualizácií cez TUCNIAK_NO_UPDATE_CHECK=1.

## 1.5.1 (25. decembra 2026)

- Oprava len balíčkom, bez nového ISO. Balíček 1.5 dodával časť súborov s oprávneniami 660, takže bežní používatelia nevedeli čítať časti skel, ikonky docku, tapety a preklady menu a migrácia konfigurácie sa zastavila na prvom nečitateľnom súbore, hoci apt hlásil úspech. Build balíčka teraz všetky dodávané súbory sprístupní na čítanie cez chmod a+rX a zlyhá, ak je niektorý súbor stále nečitateľný. Migrácia pokračuje aj po jednom zlom súbore, nahlási každý zlyhaný súbor a skončí s nenulovým kódom a postinst balíčka chyby migrácie už neskrýva.

## 1.5 (25. decembra 2026)

- Polárna žiara je predvolená tapeta od 1.5, na ploche aj na lock screene. Existujúce inštalácie si nechávajú zvolenú tapetu.
- Len dve témy, tmavá a svetlá, žiadne ďalšie. Pravý dvojklik na prázdnu plochu otvorí výber témy ako výber tapety: šípky alebo klik prepínajú Tmavú (námornícka modrá a mätová) a Svetlú (tá istá paleta prevrátená do svetlých kontrastných farieb), horná lišta, dock, menu a náhľad terminálu naživo, Enter uloží, Esc vráti. Šesť ďalších tém menu, ktoré volali chýbajúci skript, je preč.
- Posledné dve tapety vybrané z návrhov: Jazero a Cesta, v dvojklikovom výbere aj v menu Štýl. Dvadsaťtri tapiet dokopy, sada je uzavretá.
- Ďalšie dve tapety vybrané z návrhov: Oblúky a Lomy, v dvojklikovom výbere aj v menu Štýl. Dvadsaťjeden tapiet dokopy.
- Tri ďalšie tapety vybrané z návrhov: Maják, Les v hmle a Ľadovec a mesiac, v dvojklikovom výbere aj v menu Štýl. Devätnásť tapiet dokopy.
- Štyri ďalšie tapety vybrané z návrhov: Polárna žiara, Hory a slnko, Stopy v snehu a Signál, v dvojklikovom výbere aj v menu Štýl. Šestnásť tapiet dokopy.
- Dve nové tapety vybrané z návrhov: Mätové vlny a Tučniak na ľade, v dvojklikovom výbere aj v menu Štýl. Dvanásť tapiet dokopy.
- Aktualizačný balíček a repozitár: balíček tucniak (1.5) nesie konfigurácie plochy, skripty, ikonky a apK.y a závisí od predvolených aplikácií. Slúži z podpísaného apt repozitára na files.kacmar.online/tucniak/apt, takže existujúce inštalácie dostávajú nové verzie cez apt a odznak aktualizácií v hornej lište namiesto nového ISO. Inštalácia novej verzie migruje používateľské konfigurácie a zachová tapetu, jazyk, položky používateľského menu, mierku displeja a tému. Existujúce inštalácie pred 1.5 si repozitár pridajú raz bootstrap príkazom na stránke tucniaK.
- Výber tapety sa po dvojkliku znova viditeľne otvára. python3-gi-cairo je teraz výslovný balíček, lebo audit konzistentnosti odstránil Loupe a jeho osirotené závislosti vzali so sebou konvertor Cairo, takže výber sa otváral ako neviditeľná vrstva, ktorá blokovala plochu. Klik mimo výberu ho teraz zruší a chyby výberu idú do runtime logu namiesto zmiznutia.
- Odznak aktualizácií v hornej lište sa obnovuje každých 60 sekúnd a hneď po každej apt inštalácii, aktualizácii alebo update cez apt hook, ktorý signalizuje Waybar. Predtým sa obnovoval len raz za hodinu, takže počet zostával zastaraný aj po aktualizácii.
- Ikonka LocalSend v docku si necháva pôvodný tvar loga, prefarbená do odtieňov námorníckej modrej a mätovej tucniaK., aby ladila s ostatnými ikonkami docku.
- Terminál foot sa otvára s väčším predvoleným písmom, JetBrains Mono 14 namiesto 11.
- Čistenie docku: pripnutie Telefón je teraz LocalSend s normálnou ikonkou a menom, Záloha už v docku pripnutá nie je (funkcia zálohy zostáva v menu a indikátore hornej lišty), ikonka KeePassXC v docku si necháva tvar vo farbách tucniaK., námorníckej modrej a mätovej, a lev Brave Origin zostáva typický lev, prefarbený na námornícku modrú a mätovú.
- Thunar dostáva ikonku docku vo farbách tucniaK., mätovú a bielu zložku v mätovom zaoblenom štvorci na námorníckej modrej, v súlade s ikonkami foot a VSCodium. Každá ikonka docku teraz pri prejdení myšou ukazuje meno aplikácie.
- VSCodium dostáva ikonku docku vo farbách tucniaK., mätové a biele kódové zátvorky v mätovom zaoblenom štvorci na námorníckej modrej, v súlade s ikonkami foot.
- Terminál foot dostáva vlastnú ikonku docku vo farbách tucniaK.: holá stopa ako pôvodné logo foot v mätovom zaoblenom štvorci na námorníckej modrej, s podčiarkovníkovým kurzorom v pravom dolnom rohu.
- Predvolené aplikácie: Satty anotácia na Print a OCR/QR snímanie na Shift+Print, launcher fuzzel, LocalSend a KDE Connect ako jedna funkcia Telefón, KeePassXC-full, prednastavenie mikrofónu EasyEffects, OpenSnitch s predpripraveným zoznamom povolených a Piper čítanie nahlas s hlasom sťahovaným na požiadanie. LocalSend, KeePassXC a Diktovanie sú pripnuté v docku. Diktovanie, telefón, záloha, mikrofón a firewall sa ukazujú ako stavové indikátory v hover skupine hornej lišty, aktívne zostávajú viditeľné. Vicinae, Voxtype a Pika Backup nie sú súčasťou vydania 1.5: položky a indikátory Diktovanie a Záloha sú pripravené, ale Voxtype a Pika nie sú nainštalované a o ich zaradení sa ešte rozhoduje a Vicinae je len plánované, dodávaným launcherom je fuzzel. Skoršie znenie tejto poznámky všetky tri nesprávne uvádzalo ako dodávané predvolené aplikácie.
- Audit nekonzistentností opravený celý: menu len Super+M, predvolené aplikácie Thunar, imv, Evince a Mousepad vrátane PDF, textu a archívov, Loupe, Seahorse, notification-daemon, htop a vim-tiny preč, nastavenia na jednom mieste v menu a duplicity skryté z launchera, hodiny bežia v jednej kópii, tri workspaces všade, skratky emoji a nočného svetla fungujú, odhlásenie len z menu Systém, kanshi je jediný zdroj displejov, téma sa zapisuje aj do gsettings, SSH server je predvolene vypnutý a zapína sa v menu Nastavenia, ModemManager a avahi predvolene vypnuté, portály majú portals.conf, snímky idú do Obrázky/Snímky a nahrávky do Videá, indikátory majú ikonky v štýle lišty.
- Inšpirácie z macOS, ktoré Omarchy nemá: Quick Look medzerníkom v Thunare (obrázky, prvá strana PDF a text bez otvárania aplikácie), hot corners (ľavý horný roh menu, pravý horný zámok, dolné rohy prepínajú plochu), Mission Control prehľad plôch a okien na Super+Tab alebo F3, náhľad snímky v rohu s Otvoriť a Upraviť a gestá touchpadu tromi prstami (vodorovne prepína plochu, hore otvorí prehľad).
- Hover indikátory v hornej lište pred dátumom, ako v Omarchy: caffeine, nerušiť, nočné svetlo a nahrávanie obrazovky. Aktívne svietia stále, neaktívne sa ukážu pri prejdení myšou, klik prepína. Používajú tie isté mechanizmy ako menu Prepínače a Akcie, žiadne duplicity. Nočné svetlo funguje cez Hyprland screen shader, položka v menu predtým volala chýbajúci skript.
- Tray ikonky vpravo sú schované v hover zásuvke, sieť, zvuk, batéria a napájanie zostávajú viditeľné. Stav batérie je v lište.
- Naľavo v hornej lište je len logo tučniaka a tri workspaces, bez nápisu tucniaK.
- Dvojbodka v hodinách hornej lišty bliká pol sekundy viditeľná a pol sekundy neviditeľná, jeden blik za sekundu. Dátum zostáva mätový, čas biely, názov dňa nasleduje zvolený jazyk.
- Dvojklik na prázdnu plochu otvorí výber pozadia, ako v Omarchy: carousel z desiatich obrázkov pozadí, nie textový zoznam. Šípky, koliesko myši alebo klik carousel posúvajú a pozadie sa ukazuje naživo, Enter alebo klik na stredný obrázok voľbu uloží aj po reštarte, Esc vráti pôvodné pozadie. Kliky v oknách, hornej lište a docku sa správajú ako predtým.
- Plasma System Settings sa už neukazuje v menu ani v spúšťači. Prišlo ako závislosť, v tucniaK. nemá žiadne moduly a otváralo sa prázdne s textom, že žiadne položky nezodpovedajú vyhľadávaniu. Menu teraz rešpektuje OnlyShowIn/NotShowIn a skrýva položky nastavení Plasmy; skutočné nastavenia zostávajú v menu Nastavenia.
- Pozostatky KDE a Plasmy prešli celým auditom. Reťaz bola Calamares, ktorý cez libkf6parts6 potrebuje kio6, a kio6 odporúča systemsettings, ktoré odporúča démona Plasma aktivít. Balíčky systemsettings, plasma-activities-bin a kactivitymanagerd sú teraz blokované apt pinmi pri stavbe obrazu aj v nainštalovanom systéme, vyhodené v build hooku a inštalátor ich odstraňuje spolu s kio6, kded6 a kwallet6, ktoré potreboval len Calamares. Knižnice KDE Frameworks, na ktorých stoja Calamares a apK.y, zostávajú.
- Menu otvára len Super+M. Samotný Super ho už neotvorí.
- Hodiny v hornej lište: dátum je mätový, čas biely ako počasie. Názov dňa nasleduje zvolený jazyk, locale hodín sa nastavuje výslovne a prepínač jazyka ho aktualizuje, už nezostáva po anglicky.
- Text hornej lišty je o dve veľkosti väčší.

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
