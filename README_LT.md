# Dėlionė — Godot 4 žaidimas Android telefonams

Paprastas dėlionės (jigsaw) žaidimas: pasirenki paveikslėlį ir sudėtingumą,
detalės išbarstomos ekrano apačioje, tempi jas pirštu į lentą. Detalė
prilimpa, kai paleidžiama arti savo vietos.

## Kaip paleisti

1. Parsisiųsk **Godot 4** (standartinę, ne .NET): https://godotengine.org/download/windows/
2. Atidaryk Godot → **Import** → parodyk šio aplanko `project.godot` failą.
3. Spausk **F5** (Play). Pele imituojamas pirštas — gali žaisti kompiuteryje.

## Projekto struktūra

```
project.godot        projekto nustatymai (vertikalus 720×1280 ekranas, mobile renderis)
scenes/meniu.tscn    pagrindinis meniu (paleidžiama pirmiausia)
scenes/delione.tscn  žaidimo scena
scripts/global.gd    autoload: pasirinkimai tarp scenų + progreso išsaugojimas
scripts/meniu.gd     meniu UI (kuriamas kodu)
scripts/delione.gd   visa žaidimo logika: pjaustymas, tempimas, prilipimas, laimėjimas
images/              dėlionių paveikslėliai (3 sugeneruoti pavyzdžiai)
```

## Kaip įdėti savo paveikslėlius

Tiesiog nukopijuok PNG / JPG / WEBP failus į `images/` aplanką — meniu juos
suras automatiškai. Geriausiai tinka kvadratiniai ~1024×1024 vaizdai; iš ne
kvadratinių automatiškai iškerpamas centrinis kvadratas.

**Licencijos:** jei planuoji Google Play — naudok tik savo nuotraukas arba
CC0 šaltinius (unsplash.com, pexels.com, kenney.nl).

## Ką galima keisti

- Sudėtingumo lygiai: `scripts/meniu.gd` konstanta `DYDZIAI := [3, 6, 8, 10]`
- Prilipimo jautrumas: `delione.gd` → `langelio_dydis * 0.4` (didesnis = lengviau)
- Užuominos (blyškaus fono) ryškumas: `_sukurti_vaiduokli()` → `Color(1, 1, 1, 0.15)`

## Eksportas į Android (kai norėsi į telefoną)

1. Įsidiek JDK 17 (https://adoptium.net) ir Android Studio (SDK).
2. Godot: **Editor → Manage Export Templates** → Download.
3. **Project → Export → Add → Android**, sek oficialų gidą:
   https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_android.html
4. Telefone įjunk Developer mode + USB debugging — tada Godot viršuje
   atsiras Android ikona, paleidžianti žaidimą tiesiai telefone.

## Idėjos v2.0 (sąmoningai atidėta)

Pasiekimai · garsai · detalių pasukimas · tikros dėlionės formos (su
iškyšomis) · žvaigždutės pagal laiką · tamsus/šviesus režimas · kelios kalbos
