# Pirmasis žaidimo ekranas: prisijungimas prie paskyros (vardas + slaptažodis),
# registracija arba žaidimas be paskyros. Turint išsaugotą žetoną — jungiamasi
# automatiškai. Serveriui neatsakius žaidimas vis tiek pasiekiamas be paskyros.
extends Control

var vardo_laukas: LineEdit
var slaptazodzio_laukas: LineEdit
var pranesimas: Label
var prisijungti_mygtukas: Button
var registruotis_mygtukas: Button
var be_paskyros_mygtukas: Button
var uzklausa: HTTPRequest
var apacia: MarginContainer  # formos konteineris (keliamas virš klaviatūros)

const FORMOS_AUKSTIS := 520.0


# Sukuria UI ir, jei yra išsaugotas žetonas, bando prisijungti automatiškai.
func _ready() -> void:
	_sukurti_ui()
	# Formos kėlimas virš klaviatūros aktualus tik ten, kur ji ekraninė (telefone)
	set_process(DisplayServer.has_feature(DisplayServer.FEATURE_VIRTUAL_KEYBOARD))
	if Global.prisijunges():
		_rodyti_busena("Jungiamasi kaip %s..." % Global.vardas)
		_siusti({"veiksmas": "zetonu", "zetonas": Global.zetonas})


