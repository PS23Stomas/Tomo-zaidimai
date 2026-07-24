# Globalus singletonas (autoload) — pasirinkimai tarp scenų, valiutos ir
# kelionės režimo progresas. Viskas saugoma lokaliai user://progresas.cfg.
extends Node

var pasirinktas_paveikslas := ""
var tinklelio_dydis := 3
var delione_tipas := "klasikine"  # klasikine / sukama / slankiojanti / bloku
var rezimas := "laisvas"  # "laisvas" arba "kelione"
var dienos_delione := false  # ar dabar žaidžiama dienos dėlionė (kitas laimėjimo ekranas)
var vartu_lygis := 0      # kelionės režime: kurie vartai žaidžiami (1..10)

const PROGRESO_KELIAS := "user://progresas.cfg"
const VARTU_SKAICIUS := 10

# Versija rodoma prisijungimo lange — pagal ją matosi, ar telefone
# tikrai įsidiegė naujausias atnaujinimas. Didinti su kiekvienu APK!
const VERSIJA := "1.0"

# Dėlionių tipų žaidimo scenos.
const TIPU_SCENOS := {
	"klasikine": "res://scenes/delione.tscn",
	"sukama": "res://scenes/sukama.tscn",
	"slankiojanti": "res://scenes/slankiojanti.tscn",
	"bloku": "res://scenes/blokai.tscn",
}

const PAVEIKSLU_APLANKAS := "res://images/"

# Failo vardo pirmas skaitmuo = kategorija (vartotojo susitarimas).
const KATEGORIJOS := {
	"1": "Istorija",
	"2": "Gamta",
	"3": "Žmonės",
	"4": "Gyvūnai",
	"5": "Mašinos",
	"6": "Ginklai",
	"7": "Šventyklos",
}

# Kortelių pavadinimai pagal failo vardą (be plėtinio).
const PAVADINIMAI := {
	"10002": "Atėnų Akropolis",
	"10003": "Vėjų bokštas",
	"10004": "Atėnų akademija",
	"10005": "Rūmų grota",
	"10006": "Vasa laivo bortas",
	"10007": "Vasa stiebai",
	"10008": "Laivo virvynas",
	"20001": "Dolomitų viršūnės",
	"20002": "Kalnų takas",
	"20003": "Meteorų uolos",
	"30001": "Užeigoje",
	"40001": "Voras tinkle",
	"50001": "Mėlynasis visureigis",
	"60001": "Senoji patranka",
	"70001": "Šventovės kupolas",
	"70002": "Milano katedra",
	# 2026-07-23 vartotojo nuotraukos, suskirstytos pagal kategorijas
	"10009": "Koliziejus",
	"10010": "Noišvanšteino pilis",
	"10011": "Toledas",
	"10012": "Alhambra",
	"10013": "Senamiestis prie upės",
	"10014": "Senasis tiltas",
	"10015": "Petra",
	"10016": "Rudens pilis",
	"10017": "Pilis prie upės",
	"10018": "Brandenburgo vartai",
	"20004": "Pozitano pakrantė",
	"20005": "Santorinis",
	"20006": "Kalnų ežero miestelis",
	"20007": "Norvegijos fjordas",
	"20008": "Pajūrio miestelis",
	"20009": "Alpių kaimelis",
	"20010": "Žalieji kalvų laukai",
	"20011": "Uolų tiltas",
	"20012": "Spalvotieji šaltiniai",
	"20013": "Kapadokija",
	"20014": "Jūros uola",
	"20015": "Švytinti grota",
	"20016": "Uolų būstai",
	"20017": "Rūko uola",
	"20018": "Krioklių uola",
	"20019": "Grotos valtis",
	"20020": "Kapadokijos miestas",
	"20021": "Uolų kaimelis",
	"20022": "Miško krioklys",
	"70003": "Mon Sen Mišelis",
	"70004": "Angkor Vatas",
	"70005": "Japonų šventykla",
	"70006": "Meteorų vienuolynas",
	"70007": "Melko abatija",
	"70008": "Berlyno katedra",
	"70009": "Vienos katedra",
}

# Serverio API adresas — Render.com (nemokamas planas: po 15 min be veiklos
# serveris užmiega ir pirmoji užklausa jį žadina ~30–60 s, todėl ilgi timeout).
# Kodas — github.com/PS23Stomas/Tomo-zaidimai, DB — Neon PostgreSQL.
const API_URL := "https://tomo-zaidimai.onrender.com"

var zetonas := ""  # prisijungimo žetonas iš serverio ("" = žaidžiama be paskyros)
var vardas := ""   # prisijungusio žaidėjo vardas

var _cfg := ConfigFile.new()


# Paleidus žaidimą įkeliamas išsaugotas progresas ir paskyra iš disko.
func _ready() -> void:
	_cfg.load(PROGRESO_KELIAS)  # jei failo dar nėra — liks tuščias
	zetonas = _cfg.get_value("paskyra", "zetonas", "")
	vardas = _cfg.get_value("paskyra", "vardas", "")


# Įrašo visą progresą į diską (kviečiama po kiekvieno pakeitimo).
func _issaugoti() -> void:
	_cfg.save(PROGRESO_KELIAS)


