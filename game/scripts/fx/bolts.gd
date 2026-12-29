extends RefCounted
## Kahramanın ışık mermisi ve canavarın göz ateşi: çizim, iz, namlu burgusu, sönüş. Hareketleri arsenal.gd ve brain.gd'dedir.

const Sprites := preload("res://game/scripts/fx/sprites.gd")
const TONES := {"fener": Color(1.0, 0.74, 0.36), "posta": Color(1.0, 0.72, 0.5), "toprak": Color(0.92, 0.86, 0.5), "safak": Color(1.0, 0.56, 0.2), "telek": Color(0.82, 0.86, 1.0), "buz": Color(0.66, 0.86, 1.0), "sarkac": Color(1.0, 0.8, 0.45)}
const EYE := Color(0.24, 1.0, 0.6) ## Canavar gözü (GDD 08).
const DANGER := Color(1.0, 0.42, 0.12)

var s: Node3D
var kind := "fener" ## Kuşanılan silahın mermisi (data/olay.json `mermi`).
var _last: Array[Dictionary] = []
var _eyes: Array[Dictionary] = []
var _fired := 0
var _beam := OmniLight3D.new() ## Öndeki merminin gerçek ışığı.

func start() -> void:
	_beam.omni_range = 4.6
	_beam.visible = false
	s.add_child(_beam)
	_fired = s.main.arsenal_view.arsenal.fired

func enter() -> void:
	_last.clear()
	_eyes.clear()
	_beam.visible = false

func tone() -> Color:
	return TONES[kind]

## Darbenin geldiği yer: yakındaki mermi, yoksa kahraman.
func came_from(at: Vector3) -> Vector3:
	for shot: Dictionary in s.main.arsenal_view.arsenal.shots:
		if Vector2(shot["pos"].x - at.x, shot["pos"].z - at.z).length() < 1.8:
			return at - (shot["vel"] as Vector3)
	return s.hero()

func tick(_delta: float) -> void:
	if not s.field():
		_beam.visible = false
		return
	var gear: Dictionary = s.main.inventory.equipped.get("silah", {})
	var arsenal: RefCounted = s.main.arsenal_view.arsenal
	kind = s.cfg["mermi"].get(gear.get("item", ""), s.cfg["mermi"].get(arsenal.levels.keys()[0], "fener"))
	if arsenal.fired != _fired:
		_fired = arsenal.fired
		if arsenal.swings.pending.is_empty(): # Savuranın namlusu yok (skills/view_frost.gd).
			_muzzle()
	var shots: Array[Dictionary] = arsenal.shots
	for old in _last:
		if old["left"] <= 0.0:
			s.parts["hits"].fizzle(_spot(old), (old["vel"] as Vector3).normalized())
	_last = shots.duplicate()
	_beam.visible = not shots.is_empty()
	for shot in shots:
		_draw(shot)
	if _beam.visible:
		_beam.position = _spot(shots[-1]) + Vector3(0, 0.35, 0)
		_beam.light_color = tone()
		_beam.light_energy = 2.0 + 0.3 * sin(s.sprites.clock * 40.0)
	_eye_fire()

## Mermi göğüsten çıkar ama fenerden doğar: ilk adımda aradaki kayma erir.
func _spot(shot: Dictionary) -> Vector3:
	var at: Vector3 = shot["pos"]
	if not shot.has("cikis"):
		shot["cikis"] = at
		shot["kayma"] = s.main.player.get_node("Model").muzzle_at() - at
		shot["iz"] = at
		shot["tohum"] = s.rng.randf() * TAU
	return at + (shot["kayma"] as Vector3) * maxf(1.0 - at.distance_to(shot["cikis"]) / 2.4, 0.0)

func _muzzle() -> void:
	var out: Sprites = s.sprites
	var at: Vector3 = s.main.player.get_node("Model").muzzle_at()
	var way := Vector3(s.main.player.facing.x, 0, s.main.player.facing.y)
	out.fly(Sprites.SWIRL, Sprites.FACE, at, way * 0.8, 0.26, 0.35, 1.15, Color(tone(), 0.95), 1.0, 0.0, 0.0, 13.0)
	out.fly(Sprites.FLASH, Sprites.FACE, at, Vector3.ZERO, 0.1, 0.5, 1.0, Color(tone(), 0.8), 1.0)
	out.burst(Sprites.SPARK, Sprites.STREAK, at, 3, 3.4, 0.3, 0.26, Color(tone(), 1.0), 1.0, 7.0, way)
	s.lamp_boost = 1.0
	s.say("ates")