# Sukuria visą prisijungimo lango UI: plakatą per visą ekraną (jame jau yra
# žaidimo logotipas ir šūkis) ir prisijungimo formą apačioje ant skydelio.
func _sukurti_ui() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)

	# Fonas — vartotojo plakatas (riterė, pilis, 10 vartų kelias)
	var fonas := TextureRect.new()
	fonas.texture = load("res://images/grafika/plakatas.jpg")
	fonas.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	fonas.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	fonas.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(fonas)

	# Forma — apatinėje ekrano dalyje ant pritemdyto skydelio
	apacia = MarginContainer.new()
	apacia.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	apacia.offset_top = -FORMOS_AUKSTIS
	for pavadinimas in ["margin_left", "margin_right", "margin_bottom"]:
		apacia.add_theme_constant_override(pavadinimas, 20)
	add_child(apacia)

	var skydelis := PanelContainer.new()
	var stilius := StyleBoxFlat.new()
	stilius.bg_color = Color(0.05, 0.06, 0.16, 0.88)
	stilius.set_corner_radius_all(22)
	stilius.set_content_margin_all(20)
	skydelis.add_theme_stylebox_override("panel", stilius)
	apacia.add_child(skydelis)

	var stulpelis := VBoxContainer.new()
	stulpelis.add_theme_constant_override("separation", 12)
	skydelis.add_child(stulpelis)

	var paantraste := Label.new()
	paantraste.text = "Prisijunk, kad progresas būtų saugomas debesyje"
	paantraste.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	paantraste.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	paantraste.add_theme_font_size_override("font_size", 19)
	paantraste.modulate = Color(1, 1, 1, 0.75)
	stulpelis.add_child(paantraste)

	vardo_laukas = LineEdit.new()
	vardo_laukas.placeholder_text = "Vardas"
	vardo_laukas.max_length = 20
	vardo_laukas.custom_minimum_size = Vector2(0, 72)
	vardo_laukas.add_theme_font_size_override("font_size", 26)
	stulpelis.add_child(vardo_laukas)

	# Slaptažodžio laukas su „Rodyti" mygtuku (telefone patogu pasitikrinti)
	var slaptazodzio_eilute := HBoxContainer.new()
	slaptazodzio_eilute.add_theme_constant_override("separation", 10)
	stulpelis.add_child(slaptazodzio_eilute)

	slaptazodzio_laukas = LineEdit.new()
	slaptazodzio_laukas.placeholder_text = "Slaptažodis"
	slaptazodzio_laukas.secret = true
	slaptazodzio_laukas.custom_minimum_size = Vector2(0, 72)
	slaptazodzio_laukas.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	slaptazodzio_laukas.add_theme_font_size_override("font_size", 26)
	slaptazodzio_eilute.add_child(slaptazodzio_laukas)

	var rodyti := Button.new()
	rodyti.text = "Rodyti"
	rodyti.toggle_mode = true
	rodyti.custom_minimum_size = Vector2(110, 72)
	rodyti.add_theme_font_size_override("font_size", 20)
	rodyti.toggled.connect(func(ijungta: bool) -> void:
		slaptazodzio_laukas.secret = not ijungta
		rodyti.text = "Slėpti" if ijungta else "Rodyti")
	slaptazodzio_eilute.add_child(rodyti)

	var uzuomina := Label.new()
	uzuomina.text = "Slaptažodis — bent 8 simboliai"
	uzuomina.add_theme_font_size_override("font_size", 16)
	uzuomina.modulate = Color(1, 1, 1, 0.5)
	stulpelis.add_child(uzuomina)

	pranesimas = Label.new()
	pranesimas.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pranesimas.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	pranesimas.add_theme_font_size_override("font_size", 20)
	pranesimas.add_theme_color_override("font_color", Color(1.0, 0.6, 0.5))
	pranesimas.visible = false
	stulpelis.add_child(pranesimas)

	prisijungti_mygtukas = Button.new()
	prisijungti_mygtukas.text = "PRISIJUNGTI"
	prisijungti_mygtukas.custom_minimum_size = Vector2(0, 80)
	prisijungti_mygtukas.add_theme_font_size_override("font_size", 30)
	prisijungti_mygtukas.pressed.connect(_prisijungti)
	stulpelis.add_child(prisijungti_mygtukas)

	registruotis_mygtukas = Button.new()
	registruotis_mygtukas.text = "Registruotis"
	registruotis_mygtukas.custom_minimum_size = Vector2(0, 72)
	registruotis_mygtukas.add_theme_font_size_override("font_size", 26)
	registruotis_mygtukas.pressed.connect(_registruotis)
	stulpelis.add_child(registruotis_mygtukas)

	be_paskyros_mygtukas = Button.new()
	be_paskyros_mygtukas.text = "Žaisti be paskyros"
	be_paskyros_mygtukas.flat = true
	be_paskyros_mygtukas.custom_minimum_size = Vector2(0, 60)
	be_paskyros_mygtukas.add_theme_font_size_override("font_size", 22)
	be_paskyros_mygtukas.pressed.connect(_i_meniu)
	stulpelis.add_child(be_paskyros_mygtukas)

	uzklausa = HTTPRequest.new()
	uzklausa.timeout = 75.0  # nemokamas serveris po pertraukos žadinasi iki minutės
	uzklausa.request_completed.connect(_gautas_atsakymas)
	add_child(uzklausa)

	# Versijos užrašas kampe — matosi, kuri žaidimo versija įdiegta
	var versija := Label.new()
	versija.text = "v" + Global.VERSIJA
	versija.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	versija.offset_left = -110
	versija.offset_top = 8
	versija.add_theme_font_size_override("font_size", 18)
	versija.modulate = Color(1, 1, 1, 0.65)
	add_child(versija)


# Telefone atsidariusi ekraninė klaviatūra uždengia formą — kas kadrą
# pasitikrinam jos aukštį ir formą pakeliam virš klaviatūros.
func _process(_delta: float) -> void:
	var klaviatura := DisplayServer.virtual_keyboard_get_height()
	var poslinkis := 0.0
	if klaviatura > 0:
		# Klaviatūros aukštis — ekrano pikseliais; verčiame į žaidimo taškus
		var langas := DisplayServer.window_get_size()
		var mastelis: float = min(langas.x / 720.0, langas.y / 1280.0)
		if mastelis > 0.0:
			poslinkis = klaviatura / mastelis
	apacia.offset_bottom = -poslinkis
	apacia.offset_top = -FORMOS_AUKSTIS - poslinkis


# Vietinė įvesties patikra prieš siunčiant į serverį (greitesnis atsakas
# ir mažiau bereikalingų užklausų). Grąžina klaidos tekstą arba "".
func _ivesties_klaida() -> String:
	var vardas := vardo_laukas.text.strip_edges()
	if vardas.length() < 3 or vardas.length() > 20:
		return "Vardas turi būti 3–20 simbolių."
	if slaptazodzio_laukas.text.length() < 8:
		return "Slaptažodis turi būti bent 8 simbolių."
	return ""


