extends RefCounted
## Zorlukla gelen canavar özelliklerinin görüntüsü (GDD 15, 19). Kuralı değiştirmez: sürüyü okur, olay atlasıyla çizer (çizim çağrısı eklemez).
## Her özellik hareketsizken de tanınır: soğuk buğu, yerde küf, aynanın mührü, kırmızı ip, kısılan fener, geri dönen ibre, iki nüshayı bağlayan mürekkep.

const Sprites := preload("res://game/scripts/fx/sprites.gd")
const COLD := Color(0.5, 0.86, 1.0)
const MOULD := Color(0.55, 0.72, 0.22)
const SILVER := Color(0.86, 0.92, 1.0)
const RED := Color(0.86, 0.12, 0.1)
const BRASS := Color(0.95, 0.72, 0.36)
const INK := Color(0.36, 0.3, 0.85)
const NEAR := 15.0

var s: Node3D ## Olay sahnesi (stage.gd).
var swarm: RefCounted
var _dim: Array[Dictionary] = [] ## Kısılan fenerler: {"lamba", "eski"}.
var _look := 0.0

func start() -> void:
	swarm = s.main.swarm_view.swarm
	swarm.did.connect(_did)

func enter() -> void:
	_dim.clear()

func tick(delta: float) -> void:
	if not s.field():
		return
	_mould()
	_returned()
	for i: int in swarm.count():
		if swarm.traits[i].is_empty() or swarm.falling[i] > 0.0 or swarm.mind[i].has("gizli") or not s.seen(swarm.pos[i], NEAR):
			continue
		for gift: String in swarm.traits[i]:
			match gift:
				"buzlu": _breath(i, delta)
				"yansitan": _shell(i)
				"kalkanli": _strings(i)
				"golgeli": _soot(i, delta)
				"zamansiz": _hands(i)
				"ikiz": _bond(i)
	_look -= delta
	if _look <= 0.0:
		_look = 0.2
		_dim_lamps()

func _tall(i: int) -> float:
	return 0.75 * float(swarm.look[i].get("size", 1.25))

# --- Buz tutmuş: ayağında kırağı, omzundan dökülen buğu ---

func _breath(i: int, delta: float) -> void:
	var out: Sprites = s.sprites
	var at: Vector3 = swarm.pos[i]
	out.now(Sprites.FROST, Sprites.FLAT, at + Vector3(0, 0.1, 0), 1.9, 1.9, Color(COLD, 0.55), 1.0, float(i))
	if s.rng.randf() < delta * 9.0:
		out.fly(Sprites.MIST, Sprites.FACE, at + Vector3(s.rng.randf_range(-0.3, 0.3), _tall(i), 0), Vector3(s.rng.randf_range(-0.4, 0.4), -0.5, 0.2), 1.1, 0.35, 0.95, Color(COLD, 0.5), 1.0, 0.0, 1.0)
	if s.rng.randf() < delta * 4.0:
		out.fly(Sprites.GLASS, Sprites.TUMBLE, at + Vector3(0, _tall(i), 0), Vector3(s.rng.randf_range(-0.8, 0.8), 0.8, 0.4), 0.8, 0.12, 0.1, Color(0.8, 0.95, 1.0), 0.6, 8.0)

# --- Küflenmiş: her adımda büyüyen leke ---

func _mould() -> void:
	var out: Sprites = s.sprites
	var wide := float(swarm.Traits.rules()["kuf_yaricap"]) * 2.0
	for spot: Dictionary in swarm.Late.mould(swarm)["iz"]:
		var age: float = spot["tam"] - spot["left"]
		var full := clampf(age / 0.35, 0.0, 1.0) * clampf(spot["left"] / 0.8, 0.0, 1.0)
		out.now(Sprites.MIST_B, Sprites.FLAT, spot["pos"] + Vector3(0, 0.1, 0), wide * (0.9 + 0.7 * full), wide, Color(0.16, 0.2, 0.05, 0.85 * full), 0.0, spot["tohum"] * TAU)
		out.now(Sprites.MOSS, Sprites.FLAT, spot["pos"] + Vector3(0, 0.12, 0), wide * 1.0 * full, wide, Color(0.62, 0.6, 0.24, full), 0.25, spot["tohum"] * 17.0)
		if s.rng.randf() < 0.012:
			out.fly(Sprites.GLOW, Sprites.FACE, spot["pos"] + Vector3(s.rng.randf_range(-0.4, 0.4), 0.1, 0), Vector3(0, 0.7, 0), 1.2, 0.1, 0.24, Color(MOULD, 0.8), 1.0)

