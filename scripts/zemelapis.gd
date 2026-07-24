# Kelionės žemėlapis: vingiuotas kelias su 10 vartų. Vartai atrakinami iš eilės,
# paspaudus vartus rodoma informacija (paveikslėlis, sudėtingumas, atlygis).
# Vartų grafika — vartotojo piešti vartai (užrakinti su grandinėmis / atverti);
# aplinka (medžiai, žolė, pilis) — iš pieštо fono zemelapio_fonas.jpg.
extends Node2D

const GRAFIKA := "res://images/grafika/"

# Vartų konfigūracija: pasaulio pavadinimas, dėlionės paveikslėlis, tinklelis.
# Detalių skaičius = tinklelis², t. y. 9, 16, 25, 36, 49, 64, 100, 144, 196, 256.
const VARTAI := [
	{"pavadinimas": "Miško takas", "paveikslas": "res://images/40001.jpg", "tinklelis": 3},
	{"pavadinimas": "Kalnų perėja", "paveikslas": "res://images/20001.jpg", "tinklelis": 4},
	{"pavadinimas": "Pajūris", "paveikslas": "res://images/10006.jpg", "tinklelis": 5},
	{"pavadinimas": "Dykuma", "paveikslas": "res://images/20003.jpg", "tinklelis": 6},
	{"pavadinimas": "Senoji pilis", "paveikslas": "res://images/10003.jpg", "tinklelis": 7},
	{"pavadinimas": "Kosmosas", "paveikslas": "res://images/70001.jpg", "tinklelis": 8},
	{"pavadinimas": "Fantazijų pasaulis", "paveikslas": "res://images/10005.jpg", "tinklelis": 10},
	{"pavadinimas": "Ledo karalystė", "paveikslas": "res://images/70002.jpg", "tinklelis": 12},
	{"pavadinimas": "Vulkanų žemė", "paveikslas": "res://images/60001.jpg", "tinklelis": 14},
	{"pavadinimas": "Karaliaus pilis", "paveikslas": "res://images/10004.jpg", "tinklelis": 16},
]

# Vartų vietos ekrane — sudėtos TIKSLIAI ant piešto tako (pagal vartotojo maketą
# zemelapio_fonas_naujas_originalas.png), nuo apačios (1) iki pilies viršuje (10).
const POZICIJOS := [
	Vector2(170, 1225), Vector2(371, 1133), Vector2(577, 1046), Vector2(371, 945),
	Vector2(145, 892), Vector2(348, 754), Vector2(568, 662), Vector2(388, 549),
	Vector2(178, 472), Vector2(380, 319),
]

var fono_tekstura: Texture2D  # vartotojo pieštas kelias iki pilies
var vartu_mygtukai: Array[BaseButton] = []
var popup: PanelContainer
var popup_pavadinimas: Label
var popup_paveikslas: TextureRect
var popup_detales: Label
var popup_atlygis: Label
var popup_zaisti: Button
var rodomas_lygis := 0  # kurių vartų informacija rodoma (1..10)


# Atidarius žemėlapį įkeliamas pieštas fonas, sukuriama UI ir perpiešiamas kelias.
# Ploki SVG medžiai/žolė PAŠALINTI 2026-07-22 — pieštas fonas jau turi savo
# aplinką (medžius, žolę, pilį), tad ploki objektai kūrė loginius neatitikimus.
func _ready() -> void:
	# Ryškus vartotojo peizažas su taku (be įpieštų vartų) — vartų vietos
	# sudėtos tiksliai ant piešto tako, tako linijos nebepiešiame.
	fono_tekstura = load(GRAFIKA + "zemelapio_fonas.jpg")
	_sukurti_ui()
	queue_redraw()


