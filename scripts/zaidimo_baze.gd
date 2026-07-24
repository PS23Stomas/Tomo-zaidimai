# Bendra bazė visiems dėlionių tipams su paveikslėliu ir lenta:
# įkelia teksturą, piešia lentą su tinkleliu, kuria HUD ir laimėjimo langą.
# Konkretus tipas (klasikinė/sukama/slankiojanti) perrašo _paruosti_zaidima(),
# _progreso_tekstas() ir įvesties apdorojimą.
extends Node2D

const EKRANO_PLOTIS := 720.0
const EKRANO_AUKSTIS := 1280.0
const LENTOS_DYDIS := 648.0
const LENTA_X := 36.0
const LENTA_Y := 130.0

var tinklelis := 3
var tekstura: Texture2D
var langelio_dydis := 0.0
var saltinio_rect := Rect2()  # kvadratinė iškarpa šaltinio pikseliais
var vaiduoklio_ryskumas := 0.15  # užuominos fono permatomumas

var progreso_uzrasas: Label
var hud: CanvasLayer


# Paruošia bendrą dalį (tekstūra, lenta, HUD) ir kviečia tipo paruošimą.
func _ready() -> void:
	randomize()
	tinklelis = Global.tinklelio_dydis
	var kelias := Global.pasirinktas_paveikslas
	if kelias == "":
		kelias = _pirmas_paveikslas()  # jei scena paleista tiesiogiai (F6)
	tekstura = load(kelias)
	langelio_dydis = LENTOS_DYDIS / tinklelis

	# Iš ne kvadratinio paveikslėlio imame centruotą kvadratą
	var tw := float(tekstura.get_width())
	var th := float(tekstura.get_height())
	var s: float = min(tw, th)
	saltinio_rect = Rect2((tw - s) / 2.0, (th - s) / 2.0, s, s)

	_sukurti_vaiduokli()
	_sukurti_hud()
	_paruosti_zaidima()
	_atnaujinti_progresa()


# Tipo paruošimas — perrašo konkreti dėlionė (detalių kūrimas, maišymas...).
func _paruosti_zaidima() -> void:
	pass


# Progreso užrašo tekstas — perrašo konkreti dėlionė.
func _progreso_tekstas() -> String:
	return ""


# Atsarginis variantas: randa pirmą paveikslėlį images/ aplanke,
# jei scena paleista tiesiogiai (F6), aplenkiant meniu.
func _pirmas_paveikslas() -> String:
	var dir := DirAccess.open("res://images/")
	if dir != null:
		for f in dir.get_files():
			var vardas := f.trim_suffix(".import").trim_suffix(".remap")
			if vardas.get_extension().to_lower() in ["png", "jpg", "jpeg", "webp"]:
				return "res://images/" + vardas
	return ""


# Blyškus visas paveikslėlis lentos fone — kaip užuomina, kur kas dedasi.
func _sukurti_vaiduokli() -> void:
	var vaiduoklis := Sprite2D.new()
	vaiduoklis.texture = tekstura
	vaiduoklis.centered = false
	vaiduoklis.region_enabled = true
	vaiduoklis.region_rect = saltinio_rect
	vaiduoklis.scale = Vector2.ONE * (LENTOS_DYDIS / saltinio_rect.size.x)
	vaiduoklis.position = Vector2(LENTA_X, LENTA_Y)
	vaiduoklis.modulate = Color(1, 1, 1, vaiduoklio_ryskumas)
	add_child(vaiduoklis)


# Lentos rėmelis ir tinklelio linijos (piešiama po vaikais, t. y. fone).
func _draw() -> void:
	var r := Rect2(LENTA_X, LENTA_Y, LENTOS_DYDIS, LENTOS_DYDIS)
	draw_rect(r.grow(6.0), Color(0, 0, 0, 0.35))
	for i in range(tinklelis + 1):
		var o := i * langelio_dydis
		draw_line(Vector2(LENTA_X + o, LENTA_Y), Vector2(LENTA_X + o, LENTA_Y + LENTOS_DYDIS),
			Color(1, 1, 1, 0.25), 1.0)
		draw_line(Vector2(LENTA_X, LENTA_Y + o), Vector2(LENTA_X + LENTOS_DYDIS, LENTA_Y + o),
			Color(1, 1, 1, 0.25), 1.0)