# --- Göndericiye iade: açıkken önünde dönen iade damgası ---

func _shell(i: int) -> void:
	var out: Sprites = s.sprites
	var m: Dictionary = swarm.mind[i]
	var at: Vector3 = swarm.pos[i] + Vector3(0, _tall(i), 0)
	var turn: float = out.clock * 2.4
	if m.has("ayna"):
		out.now(Sprites.RING, Sprites.FACE, at, 2.5, 2.5, Color(SILVER, 0.95), 1.0, turn)
		out.now(Sprites.RAYS, Sprites.FACE, at, 2.9, 2.9, Color(SILVER, 0.55), 1.0, -turn * 0.6)
		out.now(Sprites.GLOW, Sprites.FACE, at, 2.4, 2.4, Color(SILVER, 0.35), 1.0)
		out.now(Sprites.RING, Sprites.FLAT, swarm.pos[i] + Vector3(0, 0.12, 0), 2.4, 2.4, Color(SILVER, 0.8), 1.0, -turn)
	elif m.has("ayna_uyari"):
		var full := 1.0 - clampf(float(m["ayna_sn"]) / float(swarm.Traits.rules()["ayna_uyari_sn"]), 0.0, 1.0)
		out.now(Sprites.RING, Sprites.FACE, at, 4.2 - 1.8 * full, 1.0, Color(SILVER, 0.25 + 0.6 * full), 1.0, turn)
		out.now(Sprites.FLASH, Sprites.FACE, at, 0.5 + 0.7 * full, 1.0, Color(SILVER, full), 1.0)
	else: # Dinlenirken göğsünde soluk bir parıltı.
		out.now(Sprites.FLASH, Sprites.FACE, at, 0.42 + 0.1 * sin(out.clock * 5.0), 1.0, Color(SILVER, 0.6), 1.0)

## Geri dönen mermi: damgalı zarf.
func _returned() -> void:
	var out: Sprites = s.sprites
	for shot: Dictionary in swarm.shots:
		if shot.get("cizim", "") != "iade":
			continue
		var way: Vector3 = shot["dir"]
		out.now(Sprites.TRAIL, Sprites.STREAK, shot["pos"] - way * 0.6, 1.8, 1.8, Color(1.0, 0.42, 0.12, 0.85), 1.0, 0.0, way)
		out.now(Sprites.GLOW, Sprites.FACE, shot["pos"], 1.2, 1.2, Color(SILVER, 0.7), 1.0)
		out.now(Sprites.ENVELOPE, Sprites.FACE, shot["pos"], 0.62, 0.62, Color.WHITE, 0.7, out.clock * 9.0)

# --- Taahhütlü: öbeğine kırmızı iplerle bağlı ---

func _strings(i: int) -> void:
	var out: Sprites = s.sprites
	var from: Vector3 = swarm.pos[i] + Vector3(0, _tall(i), 0)
	var kin: Array[int] = swarm.Late.kin(swarm, i)
	if kin.is_empty():
		return
	out.now(Sprites.SIGIL, Sprites.FACE, from + Vector3(0, _tall(i) * 1.35, 0), 0.6, 0.6, Color(RED, 1.0), 1.0, sin(out.clock * 2.0) * 0.2)
	for j in kin:
		var to: Vector3 = swarm.pos[j] + Vector3(0, _tall(j) * 0.8, 0)
		var steps := clampi(ceili(from.distance_to(to) / 0.75), 1, 7)
		var before := from
		for n in range(1, steps + 1): # Gevşek ip: ortası sarkar, titrer.
			var t := float(n) / steps
			var spot := from.lerp(to, t) + Vector3(0, -sin(t * PI) * 0.42 + sin(out.clock * 6.0 + n + j) * 0.03, 0)
			var way := spot - before
			out.now(Sprites.STRING, Sprites.STREAK, (before + spot) * 0.5, way.length() * 1.25, 1.0, Color(0.95, 0.1, 0.08), 0.35, 0.0, way)
			out.now(Sprites.TRAIL, Sprites.STREAK, (before + spot) * 0.5, way.length() * 1.7, 1.0, Color(RED, 1.0), 1.0, 0.0, way)
			before = spot
		out.now(Sprites.RING, Sprites.FLAT, swarm.pos[j] + Vector3(0, 0.12, 0), 1.1, 1.1, Color(RED, 0.7), 1.0)