# Fonas ir kelias piešiami Node2D sluoksnyje (po dekoracijomis ir UI).
func _draw() -> void:
	# Fonas — vartotojo pieštas kelias iki pilies (uždengiant visą ekraną,
	# kerpama iš vidurio) ir pritemdymas, kad vartai bei tekstai išsiskirtų
	draw_rect(Rect2(0, 0, 720, 1280), Color(0.05, 0.07, 0.18))
	if fono_tekstura != null:
		var dydis := fono_tekstura.get_size()
		var mastelis: float = max(720.0 / dydis.x, 1280.0 / dydis.y)
		var plotis := dydis.x * mastelis
		var aukstis := dydis.y * mastelis
		draw_texture_rect(fono_tekstura,
			Rect2((720.0 - plotis) / 2.0, (1280.0 - aukstis) / 2.0, plotis, aukstis), false)
	# Nepermatoma viršutinė juosta — uždengia maketo įpieštą antraštę ir
	# suteikia švarią vietą žaidimo mygtukams/valiutoms. Peizažas lieka ryškus.
	draw_rect(Rect2(0, 0, 720, 132), Color(0.07, 0.09, 0.20, 1.0))


# Sukuria visą žemėlapio UI: viršutinę juostą, antraštę, meistro titulą
# (jei pelnytas), vartų mygtukus su vartotojo grafika ir informacijos popup'ą.
func _sukurti_ui() -> void:
	var hud := CanvasLayer.new()
	add_child(hud)

	var sluoksnis := Control.new()
	sluoksnis.set_anchors_preset(Control.PRESET_FULL_RECT)
	hud.add_child(sluoksnis)

	# Viršutinė juosta: atgal + valiutos
	var atgal := Button.new()
	atgal.text = "‹ Meniu"
	atgal.position = Vector2(20, 20)
	atgal.size = Vector2(150, 56)
	atgal.add_theme_font_size_override("font_size", 24)
	atgal.pressed.connect(func() -> void:
		get_tree().change_scene_to_file("res://scenes/pagrindinis.tscn"))
	sluoksnis.add_child(atgal)

	var valiutos := Label.new()
	valiutos.text = "Monetos %d   XP %d   Deimantai %d" % \
		[Global.monetos(), Global.xp(), Global.deimantai()]
	valiutos.position = Vector2(180, 30)
	valiutos.size = Vector2(520, 40)
	valiutos.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	valiutos.add_theme_font_size_override("font_size", 20)
	valiutos.add_theme_color_override("font_color", Color(1.0, 0.85, 0.4))
	sluoksnis.add_child(valiutos)

	var antraste := Label.new()
	antraste.text = "KELIONĖS ŽEMĖLAPIS"
	antraste.position = Vector2(0, 84)
	antraste.size = Vector2(720, 44)
	antraste.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	antraste.add_theme_font_size_override("font_size", 32)
	sluoksnis.add_child(antraste)

	if Global.kelione_baigta():
		var meistras := Label.new()
		meistras.text = "★ DĖLIONIŲ MEISTRAS ★"
		meistras.position = Vector2(0, 130)
		meistras.size = Vector2(720, 40)
		meistras.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		meistras.add_theme_font_size_override("font_size", 28)
		meistras.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3))
		sluoksnis.add_child(meistras)
		var pulsas := create_tween().set_loops()
		pulsas.tween_property(meistras, "modulate:a", 0.45, 0.7)
		pulsas.tween_property(meistras, "modulate:a", 1.0, 0.7)

	_sukurti_vartus(sluoksnis)
	_sukurti_popup(sluoksnis)


# Sukuria vartų mazgus — apvalius numeruotus ženklus TIKSLIAI ant piešto tako:
# žali (įveikti), auksu švytintys (dabartiniai), pilki su spyna (užrakinti).
const MAZGO_DYDIS := 60.0

