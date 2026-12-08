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
- **`GTA KAUNAS 2.exe`** — pagrindinis kelias: portatyvus grafinis launcheris (be installerio). Paleidus žaidimą, įkelia `lt_hook.dll` į veikiantį `larp.exe`; nereikia rankinių veiksmų. Tas pats exe naudojamas ir kameros pakete (`first-person-vi`) — ten jis atpažįsta `lt_fp.dll` ir rodo kameros langą.
- `GTA-Kaunas.cmd` — tas pats konsolinis kelias / atsarginis variantas, jei `.exe` neveikia.
- `launcher/` — GPL-3.0 launcherio C# šaltinis ir `build.ps1`.
- `Attach-LT.cmd` — senas vardas, dabar tik nukreipia į `GTA-Kaunas.cmd`.
- `tools/lt-attach/` — GPL-3.0 portatyvus attach įrankis (source + binary), naudojamas `.cmd` kelio.
- `Play-LT.cmd` — alternatyvus paleidiklis, kuris per `tools/lt-inject/lt-inject.exe` įkelia `lt_hook.dll` paleidžiant LARP.
- `tools/lt-inject/` — GPL-3.0 portatyvus injector'ius (source + binary).
- `hook/` — GPL-3.0 hook'o šaltinis.
- **Jokių žaidimo failų** (RPF, exe, tekstūrų, audio) repozitorijoje nėra.

## Bendruomenė

- **Discord:** https://discord.com/invite/VhahX7hMwZ
- **Problemos / pasiūlymai:** GitHub Issues.

## Kur vyksta vertimai ir kas oficialu

- Vertimo darbai atliekami **projekto upstream**; šis repo yra oficialus **paruošto mod'o platinimo** kanalas: `packs/lt_ui.bin`, `lt_hook.dll`, `GTA KAUNAS 2.exe`.
- **Oficialūs `GTA Kaunas 2` release'ai — tik šiame repo:** https://github.com/pauliusmed/gta-kaunas-2/releases. Kiti veidrodžiai, perpublikavimai ar puslapiai su tuo pačiu pavadinimu nėra oficialūs.
- **Žaidimo** oficialus šaltinis — Rockstar Games / Take-Two Interactive. Šis projektas nėra oficialus ir neplatina žaidimo failų.

## Būsena

