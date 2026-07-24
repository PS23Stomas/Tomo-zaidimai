# SLANKIOJANTI dėlionė (15-puzzle): visos detalės lentoje, viena vieta tuščia.
# Bakstelėjus detalę šalia tuščios vietos ji ten nuslysta — reikia stumdant
# atkurti paveikslėlį. Maišoma tikrais ėjimais, todėl visada išsprendžiama.
# Bendra dalis — zaidimo_baze.gd.
extends "res://scripts/zaidimo_baze.gd"

var plyteles := {}  # Vector2i langelis -> Node2D plytelė (tuščio langelio nėra)
var tuscias := Vector2i.ZERO  # tuščio langelio koordinatė
var juda := false  # ar šiuo metu vyksta slydimo animacija


# Sukuria plyteles (be paskutinės) ir sumaišo jas tikrais ėjimais.
func _paruosti_zaidima() -> void:
	var gabalo_px := saltinio_rect.size.x / tinklelis
	for y in tinklelis:
		for x in tinklelis:
			if x == tinklelis - 1 and y == tinklelis - 1:
				continue  # paskutinis langelis lieka tuščias
			var atlasas := AtlasTexture.new()
			atlasas.atlas = tekstura
			atlasas.region = Rect2(
				saltinio_rect.position + Vector2(x, y) * gabalo_px,
				Vector2(gabalo_px, gabalo_px))

			var vaizdas := Sprite2D.new()
			vaizdas.texture = atlasas
			vaizdas.scale = Vector2.ONE * ((langelio_dydis - 2.0) / gabalo_px)

			var plytele := Node2D.new()
			plytele.add_child(vaizdas)
			plytele.set_meta("indeksas", Vector2i(x, y))  # kur ji priklauso
			plytele.position = _langelio_centras(Vector2i(x, y))
			add_child(plytele)
			plyteles[Vector2i(x, y)] = plytele

	tuscias = Vector2i(tinklelis - 1, tinklelis - 1)
	_sumaisyti()


# Sumaišo lentą atlikdamas daug atsitiktinių teisėtų ėjimų
# (taip garantuojama, kad dėlionę tikrai įmanoma sudėti).
func _sumaisyti() -> void:
	var paskutinis := Vector2i(-9, -9)
	for i in 90 * tinklelis:
		var kaimynai: Array[Vector2i] = []
		for kryptis in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
			var langelis: Vector2i = tuscias + kryptis
			if plyteles.has(langelis) and langelis != paskutinis:
				kaimynai.append(langelis)
		var pasirinktas: Vector2i = kaimynai.pick_random()
		paskutinis = tuscias  # kad iškart nesugrįžtų atgal
		_perkelti(pasirinktas, false)
	# Jei per stebuklą sumaišius viskas vietoje — maišom dar kartą
	if _vietoje_kiekis() == plyteles.size():
		_sumaisyti()


# Perkelia plytelę iš langelio į tuščią vietą (su animacija arba be).
func _perkelti(langelis: Vector2i, su_animacija: bool) -> void:
	var plytele: Node2D = plyteles[langelis]
	plyteles.erase(langelis)
	plyteles[tuscias] = plytele
	var taikinys := _langelio_centras(tuscias)
	tuscias = langelis
	if su_animacija:
		juda = true
		var judesys := create_tween()
		judesys.tween_property(plytele, "position", taikinys, 0.1) \
			.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		judesys.finished.connect(func() -> void:
			juda = false
			_atnaujinti_progresa()
			_patikrinti_laimejima())
	else:
		plytele.position = taikinys


# Kiek plytelių jau stovi savo vietose.
func _progreso_tekstas() -> String:
	return "Vietoje: %d / %d" % [_vietoje_kiekis(), plyteles.size()]


# Suskaičiuoja savo vietose stovinčias plyteles.
func _vietoje_kiekis() -> int:
	var kiek := 0
	for langelis in plyteles:
		if plyteles[langelis].get_meta("indeksas") == langelis:
			kiek += 1
	return kiek


# Bakstelėjimas: plytelė šalia tuščios vietos nuslysta į ją.
func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch and event.pressed and not juda:
		var langelis := _langelis_pagal_poza(event.position)
		if plyteles.has(langelis) and (langelis - tuscias).length_squared() == 1:
			_perkelti(langelis, true)


# Jei visos plytelės vietose — įdedama trūkstama detalė ir laimima.
func _patikrinti_laimejima() -> void:
	if _vietoje_kiekis() < plyteles.size():
		return
	# Užpildom tuščią langelį trūkstama detale, kad matytųsi visas vaizdas
	var gabalo_px := saltinio_rect.size.x / tinklelis
	var atlasas := AtlasTexture.new()
	atlasas.atlas = tekstura
	atlasas.region = Rect2(
		saltinio_rect.position + Vector2(tuscias) * gabalo_px,
		Vector2(gabalo_px, gabalo_px))
	var vaizdas := Sprite2D.new()
	vaizdas.texture = atlasas
	vaizdas.scale = Vector2.ONE * (langelio_dydis / gabalo_px)
	vaizdas.position = _langelio_centras(tuscias)
	vaizdas.modulate.a = 0.0
	add_child(vaizdas)
	var pasirodymas := create_tween()
	pasirodymas.tween_property(vaizdas, "modulate:a", 1.0, 0.5)
	pasirodymas.finished.connect(_laimeta)
