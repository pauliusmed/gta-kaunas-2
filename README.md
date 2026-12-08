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
- **`GTA KAUNAS 2.exe`** — pagrindinis kelias: portatyvus grafinis paleidiklis (be diegimo programos). Paleidus žaidimą, įkelia `lt_hook.dll` į veikiantį `larp.exe`; rankinių veiksmų nereikia. Kameros modas turi atskirą anglišką `first-person-vi.exe` — jame „GTA Kaunas“ nėra.
- `GTA-Kaunas.cmd` — konsolinis kelias ir atsarginis variantas, jei `.exe` neveikia.
- `launcher/` — GPL-3.0 paleidiklio C# šaltinis ir `build.ps1`.
- `Attach-LT.cmd` — senas vardas, dabar tik nukreipia į `GTA-Kaunas.cmd`.
- `tools/lt-attach/` — GPL-3.0 portatyvus prijungimo įrankis (šaltinis ir sukompiliuotas failas), naudojamas `.cmd` kelyje.
- `Play-LT.cmd` — alternatyvus paleidiklis, kuris per `tools/lt-inject/lt-inject.exe` įkelia `lt_hook.dll` paleidžiant LARP.
- `tools/lt-inject/` — GPL-3.0 portatyvus injektorius (šaltinis ir sukompiliuotas failas).
- `hook/` — GPL-3.0 hook'o šaltinis.
- **Jokių žaidimo failų** (RPF, exe, tekstūrų, garso) repozitorijoje nėra.

## Bendruomenė

- **Discord:** https://discord.com/invite/VhahX7hMwZ
- **Problemos ir pasiūlymai:** GitHub problemų seklys.

## Kur vyksta vertimai ir kas oficialu

- Vertimo darbai atliekami **pagrindinėje projekto saugykloje**; ši repozitorija yra oficialus **paruošto modifikacijos paketo platinimo** kanalas: `packs/lt_ui.bin`, `lt_hook.dll`, `GTA KAUNAS 2.exe`.
- **Oficialūs „GTA Kaunas 2“ leidimai — tik šioje repozitorijoje:** https://github.com/pauliusmed/gta-kaunas-2/releases. Kiti veidrodžiai, perpublikavimai ar puslapiai su tuo pačiu pavadinimu nėra oficialūs.
- **Žaidimo** oficialus šaltinis — „Rockstar Games“ / „Take-Two Interactive“. Šis projektas nėra oficialus ir neplatina žaidimo failų.

## Būsena

0.3.0 — **beta**. `GTA KAUNAS 2.exe` yra pagrindinis kelias: portatyvus grafinis paleidiklis su logotipu, būsena ir instrukcijomis, pats suranda žaidimą ir įkelia `lt_hook.dll` (injektorius įdėtas į patį exe). Paleidiklis atpažįsta **LARP, Darner, ReVictory ir VIctory** procesus (pasirenka tą, kuris naudoja daugiausiai atminties); LARP — testuota, kiti — netestuoti. Jei žaidimas nepaleistas, programa iš karto praneša „Žaidimas nepaleistas“ ir prašo pirmiau paleisti GTA VI. Jei žaidimas veikia, bet dar kraunasi, laukiama iki 2 min. Po sėkmės langas pats užsidaro po 5 s. Kameros modas turi atskirą anglišką `first-person-vi.exe`. Nereikia diegimo programos, `lt-attach.exe` ar konsolės. `GTA-Kaunas.cmd` lieka kaip atsarginis kelias. Hook'as pats suranda `packs/lt_ui.bin` pagal DLL vietą ir patikrina žaidimo build'ą.

## Reikalavimai

- Teisėtai turima GTA VI Xbox Series X|S kopija. Palaikomą žaidimo rinkinį hook'as patikrina paleidimo metu; netinkamą rinkinį atmeta (`hook_error`) ir žaidimo nekeičia.
- Windows 10/11 x64.
- LARP (LarpCity / CNF) **v1.2.3–v1.2.6-rc.1 Windows NVIDIA** (testuota su v1.2.4 ir v1.2.6-rc.1).
- Darner, ReVictory, VIctory — launcheris atpažįsta jų procesus, bet šiame leidime su jais netestuota. Hook'as veikia tik su tuo pačiu palaikomu GTA VI build'u; netinkamą build'ą atmes (`hook_error`).
- 64 GB RAM rekomenduojama; žaidimas naudoja ~10–15 GB.
- LARP modifikacijų įkėlėjas **nereikalingas** — hook'ą įkelia `GTA KAUNAS 2.exe` arba `Play-LT` tiesiai į `larp.exe`.

## Paleidus žaidimą (rekomenduojama)

1. Išpakuok šį paketą kur nors, kur jo neperrašys LARP atnaujinimas.
2. Paleisk žaidimą **kaip įprastai** — `series-x.cmd`, „AmericasLauncher“ ar bet kurį kitą paleidiklį.
3. Palauk, kol `larp.exe` veikia (jei ką tik paleidai, `GTA KAUNAS 2.exe` palauks iki 12 s, kol praeis ankstyvas starto patikrinimas).
4. Dukart spausk **`GTA KAUNAS 2.exe`**. Jis suras `larp.exe`, įkels `mods\lt_hook.dll` ir parodys rezultatą.
5. Atidaryk meniu ar telefoną **iš naujo** — jau atvaizduotas tekstas gali likti angliškas.

Nereikia nieko diegti, kopijuoti DLL į LARP `mods`, nustatinėti `VICTORY_ARABIC_PACK` ar paleisti injektoriaus ranka. `GTA KAUNAS 2.exe` turi injektorių viduje ir palieka žaidimo failus nepakeistus. Jei `larp.exe` neveikia, paleidiklis laukia iki 5 min. ir parodo, ką daryti. Windows SmartScreen gali parodyti „Unknown publisher“ — spausk „More info“ → „Run anyway“. Jei antivirusas ištrina exe, atkurk jį iš karantino ir leisk; patikrink SHA-256 iš leidimo.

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
