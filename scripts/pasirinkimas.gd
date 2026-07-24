# Dėlionės pasirinkimo ekranas (atidaromas iš pagrindinio per ŽAISTI):
# kategorijų juosta, paveikslėlių kortelės, tipas ir sudėtingumas.
# Visa UI kuriama kodu, kad būtų lengva skaityti ir keisti vienoje vietoje.
extends Control

const DYDZIAI := [3, 6, 8, 10]  # 9 / 36 / 64 / 100 detalių
const SUDETINGUMO_SPALVOS := [
	Color(0.45, 0.85, 0.40),  # lengva — žalia
	Color(0.95, 0.85, 0.30),  # vidutinė — geltona
	Color(0.95, 0.55, 0.25),  # sudėtinga — oranžinė
	Color(0.80, 0.50, 0.95),  # labai sudėtinga — violetinė
]

# Dėlionių tipai: raktas ir pavadinimas meniu (scenos — Global.TIPU_SCENOS).
const TIPAI := [
	["klasikine", "Klasikinė"],
	["sukama", "Sukama"],
	["slankiojanti", "Stumdoma"],
	["bloku", "Blokų"],
]

var paveikslai: Array[Dictionary] = []  # {kelias, pavadinimas, kategorija}
var pasirinktas_kelias := ""
var pasirinkta_kategorija := ""  # "" = visos
var pasirinktas_dydis := 3
var pasirinktas_tipas := "klasikine"

var tinklas: GridContainer
var paveikslo_grupe := ButtonGroup.new()


# Atidarius ekraną surandami paveikslėliai ir sukuriama visa UI.
func _ready() -> void:
	paveikslai = Global.paveikslu_sarasas()
	# Jei pagrindiniame ekrane jau parinktas paveikslas — pažymim jį
	if Global.pasirinktas_paveikslas != "":
		pasirinktas_kelias = Global.pasirinktas_paveikslas
	pasirinktas_tipas = Global.delione_tipas
	_sukurti_ui()


# Sukuria visą pasirinkimo UI: foną, kategorijas, kortelių tinklelį,
# tipo ir sudėtingumo mygtukus bei ŽAISTI.
func _sukurti_ui() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)

	# Fonas — vertikalus gradientas iš tamsiai mėlynos į melsvą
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
		krastine.add_theme_constant_override(pavadinimas, 24)
	add_child(krastine)

	var stulpelis := VBoxContainer.new()
	stulpelis.add_theme_constant_override("separation", 12)
	krastine.add_child(stulpelis)

	# Viršutinė eilutė: grįžimas ir antraštė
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
	antraste.text = "Pasirink dėlionę"
	antraste.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	antraste.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	antraste.add_theme_font_size_override("font_size", 34)
	virsus.add_child(antraste)

	var tarpas := Control.new()
	tarpas.custom_minimum_size = Vector2(64, 0)
	virsus.add_child(tarpas)

	_sukurti_kategoriju_juosta(stulpelis)

	var slinktis := ScrollContainer.new()
	slinktis.size_flags_vertical = Control.SIZE_EXPAND_FILL
	slinktis.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	stulpelis.add_child(slinktis)

	tinklas = GridContainer.new()
	tinklas.columns = 2
	tinklas.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tinklas.add_theme_constant_override("h_separation", 14)
	tinklas.add_theme_constant_override("v_separation", 14)
	slinktis.add_child(tinklas)

	if paveikslai.is_empty():
		var ispejimas := Label.new()
		ispejimas.text = "Aplanke 'images' nėra paveikslėlių!\nĮkelk PNG/JPG failų ir paleisk iš naujo."
		ispejimas.add_theme_font_size_override("font_size", 24)
		stulpelis.add_child(ispejimas)

	# Dėlionės tipo pasirinkimas (klasikinė / sukama / stumdoma / blokų)
	var tipo_uzrasas := Label.new()
	tipo_uzrasas.text = "Dėlionės tipas"
	tipo_uzrasas.add_theme_font_size_override("font_size", 26)
	stulpelis.add_child(tipo_uzrasas)

	var tipu_eilute := HBoxContainer.new()
	tipu_eilute.add_theme_constant_override("separation", 10)
	stulpelis.add_child(tipu_eilute)

	var tipu_grupe := ButtonGroup.new()
	for tipas in TIPAI:
		var b := Button.new()
		b.toggle_mode = true
		b.button_group = tipu_grupe
		b.text = tipas[1]
		b.custom_minimum_size = Vector2(0, 56)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.add_theme_font_size_override("font_size", 20)
		var raktas: String = tipas[0]
		b.toggled.connect(func(p: bool) -> void:
			if p:
				pasirinktas_tipas = raktas)
		tipu_eilute.add_child(b)
		if raktas == pasirinktas_tipas:
			b.set_pressed_no_signal(true)

	var uzrasas := Label.new()
	uzrasas.text = "Sudėtingumas"
	uzrasas.add_theme_font_size_override("font_size", 26)
	stulpelis.add_child(uzrasas)

	var eilute := HBoxContainer.new()
	eilute.add_theme_constant_override("separation", 10)
	stulpelis.add_child(eilute)

	var dydzio_grupe := ButtonGroup.new()
	for i in DYDZIAI.size():
		var b := Button.new()
		b.toggle_mode = true
		b.button_group = dydzio_grupe
		b.text = "%d×%d" % [DYDZIAI[i], DYDZIAI[i]]
		b.custom_minimum_size = Vector2(0, 64)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.add_theme_font_size_override("font_size", 24)
		b.add_theme_color_override("font_color", SUDETINGUMO_SPALVOS[i])
		b.add_theme_color_override("font_pressed_color", SUDETINGUMO_SPALVOS[i])
		var dydis: int = DYDZIAI[i]
		b.toggled.connect(func(p: bool) -> void:
			if p:
				pasirinktas_dydis = dydis)
		eilute.add_child(b)
		if i == 0:
			b.button_pressed = true

	var zaisti := Button.new()
	zaisti.text = "ŽAISTI"
	zaisti.custom_minimum_size = Vector2(0, 84)
	zaisti.add_theme_font_size_override("font_size", 38)
	zaisti.disabled = paveikslai.is_empty()
	zaisti.pressed.connect(_zaisti)
	stulpelis.add_child(zaisti)

	_perpiesti_tinkla()


