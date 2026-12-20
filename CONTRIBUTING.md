# Prispievanie / Contributing

tucniaK. je Debian 13 s Hyprlandom, poskladaný ako stavebnica. Slovenčina
aj angličtina sú vítané, v issues aj v pull requestoch.

## Hlásenie chýb / Bug reports

Otvor issue zo šablóny Bug report a napíš:

- verziu tucniaK. (napríklad 1.0 alebo 1.1) a či beží z live USB,
  z nainštalovaného disku alebo vo virtuálke
- hardvér, hlavne grafiku a wifi, ak ide o hardvérový problém
- čo si urobil, čo si čakal a čo sa stalo namiesto toho
- screenshot alebo výpis z terminálu, ak to pomôže

## Návrhy / Feature requests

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
- Jedna zmena, jeden commit, správa po slovensky alebo anglicky.

## Stavba ISO

Postup je v README a v AGENTS.md. Lokálne .deb balíky (Brave Origin,
VSCodium) do gitu nepatria, sťahujú sa pri stavbe.
