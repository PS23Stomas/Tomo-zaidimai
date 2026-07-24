# PROGRESO ekranas: žaidėjo statistika — sudėtos dėlionės, valiutos,
# kelionės būsena. Atidaromas iš pagrindinio ekrano (PROGRESAS / PROFILIS).
extends Control


# Sukuria visą progreso ekrano UI.
func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)

	var gradientas := Gradient.new()
	gradientas.colors = PackedColorArray([Color(0.05, 0.07, 0.18), Color(0.10, 0.14, 0.32)])
	var fono_tekstura := GradientTexture2D.new()
	fono_tekstura.gradient = gradientas
	fono_tekstura.fill_from = Vector2(0, 0)
	fono_tekstura.fill_to = Vector2(0, 1)
	var fonas := TextureRect.new()
	fonas.texture = fono_tekstura
	fonas.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(fonas)

	var krastine := MarginContainer.new()
	krastine.set_anchors_preset(Control.PRESET_FULL_RECT)
	for pavadinimas in ["margin_left", "margin_right", "margin_top", "margin_bottom"]:
		krastine.add_theme_constant_override(pavadinimas, 28)
	add_child(krastine)

	var stulpelis := VBoxContainer.new()
	stulpelis.add_theme_constant_override("separation", 16)
	krastine.add_child(stulpelis)

	# Viršus: grįžimas ir antraštė
	var virsus := HBoxContainer.new()
	stulpelis.add_child(virsus)
	var atgal := Button.new()
	atgal.text = "‹"
	atgal.custom_minimum_size = Vector2(64, 56)
	atgal.add_theme_font_size_override("font_size", 30)
	atgal.pressed.connect(func() -> void:
		get_tree().change_scene_to_file("res://scenes/pagrindinis.tscn"))
	virsus.add_child(atgal)
	var antraste := Label.new()
	antraste.text = "Progresas"
	antraste.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	antraste.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	antraste.add_theme_font_size_override("font_size", 36)
	virsus.add_child(antraste)
	var tarpas := Control.new()
	tarpas.custom_minimum_size = Vector2(64, 0)
	virsus.add_child(tarpas)

	# Paskyra
	var paskyra := Label.new()
	paskyra.text = ("Paskyra: %s (progresas saugomas debesyje)" % Global.vardas) \
		if Global.prisijunges() else "Žaidžiama be paskyros (progresas tik šiame įrenginyje)"
	paskyra.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	paskyra.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	paskyra.add_theme_font_size_override("font_size", 20)
	paskyra.modulate = Color(1, 1, 1, 0.7)
	stulpelis.add_child(paskyra)

	# Statistikos eilutės
	var vartai := mini(Global.atrakinta_iki() - 1, Global.VARTU_SKAICIUS)
	var eilutes := [
		["Sudėta dėlionių", str(Global.kiek_baigta())],
		["Monetos", str(Global.monetos())],
		["Patirties taškai (XP)", str(Global.xp())],
		["Deimantai", str(Global.deimantai())],
		["Kelionės vartai įveikti", "%d / %d" % [vartai, Global.VARTU_SKAICIUS]],
	]
	for eilute in eilutes:
		var fonas2 := PanelContainer.new()
		var stilius := StyleBoxFlat.new()
		stilius.bg_color = Color(0.07, 0.09, 0.22, 0.85)
		stilius.set_corner_radius_all(14)
		stilius.set_content_margin_all(18)
		fonas2.add_theme_stylebox_override("panel", stilius)
		stulpelis.add_child(fonas2)

		var vidus := HBoxContainer.new()
		fonas2.add_child(vidus)
		var pavadinimas := Label.new()
		pavadinimas.text = eilute[0]
		pavadinimas.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		pavadinimas.add_theme_font_size_override("font_size", 24)
		vidus.add_child(pavadinimas)
		var reiksme := Label.new()
		reiksme.text = eilute[1]
		reiksme.add_theme_font_size_override("font_size", 24)
		reiksme.add_theme_color_override("font_color", Color(1.0, 0.85, 0.4))
		vidus.add_child(reiksme)

	# Meistro titulas, jei pelnytas
	if Global.kelione_baigta():
		var meistras := Label.new()
		meistras.text = "★ DĖLIONIŲ MEISTRAS ★"
		meistras.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		meistras.add_theme_font_size_override("font_size", 30)
		meistras.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3))
		stulpelis.add_child(meistras)

	var tarpas2 := Control.new()
	tarpas2.size_flags_vertical = Control.SIZE_EXPAND_FILL
	stulpelis.add_child(tarpas2)

	# Paskyros valdymas: atsijungti (progresas lieka įrenginyje) arba prisijungti
	var paskyros_mygtukas := Button.new()
	paskyros_mygtukas.text = "Atsijungti" if Global.prisijunges() else "Prisijungti / Registruotis"
	paskyros_mygtukas.custom_minimum_size = Vector2(0, 72)
	paskyros_mygtukas.add_theme_font_size_override("font_size", 26)
	paskyros_mygtukas.pressed.connect(func() -> void:
		if Global.prisijunges():
			Global.atsijungti()
		get_tree().change_scene_to_file("res://scenes/prisijungimas.tscn"))
	stulpelis.add_child(paskyros_mygtukas)