func _draw(shot: Dictionary) -> void:
	if kind == "sarkac": # Ağırlığı ve izini skills/view_clock_live.gd çizer.
		return
	var out: Sprites = s.sprites
	var at := _spot(shot)
	var way: Vector3 = shot["vel"]
	var beat: float = sin(out.clock * 26.0 + shot["tohum"])
	var cell := Sprites.BOLT if beat > 0.0 else Sprites.BOLT_B
	if kind == "telek": # Rüzgâr Horozu ağır telek savurur: ışık değil, kendi ekseninde dönen tüy.
		cell = Sprites.FEATHER
	out.now(cell, Sprites.STREAK, at - way.normalized() * 0.28, 1.25 + 0.1 * beat, 1.25 + 0.1 * beat, Color(tone(), 1.25), 1.0, 0.0, way)
	out.now(Sprites.GLOW, Sprites.FACE, at, 1.15, 1.15, Color(tone(), 0.34), 1.0)
	out.now(Sprites.GLOW, Sprites.FLAT, Vector3(at.x, 0.12, at.z), 1.9, 1.9, Color(tone(), 0.24), 1.0) # Yere vuran ışığı.
	if at.distance_to(shot["iz"]) < 0.55:
		return
	var back: Vector3 = way.normalized() * 0.01
	out.fly(Sprites.TRAIL, Sprites.STREAK, ((shot["iz"] as Vector3) + at) * 0.5, back, 0.26, 0.95, 0.7, Color(tone(), 0.7), 1.0)
	shot["iz"] = at
	match kind:
		"posta": # Son Teslimat'ın ışığı ardından zarf kırpığı döker.
			out.fly(Sprites.LETTER if s.rng.randf() < 0.5 else Sprites.ENVELOPE, Sprites.TUMBLE, at, way * 0.12 + Vector3(0, 0.8, 0), 1.8, 0.16, 0.16, Color.WHITE, 0.0, 4.0, 1.5, 7.0)
		"telek":
			out.fly(Sprites.FEATHER, Sprites.TUMBLE, at, way * 0.1 + Vector3(0, 0.5, 0), 1.4, 0.2, 0.16, Color(0.8, 0.8, 0.88), 0.0, 1.6, 1.8, 4.0)
		"safak": # Sabahtan kopan kor: ardında sönmeden süzülür.
			out.fly(Sprites.PETAL, Sprites.FACE, at, way * 0.08 + Vector3(s.rng.randf_range(-0.4, 0.4), s.rng.randf_range(0.2, 0.8), 0), 0.8, 0.2, 0.06, Color(tone(), 1.0), 1.0, -0.4, 1.0, 3.0)
		"toprak": # Bekçinin Küreği'nden mezar toprağı dökülür.
			out.fly(Sprites.CLOD, Sprites.TUMBLE, at, way * 0.1 + Vector3(0, 0.6, 0), 1.6, 0.13, 0.13, Color.WHITE, 0.0, 9.0, 1.0, 7.0)
		_:
			out.fly(Sprites.SPARK, Sprites.FACE, at, way * 0.1 + Vector3(s.rng.randf_range(-0.4, 0.4), s.rng.randf_range(0.1, 0.7), 0), 0.6, 0.17, 0.05, Color(tone(), 0.9), 1.0, 2.0, 1.0, 5.0)

## Canavarın göz ateşi: içinde gözbebeği olan yeşil alev; dışını tehlikenin turuncusu yalar.
func _eye_fire() -> void:
	var out: Sprites = s.sprites
	var swarm: RefCounted = s.main.swarm_view.swarm
	for old in _eyes:
		if not swarm.shots.any(func(x: Dictionary) -> bool: return is_same(x, old)):
			_eye_out(old)
	for shot: Dictionary in swarm.shots:
		if shot.get("cizim", "") != "": # Mektup, sayfa, kelime: enemies/act2_view.gd çizer.
			continue
		if not shot.has("iz"):
			shot["iz"] = shot["pos"]
			shot["tohum"] = s.rng.randf() * TAU
			out.fly(Sprites.FLASH, Sprites.FACE, shot["pos"], Vector3.ZERO, 0.16, 0.4, 1.1, Color(EYE, 0.8), 1.0)
			if s.seen(shot["pos"], 11.0):
				s.say("goz_atesi")
		var way: Vector3 = shot["dir"]
		var side := way.cross(Vector3.UP) * sin(out.clock * 7.0 + shot["tohum"]) * 0.09 # Süzülür gibi salınır.
		var at: Vector3 = shot["pos"] + side
		var beat := sin(out.clock * 19.0 + shot["tohum"])
		out.now(Sprites.TRAIL, Sprites.STREAK, at - way * 0.6, 1.9, 1.9, Color(DANGER, 0.8), 1.0, 0.0, way)
		out.now(Sprites.GLOW, Sprites.FACE, at, 1.5, 1.5, Color(DANGER, 0.2), 1.0)
		out.now(Sprites.WISP if beat > 0.0 else Sprites.WISP_B, Sprites.STREAK, at - way * 0.25, 1.6, 1.6, Color(EYE, 0.95), 1.0, 0.0, way)
		out.now(Sprites.GLOW, Sprites.FLAT, Vector3(at.x, 0.12, at.z), 1.5, 1.5, Color(DANGER, 0.32), 1.0)
		if at.distance_to(shot["iz"]) > 0.7:
			shot["iz"] = at
			out.fly(Sprites.TONGUE, Sprites.FACE, at, Vector3(0, 0.5, 0), 0.5, 0.42, 0.1, Color(EYE.lerp(DANGER, s.rng.randf()), 0.75), 1.0, 0.0, 0.5, 0.0, s.rng.randf_range(-0.5, 0.5))
	_eyes = swarm.shots.duplicate()

func _eye_out(shot: Dictionary) -> void:
	var out: Sprites = s.sprites
	var at: Vector3 = shot["pos"]
	if not s.seen(at):
		return
	if shot.get("cizim", "") != "":
		out.burst(Sprites.LETTER, Sprites.TUMBLE, at, 1, 1.8, 2.0, 0.2, Color.WHITE, 0.0, 4.0, shot["dir"], 1.4)
		out.burst(Sprites.SPARK, Sprites.FACE, at, 3, 2.0, 0.5, 0.22, Color(DANGER, 1.0), 1.0, 3.0)
		return
	out.fly(Sprites.FLASH, Sprites.FACE, at, Vector3.ZERO, 0.16, 0.6, 1.3, Color(DANGER, 0.9), 1.0)
	out.burst(Sprites.TONGUE, Sprites.FACE, at, 3, 1.4, 0.5, 0.4, Color(EYE, 0.8), 1.0, -1.0, shot["dir"])
	out.mark(Sprites.FROST, at, 0.8, 3.0, Color(EYE, 0.35), s.rng.randf() * TAU, 1.0)
	s.say("goz_atesi_carpar")
