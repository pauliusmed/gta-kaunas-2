<p align="center">
  <img src="assets/logo.svg" alt="GTA Kaunas 2 — neoficialus lietuvių kalbos vertimas" width="720">
</p>

<p align="center">
  <a href="https://discord.com/invite/VhahX7hMwZ"><img src="https://img.shields.io/badge/Discord-Prisijunk%20prie%20bendruomen%C4%97s-5865F2?logo=discord&amp;logoColor=white" alt="Discord — prisijunk prie bendruomenės"></a>
</p>

# GTA Kaunas 2

**Neoficialus GTA VI lietuvių kalbos vertimo modas. Tai ne atskiras žaidimas.**

> „GTA Kaunas 2“ yra bendruomenės projekto pavadinimas. Tai vertimo modas, skirtas GTA VI Xbox Series X|S kopijai, paleidžiamai per LARP (LarpCity / CNF) Windows aplinkoje. Projektas nesusijęs su „Rockstar Games“ ar „Take-Two Interactive“.

## Kas tai

- `lt_hook.dll` — hook'as, veikiantis žaidimo vykdymo metu ir keičiantis žaidimo tekstus į lietuvių kalbą.
- `packs/lt_ui.bin` — 556 494 įrašų vertimo paketas (hash → lietuviškas tekstas).
- **`GTA KAUNAS 2.cmd`** — pagrindinis kelias: įdiegia `lt_hook.dll` ir `lt_ui.bin` į LARP `mods` / `packs`, nustato `LT_HOOK_DELAY_MS=12000` ir paleidžia žaidimą. Modą įkelia pats LARP mods loader'is, todėl nereikia injektoriaus exe.
- `mods/lt_hook.dll` — vertimo hook'as, kurį įkelia LARP.
- `packs/lt_ui.bin` — vertimo paketas; hook'as jį suranda pagal DLL vietą.
- `tools/legacy/` — seni injektoriaus keliai (`GTA KAUNAS 2.exe`, `GTA-Kaunas.cmd`, `Play-LT.cmd`); palikti tik kaip atsarginis variantas.
- `hook/` — GPL-3.0 hook'o šaltinis.
- **Jokių žaidimo failų** (RPF, exe, tekstūrų, garso) repozitorijoje nėra.

## Bendruomenė

- **Discord:** https://discord.com/invite/VhahX7hMwZ
- **Problemos ir pasiūlymai:** GitHub problemų seklys.

## Kur vyksta vertimai ir kas oficialu

- Vertimo darbai atliekami **pagrindinėje projekto saugykloje**; ši repozitorija yra oficialus **paruošto modifikacijos paketo platinimo** kanalas: `packs/lt_ui.bin`, `lt_hook.dll`, `GTA KAUNAS 2.cmd`.
- **Oficialūs „GTA Kaunas 2“ leidimai — tik šioje repozitorijoje:** https://github.com/pauliusmed/gta-kaunas-2/releases. Kiti veidrodžiai, perpublikavimai ar puslapiai su tuo pačiu pavadinimu nėra oficialūs.
- **Žaidimo** oficialus šaltinis — „Rockstar Games“ / „Take-Two Interactive“. Šis projektas nėra oficialus ir neplatina žaidimo failų.

## Būsena

0.4.0 — **beta**. Pagrindinis kelias — **`GTA KAUNAS 2.cmd`**: įdiegia `lt_hook.dll` ir `lt_ui.bin` į LARP `mods` / `packs`, nustato `LT_HOOK_DELAY_MS=12000` ir paleidžia žaidimą. Modą įkelia pats LARP mods loader'is, todėl nereikia jokio injektoriaus exe ir Avast neturi ko suspenduoti. Pirmą kartą paleidus, sukuriamos `.bak` atsarginės kopijos. Jei LARP nerastas, batch paprašo kelio. Kameros modas turi atskirą anglišką `first-person-vi.exe` (kamera dar naudoja injektorių).

## Reikalavimai

