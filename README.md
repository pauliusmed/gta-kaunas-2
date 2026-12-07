<p align="center">
  <img src="assets/logo.svg" alt="GTA Kaunas 2 — unofficial Lithuanian translation" width="720">
</p>

<p align="center">
  <a href="https://discord.com/invite/VhahX7hMwZ"><img src="https://img.shields.io/badge/Discord-Join%20the%20community-5865F2?logo=discord&amp;logoColor=white" alt="Discord"></a>
</p>

# GTA Kaunas 2

**Neoficialus GTA VI lietuvių kalbos vertimo modas. Tai ne atskiras žaidimas.**

> „GTA Kaunas 2“ yra bendruomenės projekto pavadinimas. Tai vertimo modas, skirtas GTA VI Xbox Series X|S build 1.0.2.1, veikiančiam per LARP (LarpCity / CNF) Windows aplinkoje. Projektas nesusijęs su Rockstar Games ar Take-Two Interactive.

## Kas tai

- `lt_hook.dll` — runtime hook, keičiantis žaidimo tekstus į lietuvių kalbą.
- `packs/lt_ui.bin` — 556 494 įrašų vertimo pack'as (hash → LT tekstas).
- `Play-LT.cmd` — paleidiklis, įkeliantis hook'ą į LARP ir nustatantis reikiamus kintamuosius.
- `hook/` — GPL-3.0 hook'o šaltinis.
- **Jokių žaidimo failų** (RPF, exe, tekstūrų, audio) repozitorijoje nėra.

## Bendruomenė

- **Discord:** https://discord.com/invite/VhahX7hMwZ
- **Problemos / pasiūlymai:** GitHub Issues.

## Kur vyksta vertimai ir kas oficialu

- Vertimo darbai atliekami **projekto upstream**; šis repo yra oficialus **paruošto mod'o platinimo** kanalas: `packs/lt_ui.bin`, `lt_hook.dll`, `Play-LT.cmd`.
- **Oficialūs `GTA Kaunas 2` release'ai — tik šiame repo:** https://github.com/pauliusmed/gta-kaunas-2/releases. Kiti veidrodžiai, perpublikavimai ar puslapiai su tuo pačiu pavadinimu nėra oficialūs.
- **Žaidimo** oficialus šaltinis — Rockstar Games / Take-Two Interactive. Šis projektas nėra oficialus ir neplatina žaidimo failų.

## Būsena

0.1.0 — **beta, LARP-only**. Hook + pack veikia per injector'iaus kelią (LARP v1.2.4, 2026-12-07). `Play-LT.cmd` stock LARP mods-loader kelias dar netestuotas — jei jis neveikia, naudok rankinį įdiegimą arba injector kelią. Kiti runner'iai (Darner, ReVictory) — planuojami, šiame release netestuoti.

## Reikalavimai

- Teisėtai turima GTA VI Xbox Series X|S kopija, build **1.0.2.1** (game image hash `b99f876b74d4a77f`).
- Windows 10/11 x64.
- LARP (LarpCity / CNF) **v1.2.3–v1.2.4 Windows NVIDIA** (testuota su v1.2.4).
- 64 GB RAM rekomenduojama; žaidimas naudoja ~10–15 GB.
- LARP `mods` loaderis turi būti įjungtas (stock `series-x.cmd`; ne `LARP_NO_MODS=1`).

## Įdiegimas