# PRISIJUNGTI mygtukas: siunčia vardą ir slaptažodį į serverį.
func _prisijungti() -> void:
	var klaida := _ivesties_klaida()
	if klaida != "":
		_rodyti_klaida(klaida)
		return
	_siusti({
		"veiksmas": "prisijungti",
		"vardas": vardo_laukas.text.strip_edges(),
		"slaptazodis": slaptazodzio_laukas.text,
	})


# Registruotis mygtukas: kuria naują paskyrą serveryje.
func _registruotis() -> void:
	var klaida := _ivesties_klaida()
	if klaida != "":
		_rodyti_klaida(klaida)
		return
	_siusti({
		"veiksmas": "registruotis",
		"vardas": vardo_laukas.text.strip_edges(),
		"slaptazodis": slaptazodzio_laukas.text,
	})


# Išsiunčia užklausą į API ir užrakina mygtukus, kol laukiama atsakymo.
func _siusti(duomenys: Dictionary) -> void:
	_rodyti_busena("Jungiamasi... (po pertraukos serveris bunda — gali užtrukti iki minutės)")
	_uzrakinti(true)
	var klaida := uzklausa.request(Global.API_URL, ["Content-Type: application/json"],
		HTTPClient.METHOD_POST, JSON.stringify(duomenys))
	if klaida != OK:
		_rodyti_klaida("Nepavyko išsiųsti užklausos.")
		_uzrakinti(false)


# Apdoroja serverio atsakymą: sėkmės atveju įsimena paskyrą ir atidaro meniu.
func _gautas_atsakymas(rezultatas: int, _kodas: int,
		_antrastes: PackedStringArray, turinys: PackedByteArray) -> void:
	_uzrakinti(false)
	if rezultatas != HTTPRequest.RESULT_SUCCESS:
		_rodyti_klaida("Serveris nepasiekiamas — gali žaisti be paskyros.")
		Global.zetonas = ""  # nekartoti automatinio jungimosi kitame lange
		return
	var atsakymas: Variant = JSON.parse_string(turinys.get_string_from_utf8())
	if not atsakymas is Dictionary:
		_rodyti_klaida("Netikėtas serverio atsakymas.")
		return
	if not atsakymas.get("gerai", false):
		# Pasibaigus žetono galiojimui — rodome formą prisijungti iš naujo
		if Global.prisijunges():
			Global.atsijungti()
		_rodyti_klaida(str(atsakymas.get("klaida", "Nežinoma klaida.")))
		return

	var naujas_zetonas: String = atsakymas.get("zetonas", Global.zetonas)
	Global.issaugoti_paskyra(naujas_zetonas, str(atsakymas.get("vardas", "")))
	if atsakymas.has("progresas"):
		# Prisijungus — serverio progresas tampa tikruoju
		Global.pritaikyti_progresa(atsakymas.progresas)
	else:
		# Po registracijos — nusiunčiam turimą lokalų progresą į serverį
		Global.siusti_progresa()
	_i_meniu()


# Atidaro pagrindinį ekraną.
func _i_meniu() -> void:
	get_tree().change_scene_to_file("res://scenes/pagrindinis.tscn")


# Parodo neutralų būsenos pranešimą (baltas tekstas).
func _rodyti_busena(tekstas: String) -> void:
	pranesimas.text = tekstas
	pranesimas.add_theme_color_override("font_color", Color(0.85, 0.88, 1.0))
	pranesimas.visible = true


# Parodo klaidos pranešimą (rausvas tekstas).
func _rodyti_klaida(tekstas: String) -> void:
	pranesimas.text = tekstas
	pranesimas.add_theme_color_override("font_color", Color(1.0, 0.6, 0.5))
	pranesimas.visible = true


# Užrakina/atrakina mygtukus, kol vyksta užklausa.
func _uzrakinti(uzrakinta: bool) -> void:
	prisijungti_mygtukas.disabled = uzrakinta
	registruotis_mygtukas.disabled = uzrakinta
