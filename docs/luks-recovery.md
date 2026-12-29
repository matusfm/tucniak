# LUKS recovery kľúč a záloha hlavičky

Šifrovaný disk nemá zadné dvierka. Zabudnuté LUKS heslo alebo poškodená
LUKS hlavička na začiatku oddielu znamená totálnu stratu dát. Preto má
tucniaK. nástroj `tucniak-luks-recovery`, ktorý vytvorí záchranný
recovery kľúč do ďalšieho LUKS slotu a zálohu hlavičky každého
šifrovaného oddielu.

English version below.

## Kedy a kde

Hneď po inštalácii so šifrovaním, kým si heslo čerstvo pamätáš.
Sprievodca prvým bootom to ponúkne sám. Neskôr kedykoľvek:

- Nastavenia, sekcia Súkromie a bezpečnosť, riadok LUKS recovery kľúč
- menu Super+M, položka Nastavenia: LUKS recovery kľúč a záloha hlavičky
- terminál: `tucniak-luks-recovery`, stav bez zásahu ukáže
  `tucniak-luks-recovery status`

## Čo nástroj robí

1. Nájde všetky LUKS oddiely z `/etc/crypttab` a koreňového systému,
   teda typicky systémový oddiel a samostatný šifrovaný swap oddiel.
2. Vygeneruje recovery kľúč: 8 skupín po 4 malých písmenách oddelených
   pomlčkami, napríklad `abcd-efgh-ijkl-mnop-qrst-uvwx-yzab-cdef`.
   Len písmená a pomlčky zámerne, aby sa dal napísať aj v GRUBe s US
   rozložením klávesnice. Číslice a symboly zo slovenskej klávesnice
   sú známa pasca, kvôli ktorej sa heslo pri boote nemusí dať napísať.
3. Kľúč najprv zapíše do `~/tucniak-luks-recovery-<dátum>/recovery-key.txt`
   (práva 600, adresár 700), až potom ho pridá do ďalšieho slotu každého
   LUKS oddielu. Súčasné heslo zadávaš priamo cryptsetupu, nástroj ho
   nečíta ani neukladá. Po pridaní kľúč overí testom odomknutia.
4. Uloží zálohu hlavičky každého oddielu ako `luks-header-<uuid>.img`
   a návod `README.txt` do toho istého adresára.
5. Ponúkne zmazanie lokálnej kópie po skopírovaní mimo disk.

Recovery kľúč sa nevytvára automaticky v inštalátore. V inštalátore by
vznikol bez toho, aby si ho videl, a ležal by v domovskom adresári
vnútri šifrovaného disku, kde je pri zabudnutom hesle nedostupný
a pri odomknutom systéme čitateľný každým procesom používateľa.
Vytvorenie pri prvom boote s tvojím heslom a okamžitým skopírovaním
mimo disk je bezpečnejšia cesta.

## Čo musíš spraviť ty

- Skopíruj recovery kľúč a zálohy hlavičiek mimo tento disk: USB kľúč,
  správca hesiel, papier v zásuvke. Ideálne na dve rôzne miesta.
- Lokálny adresár `~/tucniak-luks-recovery-*` potom zmaž. Kto má
  recovery kľúč, odomkne celý disk, takže ho nenechávaj ležať v home.
- Záloha hlavičky sama dáta neodomkne, spolu s recovery kľúčom alebo
  heslom áno. Po každej zmene LUKS hesla alebo slotov vytvor novú
  zálohu hlavičky, stará nemusí poznať nové sloty.

## Obnova

Zabudnuté heslo: pri výzve LUKS pri štarte napíš recovery kľúč presne
vrátane pomlčiek. Po prihlásení si nastav nové heslo a vytvor nový
recovery kľúč, starý slot odstráň cez `cryptsetup luksKillSlot`.

Poškodená hlavička: nabootuj z live USB a obnov hlavičku zo zálohy,
až potom odomykaj heslom alebo recovery kľúčom:

```sh
sudo cryptsetup luksHeaderRestore /dev/sdXN \
  --header-backup-file luks-header-<uuid>.img
```

## Swap

Inštalátor (Calamares) pri šifrovanej inštalácii vytvorí swap ako
samostatný LUKS oddiel s rovnakým heslom ako systém, nie vnútri
systémového LUKS a nie ako nešifrovaný oddiel. Pri boote ho odomyká
keyfile `/crypto_keyfile.bin`, ktorý inštalátor zaregistruje do
všetkých LUKS oddielov a vloží do initramfs vnútri šifrovaného
systému. Recovery kľúč preto nástroj pridáva aj do swap oddielu.
Skutočný stav na tvojom stroji ukáže `tucniak-luks-recovery status`,
vrátane varovania, ak swap šifrovaný nie je (napríklad po ručnom
particionovaní).

---

# LUKS recovery key and header backup (English)

An encrypted disk has no back door. A forgotten LUKS passphrase or a
damaged LUKS header means total data loss. tucniaK. therefore ships
`tucniak-luks-recovery`, which creates a rescue recovery key in
another LUKS slot plus a header backup of every encrypted partition.

Run it right after an encrypted install, while you still remember the
passphrase. The first-boot wizard offers it. Later it lives in
Settings, Privacy and security, in the Super+M menu under Setup, and
as `tucniak-luks-recovery` in a terminal (`status` shows the current
state without changing anything).

The tool finds all LUKS partitions from `/etc/crypttab` and the root
filesystem, generates a recovery key of 8 groups of 4 lowercase
letters separated by hyphens (letters and hyphens only, so it can be
typed in GRUB with a US keyboard layout), writes it to
`~/tucniak-luks-recovery-<date>/recovery-key.txt` with mode 600
before adding it to another slot of every LUKS partition, verifies it
with a test unlock, and saves `luks-header-<uuid>.img` backups next
to it. You type the current passphrase to cryptsetup itself; the tool
never reads or stores it. The key is not created automatically in the
installer, because it would then sit unseen inside the encrypted
disk, unreachable exactly when the passphrase is forgotten.

Your part: copy the recovery key and header backups off this disk
(USB stick, password manager, paper), ideally to two places, then
delete the local directory. Whoever has the recovery key unlocks the
whole disk. Make a fresh header backup after every LUKS passphrase
or slot change.

Forgotten passphrase: type the recovery key, hyphens included, at the
LUKS prompt during boot. Damaged header: boot the live USB and run
`cryptsetup luksHeaderRestore` with the backup file before unlocking.

Swap: with an encrypted install, Calamares creates swap as a separate
LUKS partition with the same passphrase as the system, unlocked at
boot by the `/crypto_keyfile.bin` keyfile registered in all LUKS
partitions and embedded in the initramfs inside the encrypted system.
It is neither inside the root LUKS nor a plain partition. The tool
adds the recovery key to the swap partition too, and `status`
reports the real state, including a warning if swap is not encrypted.
