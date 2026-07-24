# PAGRINDINIS ekranas pagal vartotojo maketą — 5 zonos:
# 1) viršutinė juosta: avataras, pasisveikinimas, XP, monetos, deimantai, nustatymai
# 2) didžiosios kortelės: ŽAISTI / PROGRESAS / PASIEKIMAI
# 3) karuselė „Pasirink dėlionę" + „Žiūrėti visas"
# 4) plytelės: Dienos dėlionė / Kelionė / Daugiažaidis / Mėgstamiausios
# 5) apatinė navigacija su ikonomis.
# Neįgyvendintos funkcijos rodo pranešimą „Netrukus!".
extends Control

const IKONOS := "res://images/ikonos/"

var paveikslai: Array[Dictionary] = []


# Sukuria visą pagrindinio ekrano UI.
func _ready() -> void:
	paveikslai = Global.paveikslu_sarasas()
	_sukurti_ui()


# Įkelia ikoną iš ikonų aplanko.
func _ikona(vardas: String) -> Texture2D:
	return load(IKONOS + vardas + ".svg")


func _sukurti_ui() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)

	# Fonas — ryškus vartotojo plakatas (vartotojo pageidavimas 2026-07-17:
	# be miglos); vos juntamas pritemdymas, kad balti tekstai neišbluktų
	var fonas := TextureRect.new()
	fonas.texture = load("res://images/grafika/plakatas.jpg")
	fonas.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	fonas.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	fonas.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(fonas)

	var tamsa := ColorRect.new()
	tamsa.color = Color(0.03, 0.04, 0.12, 0.15)
	tamsa.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(tamsa)

	var krastine := MarginContainer.new()
	krastine.set_anchors_preset(Control.PRESET_FULL_RECT)
	for pavadinimas in ["margin_left", "margin_right", "margin_top"]:
		krastine.add_theme_constant_override(pavadinimas, 20)
	krastine.add_theme_constant_override("margin_bottom", 8)
	add_child(krastine)

	var stulpelis := VBoxContainer.new()
	stulpelis.add_theme_constant_override("separation", 14)
	krastine.add_child(stulpelis)

	_sukurti_virsutine_juosta(stulpelis)   # viršus: avataras + valiutos
	_sukurti_antraste(stulpelis)

	# Vidurys paliekamas tuščias — matosi plakatas
	var tarpas := Control.new()
	tarpas.size_flags_vertical = Control.SIZE_EXPAND_FILL
	stulpelis.add_child(tarpas)

	_sukurti_meniu_tinkleli(stulpelis)     # vienodos ikonos apačioje
	_sukurti_navigacija(stulpelis)         # apatinė navigacijos juosta


# --- Zona 1: viršutinė juosta -------------------------------------------------

