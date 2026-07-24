# CLAUDE.md — Dėlionės žaidimo projektas

> Šis failas automatiškai pasikrauna Claude Code sesijoje, pradėtoje šiame aplanke.
> Bendravimo kalba su vartotoju — **lietuvių**.

## Kas tai

**Dėlionė (jigsaw puzzle)** — Godot 4 žaidimas Android telefonams. Autorius mokosi
žaidimų kūrimo nuo nulio (patirtis — PHP/web, žr. atskirą Tomas-QMS projektą, kurio
čia NELIESTI). Projektas sukurtas 2026-07-15 su Claude pagalba pagal vartotojo
infografiko planą, sąmoningai apkarpytą iki MVP.

- **Vieta:** `D:\godot projektai\delione` (asset'ų sandėlis — `D:\tomo zaidimai`)
- **Variklis:** Godot 4.3+ (standartinis, ne .NET), GDScript
- **Platforma:** Android, vertikalus ekranas 720×1280 (canvas_items stretch, keep aspect)
- **Auditorija:** labiau moteriška (vartotojo sprendimas 2026-07-16) — dizainas šiltas,
  pasakiškas; grafika — vartotojo generuota (originalai delione-originalai/):
  plakatas.jpg (prisijungimo ir pagrindinio fonas — RYŠKUS, be blur, vartotojo
  reikalavimas), zemelapio_fonas.jpg (kelionės žemėlapio fonas),
  laimejimo_vartai.jpg (vartų įveikimas), laimejimas_karuna.jpg (10-i vartai/meistras),
  laimejimas_zvaigzdes.jpg (laisvas + blokų), laimejimas_skrynia.jpg (dienos dėlionė).
  TAISYKLĖ: piešiniuose JOKIŲ skaičių/lygių — visi faktai (vartų nr., pavadinimas,
  atlygiai) rašomi dinamiškai iš žaidimo (Global.dienos_delione skiria dienos režimą).
  2026-07-22: plakatas.jpg pergeneruotas BE įpiešto teksto (buvo dubliavęsis su
  žaidimo užrašomu pavadinimu) — visą tekstą dabar rašo žaidimas (verčiamas).
- LOKALIZACIJA (pradėta 2026-07-22): AUTOLOAD "T" (scripts/tekstai.gd) — visi
  tekstai TEKSTAI žodyne (raktas -> {lt, en}), kalba pagal OS (OS.get_locale_language).
  Naudojimas: T.t("raktas"). PERKELTA: pagrindinis.gd (antraštė, šūkis, plytelės,
  navigacija, „netrukus" pranešimai). DAR NEPERKELTA (lieka lietuviškai, migruoti
  tuo pačiu principu): prisijungimas, pasirinkimas, zemelapis, progresas, pasiekimai,
  zaidimo_baze, blokai. Šūkio formatas: [laužtiniuose] žodis paryškinamas auksu.
- PERSONAŽŲ BIBLIOTEKA (dar nenaudojama žaidime, paruošta 2026-07-20):
  images/grafika/personazai/ — šuniukas 5 emocijomis: laimingas, liudnas (verkia),
  bailus (drovus), isigandes (nakties siaubai), pasiruoses_kovai (ryžtingas).
  Riterės pralaimėjimai (5): _1 klūpo prie sudužusio skydo (saulėlydis),
  _2 nuleidusi galvą prie užrakintų vartų su spyna, _3 verkia lietuje su žaibais
  (skaudžiausias), _4 pasimetusi žiūri į žemėlapį (tinka „kur toliau?"/užuominai),
  _5 sėdi apsikabinusi kelius prie vartų. Vartotojo idėjos: pralaimėjimo ekranai,
  šuniukas-užuominų davėjas (parodo detalės vietą už monetas), pasveikinimai.
- ŠARVŲ PROGRESIJA (paruošta 2026-07-21, dar neintegruota):
  personazai\ritere_sarvai_1..5.jpg ir riteris_sarvai_1..5.jpg — DU personažai
  (mergaitė ir berniukas → žaidėjas galės rinktis), kiekvienas 5 šarvų pakopų:
  1 pradiniai (skudurai), 2 čiut pagerinti, 3 labiau (plienas), 4 dar labiau
  (mėlyna+auksas), 5 legendiniai (švytintys auksiniai). Originalūs lakštai —
  delione-originalai\{ritere,riteris}_sarvai_lentele.png.
  SUMANYMAS (vartotojo): įveikus misiją už monetas PARDUOTUVĖJE (nav. juostoje,
  dabar "Netrukus") galima nusipirkti geresnį šarvą; su geresniu šarvu tolesnės
  misijos sunkesnės. Reikės Global būsenos: pasirinktas_personazas + sarvo_lygis
  (saugoti progrese ir serveryje — pridėti DB stulpelius per diegimas.php/api.php).
- DĖMESIO GOTCHA: atviras Godot REDAKTORIUS užsidarydamas perrašo
  editor_settings-4.7.tres ir IŠTRINA Android kelius (java_sdk_path ir kt.) —
  jei eksportas sako "A valid Java SDK path is required", atstatyti kelius
  (žr. 4 punktą žemiau) ir eksportuoti kol redaktorius uždarytas.
- **Godot 4.7 įdiegtas** (`C:\Users\ELGA\Downloads\Godot_v4.7-stable_win64.exe\Godot_v4.7-stable_win64.exe`,
  kopija ir darbalaukyje). 2026-07-15 projektas suimportuotas ir paleistas — klaidų nebuvo.

## Struktūra

```
project.godot        nustatymai: portrait, mobile renderis, emulate_touch_from_mouse
scenes/prisijungimas.tscn PAGRINDINĖ (pirmoji) scena: prisijungimas/registracija/
                     žaidimas be paskyros; automatinis prisijungimas žetonu
scenes/pagrindinis.tscn PAGRINDINIS EKRANAS pagal vartotojo maketą (5 zonos):
                     1 viršus (avataras, XP/monetos/deimantai, nustatymai),
                     2 kortelės ŽAISTI/PROGRESAS/PASIEKIMAI, 3 dėlionių karuselė
                     (kasdien kita pagal datą), 4 plytelės (Dienos dėlionė,
                     Kelionė, Daugiažaidis=netrukus, Mėgstamiausios=netrukus),
                     5 apatinė ikonų navigacija (veikia tik Pagrindinis+Profilis).
                     Ikonos — ranka rašyti SVG images/ikonos/ (emoji Godot nerodo!)
scenes/pasirinkimas.tscn dėlionės pasirinkimas (buvęs meniu.tscn): kategorijos,
                     kortelės, tipas, sudėtingumas, ŽAISTI
scenes/progresas.tscn statistikos ekranas; scenes/pasiekimai.tscn — 9 lokalūs
                     pasiekimai (sąlygos pasiekimai.gd _pasiekimai())
scenes/zemelapis.tscn kelionės žemėlapis: 10 vartų (VARTAI lentelė zemelapis.gd:
                     pasaulis + paveikslas + tinklelis 3..16 → 9..256 detalių),
                     vartų popup, atrakinimas iš eilės, valiutų juosta.
                     2026-07-23 PERDARYTA: fonas — RYŠKUS vartotojo peizažas su taku
                     BE įpieštų vartų (zemelapio_fonas.jpg 820x1435; originalas
                     zemelapio_fonas_naujas_originalas.png). Vietoj metalinių vartų —
                     apvalūs numeruoti MAZGAI (žali=įveikti, auksinis=dabartinis,
                     tamsūs=užrakinti) sudėti TIKSLIAI ant piešto tako (POZICIJOS
                     rankiniu būdu suderintos su maketu). Tako linija nebepiešiama
                     (peizaže jau yra takas). Viršuje nepermatoma juosta uždengia
                     maketo antraštę. Seni failai vartai_*.png, zemelapio_fonas_blur.jpg
                     nebenaudojami. Jei keisis fono paveikslas — perderinti POZICIJOS.
scenes/delione.tscn  KLASIKINĖ dėlionė (tempimas į lentą) — naudojama ir kelionėje
scenes/sukama.tscn   SUKAMŲ DETALIŲ tipas: bakstelėjimas suka detalę 90°
scenes/slankiojanti.tscn STUMDOMA (15-puzzle): viena vieta tuščia, maišoma
                     tikrais ėjimais (visada išsprendžiama)
scenes/blokai.tscn   BLOKŲ tipas (1010 stiliaus): formos tempiamos į 8×8 lentą,
                     pilnos eilutės/stulpeliai valosi, tikslas — taškai pagal
                     sudėtingumą (TIKSLAI žodynas); visa grafika _draw()
scripts/zaidimo_baze.gd BENDRA bazė paveikslo tipams (klasikinė/sukama/stumdoma):
                     tekstūra, lenta, HUD, laimėjimo langas su kelionės atlygiais.
                     Naujas tipas: extends zaidimo_baze.gd + _paruosti_zaidima()
                     + _progreso_tekstas() + įvestis. Meniu: TIPAI sąrašas meniu.gd
scripts/global.gd    AUTOLOAD "Global": rezimas ("laisvas"/"kelione"), vartu_lygis,
                     valiutos (monetos/xp/deimantai), vartu_atlygis/uzbaigti_vartus,
                     viskas į user://progresas.cfg (ConfigFile)
scripts/meniu.gd     meniu: skenuoja res://images/, kategorijų juosta + kortelės su
                     pavadinimais (PAVADINIMAI žodynas), DYDZIAI := [3, 6, 8, 10], ŽAISTI
scripts/delione.gd   žaidimo logika: AtlasTexture pjaustymas, tempimas per
                     _unhandled_input (InputEventScreenTouch/Drag), prilipimas kai
                     distance < langelio_dydis * 0.4, HUD + laimėjimo ekranas
images/              dėlionių paveikslėliai; meniu juos randa automatiškai.
                     SUSITARIMAS: failo vardo 1-as skaitmuo = kategorija
                     (1 istorija, 2 gamta, 3 žmonės, 4 gyvūnai, 5 mašinos,
                     6 ginklai, 7 šventyklos). 16 vartotojo kelionių nuotraukų,
                     sumažintos iki 1440 px (originalai — D:\tomo zaidimai\delione-originalai;
                     ten pat perkelti seni sugeneruoti pavyzdžiai burbulai/mozaika/ziedai).
                     Kortelių pavadinimai — meniu.gd PAVADINIMAI žodyne; naujoms
                     nuotraukoms pavadinimą įrašyti ten (kitaip rodys failo vardą).
                     2026-07-23: +36 vartotojo nuotraukos (buvo viber_*.jpg) suskirstytos
                     pagal kategorijas ir pervadintos (Istorija 10009-10018, Gamta
                     20004-20022, Šventyklos 70003-70009), pavadinimai PAVADINIMAI žodyne.
                     Iš viso 52 dėlionės. Originalai — delione-originalai/viber-nuotraukos/.
                     SVARBU DĖL APK DYDŽIO: visos dėlionių .jpg importuojamos LOSSY režimu
                     (compress/mode=1 .import failuose) — kitaip VRAM/lossless išpučia APK
                     (buvo 127 MB, dabar 48 MB). Naujoms nuotraukoms po importo paleisti:
                     sed 's/compress\/mode=0/compress\/mode=1/' images/*.jpg.import + reimport.
README_LT.md         instrukcija vartotojui lietuviškai
PALEISTI.bat         žaidimo paleidimas dukart spragtelėjus (be redaktoriaus)
serveris/            PHP API (.gdignore — į žaidimą nepatenka!):
                     api.php (registruotis/prisijungti/zetonu/issaugoti),
                     config.php (Neon PostgreSQL prisijungimas — NIEKUR NEKELTI VIEŠAI),
                     diegimas.php (vienkartinis lentelės sukūrimas),
                     PALEISTI_SERVERI.bat (lokalus XAMPP PHP serveris :8765).
                     DB: Neon free (projektas "Delione", lentelė zaidejai; slaptažodžiai
                     hash'uojami password_hash, sesijos — 64 simb. žetonai).
                     SAUGA: slaptažodis min. 8 simboliai (tikrinama ir kliente
                     prisijungimas.gd _ivesties_klaida, ir serveryje). Atsijungti
                     galima iš Profilio (progresas.gd) ir nustatymų (pagrindinis.gd).
                     Global.API_URL dabar rodo į 127.0.0.1:8765 — įkėlus api.php
                     į viešą hostingą pakeisti į https adresą!
```

## Kodo konvencijos

- Kintamieji/funkcijos — lietuviškai be diakritikų (`uzrakinta`, `_paimti`),
  UI tekstai — su diakritikais („Sudėtingumas").
- KIEKVIENA funkcija komentuojama lietuviškai (vartotojo prašymas 2026-07-16):
  1–2 eilučių komentaras virš funkcijos, kas ir kodėl daroma.
- Žaidimo paleidimas be redaktoriaus: dukart spragtelėti `PALEISTI.bat`.
- UI kuriama kodu `_ready()` (ne .tscn medyje) — .tscn failai minimalūs.
- Detalės = Node2D su Sprite2D vaiku (AtlasTexture); būsena per `set_meta`
  („taikinys", „uzrakinta"). Užrakintos detalės perkeliamos į child index 0.
- Ne kvadratiniai paveikslėliai centruotai apkerpami iki kvadrato.
- Eksportuotame builde `DirAccess.get_files()` grąžina `.import`/`.remap`
  priesagas — jos nukerpamos `trim_suffix`.

## MVP ribos (sąmoningi sprendimai — nekeisti be vartotojo)

- **JOKIOS registracijos / Firebase / debesų DB** — progresas tik lokaliai.
  Tai v2.0+ temos iš vartotojo plano, sąmoningai atidėtos.
- Detalės — paprasti kvadratai (ne jigsaw formos su iškyšomis) — v2.0.
- Garsai, pasiekimai, kalbos, tamsus režimas — atidėta.

## Artimiausi darbai (eilės tvarka)

1. ~~Įdiegti Godot 4, atidaryti projektą, ištaisyti paleidimo klaidas jei bus.~~ ✔ 2026-07-15
2. ~~Vartotojas atsiųs savo paveikslėlius~~ ✔ 2026-07-16: 16 kelionių nuotraukų
   įdėta, meniu perdarytas pagal vartotojo maketą (kategorijos, kortelės, šūkis).
   Iš maketo SĄMONINGAI neįgyvendinta (v2.0+, reikia backend'o): monetos/deimantai,
   parduotuvė, daugiažaidis, draugai, naujienos, profilis, dienos dėlionė;
   licencijos: tik savos nuotraukos arba CC0, jei bus Google Play).
3. ✔ 2026-07-16: Kelionės režimas pagal vartotojo scenarijų — žemėlapis su 10 vartų,
   grandinės/spyna, atlygiai (monetos/XP/deimantai/skrynia), Dėlionių meistro titulas.
   Iš scenarijaus ATIDĖTA: įžanginė/baigiamoji animacija, naujų paveikslėlių
   atrakinimas kaip atlygis, naujas pasaulis po finalo, tematiniai pasaulių fonai
   (kosmoso/ledo/dykumos nuotraukų nėra — vartams priskirtos artimiausios turimos).
4. ✔ 2026-07-16 Android eksporto aplinka PARUOŠTA: JDK 17.0.19 ir Android SDK
   (platform-tools, build-tools 35, platforma android-35) — D:\godot projektai\irankiai\;
   debug.keystore ten pat (slaptažodis "android"); Godot export templates 4.7 —
   %APPDATA%\Godot\export_templates\; keliai įrašyti editor_settings-4.7.tres.
   export_presets.cfg projekte (unique_name lt.tomas.deliones, INTERNET leidimas,
   arm64-v8a). ETC2/ASTC įjungta project.godot. Eksportas:
   godot --headless --path <projektas> --export-debug "Android" <kelias>.apk
5. ✔ 2026-07-17 SERVERIS DEBESYJE: https://tomo-zaidimai.onrender.com
   (Render.com Free, Docker/PHP 8.3, Frankfurt; DB kredencialai — Render
   Environment kintamieji DB_DSN/DB_USER/DB_PASS). Kodas:
   github.com/PS23Stomas/Tomo-zaidimai (public, be paslapčių; push iš
   delione/serveris — ten git repo). SVARBU: Free planas užmiega po 15 min,
   žadinasi ~30–60 s → žaidime timeout 75 s ir pranešimas apie budimą.
   Atnaujinus serverio kodą: commit + push + Render dashboard "Manual Deploy".
   Lokalus PALEISTI_SERVERI.bat liko tik kūrimui (nebūtinas).
   Žaidimo versija rodoma prisijungimo lange (Global.VERSIJA — didinti su
   kiekvienu APK; dabar 0.3, telefone diegiamas delione_v03.apk).
6. GOOGLE PLAY planas (aptarta 2026-07-16, vartotojas nori publikuoti):
   ① Android eksportas + testas telefone → ② viešas PHP hostingas su HTTPS
   (perkelti api.php, pakeisti Global.API_URL) → ③ PRIVALOMA prieš publikavimą:
   paskyros IŠTRYNIMO funkcija (žaidime + API) ir privatumo politikos puslapis
   → ④ Play Developer paskyra (25 USD vienkartinis), pasirašymo raktas (NEPAMESTI!)
   → ⑤ uždaras testavimas ~12 testuotojų 14 dienų (Google reikalavimas naujoms
   paskyroms) → ⑥ Production. AAB formatas, Data Safety anketa, IARC reitingas.
6. v2.0 idėjos — žr. README_LT.md pabaigą.

## Aplinka

- Windows 11, PowerShell; Godot 4.7 stable (žr. kelią viršuje „Kas tai" skiltyje).
- Šis aplankas NĖRA git repo (galima inicijuoti, jei vartotojas norės).
- Vartotojo mokymosi keliai: Brackeys „How to make a Video Game" (YouTube,
  LOhfqjmasi0), Godot docs RU vertimas — vartotojas supranta rusiškai.
