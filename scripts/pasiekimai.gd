# PASIEKIMŲ ekranas: sąrašas apdovanojimų, kurie atrakinami žaidžiant.
# Sąlygos tikrinamos iš lokalaus progreso — jokio serverio nereikia.
extends Control

const IKONOS := "res://images/ikonos/"


# Pasiekimų sąrašas: pavadinimas, aprašymas ir sąlygos funkcija.
func _pasiekimai() -> Array:
	return [
		["Pirmoji dėlionė", "Sudėk pirmą dėlionę", Global.kiek_baigta() >= 1],
		["Penketukas", "Sudėk 5 dėliones", Global.kiek_baigta() >= 5],
		["Dešimtukas", "Sudėk 10 dėlionių", Global.kiek_baigta() >= 10],
		["Kelionės pradžia", "Atverk pirmuosius vartus", Global.atrakinta_iki() >= 2],
		["Pusiaukelė", "Atverk 5 kelionės vartus", Global.atrakinta_iki() >= 6],
		["Dėlionių meistras", "Įveik visus 10 vartų", Global.kelione_baigta()],
		["Taupyklė", "Sukaupk 500 monetų", Global.monetos() >= 500],
		["Turtuolis", "Sukaupk 2000 monetų", Global.monetos() >= 2000],
		["Deimantinis", "Sukaupk 10 deimantų", Global.deimantai() >= 10],
	]


# Sukuria visą pasiekimų ekrano UI.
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
	stulpelis.add_theme_constant_override("separation", 14)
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
	antraste.text = "Pasiekimai"
	antraste.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	antraste.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	antraste.add_theme_font_size_override("font_size", 36)
	virsus.add_child(antraste)
	var tarpas := Control.new()
	tarpas.custom_minimum_size = Vector2(64, 0)
	virsus.add_child(tarpas)

	# Sąrašas slenkančiame konteineryje
	var slinktis := ScrollContainer.new()
	slinktis.size_flags_vertical = Control.SIZE_EXPAND_FILL
	slinktis.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	stulpelis.add_child(slinktis)

	var sarasas := VBoxContainer.new()
	sarasas.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sarasas.add_theme_constant_override("separation", 12)
	slinktis.add_child(sarasas)

	for pasiekimas in _pasiekimai():
		sarasas.add_child(_eilute(pasiekimas[0], pasiekimas[1], pasiekimas[2]))


# Viena pasiekimo eilutė: taurės ikona (auksinė, jei pelnyta), tekstai.
func _eilute(pavadinimas: String, aprasas: String, pelnyta: bool) -> PanelContainer:
	var fonas := PanelContainer.new()
	var stilius := StyleBoxFlat.new()
	stilius.bg_color = Color(0.07, 0.09, 0.22, 0.85) if pelnyta else Color(0.06, 0.07, 0.16, 0.7)
	stilius.set_corner_radius_all(14)
	stilius.set_content_margin_all(16)
	if pelnyta:
		stilius.set_border_width_all(2)
		stilius.border_color = Color(1.0, 0.85, 0.3, 0.6)
	fonas.add_theme_stylebox_override("panel", stilius)

	var eilute := HBoxContainer.new()
	eilute.add_theme_constant_override("separation", 16)
	fonas.add_child(eilute)

	var ikona := TextureRect.new()
	ikona.texture = load(IKONOS + "taure.svg")
	ikona.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ikona.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ikona.custom_minimum_size = Vector2(48, 48)
	ikona.modulate = Color(1.0, 0.85, 0.3) if pelnyta else Color(0.35, 0.37, 0.45)
	eilute.add_child(ikona)

	var tekstai := VBoxContainer.new()
	tekstai.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	eilute.add_child(tekstai)

	var virsutinis := Label.new()
	virsutinis.text = pavadinimas
	virsutinis.add_theme_font_size_override("font_size", 24)
	if not pelnyta:
		virsutinis.modulate = Color(1, 1, 1, 0.6)
	tekstai.add_child(virsutinis)

	var apatinis := Label.new()
	apatinis.text = aprasas
	apatinis.add_theme_font_size_override("font_size", 18)
	apatinis.modulate = Color(1, 1, 1, 0.55)
	tekstai.add_child(apatinis)

	var busena := Label.new()
	busena.text = "✓" if pelnyta else ""
	busena.add_theme_font_size_override("font_size", 30)
	busena.add_theme_color_override("font_color", Color(0.4, 0.9, 0.5))
	eilute.add_child(busena)

	return fonas