# Horizontali kategorijų mygtukų juosta: „Visos" + tik tos kategorijos,
# kuriose iš tikrųjų yra paveikslėlių. Pasirinkus — perfiltruojamas tinklelis.
func _sukurti_kategoriju_juosta(stulpelis: VBoxContainer) -> void:
	var juosta := ScrollContainer.new()
	juosta.custom_minimum_size = Vector2(0, 62)
	juosta.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	stulpelis.add_child(juosta)

	var eilute := HBoxContainer.new()
	eilute.add_theme_constant_override("separation", 10)
	juosta.add_child(eilute)

	# "Visos" + tik tos kategorijos, kuriose yra paveikslėlių
	var esamos: Array[String] = []
	for p in paveikslai:
		if not p.kategorija in esamos:
			esamos.append(p.kategorija)
	esamos.sort()

	var grupe := ButtonGroup.new()
	for pavadinimas in (["Visos"] + esamos):
		var b := Button.new()
		b.toggle_mode = true
		b.button_group = grupe
		b.text = pavadinimas
		b.custom_minimum_size = Vector2(0, 52)
		b.add_theme_font_size_override("font_size", 22)
		var kategorija: String = "" if pavadinimas == "Visos" else pavadinimas
		b.toggled.connect(func(p: bool) -> void:
			if p:
				pasirinkta_kategorija = kategorija
				_perpiesti_tinkla())
		eilute.add_child(b)
		if pavadinimas == "Visos":
			b.set_pressed_no_signal(true)


# Perkuria kortelių tinklelį pagal pasirinktą kategoriją.
func _perpiesti_tinkla() -> void:
	for vaikas in tinklas.get_children():
		vaikas.queue_free()

	var rodomi := paveikslai.filter(func(p: Dictionary) -> bool:
		return pasirinkta_kategorija == "" or p.kategorija == pasirinkta_kategorija)

	# Jei pasirinktas paveikslas iškrito iš filtro — pasirenkam pirmą rodomą
	var rodomi_keliai := rodomi.map(func(p: Dictionary) -> String: return p.kelias)
	if not pasirinktas_kelias in rodomi_keliai:
		pasirinktas_kelias = "" if rodomi.is_empty() else rodomi[0].kelias

	for p in rodomi:
		var kortele := Button.new()
		kortele.toggle_mode = true
		kortele.button_group = paveikslo_grupe
		kortele.icon = load(p.kelias)
		kortele.expand_icon = true
		kortele.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
		kortele.text = p.pavadinimas
		kortele.clip_text = true
		kortele.alignment = HORIZONTAL_ALIGNMENT_CENTER
		kortele.add_theme_font_size_override("font_size", 20)
		kortele.custom_minimum_size = Vector2(320, 330)
		var pasirinkta: bool = p.kelias == pasirinktas_kelias
		kortele.set_pressed_no_signal(pasirinkta)
		kortele.modulate = Color(1, 1, 1) if pasirinkta else Color(0.62, 0.62, 0.62)
		var kelias: String = p.kelias
		kortele.toggled.connect(func(paspausta: bool) -> void:
			kortele.modulate = Color(1, 1, 1) if paspausta else Color(0.62, 0.62, 0.62)
			if paspausta:
				pasirinktas_kelias = kelias)
		tinklas.add_child(kortele)


# ŽAISTI: perduoda pasirinkimus į Global ir paleidžia pasirinkto tipo sceną.
func _zaisti() -> void:
	if pasirinktas_kelias == "":
		return
	Global.rezimas = "laisvas"
	Global.dienos_delione = false
	Global.pasirinktas_paveikslas = pasirinktas_kelias
	Global.tinklelio_dydis = pasirinktas_dydis
	Global.delione_tipas = pasirinktas_tipas
	get_tree().change_scene_to_file(Global.TIPU_SCENOS[pasirinktas_tipas])
