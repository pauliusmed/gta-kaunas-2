# Pakeitimų žurnalas

## 0.4.25 — 2026-12-26

- **Larp More Better namai:** diegiklis dabar automatiškai randa ir Larp More Better namus (`%LOCALAPPDATA%\larp-more-better` su `bin\larp.exe`) — vertimą įdiegia į `mods\` + `packs\`, kaip į CNF namus. Kadangi Larp More Better modai kraunami ir iš bendro `%LOCALAPPDATA%\larp\mods`, radęs Larp More Better diegiklis vertimą įdiegia ir ten (įskaitant rankinį kelio įrašymą į aplanką su `bin\larp.exe` ir `larp-launcher.exe`).
- Vertimo eilutės ir `lt_hook.dll` nepakito (tas pats paketas kaip v0.4.24; 557 368 eilučių, `lt_ui.bin` SHA-256 `521CB27402D69B7B6D6A8992792696D89EE099831352558D98F0A6180DA72313`, `lt_hook.dll` SHA-256 `8D032EB0C74F4068ACF71C0FC65A7BD684C247E317DD771A7A8C935CFA32F2AF`). Keičiasi tik diegiklio namų paieška ir tekstai.

## 0.4.24 — 2026-12-26

- **Vodka Continued namai:** diegiklis dabar automatiškai randa ir Vodka Continued namus (`%LOCALAPPDATA%\vodka-continued` su `vodka-continued.exe`, AmericasLauncher custom runnerius su `vodka-continued.exe` ir `releases\custom`) — vertimą įdiegia ir ten, į `mods\` + `packs\` + `lt_ui.bin` šalia exe, kaip į senosios Vodkos namus. Rankinis kelio įrašymas dabar priima ir aplanką su `vodka-continued.exe`.
- Vertimo eilutės ir `lt_hook.dll` nepakito (tas pats paketas kaip v0.4.23; 557 368 eilučių, `lt_ui.bin` SHA-256 `521CB27402D69B7B6D6A8992792696D89EE099831352558D98F0A6180DA72313`, `lt_hook.dll` SHA-256 `8D032EB0C74F4068ACF71C0FC65A7BD684C247E317DD771A7A8C935CFA32F2AF`). Keičiasi tik diegiklio namų paieška ir tekstai.

## 0.4.23 — 2026-12-21

- **Naujas Vodka namas:** diegiklis dabar automatiškai randa ir `%LOCALAPPDATA%\vodka` (naujas Vodka duomenų namas po AmericasLauncher/Vodka atnaujinimo) — vertimą įdiegia ir ten, ne tik senajame runner’yje ar CNF namuose. Rankinis kelio įrašymas (aplankas su `vodka.exe`) vis dar veikia.
- Vertimo eilutės ir `lt_hook.dll` nepakito (tas pats paketas kaip v0.4.22; 557 368 eilučių, `lt_ui.bin` SHA-256 `521CB27402D69B7B6D6A8992792696D89EE099831352558D98F0A6180DA72313`).
- Pereinamojo tilto failai (`Atnaujinti.ps1`, `gk-update.cmd`) pakete nebėra — nuo šios versijos; senose kopijose juos paleidimo metu pašalina pats diegiklis.

## 0.4.22 — 2026-12-17

- **Nauji vertimai:** sujungti `lt/control-kontekstas` šakos darbai (UI audito 2026-12-09..2026-12-15 bangos; į `main` per gta6-lt PR #12). Paketas: **557 368 eilučių** (buvo 556 744), `lt_ui.bin` SHA-256 `521CB27402D69B7B6D6A8992792696D89EE099831352558D98F0A6180DA72313`, dydis 28 818 142 B. `lt_hook.dll` nepakito.
- Paketo surinkimas: visa workflow'e numatyta eiga (delta taikymas, paketo surinkimas, verify_pack) atlikta lokaliai, nes GitHub Actions buvo sustabdytas billing'o; gautas hash sutampa su workflow'e įtvirtintu laukiamu `521cb274…`, `verify_pack problems=0`.
- Pereinamojo tilto failai (`Atnaujinti.ps1`, `gk-update.cmd`) pakete dar paliekami; jie bus pašalinti nuo 0.4.23.

## 0.4.21 — 2026-12-16

- **Vienas failas:** visas diegimas ir atnaujinimas dabar yra pačiame `GTA KAUNAS 2.cmd` — atskiri `Atnaujinti.ps1` ir `Diegti.ps1` failai nebereikalingi ir pakete jų nebėra. Paleidimo metu `.cmd` pats paleidžia savo vidinę PowerShell logiką (su SHA-256 patikromis, procentais ir aiškia „VISKAS BAIGTA“ pabaiga).
- Atnaujinant paketą naujasis `.cmd` įdiegiamas uždarius langą, o pats diegimas jau būna baigtas tame pačiame lange — „paleiskite dar kartą“ vis tiek nereikia. Senesnėse kopijose likę `Atnaujinti.ps1` / `Diegti.ps1` / `UPDATE_PENDING.txt` naujasis diegiklis tyliai pašalina.
- Jei atnaujinat iš 0.4.20 ar senesnės kopijos, pirmą kartą dar veiks tos kopijos failai (jų pakeisti diske neįmanoma); nuo kito paleidimo liks tik vienas `GTA KAUNAS 2.cmd`.
- Pereinamuoju laikotarpiu (0.4.21–0.4.22) pakete dar yra du trumpalaikiai failai — `Atnaujinti.ps1` tiltas ir `gk-update.cmd` — kad v0.4.20 kopijos (kurių atnaujintojas pats `.cmd` niekada nekeičia) galėtų pereiti į vieno failo variantą tame pačiame lange. Jie pašalinami automatiškai pirmo paleidimo metu; nuo 0.4.23 jų pakete nebebus.
- Vertimo eilutės ir `lt_hook.dll` nepakito (tas pats paketas kaip v0.4.17–v0.4.20; 556 744 eilutės).

## 0.4.20 — 2026-12-16

- Diegiklis perrašytas į **vieno lango srautą**: `GTA KAUNAS 2.cmd` liko plonas ir stabilus, o visas darbas vyksta PowerShell’e (`Atnaujinti.ps1` → `Diegti.ps1`). Dingo savęs perrašinėjimas, tylus PowerShell keitiklis ir klaidinantis „Paleiskite GTA KAUNAS 2.cmd dar kartą“.
- Aiškus progresas ir patikra: atsisiuntimas rodo procentus ir MB, ZIP bei `lt_ui.bin` tikrinami SHA-256, kopijuojama per laikiną failą (`.tmp`) ir po to perkeliama; 28 MB paketo kopijavimas rodo procentus, esami failai lyginami pagal SHA-256 (jei jau naujausi — neperrašomi). Pabaigoje aiškiai rašoma „VISKAS BAIGTA“ ir „Šį langą galima uždaryti“, o klaidos atveju — kas nepavyko ir ką daryti (pvz., užimtas failas, kai paleistas žaidimas).
- Pašalintas senų versijų „UPDATE_PENDING“ ratas: naujasis diegiklis paliktą žymeklį tyliai ištrina ir nebereikalauja antro paleidimo. Jei nėra interneto, įspėja ir įdiegia jau turimą versiją. Jei nerastas nei CNF, nei Vodka namas — paprašo kelio arba aiškiai praneša klaidą.
- Su senomis (≤0.4.19) kopijomis pirmasis atnaujinimas dar vyksta senuoju jų kodu (jo pakeisti diske neįmanoma), todėl tada dar gali pasirodyti senasis „paleiskite dar kartą“; nuo kito paleidimo įsigalioja naujasis srautas.
- Vertimo eilutės ir `lt_hook.dll` nepakito (tas pats paketas kaip v0.4.17–v0.4.19; 556 744 eilutės).

## 0.4.19 — 2026-12-16

- Diegimo lange aiškiai matoma, kad darbas vyksta: prieš ilgą `lt_ui.bin` kopijavimą rodomas įspėjimas „VYKSTA … Prašome palaukti ir NEUŽDARYKITE lango“, kopijavimo metu eina taškai, o kiekvienam namui baigus — `[OK] Baigta`. Lango antraštė kopijavimo metu taip pat rodo „VYKSTA“. Anksčiau tylus kopijavimas (ypač su antivirusu) atrodė kaip sustingimas.
- Vertimo eilutės ir `lt_hook.dll` nepakito (tas pats paketas kaip v0.4.17/0.4.18; 556 744 eilutės). Keičiasi tik diegiklio eigos rodymas.

## 0.4.18 — 2026-12-16

- Diegiklis (`GTA KAUNAS 2.cmd`) dabar automatiškai randa ir **AmericasLauncher custom runnerių** namus (`sources\*\target\release` su `vodka.exe`, `releases\custom`) — įskaitant **BluTiger `larp-amd-rdna1`** rt-off-vodka build'ą, įdėtą į pilną Vodka namą (RDNA1 / RX 5700 XT). CNF namuose BluTiger rt-off (`bin\larp.exe`) installeris rasdavo ir anksčiau.
- Vertimo eilutės ir `lt_hook.dll` nepakito (tas pats paketas kaip v0.4.17; 556 744 eilutės). Keičiasi tik diegiklio namų paieška.

## 0.4.17 — 2026-12-15

- Transporto kapoto užrašai: du `Hood` užrašai, klaidingai išversti kaip „Rajonas“, pataisyti į „Kapotas“; patikslinti `Stripped Hood`, `Vented Hood`, `Custom Hood` ir `Carbon Inset Hood`. Rajono reikšmė dialoguose nepakito.
- Atkurtos 3 „Jack“ veiksmų etiketės („Pavogti“) — jos buvo praleistos kaip asmenvardžiai, nors PL/RU/ES/FR rodo veiksmą; atskira veikėjo vardo etiketė nepakeista.
- 13 papildomų trumpų UI užrašų: 12 praleistų eilučių (taksi valdymas, žinučių atsakymai, sporto rodiklis, losjonas, dienų santrumpos) ir viena klaidinga taksi būsena; arkados inicialai nepakeisti.
- Pakete dabar **556 744** eilutės (buvo 556 729).
- Paleidiklis ir `lt_hook.dll` nepakito.

## 0.4.16 — 2026-12-15

- BuckMe (bankinė telefonų programėlė) vertimo auditas: išversti pervedimo patvirtinimo ir užklausų tekstai, atkurtos 3 veiksmų etiketės, pataisyta **37** taupymo ir bankininkystės etiketės.
- Pakete dabar **556 729** eilutės (buvo 556 726).
- Paleidiklis ir `lt_hook.dll` nepakito.

## 0.4.15 — 2026-12-14

- Didžiausias vertimo atnaujinimas nuo v0.4.11: įtrauktos gruodžio 12–14 auditų partijos, tarp jų **1413 kontekstinių sąsajos pataisų** (gruodžio 13–14 auditas su atkurtomis praleistomis eilutėmis).
- Gruodžio 12 naktiniai auditai: įranga, valdymas ir telefonas lyginti su penkiomis kalbomis; žemėlapio vietovės, maisto ir veiklų etiketės, valgymo ir žaidėjo poreikių formuluotės.
- Gruodžio 11 popietės partijos: inventoriaus, krepšinio ir transporto sąsaja, 31 dviprasmiškas daiktų ir veiksmų užrašas, 25 užduočių ir valdymo tekstai, amerikietiškojo futbolo kamuolio pavadinimas; atkurtos skardinės ir kiti trumpi užrašai.
- Pakete dabar **556 726** eilutės (buvo 556 576).
- Paleidiklis ir `lt_hook.dll` nepakito.

## 0.4.14 — 2026-12-11

- Diegimo lange matomos progreso eilutės („Kopijuoju..."), kad nesijaustų „užstrigo" — ypač kai antivirusas skenuoja 28 MB vertimo failą.
- Vertimas į namus kopijuojamas be tarpinės `.bak` kopijos (dingsta viena 28 MB kopija ir skenavimas); senas pack'as lieka tik paketo aplanke `.bak` pavidalu.
- Vertimo eilutės nepakito (tas pats paketas kaip v0.4.11).

## 0.4.13 — 2026-12-11

- Paleidiklis dabar atsinaujina **pilnai**: paleidus senesnę versiją, ji pati parsisiunčia naujausią leidimą ir pakeičia visus paketo failus (paleidiklis pasikeičia užsidarius langui — paleiskite dar kartą). Taip senas paketas iškart gauna naujausias funkcijas (pvz. Vodka palaikymą), ne tik naują vertimą.
- Jei turite versiją iki 0.4.12, atsisiųskite šį leidimą ranka — nuo jo toliau atsinaujins pats.
- Vertimo eilutės nepakito (tas pats paketas kaip v0.4.11).

## 0.4.12 — 2026-12-11

- Rankiniu būdu nurodžius Vodka aplanką, vertimas įdiegiamas ir į jį (anksčiau buvo ieškomas tik AmericasLauncher kelias; ranka išpakuota Vodka buvo praleidžiama).
- Vertimo eilutės ir `lt_hook.dll` nepakito (tas pats paketas kaip v0.4.11).

## 0.4.11 — 2026-12-11

- Atnaujintos **132** eilutės (127 pataisytos, 5 naujos). Pašalintų eilučių nėra.
- Drabužių ir avalynės pavadinimai: „Sneakers“ → „Sportbačiai“, „Heels“ → „Aukštakulniai“, „Tennis Shoes“ → „Teniso bateliai“, kargo šortų formulavimai suvienodinti.
- Veiksmų formuluotės: „Shower“ → „Nusiprausti duše“, „Move Hands“ → „Judinti rankas“.
- Naujos eilutės: „Skardinė“, „Intensyviosios terapijos skyrius“.
- Paleidiklis dabar palaiko ir **Vodka** build'ą: vertimą įdiegs ir į CNF LARP namą, ir į Vodka (AmericasLauncher) aplanką — kurį randa, į tą ir įdiegs.
- `lt_hook.dll` ir banneris nepakito.

## 0.4.10 — 2026-12-10

- Pataisytas aprašymas: aiškiai pasakyta, kad lietuviškai rodomi ne tik sąsajos užrašai, bet ir **subtitrai** (veikėjų balsai lieka anglų kalba); įkvėpimas įvardytas tiksliai — **GTA Kaunas**, lietuviškas GTA Vice City modas, perkėlęs veiksmą į Kauną.
- Failai ir vertimo eilutės nepakito.

## 0.4.9 — 2026-12-10

- Paleidiklio banner'is Miami stiliumi: neoninis cyan/magenta rėmelis ir didelės „VI“ raidės iš blokų, su lietuviškais akcentais.
- Vertimo eilutės ir `lt_hook.dll` nepakito.

## 0.4.8 — 2026-12-10

- Paleidiklio langas papuoštas: rėmelis su simboliais ir mėlyna spalva atidarant.
- Vertimo eilutės ir `lt_hook.dll` nepakito.

## 0.4.7 — 2026-12-10

- Atnaujintos **393** eilutės (384 pataisytos, 9 naujos). Pašalintų eilučių nėra.
- Baro meniu: suvienodinti kokteilių pavadinimai („Gin Martini“ → „„Martini“ su džinu“, naujas „„Old Fashioned““), alaus šešių vienetų pakuotės dabar vadinamos sikspakais („„Barracho“ alaus sikspakas“).
- Policijos ir paieškos terminai suvienodinti („Mentai perspėti“ → „Policija įspėta“, „Lose the cops“ → „Paspruk nuo policijos“).
- Naujos eilutės: „Furgonai“, „Čoperis“, „Sąsaja“.
- Paleidiklis, `lt_hook.dll` ir banneris nepakito.

## 0.4.6 — 2026-12-10

- Patobulintas aprašymas: aiškiau, kas modas yra, kuo ypatingas, kiek eilučių verčia (556 562) ir ko reikia, kad jis veiktų.
- Failai ir vertimo eilutės nepakito.

## 0.4.5 — 2026-12-10

- Paleidiklis dabar pats patikrina, ar nėra naujesnio vertimo: paleidus `GTA KAUNAS 2.cmd`, jis palygina vertimo failą su naujausiu leidimu ir, jei reikia, atsisiunčia bei įdiegia naują vertimą (senas failas išsaugomas kaip atsarginė kopija).
- Be interneto viskas veikia kaip anksčiau — įdiegiamas esamas vertimas.
- Vertimo tekstai, `lt_hook.dll` ir banneris nepakito (tas pats paketas kaip v0.4.4).

## 0.4.4 — 2026-12-10

- Atnaujinti **430** vartotojo sąsajos tekstų (408 pataisyti, 22 nauji). Pašalintų tekstų nėra.
- Pagrindiniai pagerinimai: tiuningo dalių ir drabužių pavadinimai, automobilių dirbtuvių ir programėlių užrašai, kamerų ir taikiklio nustatymų aprašymai, užduočių ir golfo tekstai.
- Pavyzdžiai: „Bull Bars“ → „Apsauginiai lankai“, „Stunt Jumps“ → „Akrobatiniai šuoliai“, „[engine starts]“ → „[variklis užsiveda]“, nauji užrašai: „Automobilių apklijavimo dirbtuvės“, „Programėlė „Pester““.
- `lt_hook.dll`, paleidiklis ir banneris nepakito.

## 0.4.3 — 2026-12-09

- Atnaujintas vertimo paketas: 556 540 tekstų, pataisyta automobilių terminija ir sąsajos užrašai.
- `lt_hook.dll`, `first-person-vi`, batch nepakito.

## 0.4.2 — 2026-12-09

- Į README įdėtas naujas GTA KAUNAS 2 banneris (`assets/banner.png`).
- Modo failai (`lt_hook.dll`, `lt_ui.bin`) ir batch nepakito.

## 0.4.1 — 2026-12-08

- Trumpa pauzė prieš paleidimą pakeista iš `timeout` į `ping -n 3`, kad batch veiktų ne tik dukart spustelėjus, bet ir iš kitų scenarijų (kur `timeout` atmeta nukreipimą).
- `GTA KAUNAS 2.cmd` ir `first-person-vi.cmd` atnaujinti; modų failai nepakito.

## 0.4.0 — 2026-12-08

- Pagrindinis kelias — **`GTA KAUNAS 2.cmd`**: įdiegia `lt_hook.dll` / `lt_ui.bin` į LARP `mods` / `packs`, nustato `LT_HOOK_DELAY_MS=12000` ir paleidžia žaidimą. Modą įkelia LARP mods loader'is — jokio injektoriaus, jokio Avast suspendavimo.
- Pirmą kartą sukuriamos `.bak` atsarginės kopijos; jei failai jau tokie patys, nebekopijuojama.
- `-InstallOnly` parametras įdiegia be paleidimo.
- Seni injektoriaus exe/cmd palikti tik istorinis atsarginis variantas.
- `lt_hook.dll`, vertimo paketas ir `lt_fp.dll` nepakito.

## 0.3.1 — 2026-12-08

- Jei žaidimas nepaleistas, programa rodo „Žaidimas nepaleistas“ ir kas 30 s patikrina iš naujo; žaidimui pasirodžius įkelia automatiškai.
- Langas visada viršuje (`TopMost`), kad būtų matomas net per pilno ekrano žaidimą; uždarymas X, „Uždaryti“ arba Esc.
- `FindGame` vykdomas fone, kad sąsaja neužšaltų.
- `lt_hook.dll`, vertimo paketas ir `lt_fp.dll` nepakito.

## 0.3.0 — 2026-12-08

- Launcheris atpažįsta ne tik `larp.exe`, bet ir `darner.exe`, `victory.exe`, `revictory.exe`; pasirenkamas procesas, naudojantis daugiausiai atminties.
- LARP — testuota; Darner / ReVictory / VIctory — netestuota, bet turėtų veikti su tuo pačiu GTA VI build'u. Hook'as netinkamą build'ą atmeta (`hook_error`).
- `lt_hook.dll`, vertimo paketas ir `lt_fp.dll` nepakito.

## 0.2.9 — 2026-12-08

- Jei žaidimas nepaleistas, programa iš karto rodo „Žaidimas nepaleistas“ ir prašo pirmiau paleisti GTA VI; nebelaukia 5 min.
- Po sėkmingo įkėlimo ir hook'ų patikros langas pats užsidaro po 5 s.
- Laukiama tik tada, kai `larp.exe` jau veikia, bet dar kraunasi (atmintis >1,5 GB arba iki 2 min.).
- `lt_hook.dll`, vertimo paketas ir `lt_fp.dll` nepakito.

## 0.2.8 — 2026-12-08

- Prieš įkėlimą laukiama, kol `larp.exe` naudos daugiau kaip 1,5 GB atminties (žaidimo atvaizdas sukrautas) arba iki 2 min. Tai sustabdo per ankstyvą įkėlimą, po kurio hook'ai neįsiregistruodavo.
- Po įkėlimo tikrinamas `arabic_report.json`; „SĖKMĖ“ rodoma tik kai `hooks_installed >= 3`, kitu atveju rodomas įspėjimas, o ne klaidinga sėkmė.
- Visi veiksmai (rastas procesas, atmintis, įkėlimas, hook'ų būsena) rašomi `launcher.log` šalia exe.
- `lt_hook.dll`, vertimo paketas ir `lt_fp.dll` nepakito.

## 0.2.7 — 2026-12-08

- Uždarius langą (X arba „Uždaryti“) jokie foniniai atnaujinimai nebevykdomi, todėl nebelieka galimo klaidos dialogo po uždarymo.
- Nebeliko uždarymo patvirtinimo per DLL įkėlimą: langas uždaromas iš karto, o įkėlimas žaidimo procese baigiamas savarankiškai.
- `lt_hook.dll`, vertimo paketas ir `lt_fp.dll` nepakito.

## 0.2.6 — 2026-12-08

- DLL įkėlimas atliekamas fone (`Task.Run`), todėl sąsaja neužšąla net kai įkėlimas trunka iki 30 s.
- Prieš įkeliant palaukiama, kol žaidimas sukurs savo langą ir praeis ankstyvą starto patikrinimą (iki 30 s be lango, ilgiau tik jei žaidimas dar neseniai paleistas).
- Jei paleidai programą pirmiau nei žaidimą, ji toliau laukia ir įkelia modą, kai žaidimas pasirodo.
- `lt_hook.dll`, vertimo paketas ir `lt_fp.dll` nepakito.

## 0.2.5 — 2026-12-08

- Laukimo metu mygtukas tampa **„Atšaukti laukimą“**; jį paspaudus laukimas nutraukiamas ir parodoma „Laukimas atšauktas“.
- Langą galima uždaryti iš karto, kol laukiama žaidimo; patvirtinimo klausiama tik per patį DLL įkėlimą.
- Uždarant langą laukimas automatiškai atšaukiamas.
- `lt_hook.dll`, vertimo paketas ir `lt_fp.dll` nepakito.

## 0.2.4 — 2026-12-08

- Sutvarkyta paleidiklio sąsaja: vietoje fiksuotų koordinačių naudojami išdėstymo konteineriai (`TableLayoutPanel`) ir automatiškai besikeičiantys dydžiai, todėl esant didesniam ekrano masteliui tekstai nebekerpami.
- Didesnis langas (680×560); laukiant žaidimo kas 10 s rodomas likęs laikas, kad langas neatrodytų „užstrigęs“.
- Jei `larp.exe` sąrašo nepavyksta perskaityti, paleidiklis vis tiek bando proceso pavadinimo atitikmenį.
- `lt_hook.dll`, vertimo paketas ir `lt_fp.dll` nepakito.

## 0.2.3 — 2026-12-08

- Dokumentacija, pakeitimų žurnalas ir leidimų aprašai suvienodinti lietuvių kalba — projektas skirtas lietuvių auditorijai.
- Paleidiklio failas `GTA KAUNAS 2.exe` nepakito (30 208 B, SHA-256 `6FED2ADA…`).
- Hook'as, vertimo paketas ir `lt_fp.dll` nepakito.

## 0.2.2 — 2026-12-08

- Kameros modas atskirtas: jo pakete yra savas angliškas **`first-person-vi.exe`**, be „GTA Kaunas“ pavadinimo ir lietuviškos sąsajos.
- `GTA KAUNAS 2.exe` lieka tik vertimo pakete; paleidiklio failas nepakito.
- Hook'as, vertimo paketas ir `lt_fp.dll` nepakito.

## 0.2.1 — 2026-12-08

- Paleidiklis pervadintas į **`GTA KAUNAS 2.exe`**; lango pavadinimas ir programos metaduomenys — **GTA KAUNAS 2**.
- Injektoriaus logika nepakito; tuo metu tas pats exe buvo naudojamas abiejuose paketuose.
- Hook'as, vertimo paketas ir `lt_fp.dll` nepakito.

## 0.2.0 — 2026-12-08

- **`GTA-Kaunas.exe`** — portatyvus grafinis paleidiklis (WinForms, .NET Framework 4.8): logotipas, būsena, instrukcijos, automatinis `larp.exe` aptikimas, klaidų pranešimai. Be diegimo programos, be konsolės.
- Injektorius įdėtas į patį exe (`LoadLibraryW` per `CreateRemoteThread`), todėl nebereikia `lt-attach.exe` ar `lt-inject.exe`.
- `GTA-Kaunas.cmd` / `Attach-LT.cmd` palikti kaip atsarginiai konsoliniai keliai.
- Hook'as, vertimo paketas ir `lt-attach` nepakito nuo 0.1.3. Paleidiklio šaltinis — `launcher/`.
- Žinoma: antivirusai gali klaidingai blokuoti injektorių (`IDP.Generic`); žr. README trikčių sprendimą.

## 0.1.4 — 2026-12-08

- Naujas `GTA-Kaunas.cmd` / `GTA-Kaunas.ps1`: ASCII logotipas, lietuviškos instrukcijos, laukimo / įkėlimo / sėkmės būsenos, aiškus „galite uždaryti langą“.
- `Attach-LT.cmd` paliktas kaip alias; `Play-LT` — alternatyva.
- Hook'as, vertimo paketas ir `lt-attach` nepakito nuo 0.1.3.

## 0.1.3 — 2026-12-08

- `Attach-LT.cmd` / `tools/lt-attach`: `lt_hook.dll` įkeliamas į **jau veikiantį** `larp.exe`; nereikia injektoriaus komandos ar LARP `mods` katalogo.
- `lt_hook` pats suranda `packs/lt_ui.bin` pagal DLL vietą (`mods\..\packs\lt_ui.bin`), todėl prijungimo kelyje nereikia `VICTORY_ARABIC_PACK`.
- Hook'as: 239 616 B, SHA-256 `8D032EB0C74F4068ACF71C0FC65A7BD684C247E317DD771A7A8C935CFA32F2AF`; vertimo paketas v7 ir `lt-inject` nepakito.
- Išbandyta: standartinio LARP v1.2.6-rc.1 paleidimas + `Attach-LT` → 3 hook'ai, paketas rastas; atskirai `Attach-FP` → kamera įdiegta.

## 0.1.2 — 2026-12-08

- Dokumentacijos pataisa: iš viešų README ir leidimų tekstų pašalintas tikslus žaidimo rinkinio numeris ir atvaizdo hash. Kodo patikra nepakito; netinkamas rinkinys atmetamas (`hook_error`).
- Hook'as, vertimo paketas, injektorius ir jų SHA-256 nepakito.

## 0.1.1 — 2026-12-08

- Įtrauktas portatyvus `lt-inject` (`tools/lt-inject`, šaltinis ir sukompiliuotas failas, GPL-3.0-or-later).
- `Play-LT.cmd` dabar naudoja injektorių, o ne LARP modifikacijų įkėlėją; veikia su standartiniu ir bendruomenės LARP.
- `Play-LT-inject.ps1`: nuskaito `game-dir.txt` / `options.ini`, nustato LARP aplinkos kintamuosius, įkelia `mods\lt_hook.dll`; `-SeriesS`, `-Intro`, `-DryRun`.
- Bandomasis testas: injektorius įkėlė `dummy.dll` į `ping.exe`; scenarijaus `-DryRun` veikė. Pilnas žaidimo paleidimas dar nebuvo testuotas.
- `NOTICE`: pridėta injektoriaus padėka ir VIctory kaip istorinis šaltinis; jokių VIctory failų.

## 0.1.0 — 2026-12-08

- Pirmas 0.1.0 beta leidimas: **GTA Kaunas 2**.
- Portatyvus `lt_hook.dll`: pašalintas užkoduotas vertimo paketo kelias; atsarginis `lt_ui.bin`, o `VICTORY_ARABIC_PACK` nustato `Play-LT.cmd`.
- `Play-LT.cmd`: LARP v1.2.4 modifikacijų įkėlėjas, 12 s delsa, vertimo paketo / ataskaitos / žurnalo keliai.
- Vertimo paketas v7: 28 761 294 B, 556 494 įrašai, SHA-256 `3AADC18EC5CE862B9E58FD2A8A8B75552B1D99C032FDB70231BEC956A7CDC8C3`.
- Hook'as: 236 032 B, SHA-256 `9890E6F76B69529456C7D29B0FE1ADD611B0AB6178479DDA0995075600505D48`.
- Sutvarkyta vieša `LICENSE-TRANSLATION` ir `NOTICE`: jokių privačių `data/*.tsv` nuorodų; licencija taikoma tik `packs/lt_ui.bin` ir `assets/logo.svg`.
- Jokių žaidimo failų ar išgauto teksto.