# Suranda visus dėlionių paveikslėlius images/ aplanke (be ikonų poaplankio).
# Eksportuotame žaidime failai turi .import/.remap priesagas — jas nukerpame.
func paveikslu_sarasas() -> Array[Dictionary]:
	var sarasas: Array[Dictionary] = []
	var dir := DirAccess.open(PAVEIKSLU_APLANKAS)
	if dir == null:
		return sarasas
	var rasti: PackedStringArray = []
	for f in dir.get_files():
		var vardas := f.trim_suffix(".import").trim_suffix(".remap")
		var ext := vardas.get_extension().to_lower()
		if not ext in ["png", "jpg", "jpeg", "webp"] or vardas in rasti:
			continue
		rasti.append(vardas)
		var bazinis := vardas.get_basename()
		sarasas.append({
			"kelias": PAVEIKSLU_APLANKAS + vardas,
			"pavadinimas": PAVADINIMAI.get(bazinis, bazinis),
			"kategorija": KATEGORIJOS.get(vardas.substr(0, 1), "Kita"),
		})
	return sarasas


# --- Statistika ir valiutos -------------------------------------------------

# Kiek iš viso dėlionių žaidėjas yra sudėjęs (abiejuose režimuose).
func kiek_baigta() -> int:
	return _cfg.get_value("statistika", "baigta", 0)


# Padidina sudėtų dėlionių skaitliuką vienetu (laisvame režime).
func prideti_baigta() -> void:
	_cfg.set_value("statistika", "baigta", kiek_baigta() + 1)
	_issaugoti()
	siusti_progresa()


# Kiek monetų žaidėjas turi sukaupęs.
func monetos() -> int:
	return _cfg.get_value("valiutos", "monetos", 0)


# Kiek patirties taškų (XP) žaidėjas turi sukaupęs.
func xp() -> int:
	return _cfg.get_value("valiutos", "xp", 0)


# Kiek deimantų žaidėjas turi sukaupęs.
func deimantai() -> int:
	return _cfg.get_value("valiutos", "deimantai", 0)


# --- Kelionės režimas ---------------------------------------------------------

# Aukščiausi šiuo metu pasiekiami vartai: 1..10, o 11 reiškia „viskas įveikta".
func atrakinta_iki() -> int:
	return _cfg.get_value("kelione", "atrakinta", 1)


# Ar žaidėjas jau įveikė visus 10 vartų (pelnė Dėlionių meistro titulą).
func kelione_baigta() -> bool:
	return atrakinta_iki() > VARTU_SKAICIUS


# Koks atlygis laukia už nurodytus vartus (rodoma popup'e prieš žaidžiant).
func vartu_atlygis(lygis: int) -> Dictionary:
	return {
		"monetos": 25 * lygis,
		"xp": 40 * lygis,
		"deimantai": maxi(0, lygis - 6) * 2,  # nuo 7-ų vartų
	}


# Kviečiama laimėjus kelionės režime. Prideda atlygį (su atsitiktine skrynia),
# atrakina kitus vartus ir grąžina, kas gauta — laimėjimo ekranui.
func uzbaigti_vartus(lygis: int) -> Dictionary:
	var atlygis := vartu_atlygis(lygis)
	atlygis["skrynia"] = randi_range(5, 20 + 5 * lygis)  # bonusas monetomis
	_cfg.set_value("valiutos", "monetos", monetos() + atlygis.monetos + atlygis.skrynia)
	_cfg.set_value("valiutos", "xp", xp() + atlygis.xp)
	_cfg.set_value("valiutos", "deimantai", deimantai() + atlygis.deimantai)
	if lygis == atrakinta_iki():
		_cfg.set_value("kelione", "atrakinta", lygis + 1)
	_cfg.set_value("statistika", "baigta", kiek_baigta() + 1)
	_issaugoti()
	siusti_progresa()
	return atlygis


# --- Serveris (paskyra ir sinchronizacija) -----------------------------------

# Ar žaidėjas prisijungęs prie paskyros (turi galiojantį žetoną).
func prisijunges() -> bool:
	return zetonas != ""


# Įsimena paskyrą diske, kad kitą kartą prisijungtų automatiškai.
func issaugoti_paskyra(naujas_zetonas: String, naujas_vardas: String) -> void:
	zetonas = naujas_zetonas
	vardas = naujas_vardas
	_cfg.set_value("paskyra", "zetonas", zetonas)
	_cfg.set_value("paskyra", "vardas", vardas)
	_issaugoti()


# Atsijungia nuo paskyros (žetonas pamirštamas, progresas lieka lokaliai).
func atsijungti() -> void:
	issaugoti_paskyra("", "")


# Perrašo lokalų progresą serverio duomenimis (po prisijungimo).
func pritaikyti_progresa(p: Dictionary) -> void:
	_cfg.set_value("valiutos", "monetos", int(p.get("monetos", 0)))
	_cfg.set_value("valiutos", "xp", int(p.get("xp", 0)))
	_cfg.set_value("valiutos", "deimantai", int(p.get("deimantai", 0)))
	_cfg.set_value("kelione", "atrakinta", int(p.get("atrakinta", 1)))
	_cfg.set_value("statistika", "baigta", int(p.get("baigta", 0)))
	_issaugoti()


# Nusiunčia dabartinį progresą į serverį (tyliai, fone; be paskyros — nieko nedaro).
func siusti_progresa() -> void:
	if not prisijunges():
		return
	var uzklausa := HTTPRequest.new()
	uzklausa.timeout = 75.0  # ilgas, nes nemokamas serveris gali žadintis
	add_child(uzklausa)
	uzklausa.request_completed.connect(
		func(_rez: int, _kodas: int, _antrastes: PackedStringArray, _turinys: PackedByteArray) -> void:
			uzklausa.queue_free())
	var duomenys := {
		"veiksmas": "issaugoti",
		"zetonas": zetonas,
		"monetos": monetos(),
		"xp": xp(),
		"deimantai": deimantai(),
		"atrakinta": atrakinta_iki(),
		"baigta": kiek_baigta(),
	}
	uzklausa.request(API_URL, ["Content-Type: application/json"],
		HTTPClient.METHOD_POST, JSON.stringify(duomenys))