0.2.1 — **beta, LARP-only**. Launcheris ir failas vadinasi **`GTA KAUNAS 2.exe`** (0.2.0 buvo `GTA-Kaunas.exe`). Portatyvus grafinis launcheris su logotipu, būsena ir instrukcijomis, pats suranda žaidimą ir įkelia `lt_hook.dll` (injektorius įdėtas į patį exe). Tas pats exe kameros pakete įkelia `lt_fp.dll`. Nereikia installerio, `lt-attach.exe` ar konsolės. `GTA-Kaunas.cmd` lieka kaip atsarginis kelias. Hook'as pats suranda `packs/lt_ui.bin` pagal DLL vietą. Hook'as testuotas su LARP v1.2.4 ir v1.2.6-rc.1 (3 hook'ai); launcherio GUI — su testiniu `larp.exe` taikiniu.

## Reikalavimai

- Teisėtai turima GTA VI Xbox Series X|S kopija. Palaikomą build'ą hook'as patikrina paleidimo metu; netinkamą build'ą atmeta (`hook_error`) ir žaidimo nekeičia.
- Windows 10/11 x64.
- LARP (LarpCity / CNF) **v1.2.3–v1.2.6-rc.1 Windows NVIDIA** (testuota su v1.2.4 ir v1.2.6-rc.1).
- 64 GB RAM rekomenduojama; žaidimas naudoja ~10–15 GB.
- LARP `mods` loader'is **nereikalingas** - hook'ą įkelia `GTA-Kaunas` arba `Play-LT` tiesiai į `larp.exe`.

## Paleidus žaidimą (rekomenduojama)

1. Išpakuok šį paketą kur nors, kur jo neperrašys LARP atnaujinimas.
2. Paleisk žaidimą **kaip įprastai** — `series-x.cmd`, AmericasLauncher, bet kuris paleidiklis.
3. Palauk, kol `larp.exe` veikia (jei ką tik paleidai, `GTA-Kaunas` palauks iki 12 s, kol praeis ankstyvas starto patikrinimas).
4. Dukart spausk **`GTA KAUNAS 2.exe`**. Jis suras `larp.exe`, įkels `mods\lt_hook.dll` ir parodys rezultatą.
5. Atidaryk meniu ar telefoną **iš naujo** — jau atvaizduotas tekstas gali likti angliškas.

Nereikia nieko instaliuoti, kopijuoti DLL į LARP `mods`, nustatinėti `VICTORY_ARABIC_PACK` ar paleisti injector'iaus ranka. `GTA KAUNAS 2.exe` turi injektorių viduje ir palieka žaidimo failus nepakeistus. Jei `larp.exe` neveikia, launcheris laukia iki 5 min. ir parodo, ką daryti. Windows SmartScreen gali parodyti „Unknown publisher“ — spausk „More info“ → „Run anyway“. Jei antivirusas ištrina exe, atkurk jį iš karantino ir leisk; patikrink SHA-256 iš release.

## Paleidimas per Play-LT (alternatyva)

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

- `%LOCALAPPDATA%\darner\logs\lt_hook.log` (arba `<paketas>\logs\lt_hook.log`, jei naudojai `Play-LT`) — turi būti `įdiegta 3 hook'ai`.
- `%LOCALAPPDATA%\darner\arabic_report.json` — `pack_entries=556494`, `hooks_installed=3`, `pack_path` turi rodyti į `packs\lt_ui.bin`, `hook_hits_total` auga.
- `%LOCALAPPDATA%\CNF-Larp-Community\logs\play.log` — LARP išvestis.
- Žaidime: UI tekstai (meniu, telefonas, pranešimai) lietuviški; dialogai/subtitrai gali likti EN, nes `lt_ui` yra UI pack'as.

## Šalinimas

- Ištrink šį mod'o katalogą.
- LARP `mods` kataloge nieko nebuvo įrašyta, tad ten nieko trinti nereikia.
- Žaidimo failai nekeičiami.

## Trikčių sprendimas

| Simptomas | Priežastis / sprendimas |
|---|---|
| Nėra lietuviško teksto | `logs\lt_hook.log` neturi `įdiegta 3 hook'ai` → hook neįkeltas. Patikrink `GTA KAUNAS 2.exe` rezultatą; `.cmd` kelyje — `LT_HOOK_DELAY_MS=12000` ir `tools\lt-inject\lt-inject.exe`. |
| Antivirusas ištrina arba blokuoja `GTA KAUNAS 2.exe` | Tai injektorius, todėl behavior shield gali klaidingai žymėti (`IDP.Generic`). Atkurk iš karantino, leisk failą, palygink SHA-256 su release. Jei blokuoja toliau — naudok `GTA-Kaunas.cmd` arba `Play-LT.cmd`. |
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
- Launcheris (`launcher/`): **GPL-3.0-or-later**; source įtrauktas.
- Injector (`tools/lt-inject`): **GPL-3.0-or-later**; source ir binary įtraukti.
- Vertimo tekstai / `packs/lt_ui.bin`: **CC BY-NC-SA 4.0** (`LICENSE-TRANSLATION`).
- Originalus `assets/logo.svg`: **CC BY-NC-SA 4.0**.
- Žaidimo tekstas ir prekės ženklai: Rockstar Games / Take-Two; šis repo jų neplatina.
- `NOTICE` — Mandy / Leonida, Tetn5 / GTA6-Arabic, VIctory kaip istorinis šaltinis ir kiti creditai.

## Teisinė pastaba

Tai neoficialus, nekomercinis fanų vertimas. Nesusijęs su Rockstar Games ar Take-Two Interactive. Repo neplatina jokių žaidimo failų, raktų ar DRM apeities priemonių. Naudoti galima tik su teisėtai turima žaidimo kopija. Jei esate teisių savininkas ir norite pašalinti turinį, susisiekite — turinys bus pašalintas.

**GTA Kaunas 2** yra bendruomenės projekto pavadinimas, ne atskiras žaidimas ir ne oficialus „Grand Theft Auto“ produktas.

Projektas neplatina žaidimo failų ir nėra oficialus jokio GTA VI build'o platinimo kanalas. Suderinamumą tikrina pats hook'as; jis keičia tik atpažintą build'ą.
