extends RefCounted
## Yürüme (GDD 15): adım koşu klibine uyar, zemine göre toz, su halkası, saman ya da ot kalkar; iz yerde kalır ve solar.
## Canavarın adımı da türünü anlatır: Toslayan yeri titretir, Gözcü değmeden soğuk bırakır, Tümsek tırnağıyla çizer.

const Sprites := preload("res://game/scripts/fx/sprites.gd")
const Act4 := preload("res://game/scripts/fx/deaths_act4.gd") ## `kit`: gövdenin perdesi.
const Footprints := preload("res://game/scripts/fx/footprints.gd")
const HEFT := {"CHR_002": 0.6, "CHR_003": 1.35, "CHR_004": 0.9} ## Ağır olan derin basar.
const CONTACTS := [0.3, 0.8] ## Koşu klibinde ayağın yere bastığı anlar (0-1).
const BEATS := {"kabuk": 4, "plaka": 2, "kefen": 1, "mezar": 2, "toprak": 2, "yas": 1, "kagit": 1} ## Koşu klibinde kaç basış.

var s: Node3D
var _rig: Node3D
var _phase := 0.0
var _foot := 1.0
var _still := 0.0
var _print := Sprites.SOLE ## Tavuk Büyücüsü üç parmaklı iz bırakır.
var _wet := 0.0 ## Islak basınca sonraki adımlar da ıslak iz bırakır.

func start() -> void:
	_rig = s.main.player.get_node("Model")
	if _rig.body_word("iz") == "pence":
		_print = Sprites.CLAW

	s.sprites.prints.hero_sole = Footprints.SOLES.get(s.main.class_id, Footprints.BOOT)

func enter() -> void:
	_wet = 0.0
	s.sprites.prints.enter(s.ground().painted.look)

func tick(delta: float) -> void:
	s.sprites.walking = true
	_walk(delta)
	if s.field():
		_monsters()
	s.sprites.walking = false

## Kahramanın izi: ayara göre kabartmalı taban ya da düz leke. `wet`: ıslak basış.
func _press(at: Vector3, yaw: float, life: float, color: Color, wet := 0.0) -> void:
	var prints: Footprints = s.sprites.prints
	if not prints.on():
		s.sprites.mark(_print, at, 0.5, life, color, yaw)
		return
	prints.side = _foot
	prints.wet = wet
	prints.stamp(prints.hero_sole, at, 0.56, yaw + 0.09 * _foot, HEFT.get(s.main.class_id, 1.0) * (0.55 if wet > 0.0 else 1.0), life if wet > 0.0 else 0.0)
	prints.wet = 0.0

func surface(at: Vector3) -> String:
	return s.cfg["yurume"]["zemin"].get(s.ground().painted.look, "tas")

## Mahzende yerin yarısı ıslaktır: aynı yer hep ıslaktır.
func _puddle(at: Vector3) -> bool:
	return sin(at.x * 0.83 + 2.0) + sin(at.z * 0.71 + at.x * 0.4) > 0.35

func _walk(delta: float) -> void:
	var anim: AnimationPlayer = _rig.anim
	if not anim.current_animation in ["run", "run_attack"]:
		_phase = 0.0
		_still += delta
		return
	if _still > 0.25: # Duruştan kalkış: ayağın ittiği toz arkada kalır.
		s.puff(s.hero() - _way() * 0.3, 2, 0.5, 0.3)
	_still = 0.0
	var now := anim.current_animation_position / anim.current_animation_length
	for contact: float in CONTACTS:
		if (_phase < contact and now >= contact) or (now < _phase and (contact > _phase or contact <= now)):
			_foot = -1.0 if contact < 0.5 else 1.0
			_step()
	_phase = now

func _way() -> Vector3:
	return Vector3(s.main.player.facing.x, 0, s.main.player.facing.y)

func _step() -> void:
	var way := _way()
	var at: Vector3 = s.hero() + way.cross(Vector3.UP) * 0.13 * -_foot + way * 0.12
	if not s.standing(at) or s.main.player.is_dashing():
		return
	var yaw := atan2(way.x, -way.z)
	var life: float = s.cfg["yurume"]["iz_omru"]
	var out: Sprites = s.sprites
	match surface(at):
		"islak":
			if _puddle(at):
				_wet = 5.0
				out.mark(Sprites.MIST, at, 1.3, 5.0, Color(0.0, 0.05, 0.06, 0.75), out.rng.randf() * TAU) # Sıçrayan su taşı koyultur.
				out.mark(Sprites.RIPPLE, at, 0.35, 1.1, Color(0.75, 1.0, 1.0, 1.0), out.rng.randf() * TAU, 1.0, 3.6)
				out.burst(Sprites.DROP, Sprites.FACE, at, 3, 1.6, 0.4, 0.1, Color(0.6, 0.9, 0.95, 0.8), 0.6, 9.0, -way * 0.5)
				s.say("adim_islak")
				return
			s.say("adim_tas")
			if _wet > 0.0:
				_wet -= 1.0
				_press(at, yaw, life * 0.6, Color(0.01, 0.05, 0.06, 0.18 * _wet), 0.2 * _wet)
				return
			s.puff(at, 1, 0.3, 0.2)
		"saman":
			_press(at, yaw, life, Color(0.1, 0.06, 0.03, 0.75))
			s.puff(at, 2, 0.45, 0.38, Color.TRANSPARENT, -way * 0.4)
			if out.rng.randf() < 0.4:
				out.fly(Sprites.STRAW, Sprites.TUMBLE, at, -way * 0.8 + Vector3(out.rng.randf_range(-0.5, 0.5), 1.3, 0), 2.6, 0.2, 0.2, Color.WHITE, 0.0, 7.0, 1.0, 6.0)
			s.say("adim_saman")
		_:
			_press(at, yaw, life, Color(0.02, 0.025, 0.04, 0.8))
			s.puff(at, 2, 0.45, 0.42, Color.TRANSPARENT, -way * 0.5)
			var green: bool = float(s.ground().painted.theme["ot"]["oran"]) > 0.0
			if green and out.rng.randf() < 0.18: # Basılan ot kopar.
				out.fly(Sprites.LEAF_B, Sprites.TUMBLE, at, -way * 0.7 + Vector3(0, 1.5, 0), 2.0, 0.16, 0.16, Color(0.6, 0.85, 0.7), 0.0, 5.0, 1.4, 5.0)
				s.say("adim_ot")
			else:
				s.say("adim_tas")

