<p align="center">
  <img src="assets/logo.svg" alt="GTA Kaunas 2 — unofficial Lithuanian translation" width="720">
</p>

<p align="center">
  <a href="https://discord.com/invite/VhahX7hMwZ"><img src="https://img.shields.io/badge/Discord-Join%20the%20community-5865F2?logo=discord&amp;logoColor=white" alt="Discord"></a>
</p>

# GTA Kaunas 2

**Neoficialus GTA VI lietuvių kalbos vertimo modas. Tai ne atskiras žaidimas.**

> „GTA Kaunas 2“ yra bendruomenės projekto pavadinimas. Tai vertimo modas, skirtas GTA VI Xbox Series X|S kopijai, paleidžiamai per LARP (LarpCity / CNF) Windows aplinkoje. Projektas nesusijęs su Rockstar Games ar Take-Two Interactive.

## Kas tai

- `lt_hook.dll` — runtime hook, keičiantis žaidimo tekstus į lietuvių kalbą.
- `packs/lt_ui.bin` — 556 494 įrašų vertimo pack'as (hash → LT tekstas).
- `Play-LT.cmd` — paleidiklis, kuris per `tools/lt-inject/lt-inject.exe` įkelia `lt_hook.dll` į LARP.
- `tools/lt-inject/` — GPL-3.0 portatyvus injector'ius (source + binary).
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