# Kurioje lentos ląstelėje (x, y) yra ekrano taškas; (-1, -1) jei už lentos ribų.
func _langelis_pagal_poza(poz: Vector2) -> Vector2i:
	var vietinis := (poz - Vector2(LENTA_X, LENTA_Y)) / langelio_dydis
	var langelis := Vector2i(floori(vietinis.x), floori(vietinis.y))
	if langelis.x < 0 or langelis.y < 0 or langelis.x >= tinklelis or langelis.y >= tinklelis:
		return Vector2i(-1, -1)
	return langelis


# Ląstelės centro taškas ekrane.
func _langelio_centras(langelis: Vector2i) -> Vector2:
	return Vector2(LENTA_X, LENTA_Y) + (Vector2(langelis) + Vector2(0.5, 0.5)) * langelio_dydis


# Viršutinė juosta: grįžimo mygtukas (į žemėlapį arba meniu pagal režimą)
# ir progreso užrašas.
func _sukurti_hud() -> void:
	hud = CanvasLayer.new()
	add_child(hud)

	var kelione := Global.rezimas == "kelione"
	var atgal := Button.new()
	atgal.text = "‹ Žemėlapis" if kelione else "‹ Atgal"
	atgal.position = Vector2(24, 28)
	atgal.size = Vector2(200, 64)
	atgal.add_theme_font_size_override("font_size", 26)
	atgal.pressed.connect(func() -> void:
		get_tree().change_scene_to_file(
			"res://scenes/zemelapis.tscn" if kelione else "res://scenes/pasirinkimas.tscn"))
	hud.add_child(atgal)

	progreso_uzrasas = Label.new()
	progreso_uzrasas.position = Vector2(400, 40)
	progreso_uzrasas.size = Vector2(296, 44)
	progreso_uzrasas.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	progreso_uzrasas.add_theme_font_size_override("font_size", 26)
	hud.add_child(progreso_uzrasas)


# Atnaujina HUD progreso užrašą.
func _atnaujinti_progresa() -> void:
	progreso_uzrasas.text = _progreso_tekstas()


# Dėlionė sudėta: kelionės režime išduoda atlygį ir atrakina kitus vartus,
# laisvame — tik padidina skaitliuką; tada rodo laimėjimo langą.
func _laimeta() -> void:
	var atlygis := {}
	if Global.rezimas == "kelione":
		atlygis = Global.uzbaigti_vartus(Global.vartu_lygis)
	else:
		Global.prideti_baigta()
	_parodyti_laimejima(atlygis)


