#!/bin/sh
# SPDX-License-Identifier: MIT
# Copyright (c) 2026-2027 Matúš Kačmár
# Offline záloha podpisového GPG kľúča tucniaK. a revokačného certifikátu.
#
# Spúšťa sa ručne na stroji, kde žije súkromný kľúč (optiplex), a len
# Matúšom. Skript kľúč nikam neposiela a plaintext kľúča nikdy nezapíše
# na disk: export ide cez pipe rovno do symetrického šifrovania heslom,
# ktoré zadáva Matúš cez pinentry. Heslá záloh nepatria do argumentov,
# premenných prostredia ani do tohto repozitára.
#
# Použitie:
#   ./packaging/gpg-backup.sh /media/.../usb1 /media/.../usb2
# Prvý adresár: šifrovaná záloha kľúča + verejný kľúč + fingerprint.
# Druhý adresár: šifrovaný revokačný certifikát. Musia to byť dva rôzne
# adresáre, ideálne dve rôzne médiá na dvoch rôznych miestach. Revokácia
# patrí oddelene od kľúča: kto má oboje, vie kľúč aj zabiť, aj zneužit.
# Podrobný postup a obnova: docs/gpg-zaloha.md
set -eu
umask 077

KEY_ID=${TUCNIAK_GPG_KEY:-tucniak@kacmar.online}
EXPECTED_FPR=918A895A0220E14CCE3D79B5CE7F41BD2216B315

if [ $# -ne 2 ]; then
    echo "Použitie: $0 <adresár-na-zálohu-kľúča> <adresár-na-revokáciu>" >&2
    echo "Dva rôzne adresáre, ideálne dve rôzne offline médiá." >&2
    exit 2
fi
KEY_DIR=$1
REVOKE_DIR=$2

for dir in "$KEY_DIR" "$REVOKE_DIR"; do
    [ -d "$dir" ] || { echo "Adresár neexistuje: $dir" >&2; exit 1; }
    [ -w "$dir" ] || { echo "Do adresára sa nedá zapisovať: $dir" >&2; exit 1; }
    # Záloha nikdy do git repozitára: odtiaľ by mohla odísť pushom.
    case "$(cd "$dir" && pwd)" in
        */tucniak-repo*|*/.git*)
            echo "Odmietam zapisovať do repozitára: $dir" >&2; exit 1 ;;
    esac
    if git -C "$dir" rev-parse --git-dir >/dev/null 2>&1; then
        echo "Odmietam zapisovať do git pracovného stromu: $dir" >&2; exit 1
    fi
done
if [ "$(cd "$KEY_DIR" && pwd)" = "$(cd "$REVOKE_DIR" && pwd)" ]; then
    echo "Záloha kľúča a revokácia musia ísť do dvoch rôznych adresárov." >&2
    exit 1
fi

# Len metadáta: over, že na tomto stroji je ten správny súkromný kľúč.
actual_fpr=$(gpg --batch --with-colons --list-secret-keys "$KEY_ID" 2>/dev/null \
    | awk -F: '$1 == "fpr" { print $10; exit }')
if [ -z "$actual_fpr" ]; then
    echo "Súkromný kľúč $KEY_ID sa na tomto stroji nenašiel." >&2
    echo "Skript patrí na optiplex, kde kľúč žije." >&2
    exit 1
fi
if [ "$actual_fpr" != "$EXPECTED_FPR" ]; then
    echo "Fingerprint nesedí!" >&2
    echo "  očakávaný: $EXPECTED_FPR" >&2
    echo "  nájdený:   $actual_fpr" >&2
    exit 1
fi
echo "Kľúč: $KEY_ID"
echo "Fingerprint: $actual_fpr"
gpg --list-secret-keys "$KEY_ID"
echo
echo "Ak kľúč nemá heslo ani expiráciu, pozri docs/gpg-zaloha.md."
echo "Záloha nižšie je chránená vlastným heslom bez ohľadu na heslo kľúča."
printf 'Pokračovať? Napíš ANO: '
read -r answer
case "$answer" in ANO|ano) ;; *) echo "Zrušené."; exit 1 ;; esac

stamp=$(date +%Y%m%d)
key_file="$KEY_DIR/tucniak-signing-key-$stamp.asc.gpg"
revoke_file="$REVOKE_DIR/tucniak-revocation-$stamp.asc.gpg"
for f in "$key_file" "$revoke_file"; do
    [ -e "$f" ] && { echo "Súbor už existuje, neprepisujem: $f" >&2; exit 1; }
done

