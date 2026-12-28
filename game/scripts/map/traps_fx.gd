extends RefCounted
## İleri perde tuzaklarının beş katmanı (GDD 15): uyarı, an, çevre, iz ve ses. Biçim verideki `gorunus` alanıdır; 1. perdeninkiler view_world.gd ve ruin_links.gd'dedir.

const Sprites := preload("res://game/scripts/fx/sprites.gd")
const SPORE := Color(0.72, 0.8, 0.28)
const WATER := Color(0.62, 1.0, 0.95)
const INK := Color(0.42, 0.08, 0.1)
const ICE := Color(0.72, 0.92, 1.0)
const STEAM := Color(0.86, 0.83, 0.84)

static func _say(w: Node3D, data: Dictionary, key: String, at: Vector3) -> void:
	var name_: String = (data.get("ses", {}) as Dictionary).get(key, "")
	if name_ != "":
		w.land.say(name_, at)

static func ruin_of(w: Node3D) -> Node3D:
	return w.land.ruin()

static func stirred(w: Node3D, id: String, at: Vector3, time: float, data: Dictionary) -> void:
	if not data.has("gorunus"):
		return
	_say(w, data, "uyari", at)
	var ruin: Node3D = w.land.ruin()
	var s: Node3D = w.land.stage()
	if ruin:
		ruin.marks.add(ruin.marks.SHADOW, at, Vector2.ONE * float(data["yaricap"]) * 2.2, time, randf() * TAU)
	if s == null:
		return
	match data["gorunus"]:
		"puf":
			for n in 3:
				s.later(time * n / 3.0, s.puff.bind(at + Vector3(0, 0.8, 0), 1, 0.7, 0.5, SPORE))
		"kok":
			s.puff(at, 3, 0.8)
			if ruin:
				ruin.debris.scatter(at + Vector3(0, 0.1, 0), 4, 1.8, Vector3.ZERO, 0.6, 0.4)
		"burgac": # Su çevreden içeri çekilir.
			for n in 9:
				s.later(time * n / 10.0, func() -> void:
					var way := Vector3.RIGHT.rotated(Vector3.UP, n * 1.9)
					s.sprites.fly(Sprites.DROP, Sprites.STREAK, at + way * float(data["yaricap"]) + Vector3(0, 0.25, 0), way.rotated(Vector3.UP, 2.4) * 3.4 + Vector3(0, 1.0, 0), 0.5, 0.16, 0.12, WATER, 0.6))
			s.sprites.fly(Sprites.SWIRL, Sprites.FLAT, at + Vector3(0, 0.15, 0), Vector3.ZERO, time, 0.8, float(data["yaricap"]) * 2.0, Color(WATER, 0.7), 0.5, 0.0, 0.0, 5.0)
		"pres": # Kafa kalkar, mühürden mürekkep damlar.
			for n in 4:
				s.later(time * n / 5.0, func() -> void:
					s.sprites.fly(Sprites.DROP, Sprites.STREAK, at + Vector3(randf_range(-0.4, 0.4), 1.7, randf_range(-0.4, 0.4)), Vector3(0, -0.5, 0), 0.5, 0.13, 0.13, INK, 0.1, 9.0))
		"sarkit":
			for n in 5: # Raftan kırağı dökülür.
				s.later(time * n / 6.0, func() -> void:
					s.sprites.fly(Sprites.SPARK, Sprites.FACE, at + Vector3(randf_range(-0.6, 0.6), 2.4, randf_range(-0.6, 0.6)), Vector3(0, -0.5, 0), 1.0, 0.13, 0.08, ICE, 0.7, 5.0))

		"buhar": # Vana titrer: ızgaradan önce sızıntı, sonra uğultu gelir; üstündeki küller havalanır.
			for n in 5:
				s.later(time * n / 5.0, func() -> void:
					s.puff(at + Vector3(randf_range(-0.6, 0.6), 0.15, randf_range(-0.6, 0.6)), 1, 0.25 + 0.1 * n, 0.4, STEAM, Vector3(0, 1.2 + n * 0.3, 0))
					s.sprites.fly(Sprites.SPARK, Sprites.FACE, at + Vector3(randf_range(-0.7, 0.7), 0.1, randf_range(-0.7, 0.7)), Vector3(0, 1.8, 0), 0.6, 0.09, 0.03, Color(1.0, 0.5, 0.15), 1.0))

## Sarkaç dipten geçti: yerdeki kül iki yana açılır.
static func passed(w: Node3D, trap: Dictionary, data: Dictionary) -> void:
	var at: Vector3 = trap["node"].position
	_say(w, data, "gecer", at)
	var s: Node3D = w.land.stage()
	if s == null or not s.seen(at, 14.0):
		return
	var way: Vector3 = trap["node"].basis.x * signf(cos(TAU * trap["time"] / float(data["periyot"])))
	s.gust(at, 2.4, 0.7, 0.4)
	for side: float in [-0.3, 0.3]:
		s.sprites.fly(Sprites.MIST, Sprites.FACE, at + way.cross(Vector3.UP) * side + Vector3(0, 0.15, 0), way * 2.4 + way.cross(Vector3.UP) * side * 3.0, 0.7, 0.3, 0.9, Color(0.6, 0.55, 0.5, 0.35), 0.1, 0.0, 2.0)