0.1.2 — **beta, LARP-only**. 0.1.1 kodas nepakito; šiame release pašalintas tikslus žaidimo build numeris ir image hash iš viešų tekstų. Hook + pack veikia per injector'iaus kelią (LARP v1.2.4 ir v1.2.6-rc.1, 2026-12-08). `Play-LT.cmd` / `Play-LT-inject.ps1` naudoja portatyvų `lt-inject` ir nepriklauso nuo LARP mods loader'io; pilnas paleidimas išbandytas su LARP v1.2.4 ir v1.2.6-rc.1 (3 hook'ai). Kiti runner'iai (Darner, ReVictory) — planuojami, šiame release netestuoti.

## Reikalavimai

- Teisėtai turima GTA VI Xbox Series X|S kopija. Palaikomą build'ą hook'as patikrina paleidimo metu; netinkamą build'ą atmeta (`hook_error`) ir žaidimo nekeičia.
- Windows 10/11 x64.
- LARP (LarpCity / CNF) **v1.2.3–v1.2.6-rc.1 Windows NVIDIA** (testuota su v1.2.4 ir v1.2.6-rc.1).
- 64 GB RAM rekomenduojama; žaidimas naudoja ~10–15 GB.
- LARP `mods` loader'is **nereikalingas** — injector'ius įkelia hook'ą tiesiai į `larp.exe`.

## Įdiegimas

1. Atsisiųsk naujausią release arba nusiklonuok repo.
2. Įsitikink, kad LARP jau sukonfigūruotas (`game-dir.txt` arba `options.ini` turi game_dir) ir veikia be modų.
3. Paleisk **`Play-LT.cmd`**.
   - Jis suras `%LOCALAPPDATA%\CNF-Larp-Community` arba `CNF-Larp` (kitu atveju paklaus kelio).
   - Nustatys `LT_HOOK_DELAY_MS=12000`, `VICTORY_ARABIC_PACK`, `DARNER_HOME`, `VICTORY_ARABIC_REPORT`.
   - Per `tools\lt-inject\lt-inject.exe` įkels `mods\lt_hook.dll` į `larp.exe`; **nieko nekopijuos į LARP `mods`**.
   - Paleis žaidimą ir lauks pabaigos.
4. Pirmas startas gali ilgiau krautis (shader cache); leisk baigti.

Papildomi parametrai: `Play-LT.cmd -SeriesS`, `Play-LT.cmd -Intro` ir `Play-LT.cmd -DryRun` (tik parodyti kelius ir argumentus, nieko nepaleisti).

## Rankinis paleidimas

Jei `Play-LT.cmd` netinka, paleisk:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\Play-LT-inject.ps1
```

arba naudok `tools\lt-inject\lt-inject.exe` su `LT_INJECT_TARGET` (LARP `bin\larp.exe`) ir `LT_INJECT_DLL` (absoliutus `mods\lt_hook.dll` kelias), perduodant tuos pačius argumentus, kuriuos LARP `launch.ps1` perduoda `larp.exe`.

## Patikra

- `logs\lt_hook.log` — turi būti `įdiegta 3 hook'ai`.
- `logs\arabic_report.json` — `pack_entries=556494`, `hooks_installed=3`, `hook_hits_total` auga.
- `logs\play.log` — injector'iaus ir žaidimo išvestis.
- Žaidime: meniu ir dialogų tekstai lietuviški.

## Šalinimas

- Ištrink šį mod'o katalogą.
- LARP `mods` kataloge nieko nebuvo įrašyta, tad ten nieko trinti nereikia.
- Žaidimo failai nekeičiami.

## Trikčių sprendimas

| Simptomas | Priežastis / sprendimas |
|---|---|
| Nėra lietuviško teksto | `logs\lt_hook.log` neturi `įdiegta 3 hook'ai` → hook neįkeltas. Patikrink `LT_HOOK_DELAY_MS=12000` ir `tools\lt-inject\lt-inject.exe`. |
| `pack_path` tuščias / pack neįkeltas | `VICTORY_ARABIC_PACK` nenustatytas arba blogas kelias; naudok `Play-LT.cmd`. |
| Crash starte | `LT_HOOK_DELAY_MS` per mažas / hook patchina per anksti; naudok 12000 ms. |
| `CreateProcessW` / `larp.exe` klaida | Blogas LARP kelias arba `bin\larp.exe` nėra; paleisk `Play-LT.cmd -DryRun` ir patikrink. |
| `game_scarlett_master.exe` nerastas | LARP `game-dir.txt` / `options.ini` `game_dir` neteisingas; paleisk LARP `configure.cmd`. |
| Kitos klaidos | Žr. `logs\lt_hook.log`, `logs\arabic_report.json`, `logs\play.log`; atidaryk issue su logais. |

## Suderinamumas

- Palaikomas build'as tikrinamas pagal žaidimo atvaizdą paleidimo metu; netinkamas build'as atmetamas (`hook_error`).
- LARP **v1.2.3–v1.2.6-rc.1 Windows NVIDIA** — testuota v1.2.4 ir v1.2.6-rc.1; stock ir community LARP, nes injector'ius nepriklauso nuo mods loader'io.
- Darner / ReVictory / VIctory — hook source turi jų image vardus, bet šiame release netestuota.
- Kitas game build — hook neinstaliuosis (`hook_error`).

## Licencijos

- Hook kodas: **GPL-3.0** (`LICENSE`).
- Injector (`tools/lt-inject`): **GPL-3.0-or-later**; source ir binary įtraukti.
- Vertimo tekstai / `packs/lt_ui.bin`: **CC BY-NC-SA 4.0** (`LICENSE-TRANSLATION`).
- Originalus `assets/logo.svg`: **CC BY-NC-SA 4.0**.
- Žaidimo tekstas ir prekės ženklai: Rockstar Games / Take-Two; šis repo jų neplatina.
- `NOTICE` — Mandy / Leonida, Tetn5 / GTA6-Arabic, VIctory kaip istorinis šaltinis ir kiti creditai.

## Teisinė pastaba

Tai neoficialus, nekomercinis fanų vertimas. Nesusijęs su Rockstar Games ar Take-Two Interactive. Repo neplatina jokių žaidimo failų, raktų ar DRM apeities priemonių. Naudoti galima tik su teisėtai turima žaidimo kopija. Jei esate teisių savininkas ir norite pašalinti turinį, susisiekite — turinys bus pašalintas.

**GTA Kaunas 2** yra bendruomenės projekto pavadinimas, ne atskiras žaidimas ir ne oficialus „Grand Theft Auto“ produktas.

Projektas neplatina žaidimo failų ir nėra oficialus jokio GTA VI build'o platinimo kanalas. Suderinamumą tikrina pats hook'as; jis keičia tik atpažintą build'ą.