func _sukurti_vartus(sluoksnis: Control) -> void:
	var atrakinta := Global.atrakinta_iki()

	for i in VARTAI.size():
		var lygis := i + 1
		var centras: Vector2 = POZICIJOS[i]

		# Dabartinio mazgo pulsuojantis auksinis švytėjimas (po ženklu)
		if lygis == atrakinta:
			var svytejimas := Panel.new()
			var gs := StyleBoxFlat.new()
			gs.bg_color = Color(1.0, 0.85, 0.3, 0.28)
			gs.set_corner_radius_all(60)
			svytejimas.add_theme_stylebox_override("panel", gs)
			svytejimas.size = Vector2(112, 112)
			svytejimas.position = centras - svytejimas.size / 2.0
			svytejimas.mouse_filter = Control.MOUSE_FILTER_IGNORE
			sluoksnis.add_child(svytejimas)
			var pulsas := create_tween().set_loops()
			pulsas.tween_property(svytejimas, "modulate:a", 0.3, 0.85)
			pulsas.tween_property(svytejimas, "modulate:a", 1.0, 0.85)

		# Apvalus mazgo mygtukas su numeriu (uždengia maketo įpieštą numerį)
		var b := Button.new()
		b.text = str(lygis)
		b.size = Vector2(MAZGO_DYDIS, MAZGO_DYDIS)
		b.position = centras - b.size / 2.0
		b.add_theme_font_size_override("font_size", 26)
		b.add_theme_color_override("font_color", Color(1, 1, 1))
		b.add_theme_color_override("font_outline_color", Color(0.05, 0.06, 0.15))
		b.add_theme_constant_override("outline_size", 5)

		var st := StyleBoxFlat.new()
		st.set_corner_radius_all(int(MAZGO_DYDIS / 2.0))
		st.set_border_width_all(4)
		st.shadow_color = Color(0, 0, 0, 0.45)
		st.shadow_size = 4
		if lygis < atrakinta:  # įveikti — žali
			st.bg_color = Color(0.20, 0.55, 0.28)
			st.border_color = Color(0.55, 0.9, 0.55)
		elif lygis == atrakinta:  # dabartiniai — auksinis rėmas
			st.bg_color = Color(0.10, 0.13, 0.30)
			st.border_color = Color(1.0, 0.82, 0.28)
		else:  # užrakinti — tamsūs, pilkas rėmas
			st.bg_color = Color(0.09, 0.10, 0.20)
			st.border_color = Color(0.45, 0.48, 0.6)
			b.add_theme_color_override("font_color", Color(0.75, 0.77, 0.85))
		var st_hover: StyleBoxFlat = st.duplicate()
		st_hover.bg_color = st.bg_color.lightened(0.12)
		b.add_theme_stylebox_override("normal", st)
		b.add_theme_stylebox_override("hover", st_hover)
		b.add_theme_stylebox_override("pressed", st_hover)
		b.pressed.connect(_parodyti_vartus.bind(lygis))
		sluoksnis.add_child(b)
		vartu_mygtukai.append(b)


