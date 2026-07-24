# BLOKŲ dėlionė: skirtingų formų blokai tempiami į 8×8 lentą. Pilnai
# užpildytos eilutės ir stulpeliai išsivalo ir duoda taškų. Laimima surinkus
# tikslo taškus (pagal pasirinktą sudėtingumą); pralaimima, kai nebėra kur
# padėti nė vieno bloko. Viskas piešiama _draw() — be atskirų mazgų.
extends Node2D

const LENTOS_N := 8            # lentos dydis langeliais
const LANGAS := 76.0           # langelio dydis pikseliais
const LENTA_X := (720.0 - LENTOS_N * LANGAS) / 2.0
const LENTA_Y := 170.0
const DEZES_Y := 1060.0        # blokų dėžutės (apačioje) centro aukštis
const DEZES_MASTELIS := 0.5    # blokai dėžutėje rodomi sumažinti

# Tikslo taškai pagal meniu pasirinktą sudėtingumą (tinklelio dydį).
const TIKSLAI := {3: 300, 6: 600, 8: 900, 10: 1200}

# Blokų formos: langelių sąrašai (x, y) nuo viršutinio kairio kampo.
const FORMOS := [
	[Vector2i(0, 0)],
	[Vector2i(0, 0), Vector2i(1, 0)],
	[Vector2i(0, 0), Vector2i(0, 1)],
	[Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0)],
	[Vector2i(0, 0), Vector2i(0, 1), Vector2i(0, 2)],
	[Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0), Vector2i(3, 0)],
	[Vector2i(0, 0), Vector2i(0, 1), Vector2i(0, 2), Vector2i(0, 3)],
	[Vector2i(0, 0), Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1)],
	[Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0),
		Vector2i(0, 1), Vector2i(1, 1), Vector2i(2, 1),
		Vector2i(0, 2), Vector2i(1, 2), Vector2i(2, 2)],
	[Vector2i(0, 0), Vector2i(0, 1), Vector2i(1, 1)],
	[Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1)],
	[Vector2i(0, 0), Vector2i(1, 0), Vector2i(0, 1)],
	[Vector2i(0, 0), Vector2i(1, 0), Vector2i(1, 1)],
]

const SPALVOS := [
	Color(0.45, 0.85, 0.40), Color(0.95, 0.85, 0.30), Color(0.95, 0.55, 0.25),
	Color(0.80, 0.50, 0.95), Color(0.35, 0.65, 0.95), Color(0.90, 0.45, 0.55),
]

var lenta := {}          # Vector2i langelis -> Color (užimti langeliai)
var deze: Array = []     # trys blokai: {forma, spalva, panaudotas}
var velkamas := -1       # kuris dėžutės blokas velkamas (-1 = joks)
var velkamo_poz := Vector2.ZERO
var taskai := 0
var tikslas := 300
var baigta := false

var tasku_uzrasas: Label
var hud: CanvasLayer


# Paruošia lentą, HUD ir pirmą blokų trijulę.
func _ready() -> void:
	randomize()
	tikslas = TIKSLAI.get(Global.tinklelio_dydis, 300)
	_sukurti_hud()
	_nauja_deze()
	queue_redraw()


# Viršutinė juosta: grįžimas į meniu ir taškų užrašas.
func _sukurti_hud() -> void:
	hud = CanvasLayer.new()
	add_child(hud)

	var atgal := Button.new()
	atgal.text = "‹ Atgal"
	atgal.position = Vector2(24, 28)
	atgal.size = Vector2(170, 64)
	atgal.add_theme_font_size_override("font_size", 26)
	atgal.pressed.connect(func() -> void:
		get_tree().change_scene_to_file("res://scenes/pasirinkimas.tscn"))
	hud.add_child(atgal)

	tasku_uzrasas = Label.new()
	tasku_uzrasas.position = Vector2(300, 40)
	tasku_uzrasas.size = Vector2(396, 44)
	tasku_uzrasas.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	tasku_uzrasas.add_theme_font_size_override("font_size", 26)
	hud.add_child(tasku_uzrasas)
	_atnaujinti_taskus()


# Atnaujina taškų užrašą HUD'e.
func _atnaujinti_taskus() -> void:
	tasku_uzrasas.text = "Taškai: %d / %d" % [taskai, tikslas]


# Pripildo dėžutę trimis atsitiktiniais blokais.
func _nauja_deze() -> void:
	deze.clear()
	for i in 3:
		deze.append({
			"forma": FORMOS.pick_random(),
			"spalva": SPALVOS.pick_random(),
			"panaudotas": false,
		})


