# Changelog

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
