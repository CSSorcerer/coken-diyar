extends "res://game/scripts/map/mechanics/kind.gd"
## Kül yağmuru (GDD 17): baca öksürür, yakılan mektupların külü beş saniye iner. Görüş daralır ama ateşli canavarın koru külün içinden parlar: kör eden, ele de verir.
## Hazırlık: baca öksürür, iri taneler. An: kül iner, uzak silinir. Çevre: fenerler kızarır. İz: yerde kül tabakası; üstünde herkesin adımı kalır. Ses: boğuk hışırtı.

const EMBER := Color(1.0, 0.45, 0.12)
const Footprints := preload("res://game/scripts/fx/footprints.gd")
const SOLES := {"curuf": Footprints.BARE, "memur": Footprints.BARE, "katip": Footprints.BARE, "saniye": Footprints.CLAW, "imzasiz": Footprints.SHOE} ## Külde izi buradan çıkan bedenler (olay.json beden).
const OWN := ["hamal", "tazi", "sahte_fener"] ## Kendi adımı zaten kabartmalı iz bırakan (fx/deaths_act4.gd).
const RED := Color(1.0, 0.30, 0.10)

var thick := 0.0 ## 0 açık, 1 kül içinde.
var _wait := 0.0
var _left := 0.0
var _settled := 0.0 ## Yerdeki külün kalan ömrü.
var _coughed := false
var _next := 0.0
var _touched := false
var _walked := {} ## Canavar beyni -> son izinin yeri.
var _foot := Vector3.INF
var _side := 1.0
var _patch := 0.0
var _flakes: CPUParticles3D ## İnen kül: yağarken tek ek çizim.

func place() -> void:
	_wait = rng.randf_range(cfg["aralik"][0], cfg["aralik"][1])

func falling() -> bool:
	return _left > 0.0

func affects(_at: Vector3) -> Dictionary:
	return {"gorus": lerpf(1.0, float(cfg["gorus"]), thick)} if thick > 0.05 else {}

func clear() -> void:
	left()
	if _flakes:
		_flakes.free()
		_flakes = null

## Yumuşak kenarlı kül tanesi yağmuru; ulağı izler.
func _snow() -> CPUParticles3D:
	var out := CPUParticles3D.new()
	var disc := Gradient.new()
	disc.set_color(0, Color.WHITE)
	disc.set_color(1, Color(1, 1, 1, 0))
	disc.set_offset(0, 0.55)
	var soft := GradientTexture2D.new()
	soft.gradient = disc
	soft.fill = GradientTexture2D.FILL_RADIAL
	soft.fill_from = Vector2(0.5, 0.5)
	soft.fill_to = Vector2(1.0, 0.5)
	soft.width = 32
	soft.height = 32
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	mat.vertex_color_use_as_albedo = true
	mat.albedo_texture = soft
	var quad := QuadMesh.new()
	quad.size = Vector2(0.17, 0.10)
	quad.material = mat
	out.mesh = quad
	out.amount = 460
	out.lifetime = 2.6
	out.emitting = false
	out.local_coords = false
	out.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	out.emission_box_extents = Vector3(11, 0.6, 8)
	out.direction = Vector3(-0.25, -1, 0.05)
	out.spread = 14.0
	out.gravity = Vector3.ZERO
	out.initial_velocity_min = 1.5
	out.initial_velocity_max = 2.6
	out.angular_velocity_min = -90.0
	out.angular_velocity_max = 90.0
	out.scale_amount_min = 0.5
	out.scale_amount_max = 1.7
	var tones := Gradient.new()
	tones.set_color(0, Color(0.13, 0.11, 0.11, 0.95))
	tones.set_color(1, Color(0.40, 0.33, 0.30, 0.95))
	out.color_initial_ramp = tones
	return out

func left() -> void:
	thick = 0.0
	_left = 0.0
	_settled = 0.0
	_dim()

