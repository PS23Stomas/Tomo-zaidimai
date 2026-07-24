# KLASIKINĖ dėlionė: paveikslėlis supjaustomas į detales, jos išbarstomos
# ekrano apačioje, žaidėjas tempia jas pirštu į lentą. Detalė "prilimpa",
# kai paleidžiama arti savo vietos. Bendra dalis — zaidimo_baze.gd.
extends "res://scripts/zaidimo_baze.gd"

var detaliu_sluoksnis: Node2D
var detales: Array[Node2D] = []
var uzrakinta_kiek := 0

var velkama: Node2D = null
var vilkimo_poslinkis := Vector2.ZERO


# Supjausto paveikslėlį į detales ir išbarsto jas ekrano apačioje.
func _paruosti_zaidima() -> void:
	detaliu_sluoksnis = Node2D.new()
	add_child(detaliu_sluoksnis)

	var gabalo_px := saltinio_rect.size.x / tinklelis
	for y in tinklelis:
		for x in tinklelis:
			var atlasas := AtlasTexture.new()
			atlasas.atlas = tekstura
			atlasas.region = Rect2(
				saltinio_rect.position + Vector2(x, y) * gabalo_px,
				Vector2(gabalo_px, gabalo_px))

			var vaizdas := Sprite2D.new()
			vaizdas.texture = atlasas
			vaizdas.scale = Vector2.ONE * (langelio_dydis / gabalo_px)

			var detale := Node2D.new()
			detale.add_child(vaizdas)
			detale.set_meta("taikinys", _langelio_centras(Vector2i(x, y)))
			detale.set_meta("uzrakinta", false)
			detale.position = _atsitiktine_pozicija()
			detaliu_sluoksnis.add_child(detale)
			detales.append(detale)


# Kiek detalių jau prilipo prie savo vietų.
func _progreso_tekstas() -> String:
	return "Sudėta: %d / %d" % [uzrakinta_kiek, detales.size()]


# Atsitiktinė vieta detalei ekrano apačioje, žemiau lentos.
func _atsitiktine_pozicija() -> Vector2:
	var virsus := LENTA_Y + LENTOS_DYDIS + 90.0
	return Vector2(
		randf_range(70.0, EKRANO_PLOTIS - 70.0),
		randf_range(virsus, EKRANO_AUKSTIS - 70.0))


# Piršto (ar pelės) įvykiai: prispaudimas paima detalę, tempimas ją velka,
# paleidimas — bando prilipdyti prie taikinio.
func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:
			_paimti(event.position)
		else:
			_paleisti()
	elif event is InputEventScreenDrag and velkama != null:
		velkama.position = event.position + vilkimo_poslinkis


# Suranda ir paima detalę po pirštu (viršutinę, jei kelios persidengia).
func _paimti(pozicija: Vector2) -> void:
	var vaikai := detaliu_sluoksnis.get_children()
	var pusdydis := langelio_dydis / 2.0
	# Nuo viršutinės (paskutinės nupieštos) žemyn — imame viršutinę detalę
	for i in range(vaikai.size() - 1, -1, -1):
		var d: Node2D = vaikai[i]
		if d.get_meta("uzrakinta"):
			continue
		if absf(pozicija.x - d.position.x) <= pusdydis and absf(pozicija.y - d.position.y) <= pusdydis:
			velkama = d
			vilkimo_poslinkis = d.position - pozicija
			detaliu_sluoksnis.move_child(d, detaliu_sluoksnis.get_child_count() - 1)
			d.scale = Vector2.ONE * 1.06
			return


# Paleidžia velkamą detalę: jei ji arti savo vietos — prilimpa ir užsirakina;
# sudėjus visas detales kviečiamas laimėjimas.
func _paleisti() -> void:
	if velkama == null:
		return
	velkama.scale = Vector2.ONE
	var taikinys: Vector2 = velkama.get_meta("taikinys")
	if velkama.position.distance_to(taikinys) < langelio_dydis * 0.4:
		velkama.set_meta("uzrakinta", true)
		# Užrakintos detalės keliauja po neužrakintomis, kad netrukdytų imti kitų
		detaliu_sluoksnis.move_child(velkama, 0)
		var judesys := create_tween()
		judesys.tween_property(velkama, "position", taikinys, 0.12) \
			.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		uzrakinta_kiek += 1
		_atnaujinti_progresa()
		if uzrakinta_kiek == detales.size():
			_laimeta()
	velkama = null