func _monsters() -> void:
	var swarm: RefCounted = s.main.swarm_view.swarm
	var far: float = s.cfg["yurume"]["canavar_uzaklik"]
	for i: int in swarm.count():
		var d: Dictionary = swarm.look[i]
		if not d.has("size") or swarm.falling[i] > 0.0 or not d["clip"] in ["run", "charge", "crawl"] or not s.seen(swarm.pos[i], far):
			continue
		var body: String = s.cfg["beden"].get(swarm.kind[i], "kabuk")
		var clip: float = {"kabuk": 0.5, "kefen": 1.0, "plaka": 0.4 if d["clip"] == "charge" else 0.8, "mezar": 1.2, "mantar": 0.5, "kutuk": 0.45 if d["clip"] == "charge" else 2.2, "tuy": 0.43, "komur_vagonu": 0.4 if d["clip"] == "charge" else 1.3, "madenci": 0.8, "yutan": 0.56, "kus_kafesi": 0.9, "ocak_ati": 0.6}.get(body, 1.0)
		var beat := int(d["t"] / clip * BEATS.get(body, 2))
		if beat == d.get("adim", -1):
			continue
		d["adim"] = beat
		_track(body, swarm.pos[i], Vector3(sin(d["face"]), 0, cos(d["face"])), beat, d["clip"] == "charge", d["size"])

func _track(body: String, at: Vector3, way: Vector3, beat: int, rush: bool, size: float) -> void:
	var out: Sprites = s.sprites
	var side := way.cross(Vector3.UP) * (0.24 if beat % 2 == 0 else -0.24) * size
	var yaw := atan2(way.x, -way.z)
	match body:
		"kabuk":
			if beat % 4 == 0 and out.rng.randf() < 0.6:
				out.mark(Sprites.CLAW, at + side, 0.34 * size, 4.5, Color(0.02, 0.02, 0.03, 0.5), yaw + out.rng.randf_range(-0.4, 0.4))
				s.say("adim_tumsek")
		"plaka":
			out.mark(Sprites.HOOF, at + side, 0.42 * size, 6.0, Color(0.02, 0.02, 0.03, 0.55), yaw)
			s.puff(at + side, 2 if rush else 1, 0.7 if rush else 0.4, 0.42 if rush else 0.25, Color.TRANSPARENT, -way * 0.6)
			if s.wreck.alive: # Ağırlığı yerdeki taşı zıplatır.
				s.wreck.debris.rattle(s.wreck.debris._index(at))
				if rush or beat % 4 == 0:
					s.wreck.debris.launch(at + side + Vector3(0, 0.1, 0), Vector3(out.rng.randf_range(-1, 1), 1.8, out.rng.randf_range(-1, 1)) - way, 0.45)
			if s.seen(at, 6.0):
				s.say("adim_toslayan")
		"kefen": # Yere değmez: geçtiği yerde kırağı ve soğuk buğu kalır.
			out.mark(Sprites.FROST, at, 0.7 * size, 4.0, Color(0.35, 0.75, 0.7, 0.24), out.rng.randf() * TAU, 1.0, 1.3)
			out.fly(Sprites.MIST, Sprites.FACE, at + Vector3(0, 0.25, 0), -way * 0.4, 1.4, 0.5, 1.2, Color(0.5, 0.85, 0.8, 0.2), 0.0, 0.0, 1.0, 0.4)
		"toprak": # Geri Dönen bastığı yere mezarının toprağını bırakır.
			out.mark(Sprites.SOLE, at + side, 0.34 * size, 5.0, Color(0.08, 0.05, 0.03, 0.5), yaw)
			if beat % 4 == 0:
				out.burst(Sprites.CLOD, Sprites.TUMBLE, at + side, 1, 1.0, 0.9, 0.12, Color.WHITE, 0.0, 12.0)
		"yas": # Mumları damlar: geçtiği yol mumla işaretlidir.
			out.mark(Sprites.RIPPLE, at + side, 0.2 * size, 9.0, Color(0.95, 0.88, 0.72, 0.6), yaw)
		"kagit": # Uçar; ardından kırpıntı süzülür.
			if out.rng.randf() < 0.4:
				out.burst(Sprites.LETTER, Sprites.TUMBLE, at + Vector3(0, 1.0, 0), 1, 0.5, 0.2, 0.12, Color(1.0, 0.94, 0.8), 0.0, 1.4, -way, 1.8)
		"mezar":
			out.mark(Sprites.CRACK, at + side * 2.0, 1.1, 7.0, Color(0.0, 0.0, 0.0, 0.6), out.rng.randf() * TAU)
			s.puff(at + side * 2.0, 3, 1.0, 0.4)
			out.burst(Sprites.CLOD, Sprites.TUMBLE, at + side * 2.0, 2, 2.4, 1.8, 0.22, Color.WHITE, 0.0, 12.0)
			s.shaken.emit(0.07)
			s.say("adim_toslayan")
		_:
			Act4.kit(body).track(s, body, at, side, yaw, beat, rush, size)
