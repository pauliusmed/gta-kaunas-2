<p align="center">
  <img src="assets/logo.svg" alt="GTA Kaunas 2 — neoficialus lietuvių kalbos vertimas" width="720">
</p>

<p align="center">
  <a href="https://discord.com/invite/VhahX7hMwZ"><img src="https://img.shields.io/badge/Discord-Bendruomen%C4%97-5865F2?logo=discord&amp;logoColor=white" alt="Discord"></a>
</p>

# GTA Kaunas 2

Neoficialus **GTA VI** lietuvių kalbos vertimo modas (beta `0.4.0`), skirtas Xbox Series X|S kopijai, paleidžiamai Windows aplinkoje per **LARP (CNF)**.

> **Pastaba:** Projektas nesusijęs su „Rockstar Games“ ar „Take-Two Interactive“. Repozitorijoje **nėra jokių žaidimo failų**. Oficialūs leidimai — tik [Releases](https://github.com/pauliusmed/gta-kaunas-2/releases).

## Reikalavimai

- Teisėtai turima GTA VI Xbox Series X|S kopija (palaikomas build'as tikrinamas paleidimo metu).
- Windows 10/11 x64.
- **LARP (LarpCity / CNF)** v1.2.3–v1.2.6-rc.1 Windows NVIDIA (kiti portai nepalaikomi).

## Paleidimas

1. Išpakuokite paketą bet kur, kur jo neperrašys LARP atnaujinimas.
2. Dukart paspauskite **`GTA KAUNAS 2.cmd`**.
3. Paleidėjas automatiškai suras LARP, įdiegs `lt_hook.dll` ir `lt_ui.bin` į `%LOCALAPPDATA%\CNF-Larp-Community\`, nustatys `LT_HOOK_DELAY_MS=12000` ir paleis žaidimą.
4. Žaidime atidarykite meniu arba telefoną iš naujo — tekstai bus lietuviški.

Tik įdiegti be žaidimo paleidimo: `GTA KAUNAS 2.cmd -InstallOnly`.

## Struktūra

- `GTA KAUNAS 2.cmd` — pagrindinis diegiklis ir paleidėjas.
- `mods/lt_hook.dll` — vykdymo laiko vertimo hook'as (`hook/` — GPL-3.0 šaltinis).
- `packs/lt_ui.bin` — lietuviškų tekstų paketas (556 494 įrašai).
- `tools/legacy/` — seni atsarginiai paleidėjai (nenaudoti).