func tick(delta: float) -> void:
	if not land.active():
		return
	var hero: Vector3 = land.player.position
	if _left > 0.0:
		_left -= delta
		_settled = cfg["kalma"]
		if _left <= 0.0:
			_wait = rng.randf_range(cfg["aralik"][0], cfg["aralik"][1])
			_coughed = false
	else:
		_wait -= delta
		_settled = maxf(_settled - delta, 0.0)
		if not _coughed and _wait <= float(cfg["uyari"]):
			_coughed = true
			land.say("baca_oksurur", hero + Vector3(0, 0, -12))
			var s: Node3D = land.stage()
			if s:
				s.shaken.emit(0.10)
		if _wait <= 0.0:
			_left = cfg["sure"]
			land.say("kul_iner", hero)
			land.did.emit("kul_yagmuru", hero, {"sure": _left})
	var goal := 1.0 if _left > 0.6 else 0.0
	thick = move_toward(thick, goal, delta * (0.9 if goal > thick else 0.45))
	_dim()

## Sis yaklaşır, ulağın feneri kısalır, yol fenerleri kızarır. Bitince her şey bölgenin kendi sayılarına döner.
func _dim() -> void:
	if land.main == null or land.room.painted == null or (thick <= 0.0 and not _touched):
		return
	_touched = thick > 0.0
	var theme: Dictionary = land.room.painted.theme
	var see := lerpf(1.0, float(cfg["gorus"]), thick)
	var env: Environment = (land.main.get_node("Ortam") as WorldEnvironment).environment
	var fog: Dictionary = theme["sis"]
	env.fog_depth_begin = float(fog["bas"]) * lerpf(1.0, 0.62, thick)
	env.fog_depth_end = float(fog["son"]) * see
	env.fog_light_color = Color(fog["renk"] as String).lerp(Color(0.13, 0.095, 0.09), thick)
	var s: Node3D = land.stage()
	if s and s.lamp:
		s.lamp.omni_range = 8.5 * see
	for lamp: Dictionary in land.room.painted.lanterns:
		if thick > 0.0:
			lamp["renk"] = Color(theme["fener"]["renk"] as String).lerp(RED, thick)
			if lamp["acik"]:
				lamp["guc"] = lerpf(1.0, 0.62 + 0.12 * sin(_left * 9.0 + lamp["yer"].x), thick)
		else:
			lamp.erase("renk")
			if lamp["acik"]:
				lamp["guc"] = 1.0

## Yakıcı mı: külün içinden parlayacak olan.
static func burns(def: Dictionary) -> bool:
	return def.get("tur", "") == "ates" or def.get("hasar_turu", "") == "ates" or (def.get("etki", {}) as Dictionary).has("yanik") or (def.get("mermi", {}) as Dictionary).get("tur", "") == "ates" or def.has("iz_birak")