1. Atsisiųsk naujausią release arba nusiklonuok repo.
2. Įsitikink, kad LARP veikia be modų (`series-x.cmd`).
3. Paleisk **`Play-LT.cmd`**.
   - Jis suras `%LOCALAPPDATA%\CNF-Larp-Community` arba `CNF-Larp`.
   - Nukopijuos `mods\lt_hook.dll` į LARP `mods\` (jei buvo — padarys `.backup-last`).
   - Nustatys `LT_HOOK_DELAY_MS=12000`, `VICTORY_ARABIC_PACK`, `DARNER_HOME`, `VICTORY_ARABIC_REPORT`.
   - Paleis `series-x.cmd`.
4. Pirmas startas gali ilgiau krautis (shader cache); leisk baigti.

## Rankinis įdiegimas

1. Nukopijuok `mods\lt_hook.dll` į `<LARP>\mods\lt_hook.dll`.
2. Prieš `series-x.cmd` nustatyk:

```cmd
set LT_HOOK_DELAY_MS=12000
set VICTORY_ARABIC_PACK=<kelias>\packs\lt_ui.bin
set DARNER_HOME=<kelias>\
set VICTORY_ARABIC_REPORT=<kelias>\logs\arabic_report.json
```

3. Paleisk `<LARP>\series-x.cmd`.

**Nenaudok `LARP_NO_MODS=1`** — jis išjungia LARP mods loaderį, ir hook'as neįsikraus. Jei naudoji `lt-inject` su `LARP_NO_MODS=1`, tai kitas kelias; `Play-LT.cmd` jo nenaudoja.

## Patikra

- `logs\lt_hook.log` — turi būti `įdiegta 3 hook'ai`.
- `logs\arabic_report.json` — `pack_entries=556494`, `hooks_installed=3`, `hook_hits_total` auga.
- Žaidime: meniu ir dialogų tekstai lietuviški.

## Šalinimas

- Ištrink `<LARP>\mods\lt_hook.dll`.
- Ištrink `logs\` (neprivaloma).
- Žaidimo failai nekeičiami.

## Trikčių sprendimas

| Simptomas | Priežastis / sprendimas |
|---|---|
| Nėra lietuviško teksto | `logs\lt_hook.log` neturi `įdiegta 3 hook'ai` → hook neįkeltas; patikrink LARP mods loaderį, `LARP_NO_MODS`, `LT_HOOK_DELAY_MS=12000`. |
| `pack_path` tuščias / pack neįkeltas | `VICTORY_ARABIC_PACK` nenustatytas arba blogas kelias; naudok `Play-LT.cmd`. |
| Crash starte | `LT_HOOK_DELAY_MS` per mažas / hook patchina per anksti; naudok 12000 ms. |
| Hook neįsikrauna | LARP build'as be mods loaderio arba `launch.ps1` turi `LARP_NO_MODS=1`; naudok stock `launch.ps1` arba injector kelią. |
| Kitos klaidos | Žr. `logs\lt_hook.log` ir `logs\arabic_report.json`; atidaryk issue su logais. |

## Suderinamumas

- Game build **1.0.2.1**, image `b99f876b74d4a77f`.
- LARP **v1.2.3/v1.2.4 Windows NVIDIA** — testuota v1.2.4.
- Darner / ReVictory / VIctory — hook source turi jų image vardus, bet šiame release netestuota.
- Kitas game build — hook neinstaliuosis (`hook_error`).

## Licencijos

- Hook kodas: **GPL-3.0** (`LICENSE`).
- Vertimo tekstai / `packs/lt_ui.bin`: **CC BY-NC-SA 4.0** (`LICENSE-TRANSLATION`).
- Žaidimo tekstas ir prekės ženklai: Rockstar Games / Take-Two; šis repo jų neplatina.
- `NOTICE` — Mandy / Leonida, Tetn5 / GTA6-Arabic ir kiti creditai.

## Teisinė pastaba

Tai neoficialus, nekomercinis fanų vertimas. Nesusijęs su Rockstar Games ar Take-Two Interactive. Repo neplatina jokių žaidimo failų, raktų ar DRM apeities priemonių. Naudoti galima tik su teisėtai turima žaidimo kopija. Jei esate teisių savininkas ir norite pašalinti turinį, susisiekite — turinys bus pašalintas.

**GTA Kaunas 2** yra bendruomenės projekto pavadinimas, ne atskiras žaidimas ir ne oficialus „Grand Theft Auto“ produktas.

Build **1.0.2.1** nurodytas tik kaip suderinamumo žymė; projektas neplatina žaidimo failų ir nėra oficialus to build'o platinimo kanalas.