# Laimėjimo langas kuriamas laimėjus, nes turinys priklauso nuo režimo.
func _parodyti_laimejima(atlygis: Dictionary) -> void:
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

	var kelione := not atlygis.is_empty()
	if kelione:
		# Emocija — iš vartotojo piešinio (be jokių skaičių!), o visi faktai
		# žemiau — tikri, iš žaidimo būsenos (vartotojo reikalavimas 2026-07-17).
		# Įveikus paskutinius vartus — karūnos piešinys, kitaip — atverti vartai
		var menas := TextureRect.new()
		menas.texture = load("res://images/grafika/laimejimas_karuna.jpg"
			if Global.kelione_baigta() else "res://images/grafika/laimejimas_vartai.jpg")
		menas.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		menas.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		menas.custom_minimum_size = Vector2(440, 420)
		stulpelis.add_child(menas)

		# Kurie vartai įveikti — tiksliai
		var lygis := Global.vartu_lygis
		var pavadinimas: String = preload("res://scripts/zemelapis.gd").VARTAI[lygis - 1].pavadinimas
		var kurie := Label.new()
		kurie.text = "Įveikti %d-i vartai — %s!" % [lygis, pavadinimas]
		kurie.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		kurie.add_theme_font_size_override("font_size", 28)
		stulpelis.add_child(kurie)

		# Atlygio ženkliukai — tik tai, kas iš tikrųjų gauta
		var zenkliukai := HBoxContainer.new()
		zenkliukai.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		zenkliukai.add_theme_constant_override("separation", 12)
		stulpelis.add_child(zenkliukai)
		zenkliukai.add_child(_atlygio_zenkliukas("moneta", "+%d" % atlygis.monetos, Color(1.0, 0.8, 0.25)))
		zenkliukai.add_child(_atlygio_zenkliukas("zvaigzde", "+%d" % atlygis.xp, Color(1.0, 0.85, 0.3)))
		if atlygis.deimantai > 0:
			zenkliukai.add_child(_atlygio_zenkliukas("deimantas", "+%d" % atlygis.deimantai, Color(0.75, 0.5, 1.0)))
		zenkliukai.add_child(_atlygio_zenkliukas("skrynia", "+%d" % atlygis.skrynia, Color(0.9, 0.7, 0.35)))

		# Kelionės progresas — tikras
		var progresas := Label.new()
		progresas.text = "Atverti vartai: %d / %d" % \
			[mini(Global.atrakinta_iki() - 1, Global.VARTU_SKAICIUS), Global.VARTU_SKAICIUS]
		progresas.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		progresas.add_theme_font_size_override("font_size", 20)
		progresas.modulate = Color(1, 1, 1, 0.75)
		stulpelis.add_child(progresas)

		if Global.kelione_baigta():
			var meistras := Label.new()
			meistras.text = "★ Tu — DĖLIONIŲ MEISTRAS! ★"
			meistras.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			meistras.add_theme_font_size_override("font_size", 34)
			meistras.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3))
			stulpelis.add_child(meistras)
	else:
		# Laisvas žaidimas — trys žvaigždės; dienos dėlionė — atverta skrynia
		var menas := TextureRect.new()
		menas.texture = load("res://images/grafika/laimejimas_skrynia.jpg"
			if Global.dienos_delione else "res://images/grafika/laimejimas_zvaigzdes.jpg")
		menas.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		menas.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		menas.custom_minimum_size = Vector2(440, 420)
		stulpelis.add_child(menas)

		var sudeta := Label.new()
		sudeta.text = "Dienos dėlionė įveikta!" if Global.dienos_delione else "Dėlionė sudėta!"
		sudeta.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		sudeta.add_theme_font_size_override("font_size", 30)
		stulpelis.add_child(sudeta)

	var pirmas := Button.new()
	pirmas.text = "TĘSTI KELIONĘ  ›" if kelione else "Žaisti dar kartą"
	pirmas.custom_minimum_size = Vector2(420, 84)
	pirmas.add_theme_font_size_override("font_size", 30)
	if kelione:
		# Žalias mygtukas kaip vartotojo makete
		var zalias := StyleBoxFlat.new()
		zalias.bg_color = Color(0.28, 0.62, 0.22)
		zalias.set_corner_radius_all(20)
		pirmas.add_theme_stylebox_override("normal", zalias)
		var zalias2: StyleBoxFlat = zalias.duplicate()
		zalias2.bg_color = zalias.bg_color.lightened(0.12)
		pirmas.add_theme_stylebox_override("hover", zalias2)
		pirmas.add_theme_stylebox_override("pressed", zalias2)
	pirmas.pressed.connect(func() -> void:
		if kelione:
			get_tree().change_scene_to_file("res://scenes/zemelapis.tscn")
		else:
			get_tree().reload_current_scene())
	stulpelis.add_child(pirmas)

	var i_meniu := Button.new()
	i_meniu.text = "Pagrindinis meniu"
	i_meniu.custom_minimum_size = Vector2(420, 84)
	i_meniu.add_theme_font_size_override("font_size", 30)
	i_meniu.pressed.connect(func() -> void:
		get_tree().change_scene_to_file("res://scenes/pagrindinis.tscn"))
	stulpelis.add_child(i_meniu)


# Atlygio ženkliukas laimėjimo ekranui: ikona ir TIKRAS gautas kiekis
# tamsiame kvadratėlyje (kaip vartotojo makete).
func _atlygio_zenkliukas(ikonos_vardas: String, tekstas: String, spalva: Color) -> PanelContainer:
	var fonas := PanelContainer.new()
	var stilius := StyleBoxFlat.new()
	stilius.bg_color = Color(0.16, 0.12, 0.3, 0.95)
	stilius.set_corner_radius_all(16)
	stilius.set_border_width_all(1)
	stilius.border_color = Color(1, 1, 1, 0.15)
	stilius.set_content_margin_all(14)
	fonas.add_theme_stylebox_override("panel", stilius)

	var vidus := VBoxContainer.new()
	vidus.add_theme_constant_override("separation", 6)
	fonas.add_child(vidus)

	var ikona := TextureRect.new()
	ikona.texture = load("res://images/ikonos/" + ikonos_vardas + ".svg")
	ikona.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ikona.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ikona.custom_minimum_size = Vector2(72, 44)
	ikona.modulate = spalva
	vidus.add_child(ikona)

	var uzrasas := Label.new()
	uzrasas.text = tekstas
	uzrasas.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	uzrasas.add_theme_font_size_override("font_size", 22)
	uzrasas.add_theme_color_override("font_color", Color(1.0, 0.9, 0.55))
	vidus.add_child(uzrasas)

	return fonas