static func fired(w: Node3D, _id: String, at: Vector3, data: Dictionary) -> void:
	if not data.has("gorunus") or data["davranis"] == "ray":
		return
	_say(w, data, "an", at)
	var s: Node3D = w.land.stage()
	if s == null:
		return
	var wide: float = data.get("yaricap", 0.85)
	match data["gorunus"]:
		"buhar":
			for n in int(float(data["aktif"]) / 0.12):
				s.later(n * 0.12, func() -> void:
					var from := at + Vector3(randf_range(-0.55, 0.55), 0.3, randf_range(-0.55, 0.55))
					s.sprites.fly(Sprites.MIST + randi() % 2, Sprites.FACE, from, Vector3(randf_range(-0.4, 0.4), randf_range(3.0, 4.4), randf_range(-0.4, 0.4)), 0.9, 0.5, 1.7, Color(STEAM, 0.42), 0.35, 0.0, 1.6))
			s.sprites.burst(Sprites.LETTER, Sprites.TUMBLE, at + Vector3(0, 0.4, 0), 2, 1.6, 2.2, 0.26, Color(0.9, 0.7, 0.45), 0.3, 1.5, Vector3(0, 3.2, 0), 1.2) # Basınç bir iki mektubu geri verir.
			s.sprites.mark(Sprites.RIPPLE, at, wide * 2.2, 12.0, Color(0.05, 0.04, 0.05, 0.6), randf() * TAU) # Islak halka kurur.
			s.gust(at, 3.0, 0.9)
			s.flash(at + Vector3(0, 0.4, 0), Color(1.0, 0.55, 0.2), 1.6, 0.6, 3.5)
			s.shaken.emit(0.08)
		"sarkac":
			s.sprites.burst(Sprites.SPARK, Sprites.STREAK, at + Vector3(0, 0.9, 0), 8, 5.0, 0.5, 0.13, Color(1.0, 0.8, 0.4), 1.0, 9.0)
			s.puff(at, 3, 0.8)
			s.shaken.emit(0.22)
		"puf":
			s.puff(at + Vector3(0, 0.3, 0), 10, wide * 0.75, 0.6, SPORE)
			s.sprites.fly(Sprites.PUFFRING, Sprites.FLAT, at + Vector3(0, 0.15, 0), Vector3.ZERO, 0.55, 0.8, wide * 2.2, SPORE, 0.7)
			s.sprites.burst(Sprites.LETTER, Sprites.TUMBLE, at + Vector3(0, 0.6, 0), 3, 3.4, 2.4, 0.32, Color(0.9, 0.85, 0.7), 0.1, 3.0, Vector3.ZERO, 1.4)
			s.sprites.mark(Sprites.PUFFRING, at, wide * 1.7, 30.0, Color(SPORE.darkened(0.5), 0.8), randf() * TAU)
			s.gust(at, wide * 2.0, 1.0)
			s.shaken.emit(0.14)
		"kok":
			s.sprites.burst(Sprites.CLOD, Sprites.TUMBLE, at, 7, 3.6, 0.9, 0.2)
			s.sprites.burst(Sprites.LEAF, Sprites.TUMBLE, at + Vector3(0, 0.5, 0), 4, 2.4, 1.6, 0.2, Color.WHITE, 0.0, 3.0)
			s.gust(at, 2.4, 0.7)
			s.shaken.emit(0.16)
		"burgac":
			s.gust(at, wide * 2.2, 1.1)
			for n in 8:
				var way := Vector3.RIGHT.rotated(Vector3.UP, TAU * n / 8.0)
				s.sprites.fly(Sprites.TONGUE + n % 2, Sprites.FACE, at + way * wide * 0.4 + Vector3(0, 0.4, 0), way.rotated(Vector3.UP, 0.9) * wide * 1.7 + Vector3(0, 2.0, 0), 0.55, 1.0, 1.6, Color(WATER, 0.7), 0.35, 5.0, 1.4)
			s.sprites.burst(Sprites.DROP, Sprites.STREAK, at + Vector3(0, 0.8, 0), 10, 5.0, 0.8, 0.14, WATER, 0.6, 9.0)
			s.sprites.fly(Sprites.PUFFRING, Sprites.FLAT, at + Vector3(0, 0.15, 0), Vector3.ZERO, 0.5, 0.8, wide * 2.3, WATER, 0.5)
			s.sprites.mark(Sprites.RIPPLE, at, wide * 1.7, 10.0, Color(0.08, 0.26, 0.28, 0.8), randf() * TAU)
			s.shaken.emit(0.18)
			if ruin_of(w):
				ruin_of(w).breakables.strike(at, wide * 0.8, 18.0, Vector3.INF, true)
		"pres": # Yere basılan mühür: iade.
			s.sprites.burst(Sprites.CHIP, Sprites.TUMBLE, at + Vector3(0, 0.2, 0), 7, 3.6, 0.8, 0.16)
			s.sprites.burst(Sprites.LETTER, Sprites.TUMBLE, at + Vector3(0, 0.3, 0), 3, 3.0, 1.8, 0.3, Color(0.86, 0.82, 0.7), 0.05, 3.0, Vector3.ZERO, 1.4)
			s.puff(at, 5, 1.0, 0.4)
			s.sprites.mark(Sprites.SIGIL, at, 1.5, 40.0, Color(INK, 0.85), randf() * TAU)
			s.shaken.emit(0.24)
		"sarkit":
			s.sprites.burst(Sprites.CHIP, Sprites.TUMBLE, at + Vector3(0, 0.3, 0), 12, 5.0, 1.1, 0.24, ICE, 0.35)
			s.sprites.fly(Sprites.PUFFRING, Sprites.FLAT, at + Vector3(0, 0.14, 0), Vector3.ZERO, 0.45, 0.8, wide * 2.6, ICE, 0.7)
			s.puff(at, 5, 1.2, 0.45, Color(0.85, 0.94, 1.0))
			s.sprites.mark(Sprites.CRACK, at, wide * 1.8, 40.0, Color(0.85, 0.96, 1.0, 0.8), randf() * TAU)
			s.flash(at + Vector3(0, 1.0, 0), ICE, 2.0, 0.3, 4.0)
			s.shaken.emit(0.26)