func draw(s: Node3D, delta: float) -> void:
	var hero: Vector3 = land.player.position
	if _left > 0.0 or (_coughed and _wait > 0.0):
		if _flakes == null:
			_flakes = _snow()
			land.add_child(_flakes)
		_flakes.emitting = _left > 0.0
		_flakes.position = hero + Vector3(0.8, 5.2, -1.5)
		_next -= delta
		if _next <= 0.0:
			_next = float(cfg["tane"]) * (1.0 if _left > 0.0 else 2.0)
			var from := hero + Vector3(rng.randf_range(-8.0, 8.0), rng.randf_range(3.2, 5.5), rng.randf_range(-7.0, 4.0))
			var sway := Vector3(rng.randf_range(-0.5, 0.2), -rng.randf_range(1.2, 2.0), rng.randf_range(-0.2, 0.2))
			if rng.randf() < 0.6: # Hâlâ yanan bir köşe.
				s.sprites.fly(Sprites.SPARK, Sprites.FACE, from, sway, 2.4, 0.16, 0.05, EMBER, 1.0)
			else: # Yarısı okunan kâğıt.
				s.sprites.fly(Sprites.LETTER, Sprites.TUMBLE, from, sway * 0.7, 2.8, 0.26, 0.16, Color(0.42, 0.34, 0.28), 0.12, 0.0, 0.6, 3.0)
		if rng.randf() < 0.2:
			s.sprites.fly(Sprites.MIST + rng.randi_range(0, 1), Sprites.FACE, hero + Vector3(rng.randf_range(-9, 9), rng.randf_range(0.6, 2.4), rng.randf_range(-7, 4)), Vector3(-0.5, -0.25, 0), 2.6, 2.4, 4.2, Color(0.36, 0.31, 0.31, 0.5), 0.3)
	elif _flakes:
		_flakes.emitting = false
	if _left > 0.0:
		_patch -= delta
		if _patch <= 0.0: # Kül tabakası: yer yer birikir, sonra adımlar açar.
			_patch = 0.35
			var spot := hero + Vector3(rng.randf_range(-7, 7), 0, rng.randf_range(-6, 4))
			if s.standing(spot):
				s.sprites.mark(Sprites.MIST, spot, rng.randf_range(1.8, 3.0), float(cfg["kalma"]) + 6.0, Color(0.46, 0.42, 0.43, 0.7), rng.randf() * TAU, 0.18)
	if thick > 0.15:
		for i: int in land.swarm.count():
			if land.swarm.awake[i] and burns(land.swarm.defs[land.swarm.kind[i]]) and s.seen(land.swarm.pos[i], 15.0):
				s.sprites.now(Sprites.GLOW, Sprites.FACE, land.swarm.pos[i] + Vector3(0, 0.9, 0), 2.0 + 0.15 * sin(_left * 12.0 + i), 0.0, Color(EMBER, 0.6 * thick), 1.0)
	if _settled > 0.0:
		_prints(s, hero)

func _prints(s: Node3D, hero: Vector3) -> void:
	if Footprints.Graphics.level("iz") == 0:
		return
	var stride_: float = cfg["adim"]
	var deep: bool = s.sprites.prints.on() # Kabartmalı izde ulağın adımını zaten steps.gd basar.
	if not deep and (_foot == Vector3.INF or land.flat(_foot, hero) > stride_):
		if _foot != Vector3.INF:
			_print(s, hero, hero - _foot, 0.34, -1)
		_foot = hero
	elif deep:
		_foot = Vector3.INF
	for i: int in land.swarm.count():
		if not land.swarm.awake[i] or land.swarm.defs[land.swarm.kind[i]].has("ucar") or not s.seen(land.swarm.pos[i], 9.0):
			continue
		var who: int = (land.swarm.mind[i] as Dictionary).get("iz_no", -1)
		if who < 0:
			who = _walked.size()
			land.swarm.mind[i]["iz_no"] = who
		var last: Vector3 = _walked.get(who, land.swarm.pos[i])
		if land.flat(last, land.swarm.pos[i]) > stride_ * 1.3:
			var body: String = s.cfg["beden"].get(land.swarm.kind[i], "")
			if not deep or not body in OWN:
				_print(s, land.swarm.pos[i], land.swarm.pos[i] - last, 0.3, SOLES.get(body, Footprints.BARE) if deep else -1)
			_walked[who] = land.swarm.pos[i]
		elif not _walked.has(who):
			_walked[who] = last

## `sole`: kabartmalı taban; -1: eski düz leke.
func _print(s: Node3D, at: Vector3, way: Vector3, size: float, sole: int) -> void:
	_side = -_side
	var out := way.normalized().cross(Vector3.UP) * 0.13 * _side
	if not s.standing(at):
		return
	var yaw := atan2(way.x, -way.z)
	if sole < 0:
		s.sprites.mark(Sprites.SOLE, at + out, size, _settled + 4.0, Color(0.02, 0.018, 0.02, 0.75), yaw)
		return
	s.sprites.prints.side = _side
	s.sprites.prints.stamp(sole, at + out, size * 1.5, yaw, 1.0, _settled + 4.0)