# --- Karartılmış: is dökülür, yakınındaki fenerler kısılır ---

func _soot(i: int, delta: float) -> void:
	var out: Sprites = s.sprites
	var at: Vector3 = swarm.pos[i]
	out.now(Sprites.MIST, Sprites.FLAT, at + Vector3(0, 0.11, 0), 5.2, 5.2, Color(0.0, 0.0, 0.02, 0.95), 0.0, out.clock * 0.3)
	if s.rng.randf() < delta * 14.0:
		out.fly(Sprites.MIST_B, Sprites.FACE, at + Vector3(s.rng.randf_range(-0.4, 0.4), 0.3, 0), Vector3(0, 0.9, 0), 1.3, 0.5, 1.2, Color(0.01, 0.01, 0.03, 0.75), 0.0)
	if s.rng.randf() < delta * 5.0: # Karalanmış satırlar dökülür.
		out.fly(Sprites.BOARD, Sprites.TUMBLE, at + Vector3(0, _tall(i) * 1.6, 0), Vector3(s.rng.randf_range(-0.9, 0.9), 0.6, 0.3), 1.4, 0.24, 0.2, Color(0.02, 0.02, 0.03), 0.0, 4.0, 1.0, 5.0)

func _dim_lamps() -> void:
	for row in _dim:
		if is_equal_approx(float(row["lamba"].get("guc", 1.0)), float(row["yeni"])): # Başkası yazdıysa onun sözü geçer.
			row["lamba"]["guc"] = row["eski"]
	_dim.clear()
	if swarm.world == null:
		return
	var rules: Dictionary = swarm.Traits.rules()
	for i: int in swarm.count():
		if not swarm.Late.hidden(swarm, i):
			continue
		for lamp: Dictionary in swarm.world.lights_within(swarm.pos[i], float(rules["golge_m"])):
			if not lamp.has("guc") or _dim.any(func(row: Dictionary) -> bool: return is_same(row["lamba"], lamp)):
				continue
			_dim.append({"lamba": lamp, "eski": lamp["guc"], "yeni": float(lamp["guc"]) * float(rules["golge_isik"])})
			lamp["guc"] = _dim[-1]["yeni"]

# --- Tarihsiz: ardında ters dönen akrep ve yelkovan ---

func _hands(i: int) -> void:
	var out: Sprites = s.sprites
	var at: Vector3 = swarm.pos[i] + Vector3(0, 0.12, 0)
	out.now(Sprites.RING, Sprites.FLAT, at, 3.3, 3.3, Color(BRASS, 1.0), 1.0)
	for row: Array in [[-2.6, 1.6], [-0.4, 1.15]]:
		var way := Vector3.RIGHT.rotated(Vector3.UP, out.clock * row[0] + i)
		out.now(Sprites.TRAIL, Sprites.STREAK, at + way * row[1] * 0.5, row[1] * 1.7, 1.0, Color(BRASS.lightened(0.3), 1.0), 1.0, 0.0, way)

# --- İki nüsha: aralarında ortak canın mürekkebi akar ---

func _bond(i: int) -> void:
	var out: Sprites = s.sprites
	var j: int = swarm.Late.twin_of(swarm, i)
	if j < 0 or j < i:
		return
	var from: Vector3 = swarm.pos[i] + Vector3(0, _tall(i), 0)
	var to: Vector3 = swarm.pos[j] + Vector3(0, _tall(j), 0)
	var steps := clampi(ceili(from.distance_to(to) / 0.55), 2, 9)
	for n in steps: # Mürekkep bir ondan öbürüne, bir geri akar.
		var t := fmod((n + out.clock * 1.6) / steps, 1.0)
		out.now(Sprites.RUNE + n % 2, Sprites.FACE, from.lerp(to, t) + Vector3(0, sin(t * PI) * 0.35, 0), 0.62, 0.62, Color(INK.lightened(0.5), sin(t * PI) + 0.25), 1.0, t * 3.0)
	for k: int in [i, j]:
		out.now(Sprites.SIGIL, Sprites.FLAT, swarm.pos[k] + Vector3(0, 0.12, 0), 2.7, 2.7, Color(INK.lightened(0.3), 1.0), 1.0, out.clock * (0.5 if k == i else -0.5))

# --- Olaylar ---

func _say(event: String, at: Vector3) -> void:
	s.main.get_node("/root/Audio").event(event, at)