# Viršutinė juosta: avataras, „Sveiki!", XP žvaigždutė, monetos, deimantai,
# nustatymų krumpliaratis.
func _sukurti_virsutine_juosta(stulpelis: VBoxContainer) -> void:
	var juosta := PanelContainer.new()
	juosta.add_theme_stylebox_override("panel", _stilius(Color(0.07, 0.09, 0.22, 0.85), 20))
	stulpelis.add_child(juosta)

	var vidus := MarginContainer.new()
	for pavadinimas in ["margin_left", "margin_right", "margin_top", "margin_bottom"]:
		vidus.add_theme_constant_override(pavadinimas, 12)
	juosta.add_child(vidus)

	var eilute := HBoxContainer.new()
	eilute.add_theme_constant_override("separation", 14)
	vidus.add_child(eilute)

	# Avataras — dėlionės detalė auksiniame apskritime
	var avataras := PanelContainer.new()
	avataras.custom_minimum_size = Vector2(84, 84)
	var apskritimas := _stilius(Color(0.10, 0.14, 0.32), 42)
	apskritimas.set_border_width_all(3)
	apskritimas.border_color = Color(1.0, 0.8, 0.3)
	avataras.add_theme_stylebox_override("panel", apskritimas)
	eilute.add_child(avataras)
	var avataro_ikona := TextureRect.new()
	avataro_ikona.texture = _ikona("delione_ikona")
	avataro_ikona.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	avataro_ikona.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	avataro_ikona.custom_minimum_size = Vector2(46, 46)
	avataro_ikona.modulate = Color(0.55, 0.65, 1.0)
	var avataro_krastine := MarginContainer.new()
	for pavadinimas in ["margin_left", "margin_right", "margin_top", "margin_bottom"]:
		avataro_krastine.add_theme_constant_override(pavadinimas, 16)
	avataras.add_child(avataro_krastine)
	avataro_krastine.add_child(avataro_ikona)

	# Pasisveikinimas ir XP
	var kaire := VBoxContainer.new()
	kaire.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	kaire.add_theme_constant_override("separation", 2)
	eilute.add_child(kaire)

	var sveiki := Label.new()
	sveiki.text = T.t("sveiki")
	sveiki.add_theme_font_size_override("font_size", 20)
	sveiki.modulate = Color(1, 1, 1, 0.7)
	kaire.add_child(sveiki)

	var vardas := Label.new()
	vardas.text = "%s!" % (Global.vardas if Global.prisijunges() else T.t("zaidejau"))
	vardas.add_theme_font_size_override("font_size", 26)
	kaire.add_child(vardas)

	kaire.add_child(_zenkliukas("zvaigzde", str(Global.xp()), Color(1.0, 0.85, 0.3)))

	# Dešinė pusė: krumpliaratis ir valiutos
	var desine := VBoxContainer.new()
	desine.add_theme_constant_override("separation", 6)
	desine.alignment = BoxContainer.ALIGNMENT_BEGIN
	eilute.add_child(desine)

	# Krumpliaratis veda į Profilį — ten paskyra ir atsijungimas
	var nustatymai := Button.new()
	nustatymai.icon = _ikona("krumpliaratis")
	nustatymai.flat = true
	nustatymai.custom_minimum_size = Vector2(52, 40)
	nustatymai.expand_icon = true
	nustatymai.size_flags_horizontal = Control.SIZE_SHRINK_END
	nustatymai.pressed.connect(func() -> void:
		get_tree().change_scene_to_file("res://scenes/progresas.tscn"))
	desine.add_child(nustatymai)

	desine.add_child(_zenkliukas("moneta", str(Global.monetos()), Color(1.0, 0.8, 0.25)))
	desine.add_child(_zenkliukas("deimantas", str(Global.deimantai()), Color(0.75, 0.5, 1.0)))


# Mažas ženkliukas: ikona + skaičius tamsiame ovale (XP, monetos, deimantai).
func _zenkliukas(ikonos_vardas: String, tekstas: String, spalva: Color) -> PanelContainer:
	var fonas := PanelContainer.new()
	fonas.add_theme_stylebox_override("panel", _stilius(Color(0.04, 0.05, 0.14, 0.9), 14))
	var vidus := MarginContainer.new()
	for pavadinimas in ["margin_left", "margin_right"]:
		vidus.add_theme_constant_override(pavadinimas, 10)
	for pavadinimas in ["margin_top", "margin_bottom"]:
		vidus.add_theme_constant_override(pavadinimas, 4)
	fonas.add_child(vidus)
	var eilute := HBoxContainer.new()
	eilute.add_theme_constant_override("separation", 6)
	vidus.add_child(eilute)
	var ikona := TextureRect.new()
	ikona.texture = _ikona(ikonos_vardas)
	ikona.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ikona.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ikona.custom_minimum_size = Vector2(24, 24)
	ikona.modulate = spalva
	eilute.add_child(ikona)
	var uzrasas := Label.new()
	uzrasas.text = tekstas
	uzrasas.add_theme_font_size_override("font_size", 20)
	eilute.add_child(uzrasas)
	return fonas


# --- Antraštė ------------------------------------------------------------------