# Vartų informacijos langas ekrano apačioje (paslėptas, kol nepaspausti vartai):
# pavadinimas, paveikslėlis, detalių skaičius, atlygis, Užverti / ŽAISTI.
func _sukurti_popup(sluoksnis: Control) -> void:
	popup = PanelContainer.new()
	popup.visible = false
	popup.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	popup.offset_top = -560
	var stilius := StyleBoxFlat.new()
	stilius.bg_color = Color(0.08, 0.10, 0.22, 0.97)
	stilius.set_corner_radius_all(24)
	stilius.set_border_width_all(2)
	stilius.border_color = Color(0.4, 0.45, 0.6)
	stilius.set_content_margin_all(20)
	popup.add_theme_stylebox_override("panel", stilius)
	sluoksnis.add_child(popup)

	var stulpelis := VBoxContainer.new()
	stulpelis.add_theme_constant_override("separation", 10)
	popup.add_child(stulpelis)

	popup_pavadinimas = Label.new()
	popup_pavadinimas.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	popup_pavadinimas.add_theme_font_size_override("font_size", 30)
	stulpelis.add_child(popup_pavadinimas)

	popup_paveikslas = TextureRect.new()
	popup_paveikslas.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	popup_paveikslas.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	popup_paveikslas.custom_minimum_size = Vector2(0, 260)
	popup_paveikslas.size_flags_vertical = Control.SIZE_EXPAND_FILL
	stulpelis.add_child(popup_paveikslas)

	popup_detales = Label.new()
	popup_detales.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	popup_detales.add_theme_font_size_override("font_size", 22)
	stulpelis.add_child(popup_detales)

	popup_atlygis = Label.new()
	popup_atlygis.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	popup_atlygis.add_theme_font_size_override("font_size", 20)
	popup_atlygis.add_theme_color_override("font_color", Color(1.0, 0.85, 0.4))
	stulpelis.add_child(popup_atlygis)

	var eilute := HBoxContainer.new()
	eilute.add_theme_constant_override("separation", 12)
	stulpelis.add_child(eilute)

	var uzdaryti := Button.new()
	uzdaryti.text = "Užverti"
	uzdaryti.custom_minimum_size = Vector2(0, 70)
	uzdaryti.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	uzdaryti.add_theme_font_size_override("font_size", 26)
	uzdaryti.pressed.connect(func() -> void: popup.visible = false)
	eilute.add_child(uzdaryti)

	popup_zaisti = Button.new()
	popup_zaisti.custom_minimum_size = Vector2(0, 70)
	popup_zaisti.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	popup_zaisti.add_theme_font_size_override("font_size", 26)
	popup_zaisti.pressed.connect(_zaisti_vartus)
	eilute.add_child(popup_zaisti)


# Užpildo ir parodo popup'ą apie paspaustus vartus; užrakintiems
# vartams ŽAISTI mygtukas išjungiamas.
func _parodyti_vartus(lygis: int) -> void:
	rodomas_lygis = lygis
	var vartai: Dictionary = VARTAI[lygis - 1]
	var tinklelis: int = vartai.tinklelis
	popup_pavadinimas.text = "Vartai %d — %s" % [lygis, vartai.pavadinimas]
	popup_detales.text = "Dėlionė: %d×%d (%d detalių)" % [tinklelis, tinklelis, tinklelis * tinklelis]

	if lygis <= Global.atrakinta_iki():
		# Atrakinti vartai — rodom dėlionės paveikslėlį ir atlygį
		popup_paveikslas.texture = load(vartai.paveikslas)
		var atlygis := Global.vartu_atlygis(lygis)
		var tekstas := "Atlygis: %d monetų, %d XP" % [atlygis.monetos, atlygis.xp]
		if atlygis.deimantai > 0:
			tekstas += ", %d deimantai" % atlygis.deimantai
		popup_atlygis.text = tekstas + "  + skrynia"
		popup_zaisti.text = "ŽAISTI"
		popup_zaisti.disabled = false
	else:
		# Užrakinti vartai — riterė nuleidusi galvą prie užrakintų vartų
		popup_paveikslas.texture = load("res://images/grafika/personazai/ritere_pralaimejimas_2.jpg")
		popup_atlygis.text = "Vartai užrakinti — pirmiausia atverk ankstesnius!"
		popup_zaisti.text = "Užrakinta"
		popup_zaisti.disabled = true
	popup.visible = true


# ŽAISTI iš popup'o: nustato kelionės režimą Global'e ir paleidžia dėlionę.
func _zaisti_vartus() -> void:
	var vartai: Dictionary = VARTAI[rodomas_lygis - 1]
	Global.rezimas = "kelione"
	Global.dienos_delione = false
	Global.vartu_lygis = rodomas_lygis
	Global.pasirinktas_paveikslas = vartai.paveikslas
	Global.tinklelio_dydis = vartai.tinklelis
	get_tree().change_scene_to_file("res://scenes/delione.tscn")