echo
echo "1/2 Záloha súkromného kľúča do $key_file"
echo "    Zadaj silné heslo zálohy (pinentry). Zapíš si ho do správcu hesiel"
echo "    alebo na papier oddelene od média. Bez neho je záloha nepoužiteľná."
# Plaintext len cez FIFO v pamäti, na disk ide len šifrovaný výstup.
# FIFO namiesto pipe, aby sa dal skontrolovať exit status oboch gpg:
# POSIX sh nemá pipefail a zlyhaný export by inak zašifroval prázdno.
fifo=$(mktemp -u)
mkfifo -m 600 "$fifo"
trap 'rm -f "$fifo"' EXIT INT TERM
gpg --export-secret-keys --armor "$KEY_ID" > "$fifo" &
export_pid=$!
gpg --symmetric --cipher-algo AES256 --armor --output "$key_file" < "$fifo"
wait "$export_pid" || { rm -f "$key_file"; echo "Export kľúča zlyhal, čiastočná záloha zmazaná." >&2; exit 1; }
chmod 600 "$key_file"
[ -s "$key_file" ] || { echo "Záloha kľúča je prázdna, niečo zlyhalo." >&2; exit 1; }

# Verejný kľúč a fingerprint môžu byť pri zálohe nešifrované.
gpg --export --armor "$KEY_ID" > "$KEY_DIR/tucniak-public-$stamp.asc"
{
    echo "tucniaK. signing key backup, $stamp"
    echo "Key: $KEY_ID"
    echo "Fingerprint: $actual_fpr"
    echo "Restore: gpg --decrypt tucniak-signing-key-$stamp.asc.gpg | gpg --import"
    echo "Full runbook: docs/gpg-zaloha.md in the tucniak repository."
} > "$KEY_DIR/README-tucniak-key-$stamp.txt"
chmod 600 "$KEY_DIR/tucniak-public-$stamp.asc" "$KEY_DIR/README-tucniak-key-$stamp.txt"

echo
echo "2/2 Revokačný certifikát do $revoke_file"
echo "    gpg sa opýta na dôvod revokácie (zvoľ 1 = key compromised"
echo "    alebo 3 = key superseded, text môže byť prázdny) a na potvrdenie."
echo "    Potom zadaj INÉ heslo zálohy než pri kľúči."
# --gen-revoke je interaktívne (pýta sa cez terminál); výstup ide
# cez to isté FIFO do šifrovania, plaintext na disk nejde.
gpg --gen-revoke --armor "$KEY_ID" > "$fifo" &
revoke_pid=$!
gpg --symmetric --cipher-algo AES256 --armor --output "$revoke_file" < "$fifo"
wait "$revoke_pid" || { rm -f "$revoke_file"; echo "Generovanie revokácie zlyhalo, čiastočný súbor zmazaný." >&2; exit 1; }
chmod 600 "$revoke_file"
[ -s "$revoke_file" ] || { echo "Revokácia je prázdna, niečo zlyhalo." >&2; exit 1; }

echo
echo "Kontrolné súčty (zapíš si ich mimo médií, napríklad do Vaultwardenu):"
sha256sum "$key_file" "$revoke_file" | tee "$KEY_DIR/tucniak-key-backup-$stamp.sha256"
chmod 600 "$KEY_DIR/tucniak-key-backup-$stamp.sha256"

echo
printf 'Overiť zálohu kľúča dešifrovaním v pamäti (fingerprint musí sedieť)? Napíš ANO: '
read -r answer
case "$answer" in
    ANO|ano)
        # Dešifrovaný kľúč ide len cez pipe do --show-keys, nič sa
        # neimportuje a nič plaintextové sa nezapisuje na disk.
        verified_fpr=$(gpg --decrypt "$key_file" 2>/dev/null \
            | gpg --batch --with-colons --show-keys 2>/dev/null \
            | awk -F: '$1 == "fpr" { print $10; exit }')
        if [ "$verified_fpr" = "$EXPECTED_FPR" ]; then
            echo "Overené: záloha obsahuje kľúč $verified_fpr."
        else
            echo "POZOR: overenie zlyhalo (fingerprint: ${verified_fpr:-žiadny})." >&2
            echo "Zálohu nepovažuj za hotovú, zopakuj postup." >&2
            exit 1
        fi
        ;;
    *)
        echo "Neoverené. Overenie odporúčam, záloha bez testu je len nádej."
        ;;
esac

echo
echo "Hotovo. Teraz fyzicky:"
echo "- Médium so zálohou kľúča a médium s revokáciou ulož na dve rôzne miesta."
echo "- Heslá oboch záloh ulož oddelene od médií (správca hesiel, papier)."
echo "- Druhú kópiu zálohy kľúča sprav na ďalšie médium, ideálne iný typ."
echo "- Po každej zmene kľúča (heslo, expirácia, podkľúče) zálohu zopakuj."