# Žaidimo pavadinimas ir šūkis.
func _sukurti_antraste(stulpelis: VBoxContainer) -> void:
	# Pavadinimas — žaidybiškas: auksinis, storas tamsus apvadas, šešėlis
	var antraste := Label.new()
	antraste.text = T.t("pavadinimas")
	antraste.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	antraste.add_theme_font_size_override("font_size", 66)
	antraste.add_theme_color_override("font_color", Color(1.0, 0.82, 0.24))
	antraste.add_theme_color_override("font_outline_color", Color(0.28, 0.14, 0.02))
	antraste.add_theme_constant_override("outline_size", 16)
	antraste.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.55))
	antraste.add_theme_constant_override("shadow_offset_x", 3)
	antraste.add_theme_constant_override("shadow_offset_y", 6)
	stulpelis.add_child(antraste)

	# Šūkis — baltas su tamsiu apvadu (įskaitomas ant plakato), paskutinis
	# žodis (tarp [ ]) paryškintas auksu
	var sukis := RichTextLabel.new()
	sukis.bbcode_enabled = true
	sukis.fit_content = true
	sukis.autowrap_mode = TextServer.AUTOWRAP_OFF
	sukis.text = "[center]%s[/center]" % \
		T.t("sukis").replace("[", "[color=#ffcc33]").replace("]", "[/color]")
	sukis.add_theme_font_size_override("normal_font_size", 21)
	sukis.add_theme_color_override("default_color", Color(1, 1, 1))
	sukis.add_theme_color_override("font_outline_color", Color(0.15, 0.09, 0.02))
	sukis.add_theme_constant_override("outline_size", 8)
	sukis.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.5))
	sukis.add_theme_constant_override("shadow_offset_x", 2)
	sukis.add_theme_constant_override("shadow_offset_y", 3)
	stulpelis.add_child(sukis)


# --- Meniu tinklelis (apačioje virš navigacijos) --------------------------------

# Visos žaidimo funkcijos — vienodos ikonų plytelės tinklelyje po 4 eilutėje
# (vartotojo pageidavimas 2026-07-17: vietoj didelių kortelių — vienodos
# ikonos apatinėje dalyje, kad vidurys rodytų plakatą).
func _sukurti_meniu_tinkleli(stulpelis: VBoxContainer) -> void:
	var punktai := [
		["delione_ikona", T.t("zaisti"), Color(0.62, 0.45, 1.0), func() -> void:
			get_tree().change_scene_to_file("res://scenes/pasirinkimas.tscn")],
		["zemelapis_ikona", T.t("kelione"), Color(1.0, 0.62, 0.2), func() -> void:
			get_tree().change_scene_to_file("res://scenes/zemelapis.tscn")],
		["kalendorius", T.t("dienos_delione"), Color(0.35, 0.62, 1.0), _dienos_delione],
		["grafikas", T.t("progresas"), Color(0.3, 0.85, 0.9), func() -> void:
			get_tree().change_scene_to_file("res://scenes/progresas.tscn")],
		["taure", T.t("pasiekimai"), Color(0.4, 0.9, 0.5), func() -> void:
			get_tree().change_scene_to_file("res://scenes/pasiekimai.tscn")],
		["zmones", T.t("daugiazaidis"), Color(0.75, 0.55, 0.9), func() -> void:
			_pranesti(T.t("netrukus_daugiazaidis"))],
		["sirdis", T.t("megstamiausios"), Color(1.0, 0.45, 0.65), func() -> void:
			_pranesti(T.t("netrukus_megstamiausios"))],
	]

	var tinklas := GridContainer.new()
	tinklas.columns = 4
	tinklas.add_theme_constant_override("h_separation", 10)
	tinklas.add_theme_constant_override("v_separation", 10)
	stulpelis.add_child(tinklas)

	for punktas in punktai:
		var plytele := Button.new()
		plytele.add_theme_stylebox_override("normal", _stilius(Color(0.05, 0.06, 0.16, 0.82), 14))
		var sviesiau := _stilius(Color(0.10, 0.12, 0.26, 0.9), 14)
		plytele.add_theme_stylebox_override("hover", sviesiau)
		plytele.add_theme_stylebox_override("pressed", sviesiau)
		plytele.custom_minimum_size = Vector2(163, 104)
		plytele.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		plytele.pressed.connect(punktas[3])
		tinklas.add_child(plytele)

		var vidus := VBoxContainer.new()
		vidus.set_anchors_preset(Control.PRESET_FULL_RECT)
		vidus.alignment = BoxContainer.ALIGNMENT_CENTER
		vidus.add_theme_constant_override("separation", 6)
		vidus.mouse_filter = Control.MOUSE_FILTER_IGNORE
		plytele.add_child(vidus)

		var ikona := TextureRect.new()
		ikona.texture = _ikona(punktas[0])
		ikona.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ikona.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ikona.custom_minimum_size = Vector2(0, 42)
		ikona.modulate = punktas[2]
		vidus.add_child(ikona)

		var uzrasas := Label.new()
		uzrasas.text = punktas[1]
		uzrasas.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		uzrasas.clip_text = true
		uzrasas.add_theme_font_size_override("font_size", 13)
		vidus.add_child(uzrasas)


