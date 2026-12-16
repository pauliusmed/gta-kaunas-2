<p align="center">
  <img src="assets/banner.png" alt="GTA KAUNAS 2 — lietuvių kalbos vertimas" width="720">
</p>

<p align="center">
  <a href="https://discord.com/invite/VhahX7hMwZ"><img src="https://img.shields.io/badge/Discord-Bendruomen%C4%97-5865F2?logo=discord&amp;logoColor=white" alt="Discord"></a>
</p>

# GTA Kaunas 2

Neoficialus **GTA VI** lietuvių kalbos vertimo modas (beta `0.4.18`), skirtas Xbox Series X|S kopijai, paleidžiamai Windows aplinkoje per **LARP (CNF)** arba **Vodka**.

> **Pastaba:** Projektas nesusijęs su „Rockstar Games“ ar „Take-Two Interactive“. Repozitorijoje **nėra jokių žaidimo failų**. Oficialūs leidimai — tik [Releases](https://github.com/pauliusmed/gta-kaunas-2/releases).

## Kas tai

GTA KAUNAS 2 žaidimą „perkelia“ į lietuvių kalbą: **556 744 ekrano eilutės** — meniu, telefono žinutės, nustatymai, parduotuvės, transporto pavadinimai, užduočių ir veiklų užrašai bei subtitrai — rodomos lietuviškai. Taip lengviau sekti istoriją, suprasti, ką rašo telefonas ir ką sako veikėjai, ir ką reiškia užrašai bei slengas ten, kur anglų kalba stabdo žaidimą.

Pavadinimas ir idėja — iš **GTA Kaunas**: legendinio lietuviško modo, kuris 2005–2006 m. GTA Vice City veiksmą perkėlė į Kauną — su lietuviškais tekstais ir lietuvišku radiju. GTA KAUNAS 2 tą pačią tradiciją tęsia ant GTA VI: žaidimas tekstais ir subtitrais tampa lietuviškas. Kaip ir anuomet, čia nėra jokių žaidimo failų ir jokių įrašytų balsų: tik eilučių vertimas, paruoštas entuziastų.

Ko modas **nedaro**:

- Veikėjų balsai lieka anglų kalba (modas neperkalba žaidimo), bet **subtitrai rodomi lietuviškai** — dialogus girdi angliškai, o skaitai lietuviškai. Visa žaidimo sąsaja ir ekrano užrašai (telefonas, meniu, parduotuvės) taip pat lietuviški.
- Nėra atskiras žaidimas ir **veikti vienas negali**: reikia turėti teisėtai įgytą GTA VI Xbox Series X|S kopiją ir ją paleisti kompiuteryje per LARP (CNF) arba Vodka sluoksnį. Jei žaidimo kompiuteryje nepaleidi — šis modas tau nereikalingas.

## Reikalavimai

- Teisėtai turima GTA VI Xbox Series X|S kopija (palaikomas build'as tikrinamas paleidimo metu).
- Windows 10/11 x64.
- Žaidimas, paleidžiamas per **LARP (CNF)** (NVIDIA arba AMD build'as) arba **Vodka** (AmericasLauncher). GPU reikalavimus kelia pats sluoksnis (pvz. Vodkai reikia NVIDIA RTX), o modas veikia ten, kur žaidimas veikia. Veikia ir AmericasLauncher custom runnerių namuose bei **BluTiger `larp-amd-rdna1`** (RDNA1) build'uose, įdėtuose į pilną CNF/Vodka namą.

## Paleidimas

1. Išpakuokite paketą bet kur, kur jo neperrašys LARP atnaujinimas.
2. Dukart paspauskite **`GTA KAUNAS 2.cmd`** — jis suras LARP (CNF), Vodka ir custom (pvz. BluTiger) aplankus, patikrins, ar nėra naujesnio vertimo (jei yra internetas, atsisiųs ir įdiegs jį automatiškai), ir įdiegs `lt_hook.dll` bei `lt_ui.bin` į kiekvieną rastą namą.
3. Žaidimą paleiskite įprastai per savo LARP paleidikį (batch žaidimo nepaleidžia).
4. Žaidime atidarykite meniu arba telefoną iš naujo — eilutės bus lietuviškos.

## Struktūra

- `GTA KAUNAS 2.cmd` — pagrindinis diegiklis: patikrina naujinimą ir įdiegia vertimą į rastus CNF, Vodka ir custom namus.
- `Atnaujinti.ps1` (vidinis) — pilnas naujinimas iš GitHub leidimų (modas + vertimas); paleidžiamas automatiškai iš `.cmd`.
- `version.txt` — paketo versija (naudojama pilnam naujinimui).
- `mods/lt_hook.dll` — vykdymo laiko vertimo hook'as (`hook/` — GPL-3.0 šaltinis).
- `packs/lt_ui.bin` — lietuviškų eilučių paketas (556 744 eilutės).
- `tools/legacy/` — seni atsarginiai paleidėjai (nenaudoti).
