# Záloha podpisového GPG kľúča a revokácia

Podpisový kľúč `tucniaK <tucniak@kacmar.online>`, fingerprint
`918A 895A 0220 E14C CE3D 79B5 CE7F 41BD 2216 B315`, podpisuje ISO
aj apt repozitár. Súkromný kľúč žije len na optiplexe. Bez offline
kópie a revokačného certifikátu znamená strata optiplexu koniec
dôvery v ISO aj repozitár: nový kľúč by používatelia nemali ako
rozlíšiť od útočníkovho. Tento návod je runbook pre Matúša, skript
je `packaging/gpg-backup.sh`. Agenti kľúč nečítajú, nekopírujú ani
nepresúvajú, skript spúšťa Matúš na optiplexe.

English summary below.

## Čo má existovať

- Šifrovaná záloha súkromného kľúča na dvoch offline médiách na dvoch
  rôznych miestach, napríklad USB kľúč doma a druhý u rodičov.
  Záloha vo Vaultwardene je tretia vrstva, nie náhrada offline médií:
  Vaultwarden beží na tom istom hardvéri ako kľúč.
- Šifrovaný revokačný certifikát na inom médiu než záloha kľúča,
  s iným heslom zálohy. Revokácia kľúč zabije, podpisovať nevie.
  Kto má kľúč aj revokáciu, vie oboje, preto oddelene.
- Heslá záloh v správcovi hesiel a/alebo na papieri, oddelene od médií.
- Kontrolné súčty záloh zapísané mimo médií.

## Postup zálohy

1. Priprav dve prázdne alebo určené offline médiá, pripoj ich na
   optiplex a zisti ich mount pointy, napríklad `/media/matus/USB1`
   a `/media/matus/USB2`.
2. Na optiplexe v repozitári spusti:

   ```sh
   ./packaging/gpg-backup.sh /media/matus/USB1 /media/matus/USB2
   ```

3. Skript overí fingerprint kľúča na tomto stroji a odmietne zapisovať
   do git repozitára aj do jedného spoločného adresára. Potom:
   - exportuje súkromný kľúč cez FIFO v pamäti rovno do symetrického
     šifrovania AES256 heslom, ktoré zadáš cez pinentry. Plaintext
     kľúča sa nikdy nezapíše na disk. Výstup je
     `tucniak-signing-key-<dátum>.asc.gpg`, práva 600, vedľa neho
     verejný kľúč a README s fingerprintom.
   - vygeneruje revokačný certifikát (gpg sa opýta na dôvod, zvoľ
     1 key compromised alebo 3 key superseded, text môže byť prázdny)
     a zašifruje ho iným heslom do druhého adresára ako
     `tucniak-revocation-<dátum>.asc.gpg`.
   - vypíše SHA256 oboch súborov a ponúkne overenie zálohy kľúča
     dešifrovaním v pamäti: fingerprint z dešifrovaného kľúča musí
     sedieť, nič sa neimportuje a nič plaintextové sa nezapisuje.
4. Médiá odpoj a ulož na dve rôzne miesta. Heslá záloh ulož oddelene.
5. Druhú kópiu zálohy kľúča sprav opakovaním kroku 2 s iným médiom
   namiesto prvého adresára, alebo skopírovaním šifrovaného súboru.
   Šifrovaný súbor sa kopírovať smie, plaintext nikdy.
6. Po každej zmene kľúča (heslo, expirácia, podkľúče, user ID) zálohu
   zopakuj. Stará záloha pozná len starý stav kľúča.

## Heslo a expirácia kľúča

Kľúč má mať vlastné heslo, aj keď záloha má svoje: heslo kľúča chráni
kópiu na optiplexe pri krádeži disku alebo účtu. Nastavenie alebo
zmena, interaktívne na optiplexe:

```sh
gpg --change-passphrase tucniak@kacmar.online
```

Podpisovanie potom pýta heslo cez gpg-agent, ktorý si ho chvíľu
pamätá. Po zmene hesla zopakuj zálohu.

Expirácia núti pravidelne potvrdiť, že kľúč je stále pod kontrolou,
a obmedzí škodu pri úniku. Nastavenie na dva roky vrátane podkľúčov:

```sh
gpg --quick-set-expire tucniak@kacmar.online 2y
gpg --quick-set-expire tucniak@kacmar.online 2y '*'
gpg --export --armor tucniak@kacmar.online > tucniak-public.asc
```

