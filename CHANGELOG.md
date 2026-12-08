# Changelog

## 0.2.2 — 2026-12-08

- Kameros modas atskirtas: jo pakete yra savas angliškas **`first-person-vi.exe`**, be „GTA Kaunas“ pavadinimo ir lietuviško UI.
- `GTA KAUNAS 2.exe` lieka tik vertimo pakete; binary nepakito.
- Hook, pack ir `lt_fp.dll` nepakito.

## 0.2.1 — 2026-12-08

- Launcheris pervadintas į **`GTA KAUNAS 2.exe`**; lango pavadinimas ir assembly metadata — **GTA KAUNAS 2**.
- 0.2.0 injekcijos logika nepakito; tas pats exe abiejuose paketuose (kameros režimas pagal `lt_fp.dll`).
- Hook, pack ir `lt_fp.dll` nepakito.

## 0.2.0 — 2026-12-08

- **`GTA-Kaunas.exe`** — portatyvus grafinis launcheris (WinForms, .NET Framework 4.8): logotipas, būsena, instrukcijos, automatinis `larp.exe` aptikimas, klaidų pranešimai. Be installerio, be konsolės.
- Injektorius įdėtas į patį exe (`LoadLibraryW` per `CreateRemoteThread`), todėl nebereikia `lt-attach.exe` ar `lt-inject.exe`.
- `GTA-Kaunas.cmd` / `Attach-LT.cmd` palikti kaip atsarginiai konsoliniai keliai.
- Hook, pack ir `lt-attach` nepakito nuo 0.1.3. Launcherio šaltinis — `launcher/`.
- Žinoma: antivirusai gali klaidingai blokuoti injektorių (`IDP.Generic`); žr. README trikčių sprendimą.

## 0.1.4 — 2026-12-08

- Naujas `GTA-Kaunas.cmd` / `GTA-Kaunas.ps1`: ASCII logotipas, lietuviškos instrukcijos, laukimo / įkėlimo / sėkmės būsenos, aiškus „galite uždaryti langą“.
- `Attach-LT.cmd` paliktas kaip alias; `Play-LT` — alternatyva.
- Hook, pack ir `lt-attach` nepakito nuo 0.1.3.

## 0.1.3 — 2026-12-08

- `Attach-LT.cmd` / `tools/lt-attach`: `lt_hook.dll` įkeliamas į **jau veikiantį** `larp.exe`; nereikia injector'iaus komandos ar LARP `mods` katalogo.
- `lt_hook` pats suranda `packs/lt_ui.bin` pagal DLL vietą (`mods\..\packs\lt_ui.bin`), todėl attach kelyje nereikia `VICTORY_ARABIC_PACK`.
- Hook: 239 616 B, SHA-256 `8D032EB0C74F4068ACF71C0FC65A7BD684C247E317DD771A7A8C935CFA32F2AF`; pack v7 ir `lt-inject` nepakito.
- Išbandyta: stock LARP v1.2.6-rc.1 paleidimas + `Attach-LT` → 3 hook'ai, pack rastas; atskirai `Attach-FP` → kamera įdiegta.

## 0.1.2 — 2026-12-08

- Dokumentacijos pataisa: iš viešų README ir release tekstų pašalintas tikslus žaidimo build numeris ir image hash. Kodo build patikra nepakito; netinkamas build'as atmetamas (`hook_error`).
- Hook, pack, injector ir jų SHA-256 nepakito.

## 0.1.1 — 2026-12-08

- Įtrauktas portatyvus `lt-inject` (`tools/lt-inject`, source + binary, GPL-3.0-or-later).
- `Play-LT.cmd` dabar naudoja injector'iu, o ne LARP mods loader'į; veikia su stock ir community LARP.
- `Play-LT-inject.ps1`: nuskaito `game-dir.txt` / `options.ini`, nustato LARP env, injectina `mods\lt_hook.dll`; `-SeriesS`, `-Intro`, `-DryRun`.
- Smoke testas: injector suleido `dummy.dll` į `ping.exe`; scripto `-DryRun` OK. Pilnas žaidimo paleidimas dar netestuotas.
- `NOTICE`: pridėtas injector creditas ir VIctory kaip istorinis šaltinis; jokių VIctory binary.

## 0.1.0 — 2026-12-08

- Pirmas 0.1.0 beta: **GTA Kaunas 2**.
- Portatyvus `lt_hook.dll`: pašalintas hardcoded pack kelias; fallback `lt_ui.bin`, o `VICTORY_ARABIC_PACK` nustato `Play-LT.cmd`.
- `Play-LT.cmd`: LARP v1.2.4 mods loader, 12 s delay, pack/report/log keliai.
- Pack v7: 28 761 294 B, 556 494 įrašai, SHA-256 `3AADC18EC5CE862B9E58FD2A8A8B75552B1D99C032FDB70231BEC956A7CDC8C3`.
- Hook: 236 032 B, SHA-256 `9890E6F76B69529456C7D29B0FE1ADD611B0AB6178479DDA0995075600505D48`.
- Sutvarkyta public `LICENSE-TRANSLATION` ir `NOTICE`: jokių privačių `data/*.tsv` nuorodų; licencija taikoma tik `packs/lt_ui.bin` ir `assets/logo.svg`.
- Jokių žaidimo failų ar išgauto teksto.
