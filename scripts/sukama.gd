# SUKAMŲ DETALIŲ dėlionė: visos detalės savo vietose, bet atsitiktinai
# pasuktos. Bakstelėjus detalę ji pasisuka 90° — reikia visas pastatyti
# teisingu kampu. Bendra dalis — zaidimo_baze.gd.
extends "res://scripts/zaidimo_baze.gd"

var detales := {}  # Vector2i langelis -> Node2D detalė


# Užuominos fonas nereikalingas — vaizdas ir taip visas lentoje.
func _init() -> void:
	vaiduoklio_ryskumas = 0.0


# Sudeda visas detales į vietas ir pasuka atsitiktiniais kampais.
func _paruosti_zaidima() -> void:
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
			detale.position = _langelio_centras(Vector2i(x, y))
			detale.rotation_degrees = [0.0, 90.0, 180.0, 270.0].pick_random()
			add_child(detale)
			detales[Vector2i(x, y)] = detale

	# Jei atsitiktinai viskas jau teisingai — pasukam pirmą detalę
	if _teisingu_kiekis() == detales.size():
		detales[Vector2i(0, 0)].rotation_degrees = 90.0


# Kiek detalių jau pasukta teisingai.
func _progreso_tekstas() -> String:
	return "Teisingai: %d / %d" % [_teisingu_kiekis(), detales.size()]


# Suskaičiuoja teisingu kampu (0°) stovinčias detales.
func _teisingu_kiekis() -> int:
	var kiek := 0
	for detale in detales.values():
		if _teisinga(detale):
			kiek += 1
	return kiek


# Ar detalė stovi teisingu kampu (kartotinis 360°).
func _teisinga(detale: Node2D) -> bool:
	return posmod(roundi(detale.rotation_degrees), 360) == 0


# Bakstelėjimas pasuka detalę po pirštu.
func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch and event.pressed:
		_pasukti(event.position)


# Pasuka detalę nurodytoje vietoje 90° pagal laikrodžio rodyklę;
# pasukus patikrinama, ar dėlionė jau sudėta.
func _pasukti(pozicija: Vector2) -> void:
	var langelis := _langelis_pagal_poza(pozicija)
	if not detales.has(langelis):
		return
	var detale: Node2D = detales[langelis]
	if detale.get_meta("sukasi", false):
		return  # neleidžiam sukti, kol dar sukasi
	detale.set_meta("sukasi", true)
	var judesys := create_tween()
	judesys.tween_property(detale, "rotation_degrees",
		detale.rotation_degrees + 90.0, 0.15) \
		.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	judesys.finished.connect(func() -> void:
		detale.rotation_degrees = posmod(roundi(detale.rotation_degrees), 360)
		detale.set_meta("sukasi", false)
		_atnaujinti_progresa()
		_patikrinti_laimejima())


# Jei visos detalės teisingu kampu — laimėta.
func _patikrinti_laimejima() -> void:
	if _teisingu_kiekis() == detales.size():
		_laimeta()