Po nastavení expirácie treba nový verejný kľúč zverejniť všade, kde
je starý: tento repozitár, R2 vedľa ISO a v apt repozitári, a nový
update balíček ho doručí do `/usr/share/keyrings/` používateľov.
Fingerprint sa nemení. Urob to výrazne pred expiráciou, nie po nej:
expirovaný kľúč apt odmietne a používatelia bez nového verejného
kľúča prestanú dostávať aktualizácie. Predĺženie expirácie je
ten istý príkaz s novou dobou, potom znova zverejniť a zazálohovať.

## Valid-Until repozitára

`packaging/build-repo.sh` vkladá do Release súboru `Valid-Until`
predvolene 90 dní od zostavenia, pred podpisom, takže podpis ho
kryje. Apt po tomto dátume repozitár odmietne, čo chráni pred
prehratím starého podpísaného repozitára. Cena je prevádzková:
pred vypršaním treba repozitár znova zostaviť, podpísať a zverejniť,
aj keď sa nič nezmenilo, inak používatelia prestanú dostávať
aktualizácie. Dĺžku mení `TUCNIAK_REPO_VALID_DAYS`.

## Obnova a rotácia

Strata optiplexu, kľúč neunikol: na novom stroji importuj zálohu,

```sh
gpg --decrypt tucniak-signing-key-<dátum>.asc.gpg | gpg --import
gpg --fingerprint tucniak@kacmar.online
```

fingerprint musí byť `918A 895A 0220 E14C CE3D 79B5 CE7F 41BD 2216 B315`.
Potom nastav dôveru `gpg --edit-key tucniak@kacmar.online`, príkaz
`trust`, úroveň 5, a pokračuj v podpisovaní ako predtým.

Únik alebo podozrenie na únik kľúča: revokuj a rotuj.

1. Zverejni revokáciu: dešifruj certifikát, importuj ho a zverejni
   revokovaný verejný kľúč na webe, v repozitári a na R2.

   ```sh
   gpg --decrypt tucniak-revocation-<dátum>.asc.gpg | gpg --import
   gpg --export --armor tucniak@kacmar.online > tucniak-public-revoked.asc
   ```

2. Vygeneruj nový kľúč, nový fingerprint zverejni na webe a v
   repozitári nezávisle od R2, aby sa dal overiť aj pri kompromitácii
   úložiska.
3. Prepodpíš repozitár a ISO novým kľúčom, vydaj update balíček
   s novým keyringom a bootstrap skriptom s novým fingerprintom.
   Používatelia so starým kľúčom dostanú chybu podpisu, preto o rotácii
   napíš na web, do changelogu a na IRC.
4. Nový kľúč hneď zazálohuj týmto postupom vrátane revokácie.

## Čo zostáva fyzicky na Matúša

- Spustiť `packaging/gpg-backup.sh` na optiplexe s dvoma médiami,
  zadať dve rôzne heslá záloh a uložiť médiá aj heslá oddelene.
- Rozhodnúť a prípadne nastaviť heslo kľúča a expiráciu, potom
  zverejniť nový verejný kľúč a zopakovať zálohu.
- Strážiť Valid-Until: repozitár prepodpísať pred vypršaním.

---

# Signing key backup and revocation (English summary)

The signing key `tucniaK <tucniak@kacmar.online>`, fingerprint
`918A 895A 0220 E14C CE3D 79B5 CE7F 41BD 2216 B315`, signs the ISO
and the apt repository, and the private key lives only on the
optiplex. Run `./packaging/gpg-backup.sh <dir1> <dir2>` there with
two different offline media: it verifies the fingerprint, exports
the secret key through an in-memory FIFO straight into AES256
symmetric encryption with a passphrase you type into pinentry, so
plaintext key material never reaches disk, and writes a separately
encrypted revocation certificate to the second directory under a
different passphrase. It refuses to write into a git work tree and
offers an in-memory decrypt-and-check of the backup fingerprint.
Store media and passphrases apart, keep two copies of the key
backup in two places, and repeat after every key change. Give the
key its own passphrase and a two-year expiry, republishing the
public key everywhere well before expiry. The repository Release
file carries a 90-day Valid-Until from `packaging/build-repo.sh`;
re-sign and republish before it lapses. Recovery, revocation and
rotation steps are in the Slovak text above.