# Piešia lentą, padėtus langelius, dėžutės blokus ir velkamą bloką.
func _draw() -> void:
	# Fonas
	draw_rect(Rect2(0, 0, 720, 1280), Color(0.05, 0.07, 0.18))

	# Lentos langeliai
	for y in LENTOS_N:
		for x in LENTOS_N:
			var r := Rect2(LENTA_X + x * LANGAS, LENTA_Y + y * LANGAS, LANGAS - 3, LANGAS - 3)
			var langelis := Vector2i(x, y)
			if lenta.has(langelis):
				draw_rect(r, lenta[langelis])
			else:
				draw_rect(r, Color(0.12, 0.14, 0.24))

	# Dėžutės blokai (nepanaudoti ir nevelkami)
	for i in deze.size():
		if deze[i].panaudotas or i == velkamas:
			continue
		_piesti_bloka(deze[i], _dezutes_centras(i), DEZES_MASTELIS)

	# Velkamas blokas po pirštu (pilno dydžio, su vietos paryškinimu)
	if velkamas != -1:
		var baze := _velkamo_baze()
		if _telpa(deze[velkamas].forma, baze):
			for langelis in deze[velkamas].forma:
				var vieta: Vector2i = baze + langelis
				draw_rect(Rect2(LENTA_X + vieta.x * LANGAS, LENTA_Y + vieta.y * LANGAS,
					LANGAS - 3, LANGAS - 3), Color(1, 1, 1, 0.25))
		_piesti_bloka(deze[velkamas], velkamo_poz, 1.0)


# Nupiešia bloką nurodytame taške (centras) nurodytu masteliu.
func _piesti_bloka(blokas: Dictionary, centras: Vector2, mastelis: float) -> void:
	var dydis := LANGAS * mastelis
	var plotis := 0
	var aukstis := 0
	for langelis in blokas.forma:
		plotis = maxi(plotis, langelis.x + 1)
		aukstis = maxi(aukstis, langelis.y + 1)
	var pradzia := centras - Vector2(plotis, aukstis) * dydis / 2.0
	for langelis in blokas.forma:
		draw_rect(Rect2(pradzia + Vector2(langelis) * dydis,
			Vector2(dydis - 3, dydis - 3)), blokas.spalva)


# Dėžutės lizdo centras ekrane (trys lizdai apačioje).
func _dezutes_centras(i: int) -> Vector2:
	return Vector2(120.0 + i * 240.0, DEZES_Y)


# Prie kurio lentos langelio šiuo metu būtų padėtas velkamas blokas
# (bloko centras sulygiuojamas su pirštu).
func _velkamo_baze() -> Vector2i:
	var forma: Array = deze[velkamas].forma
	var plotis := 0
	var aukstis := 0
	for langelis in forma:
		plotis = maxi(plotis, langelis.x + 1)
		aukstis = maxi(aukstis, langelis.y + 1)
	var kaire_virsus: Vector2 = velkamo_poz - Vector2(plotis, aukstis) * LANGAS / 2.0
	return Vector2i(
		roundi((kaire_virsus.x - LENTA_X) / LANGAS),
		roundi((kaire_virsus.y - LENTA_Y) / LANGAS))


# Ar bloko forma telpa lentoje nuo nurodyto bazinio langelio.
func _telpa(forma: Array, baze: Vector2i) -> bool:
	for langelis in forma:
		var vieta: Vector2i = baze + langelis
		if vieta.x < 0 or vieta.y < 0 or vieta.x >= LENTOS_N or vieta.y >= LENTOS_N:
			return false
		if lenta.has(vieta):
			return false
	return true


# Piršto įvykiai: paimti bloką iš dėžutės, vilkti, paleisti ant lentos.
func _unhandled_input(event: InputEvent) -> void:
	if baigta:
		return
	if event is InputEventScreenTouch:
		if event.pressed:
			_paimti(event.position)
		else:
			_paleisti()
	elif event is InputEventScreenDrag and velkamas != -1:
		# Blokas kilsteli virš piršto, kad jo nedengtų ranka
		velkamo_poz = event.position + Vector2(0, -60)
		queue_redraw()


# Paima bloką iš dėžutės lizdo po pirštu.
func _paimti(pozicija: Vector2) -> void:
	for i in deze.size():
		if deze[i].panaudotas:
			continue
		if pozicija.distance_to(_dezutes_centras(i)) < 110.0:
			velkamas = i
			velkamo_poz = pozicija + Vector2(0, -60)
			queue_redraw()
			return


# Paleidžia velkamą bloką: jei telpa lentoje — padeda, kitaip grąžina į dėžutę.
func _paleisti() -> void:
	if velkamas == -1:
		return
	var baze := _velkamo_baze()
	if _telpa(deze[velkamas].forma, baze):
		_padeti_bloka(velkamas, baze)
	velkamas = -1
	queue_redraw()