func _did(what: String, at: Vector3, data: Dictionary) -> void:
	if not s.seen(at, 18.0):
		return
	var out: Sprites = s.sprites
	match what:
		"buz_kurulur": # Kırağı içe kapanır: içinde kalma.
			_say("buz_kurulur", at)
			out.mark(Sprites.FROST, at, data["yari"] * 2.2, data["sure"] + 0.3, Color(COLD, 0.8), 0.0, 1.0)
			for n in 10:
				var way := Vector3.RIGHT.rotated(Vector3.UP, TAU * n / 10.0)
				out.fly(Sprites.MIST, Sprites.FACE, at + way * data["yari"] + Vector3(0, 0.2, 0), way * -2.2, data["sure"], 0.4, 0.8, Color(COLD, 0.6), 1.0)
		"buz_halka":
			_say("buz_patlar", at)
			out.burst(Sprites.GLASS, Sprites.TUMBLE, at + Vector3(0, 0.2, 0), 14, 5.0, 1.1, 0.24, Color(0.78, 0.94, 1.0), 0.5, 11.0)
			out.mark(Sprites.PUFFRING, at, 1.2, 0.45, Color(COLD, 1.0), 0.0, 1.0, data["yari"] * 1.7)
			out.mark(Sprites.FROST, at, data["yari"] * 1.9, 5.0, Color(COLD, 0.6), 1.0, 0.6)
			s.flash(at + Vector3(0, 0.8, 0), COLD, 3.0, 0.4)
			s.shaken.emit(0.12)
		"kuf_birakir":
			_say("kuf", at)
		"kuf_basildi":
			_say("kuf_basildi", at)
			out.burst(Sprites.GLOW, Sprites.FACE, at + Vector3(0, 0.1, 0), 5, 1.2, 0.7, 0.16, Color(MOULD, 0.9), 1.0, -0.6)
		"ayna_hazir":
			_say("ayna_hazir", at)
		"ayna_acik":
			out.fly(Sprites.FLASH, Sprites.FACE, at + Vector3(0, 0.9, 0), Vector3.ZERO, 0.22, 1.0, 3.0, Color(SILVER, 1.0), 1.0)
		"ayna_dondurur":
			_say("ayna_dondurur", at)
			out.fly(Sprites.FLASH, Sprites.FACE, at + Vector3(0, 0.9, 0) + data["yon"] * 0.6, Vector3.ZERO, 0.16, 1.2, 0.3, Color(SILVER, 1.0), 1.0)
			out.burst(Sprites.SPARK, Sprites.STREAK, at + Vector3(0, 0.9, 0) + data["yon"] * 0.6, 6, 4.5, 0.4, 0.4, Color(SILVER, 1.0), 1.0, 6.0, data["yon"])
			s.shaken.emit(0.06)
		"silkinir":
			_say("silkinir", at)
			out.fly(Sprites.RING, Sprites.FACE, at + Vector3(0, 0.9, 0), Vector3.ZERO, 0.35, 0.6, 2.0, Color(BRASS, 1.0), 1.0)
			out.burst(Sprites.COIN_EDGE, Sprites.TUMBLE, at + Vector3(0, 0.9, 0), 3, 2.2, 0.8, 0.14, BRASS, 0.2, 9.0)
		"ikiz_ayrilir": # Karbon kâğıdından kopar gibi.
			_say("ikiz", at)
			out.fly(Sprites.GHOST, Sprites.FACE, at + Vector3(0, 0.9, 0), (data["yer"] - at) * 2.0, 0.6, 1.4, 1.8, Color(INK.lightened(0.3), 0.95), 1.0)
			out.burst(Sprites.LETTER, Sprites.TUMBLE, at + Vector3(0, 0.8, 0), 6, 2.6, 1.6, 0.26, Color(0.6, 0.62, 0.95), 0.0, 4.0, Vector3.ZERO, 1.6)
			out.mark(Sprites.SIGIL, data["yer"], 1.0, 1.2, Color(INK.lightened(0.3), 1.0), 0.0, 1.0, 2.2)
		"ikiz_olur":
			_say("ikiz", at)
			for spot: Vector3 in [at, data["yer"]]:
				out.burst(Sprites.RUNE, Sprites.FACE, spot + Vector3(0, 0.8, 0), 6, 2.4, 0.9, 0.3, Color(INK.lightened(0.4), 1.0), 1.0, -0.8)