- Teisėtai turima GTA VI Xbox Series X|S kopija. Palaikomą žaidimo rinkinį hook'as patikrina paleidimo metu; netinkamą rinkinį atmeta (`hook_error`) ir žaidimo nekeičia.
- Windows 10/11 x64.
- LARP (LarpCity / CNF) **v1.2.3–v1.2.6-rc.1 Windows NVIDIA** (testuota su v1.2.4 ir v1.2.6-rc.1).
- Darner, ReVictory, VIctory — launcheris atpažįsta jų procesus, bet šiame leidime su jais netestuota. Hook'as veikia tik su tuo pačiu palaikomu GTA VI build'u; netinkamą build'ą atmes (`hook_error`).
- 64 GB RAM rekomenduojama; žaidimas naudoja ~10–15 GB.
- Pagrindinis ir vienintelis rekomenduojamas paleidimo būdas — **`GTA KAUNAS 2.cmd`** (per LARP `mods\` loaderį).

## Paleidimas (rekomenduojama)

1. Išpakuok šį paketą kur nors, kur jo neperrašys LARP atnaujinimas.
2. Dukart spausk **`GTA KAUNAS 2.cmd`**.
3. Jis suras LARP, įdės `lt_hook.dll` į `%LOCALAPPDATA%\CNF-Larp-Community\mods`, `lt_ui.bin` į `packs`, nustatys `LT_HOOK_DELAY_MS=12000` ir paleis žaidimą.
4. Žaidime atidaryk meniu ar telefoną **iš naujo** — tekstai turi būti lietuviški.

Nereikia jokio atskiro exe, `lt-attach.exe` ar `LARP_NO_MODS`. Batch pats išvalo `LARP_NO_MODS`, kad LARP mods loader'is veiktų. Jei nori tik įdiegti be paleidimo: `GTA KAUNAS 2.cmd -InstallOnly`.

Seni injektoriaus keliai (`GTA-Kaunas.cmd`, `Play-LT.cmd`) palikti tik kaip istorinis atsarginis variantas; jų nenaudok, nes Avast gali suspenduoti procesą.

## Paleidimas per Play-LT (alternatyva)

1. Atsisiųsk naujausią leidimą arba nusiklonuok repozitoriją.
2. Įsitikink, kad LARP jau sukonfigūruotas (`game-dir.txt` arba `options.ini` turi `game_dir`) ir veikia be modifikacijų.
3. Paleisk **`Play-LT.cmd`**.
   - Jis suras `%LOCALAPPDATA%\CNF-Larp-Community` arba `CNF-Larp` (kitu atveju paklaus kelio).
   - Nustatys `LT_HOOK_DELAY_MS=12000`, `VICTORY_ARABIC_PACK`, `DARNER_HOME`, `VICTORY_ARABIC_REPORT`.
   - Per `tools\lt-inject\lt-inject.exe` įkels `mods\lt_hook.dll` į `larp.exe`; **nieko nekopijuos į LARP `mods`**.
   - Paleis žaidimą ir lauks pabaigos.
4. Pirmas paleidimas gali krautis ilgiau (shader cache); leisk baigti.

Papildomi parametrai: `Play-LT.cmd -SeriesS`, `Play-LT.cmd -Intro` ir `Play-LT.cmd -DryRun` (tik parodyti kelius ir argumentus, nieko nepaleisti).

## Rankinis paleidimas

Jei `Play-LT.cmd` netinka, paleisk:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\Play-LT-inject.ps1
```

arba naudok `tools\lt-inject\lt-inject.exe` su `LT_INJECT_TARGET` (LARP `bin\larp.exe`) ir `LT_INJECT_DLL` (absoliutus `mods\lt_hook.dll` kelias), perduodant tuos pačius argumentus, kuriuos LARP `launch.ps1` perduoda `larp.exe`.

## Patikra

- `%LOCALAPPDATA%\darner\logs\lt_hook.log` (arba `<paketas>\logs\lt_hook.log`, jei naudojai `Play-LT`) — turi būti `įdiegta 3 hook'ai`.
- `%LOCALAPPDATA%\darner\arabic_report.json` — `pack_entries=556494`, `hooks_installed=3`, `pack_path` turi rodyti į `packs\lt_ui.bin`, `hook_hits_total` auga.
- `%LOCALAPPDATA%\CNF-Larp-Community\logs\play.log` — LARP išvestis.
- Žaidime: sąsajos tekstai (meniu, telefonas, pranešimai) lietuviški; dialogai ir subtitrai gali likti anglų kalba, nes `lt_ui` yra sąsajos paketas.

## Šalinimas

- Ištrink šį modifikacijos katalogą.
- LARP `mods` kataloge nieko nebuvo įrašyta, tad ten nieko trinti nereikia.
- Žaidimo failai nekeičiami.

## Trikčių sprendimas

| Simptomas | Priežastis / sprendimas |
|---|---|
| Nėra lietuviško teksto | `logs\lt_hook.log` neturi `įdiegta 3 hook'ai` → hook'as neįkeltas. Patikrink `GTA KAUNAS 2.exe` rezultatą; `.cmd` kelyje — `LT_HOOK_DELAY_MS=12000` ir `tools\lt-inject\lt-inject.exe`. |
| Antivirusas ištrina arba blokuoja `GTA KAUNAS 2.exe` | Tai injektorius, todėl apsaugos nuo kenkėjiško elgesio modulis gali klaidingai žymėti (`IDP.Generic`). Atkurk iš karantino, leisk failą, palygink SHA-256 su leidimu. Jei blokuoja toliau — naudok `GTA-Kaunas.cmd` arba `Play-LT.cmd`. |
| `pack_path` tuščias / paketas neįkeltas | `VICTORY_ARABIC_PACK` nenustatytas arba blogas kelias; naudok `Play-LT.cmd`. |
| Žaidimas lūžta paleidžiant | `LT_HOOK_DELAY_MS` per mažas / hook'as keičia kodą per anksti; naudok 12000 ms. |
| `CreateProcessW` / `larp.exe` klaida | Blogas LARP kelias arba nėra `bin\larp.exe`; paleisk `Play-LT.cmd -DryRun` ir patikrink. |
| `game_scarlett_master.exe` nerastas | LARP `game-dir.txt` / `options.ini` `game_dir` neteisingas; paleisk LARP `configure.cmd`. |
| Kitos klaidos | Žr. `logs\lt_hook.log`, `logs\arabic_report.json`, `logs\play.log`; atidaryk problemą su žurnalais. |

## Suderinamumas

- Palaikomas žaidimo rinkinys tikrinamas pagal žaidimo atvaizdą paleidimo metu; netinkamas rinkinys atmetamas (`hook_error`).
- LARP **v1.2.3–v1.2.6-rc.1 Windows NVIDIA** — testuota v1.2.4 ir v1.2.6-rc.1; standartinis ir bendruomenės LARP, nes injektorius nepriklauso nuo modifikacijų įkėlėjo.
- Darner / ReVictory / VIctory — hook'o šaltinis turi jų atvaizdų vardus, bet šiame leidime netestuota.
- Kitas žaidimo rinkinys — hook'as neinstaliuosis (`hook_error`).

## Licencijos

- Hook'o kodas: **GPL-3.0** (`LICENSE`).
- Paleidiklis (`launcher/`): **GPL-3.0-or-later**; šaltinis įtrauktas.
- Injektorius (`tools/lt-inject`): **GPL-3.0-or-later**; šaltinis ir sukompiliuotas failas įtraukti.
- Vertimo tekstai / `packs/lt_ui.bin`: **CC BY-NC-SA 4.0** (`LICENSE-TRANSLATION`).
- Originalus `assets/logo.svg`: **CC BY-NC-SA 4.0**.
- Žaidimo tekstas ir prekės ženklai: „Rockstar Games“ / „Take-Two Interactive“; ši repozitorija jų neplatina.
- `NOTICE` — Mandy / Leonida, Tetn5 / GTA6-Arabic, VIctory kaip istorinis šaltinis ir kitos padėkos.

## Teisinė pastaba

Tai neoficialus, nekomercinis fanų vertimas. Nesusijęs su „Rockstar Games“ ar „Take-Two Interactive“. Repozitorija neplatina jokių žaidimo failų, raktų ar DRM apsaugos apėjimo priemonių. Naudoti galima tik su teisėtai turima žaidimo kopija. Jei esate teisių savininkas ir norite pašalinti turinį, susisiekite — turinys bus pašalintas.

**GTA Kaunas 2** yra bendruomenės projekto pavadinimas, ne atskiras žaidimas ir ne oficialus „Grand Theft Auto“ produktas.

Projektas neplatina žaidimo failų ir nėra oficialus jokio GTA VI rinkinio platinimo kanalas. Suderinamumą tikrina pats hook'as; jis keičia tik atpažintą rinkinį.
