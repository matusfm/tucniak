# Návrh oznamu 1.4.1, nepublikovať bez Matúšovho povelu

## Presný bootstrap príkaz

```sh
curl -fsSL https://files.kacmar.online/tucniak/apt/bootstrap.sh | sudo sh
```

## Stránka tucniaK., slovenská verzia

Ak už máš stiahnutú verziu pred 1.4.1, pridaj si repozitár tucniaK.
V termináli daj tento príkaz a budeš mať aj balíčky a aktualizácie:

```sh
curl -fsSL https://files.kacmar.online/tucniak/apt/bootstrap.sh | sudo sh
```

Príkaz pridá podpísaný repozitár tucniaK. a nainštaluje aktuálny balíček.
Ďalšie verzie sa potom ukážu v odznaku aktualizácií v hornej lište.

## Page tucniaK., English version

If you already downloaded a version before 1.4.1, add the tucniaK. repository.
Run this command in a terminal and you will get packages and updates:

```sh
curl -fsSL https://files.kacmar.online/tucniak/apt/bootstrap.sh | sudo sh
```

The command adds the signed tucniaK. repository and installs the current
package. Future versions will then show in the updates badge in the top bar.

## GitHub README, English

Already running a version before 1.4.1? Add the tucniaK. repository:

```sh
curl -fsSL https://files.kacmar.online/tucniak/apt/bootstrap.sh | sudo sh
```

This adds the signed apt repository at files.kacmar.online/tucniak/apt and
installs the current `tucniak` package. Future versions arrive through apt
and the top bar updates badge.
