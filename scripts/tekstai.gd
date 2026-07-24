# AUTOLOAD "T" — lokalizacija (vertimai). Visi žaidime rodomi tekstai laikomi
# čia pagal raktą, kad juos būtų galima versti į kitas kalbas. Kalba parenkama
# automatiškai pagal įrenginio nustatymus (telefono/OS kalbą).
#
# Naudojimas kode:  T.t("zaisti")  ->  "ŽAISTI" (lt) arba "PLAY" (en)
# Su skaičiais:     T.t("suideta") % skaicius
extends Node

var kalba := "lt"  # dabartinė kalba: "lt" arba "en"

# Visi tekstai: raktas -> {kalba: tekstas}. Naujam tekstui pridėti eilutę čia.
const TEKSTAI := {
	# Bendri / antraštė
	"pavadinimas": {"lt": "DĖLIONĖS", "en": "PUZZLES"},
	"sukis": {"lt": "Sujunk. Atsipalaiduok. [Mėgaukis.]", "en": "Connect. Relax. [Enjoy.]"},
	"sveiki": {"lt": "Sveiki,", "en": "Hello,"},
	"zaidejau": {"lt": "Žaidėjau", "en": "Player"},

	# Pagrindinio ekrano plytelės
	"zaisti": {"lt": "ŽAISTI", "en": "PLAY"},
	"kelione": {"lt": "KELIONĖ", "en": "JOURNEY"},
	"dienos_delione": {"lt": "DIENOS DĖLIONĖ", "en": "DAILY PUZZLE"},
	"progresas": {"lt": "PROGRESAS", "en": "PROGRESS"},
	"pasiekimai": {"lt": "PASIEKIMAI", "en": "ACHIEVEMENTS"},
	"daugiazaidis": {"lt": "DAUGIAŽAIDIS", "en": "MULTIPLAYER"},
	"megstamiausios": {"lt": "MĖGSTAMIAUSIOS", "en": "FAVORITES"},

	# Apatinė navigacija
	"nav_pagrindinis": {"lt": "PAGRINDINIS", "en": "HOME"},
	"nav_parduotuve": {"lt": "PARDUOTUVĖ", "en": "SHOP"},
	"nav_naujienos": {"lt": "NAUJIENOS", "en": "NEWS"},
	"nav_draugai": {"lt": "DRAUGAI", "en": "FRIENDS"},
	"nav_profilis": {"lt": "PROFILIS", "en": "PROFILE"},

	# Pranešimai „netrukus"
	"netrukus_parduotuve": {"lt": "Parduotuvė — netrukus!", "en": "Shop — coming soon!"},
	"netrukus_naujienos": {"lt": "Naujienos — netrukus!", "en": "News — coming soon!"},
	"netrukus_draugai": {"lt": "Draugai — netrukus!", "en": "Friends — coming soon!"},
	"netrukus_daugiazaidis": {"lt": "Daugiažaidis — netrukus!", "en": "Multiplayer — coming soon!"},
	"netrukus_megstamiausios": {"lt": "Mėgstamiausios — netrukus!", "en": "Favorites — coming soon!"},
}


# Paleidus parenka kalbą pagal įrenginio nustatymus (nežinomai — lietuvių).
func _ready() -> void:
	var sistemos := OS.get_locale_language()  # pvz. "lt", "en", "ru"
	kalba = sistemos if TEKSTAI["pavadinimas"].has(sistemos) else "lt"


# Grąžina teksto vertimą pagal raktą dabartine kalba.
# Jei rakto nėra — grąžina patį raktą (kad iškart matytųsi, ko trūksta).
func t(raktas: String) -> String:
	if not TEKSTAI.has(raktas):
		return raktas
	var vertimai: Dictionary = TEKSTAI[raktas]
	return vertimai.get(kalba, vertimai.get("lt", raktas))
