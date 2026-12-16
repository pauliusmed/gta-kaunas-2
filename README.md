<p align="center">
  <img src="assets/banner.png" alt="GTA KAUNAS 2 — lietuvių kalbos vertimas" width="720">
</p>

<p align="center">
  <a href="https://discord.com/invite/VhahX7hMwZ"><img src="https://img.shields.io/badge/Discord-Bendruomen%C4%97-5865F2?logo=discord&amp;logoColor=white" alt="Discord"></a>
</p>

# GTA Kaunas 2

Neoficialus lietuvių kalbos vertimo modas (beta `0.4.20`), skirtas Xbox Series X|S kopijai, paleidžiamai Windows aplinkoje per **LARP (CNF)** arba **Vodka**.

> **Pastaba:** Projektas nesusijęs su „Rockstar Games“ ar „Take-Two Interactive“. Repozitorijoje **nėra jokių žaidimo failų**. Oficialūs leidimai — tik [Releases](https://github.com/pauliusmed/gta-kaunas-2/releases).

## Kas tai

GTA KAUNAS 2 žaidimą „perkelia“ į lietuvių kalbą: **556 744 ekrano eilutės** — meniu, telefono žinutės, nustatymai, parduotuvės, transporto pavadinimai, užduočių ir veiklų užrašai bei subtitrai — rodomos lietuviškai. Taip lengviau sekti istoriją, suprasti, ką rašo telefonas ir ką sako veikėjai, ir ką reiškia užrašai bei slengas ten, kur anglų kalba stabdo žaidimą.

Pavadinimas ir idėja — iš **GTA Kaunas**: legendinio lietuviško modo, kuris 2005–2006 m. GTA Vice City veiksmą perkėlė į Kauną — su lietuviškais tekstais ir lietuvišku radiju. GTA KAUNAS 2 tą pačią tradiciją tęsia ant Xbox build'o: žaidimas tekstais ir subtitrais tampa lietuviškas. Kaip ir anuomet, čia nėra jokių žaidimo failų ir jokių įrašytų balsų: tik eilučių vertimas, paruoštas entuziastų.

Ko modas **nedaro**:

- Veikėjų balsai lieka anglų kalba (modas neperkalba žaidimo), bet **subtitrai rodomi lietuviškai** — dialogus girdi angliškai, o skaitai lietuviškai. Visa žaidimo sąsaja ir ekrano užrašai (telefonas, meniu, parduotuvės) taip pat lietuviški.
- Nėra atskiras žaidimas ir **veikti vienas negali**: reikia turėti teisėtai įgytą Xbox Series X|S kopiją ir ją paleisti kompiuteryje per LARP (CNF) arba Vodka sluoksnį. Jei žaidimo kompiuteryje nepaleidi — šis modas tau nereikalingas.

## Reikalavimai

- Teisėtai turima Xbox Series X|S kopija (palaikomas build'as tikrinamas paleidimo metu).
- Windows 10/11 x64.
- Žaidimas, paleidžiamas per **LARP (CNF)** (NVIDIA arba AMD build'as) arba **Vodka** (AmericasLauncher). GPU reikalavimus kelia pats sluoksnis (pvz. Vodkai reikia NVIDIA RTX), o modas veikia ten, kur žaidimas veikia. Veikia ir AmericasLauncher custom runnerių namuose bei **BluTiger `larp-amd-rdna1`** (RDNA1) build'uose, įdėtuose į pilną CNF/Vodka namą.

## Paleidimas

1. Išpakuokite paketą bet kur, kur jo neperrašys LARP atnaujinimas.
2. Dukart paspauskite **`GTA KAUNAS 2.cmd`** — viename lange jis suras LARP (CNF), Vodka ir custom (pvz. BluTiger) aplankus, patikrins, ar nėra naujesnio vertimo (jei yra internetas, atsisiųs su procentais, patikrins SHA-256 ir atsinaujins tame pačiame lange be „paleiskite dar kartą“), ir įdiegs `lt_hook.dll` bei `lt_ui.bin` į kiekvieną rastą namą. Pabaigoje pamatysite „VISKAS BAIGTA“ (arba aiškų klaidos paaiškinimą) — tada langą galima uždaryti.
3. Žaidimą paleiskite įprastai per savo LARP paleidikį (batch žaidimo nepaleidžia).
4. Žaidime atidarykite meniu arba telefoną iš naujo — eilutės bus lietuviškos.

## Struktūra

- `GTA KAUNAS 2.cmd` — plonas, nekintantis paleidiklis: iškviečia `Atnaujinti.ps1` tame pačiame lange.
- `Atnaujinti.ps1` — patikrina GitHub leidimą, atsiunčia ir patikrina SHA-256, pakeičia paketo failus (be „paleiskite dar kartą“) ir perduoda darbą `Diegti.ps1`.
- `Diegti.ps1` — randa CNF, Vodka ir custom namus, lygina esamų failų SHA-256, kopijuoja `lt_hook.dll` ir `lt_ui.bin` su pažangos procentais, rodo aiškų galutinį rezultatą.
- `version.txt` — paketo versija (naudojama pilnam naujinimui).
- `mods/lt_hook.dll` — vykdymo laiko vertimo hook'as (`hook/` — GPL-3.0 šaltinis).
- `packs/lt_ui.bin` — lietuviškų eilučių paketas (556 744 eilutės).
- `tools/legacy/` — seni atsarginiai paleidėjai (nenaudoti).