# Padeda bloką ant lentos: užpildo langelius, skaičiuoja taškus,
# valo pilnas eilutes ir tikrina pabaigą.
func _padeti_bloka(indeksas: int, baze: Vector2i) -> void:
	var blokas: Dictionary = deze[indeksas]
	for langelis in blokas.forma:
		lenta[baze + langelis] = blokas.spalva
	taskai += blokas.forma.size()
	blokas.panaudotas = true
	_isvalyti_eiles()

	# Kai visi trys panaudoti — nauja trijulė
	var liko := 0
	for b in deze:
		if not b.panaudotas:
			liko += 1
	if liko == 0:
		_nauja_deze()

	_atnaujinti_taskus()
	_patikrinti_pabaiga()
	queue_redraw()


# Išvalo pilnai užpildytas eilutes ir stulpelius, prideda premijos taškus.
func _isvalyti_eiles() -> void:
	var valomi := {}
	for i in LENTOS_N:
		var eilute_pilna := true
		var stulpelis_pilnas := true
		for j in LENTOS_N:
			if not lenta.has(Vector2i(j, i)):
				eilute_pilna = false
			if not lenta.has(Vector2i(i, j)):
				stulpelis_pilnas = false
		if eilute_pilna:
			for j in LENTOS_N:
				valomi[Vector2i(j, i)] = true
		if stulpelis_pilnas:
			for j in LENTOS_N:
				valomi[Vector2i(i, j)] = true
	if valomi.is_empty():
		return
	for langelis in valomi:
		lenta.erase(langelis)
	taskai += valomi.size() * 10  # premija už išvalytus langelius


# Ar dar yra kur padėti bent vieną dėžutės bloką.
func _yra_ejimu() -> bool:
	for b in deze:
		if b.panaudotas:
			continue
		for y in LENTOS_N:
			for x in LENTOS_N:
				if _telpa(b.forma, Vector2i(x, y)):
					return true
	return false


# Tikrina laimėjimą (taškai pasiekti) arba pralaimėjimą (nebėra ėjimų).
func _patikrinti_pabaiga() -> void:
	if baigta:
		return
	if taskai >= tikslas:
		baigta = true
		Global.prideti_baigta()
		_parodyti_pabaiga(true)
	elif not _yra_ejimu():
		baigta = true
		_parodyti_pabaiga(false)


# Pabaigos langas: laimėjimo arba pralaimėjimo pranešimas su mygtukais.
func _parodyti_pabaiga(laimeta: bool) -> void:
	var ekranas := Control.new()
	ekranas.set_anchors_preset(Control.PRESET_FULL_RECT)
	hud.add_child(ekranas)

	var tamsa := ColorRect.new()
	tamsa.color = Color(0, 0, 0, 0.78)
	tamsa.set_anchors_preset(Control.PRESET_FULL_RECT)
	ekranas.add_child(tamsa)

	var centras := CenterContainer.new()
	centras.set_anchors_preset(Control.PRESET_FULL_RECT)
	ekranas.add_child(centras)

	var stulpelis := VBoxContainer.new()
	stulpelis.add_theme_constant_override("separation", 20)
	centras.add_child(stulpelis)

	# Laimėjus — žvaigždžių piešinys; pralaimėjus — riterės nusiminimas
	# (švelnesnės pozos, atsitiktinai; be skaudžiausio lietaus su žaibais)
	var menas := TextureRect.new()
	if laimeta:
		menas.texture = load("res://images/grafika/laimejimas_zvaigzdes.jpg")
	else:
		var pralaimejimai := ["ritere_pralaimejimas_1", "ritere_pralaimejimas_2",
			"ritere_pralaimejimas_5"]
		menas.texture = load("res://images/grafika/personazai/%s.jpg" % pralaimejimai.pick_random())
	menas.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	menas.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	menas.custom_minimum_size = Vector2(420, 400)
	stulpelis.add_child(menas)

	var antraste := Label.new()
	antraste.text = "PUIKU!" if laimeta else "Vietos nebėra!"
	antraste.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	antraste.add_theme_font_size_override("font_size", 64)
	stulpelis.add_child(antraste)

	var tekstas := Label.new()
	tekstas.text = ("Tikslas pasiektas: %d taškų!" if laimeta else "Surinkta: %d / %d taškų") \
		% ([taskai] if laimeta else [taskai, tikslas])
	tekstas.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tekstas.add_theme_font_size_override("font_size", 28)
	stulpelis.add_child(tekstas)

	var dar_karta := Button.new()
	dar_karta.text = "Žaisti dar kartą"
	dar_karta.custom_minimum_size = Vector2(420, 84)
	dar_karta.add_theme_font_size_override("font_size", 30)
	dar_karta.pressed.connect(func() -> void:
		get_tree().reload_current_scene())
	stulpelis.add_child(dar_karta)

	var i_meniu := Button.new()
	i_meniu.text = "Pagrindinis meniu"
	i_meniu.custom_minimum_size = Vector2(420, 84)
	i_meniu.add_theme_font_size_override("font_size", 30)
	i_meniu.pressed.connect(func() -> void:
		get_tree().change_scene_to_file("res://scenes/pagrindinis.tscn"))
	stulpelis.add_child(i_meniu)
