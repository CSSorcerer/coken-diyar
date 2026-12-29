extends RefCounted
## Son arenanın camdan kadranı (MAP_021, kadran.gdshader): on iki rakam, iki kol, altında dönen çarklar. Boss bütün kadranı buradan yönetir:
## `put("akrep", radyan)`, `put("yanan", 0-12)`, `put("isik", 0-1)`, `put("uyari", yay)` (akrebin önü), `put("uyari_y", yay)` (yelkovanın önü), `put("kirik", 0-1)`; `pace` çarkların hızıdır (0: zaman durdu).

const Models := preload("res://game/scripts/map/models.gd")
const Settings := preload("res://game/scripts/core/settings.gd")
const SIZE := 13.55 ## Kadranın yarıçapı (m); dışı pirinç kasnak.
const START := {"isik": 0.25, "yanan": 0.0, "akrep": -0.0087, "yelkovan": -0.1047, "uyari": 0.0, "uyari_y": 0.0, "kirik": 0.0} ## On ikiye bir var.

static var pace := 1.0
static var _mat: ShaderMaterial
static var _clock := 0.0

## Kadran karolarını bölgenin çizimine kendi malzemesiyle tanıtır ve baştaki hâline getirir.
static func ready_floor(layers: Node3D) -> void:
	if _mat == null:
		_mat = ShaderMaterial.new()
		_mat.shader = load("res://game/shaders/kadran.gdshader")
	_mat.set_shader_parameter("ince", 1.0 if Settings.quality() > 0 else 0.0)
	pace = 1.0
	for what: String in START:
		put(what, START[what])
	for n in 16:
		layers.define("kadran_%d" % n, Models.mesh("%s:kadran_%d" % [layers.kit, n]), _mat)

static func put(what: String, value: float) -> void:
	if _mat:
		_mat.set_shader_parameter(what, value)

static func read(what: String) -> float:
	return float(_mat.get_shader_parameter(what)) if _mat else float(START[what])

## Çarklar saniyede bir diş atar: çabuk döner, durur, yine döner.
static func tick(delta: float) -> void:
	if _mat == null:
		return
	_clock += delta * pace
	var step := floorf(_clock)
	_mat.set_shader_parameter("an", step + smoothstep(0.0, 0.35, _clock - step))

## Rakamın dünyadaki yeri: 12 tepededir (-Z).
static func numeral_at(hour: int) -> Vector3:
	var a := TAU * hour / 12.0
	return Vector3(sin(a), 0, -cos(a)) * 11.35