# --- Zona 3: dėlionių karuselė ---------------------------------------------------

# „PASIRINK DĖLIONĘ" antraštė, „Žiūrėti visas" ir horizontali kortelių juosta.
func _sukurti_karusele(stulpelis: VBoxContainer) -> void:
	var antrastes_eilute := HBoxContainer.new()
	stulpelis.add_child(antrastes_eilute)

	var uzrasas := Label.new()
	uzrasas.text = "PASIRINK DĖLIONĘ"
	uzrasas.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	uzrasas.add_theme_font_size_override("font_size", 24)
	antrastes_eilute.add_child(uzrasas)

	var visos := Button.new()
	visos.text = "ŽIŪRĖTI VISAS ›"
	visos.flat = true
	visos.add_theme_font_size_override("font_size", 20)
	visos.add_theme_color_override("font_color", Color(0.5, 0.7, 1.0))
	visos.pressed.connect(func() -> void:
		get_tree().change_scene_to_file("res://scenes/pasirinkimas.tscn"))
	antrastes_eilute.add_child(visos)

	var slinktis := ScrollContainer.new()
	slinktis.custom_minimum_size = Vector2(0, 240)
	slinktis.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	stulpelis.add_child(slinktis)

	var eilute := HBoxContainer.new()
	eilute.add_theme_constant_override("separation", 12)
	slinktis.add_child(eilute)

	# Kasdien kita rekomendacijų ketveriukė (maišoma pagal datą)
	var d := Time.get_date_dict_from_system()
	var rng := RandomNumberGenerator.new()
	rng.seed = d.year * 10000 + d.month * 100 + d.day
	var maisyti := paveikslai.duplicate()
	for i in range(maisyti.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var laikinas: Dictionary = maisyti[i]
		maisyti[i] = maisyti[j]
		maisyti[j] = laikinas

	for i in mini(4, maisyti.size()):
		var p: Dictionary = maisyti[i]
		var kortele := Button.new()
		kortele.icon = load(p.kelias)
		kortele.expand_icon = true
		kortele.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
		kortele.text = p.pavadinimas
		kortele.clip_text = true
		kortele.alignment = HORIZONTAL_ALIGNMENT_CENTER
		kortele.add_theme_font_size_override("font_size", 17)
		kortele.custom_minimum_size = Vector2(170, 230)
		var kelias: String = p.kelias
		kortele.pressed.connect(func() -> void:
			Global.pasirinktas_paveikslas = kelias
			get_tree().change_scene_to_file("res://scenes/pasirinkimas.tscn"))
		eilute.add_child(kortele)


# --- Zona 5: apatinė navigacija -----------------------------------------------------

# Ikonų juosta ekrano apačioje: Pagrindinis / Parduotuvė / Naujienos /
# Draugai / Profilis.
func _sukurti_navigacija(stulpelis: VBoxContainer) -> void:
	var juosta := PanelContainer.new()
	juosta.add_theme_stylebox_override("panel", _stilius(Color(0.04, 0.05, 0.14, 0.95), 18))
	stulpelis.add_child(juosta)

	var eilute := HBoxContainer.new()
	eilute.custom_minimum_size = Vector2(0, 88)
	juosta.add_child(eilute)

	var punktai := [
		["namai", T.t("nav_pagrindinis"), func() -> void: pass],
		["parduotuve", T.t("nav_parduotuve"), func() -> void: _pranesti(T.t("netrukus_parduotuve"))],
		["varpelis", T.t("nav_naujienos"), func() -> void: _pranesti(T.t("netrukus_naujienos"))],
		["draugai", T.t("nav_draugai"), func() -> void: _pranesti(T.t("netrukus_draugai"))],
		["profilis", T.t("nav_profilis"), func() -> void:
			get_tree().change_scene_to_file("res://scenes/progresas.tscn")],
	]
	for i in punktai.size():
		var punktas: Array = punktai[i]
		var mygtukas := Button.new()
		mygtukas.flat = true
		mygtukas.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		mygtukas.pressed.connect(punktas[2])
		eilute.add_child(mygtukas)

		var vidus := VBoxContainer.new()
		vidus.set_anchors_preset(Control.PRESET_FULL_RECT)
		vidus.alignment = BoxContainer.ALIGNMENT_CENTER
		vidus.mouse_filter = Control.MOUSE_FILTER_IGNORE
		mygtukas.add_child(vidus)

		var spalva := Color(0.35, 0.6, 1.0) if i == 0 else Color(0.6, 0.63, 0.75)
		var ikona := TextureRect.new()
		ikona.texture = _ikona(punktas[0])
		ikona.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ikona.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ikona.custom_minimum_size = Vector2(0, 34)
		ikona.modulate = spalva
		vidus.add_child(ikona)

		var uzrasas := Label.new()
		uzrasas.text = punktas[1]
		uzrasas.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		uzrasas.add_theme_font_size_override("font_size", 12)
		uzrasas.add_theme_color_override("font_color", spalva)
		vidus.add_child(uzrasas)


# --- Pagalbinės ---------------------------------------------------------------------

# Užapvalintas vienspalvis stilius (naudojamas juostoms ir kortelėms).
func _stilius(spalva: Color, kampai: int) -> StyleBoxFlat:
	var stilius := StyleBoxFlat.new()
	stilius.bg_color = spalva
	stilius.set_corner_radius_all(kampai)
	return stilius


# Dienos dėlionė: pagal datą visiems vienoda — paveikslas, tipas ir dydis
# parenkami iš datos išskaičiuota sėkla.
func _dienos_delione() -> void:
	if paveikslai.is_empty():
		return
	var d := Time.get_date_dict_from_system()
	var rng := RandomNumberGenerator.new()
	rng.seed = d.year * 10000 + d.month * 100 + d.day + 7
	Global.rezimas = "laisvas"
	Global.dienos_delione = true
	Global.pasirinktas_paveikslas = paveikslai[rng.randi_range(0, paveikslai.size() - 1)].kelias
	Global.tinklelio_dydis = [6, 8][rng.randi_range(0, 1)]
	Global.delione_tipas = ["klasikine", "sukama", "slankiojanti"][rng.randi_range(0, 2)]
	get_tree().change_scene_to_file(Global.TIPU_SCENOS[Global.delione_tipas])


# Trumpas pranešimas ekrano apačioje (dar neįgyvendintoms funkcijoms).
func _pranesti(tekstas: String) -> void:
	var pranesimas := Label.new()
	pranesimas.text = tekstas
	pranesimas.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	pranesimas.position = Vector2(360 - 200, 1080)
	pranesimas.size = Vector2(400, 50)
	pranesimas.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pranesimas.add_theme_font_size_override("font_size", 24)
	pranesimas.add_theme_color_override("font_color", Color(1.0, 0.85, 0.4))
	add_child(pranesimas)
	var dingimas := create_tween()
	dingimas.tween_interval(1.2)
	dingimas.tween_property(pranesimas, "modulate:a", 0.0, 0.6)
	dingimas.finished.connect(pranesimas.queue_free)