# --- Vagon ---

## Ray titrer: çakıl zıplar, uzakta lamba sallanır.
static func rail_shiver(w: Node3D, trap: Dictionary) -> void:
	var s: Node3D = w.land.stage()
	if s and randf() < 0.35:
		var at: Vector3 = trap["hat"]["a"] + trap["hat"]["yon"] * randf() * (trap["hat"]["a"] as Vector3).distance_to(trap["hat"]["b"])
		if s.seen(at, 13.0):
			s.sprites.fly(Sprites.CHIP, Sprites.TUMBLE, at + Vector3(randf_range(-0.5, 0.5), 0.1, randf_range(-0.5, 0.5)), Vector3(0, randf_range(1.0, 1.9), 0), 0.6, 0.1, 0.1, Color(0.5, 0.55, 0.62), 0.0, 9.0)

static func rail_run(w: Node3D, trap: Dictionary, delta: float) -> void:
	var at: Vector3 = w.Rail.cart_at(trap)
	var go: Vector3 = w.Rail.way(trap)
	trap["wait"] -= delta
	var s: Node3D = w.land.stage()
	if s == null or not s.seen(at, 16.0):
		return
	if trap["wait"] <= 0.0:
		trap["wait"] = 0.12
		w.land.say("vagon_gecer", at)
		s.sprites.mark(Sprites.PUFFRING, at - go * 0.8, 0.9, 14.0, Color(0.03, 0.03, 0.04, 0.55), randf() * TAU) # Kömür izi.
		if randf() < 0.5: # Çuvallar titrer, bir zarf uçar.
			s.sprites.fly(Sprites.ENVELOPE, Sprites.TUMBLE, at + Vector3(0, 1.4, 0), -go * 1.5 + Vector3(randf_range(-1, 1), 2.2, randf_range(-1, 1)), 2.2, 0.3, 0.3, Color(0.85, 0.82, 0.74), 0.1, 3.0, 1.2, 3.0)
	for side: float in [-0.36, 0.36]:
		var wheel := at + Vector3(-go.z, 0, go.x) * side + Vector3(0, 0.1, 0)
		s.sprites.fly(Sprites.SPARK, Sprites.STREAK, wheel, -go * randf_range(2.0, 5.0) + Vector3(0, randf_range(0.6, 2.0), 0), 0.4, 0.14, 0.05, Color(1.0, 0.7, 0.3), 1.0, 9.0)

static func rail_stop(w: Node3D, trap: Dictionary) -> void:
	var at: Vector3 = w.Rail.cart_at(trap)
	w.land.say("vagon_durur", at)
	var s: Node3D = w.land.stage()
	if s and s.seen(at, 16.0):
		s.sprites.burst(Sprites.SPARK, Sprites.STREAK, at + Vector3(0, 0.6, 0), 9, 5.0, 0.6, 0.14, Color(1.0, 0.7, 0.3), 1.0, 9.0)
		s.puff(at, 4, 1.0)
		s.shaken.emit(0.14)
	var ruin: Node3D = w.land.ruin()
	if ruin:
		ruin.breakables.strike(at, 1.2, ruin.cfg["guc"]["tuzak"])
