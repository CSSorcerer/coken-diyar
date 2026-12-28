extends RefCounted
## Buzdolabı Şövalyesi'nin süren parçaları, her kare: soğuk nefes, sekerek uçan küp ve konserve, buz zemin, kış, kavanoz bulutu, sofra,
## kapanmış zırh, ayna yüzey, nöbet. Boştayken uğuldar, baca buğulanır. `h`: view_frost.gd.

const Fx := preload("res://game/scripts/skills/view_fx.gd")
const Sprites := preload("res://game/scripts/fx/sprites.gd")

var h: RefCounted
var _time := 0.0
var _hum := 1.0
var _breath := 0.0

func draw(delta: float) -> void:
	_time += delta
	_idle(delta)
	for e: Dictionary in h.book.engine.live:
		match e["tur"]:
			"nefes":
				_blow(e, delta)
			"mermi":
				_bolt(e)
			"alan":
				_field(e, delta)
			"guclen":
				_boost(e, delta)
			"aura":
				_watch(e, delta)

## Bacadan ve ızgaradan soğuk buhar; duranın uğultusu, kesilince bir saniye sessizlik.
func _idle(delta: float) -> void:
	var hero: Vector3 = h.main.player.position
	var clip: String = h.rig().anim.current_animation
	_breath -= delta
	if _breath <= 0.0 and h.main.player.visible:
		_breath = 0.55 if clip in ["idle", "rest"] else 0.28
		var way := Vector3(h.main.player.facing.x, 0, h.main.player.facing.y)
		h.out().fly(Sprites.WISP + randi() % 2, Sprites.FACE, hero + Vector3(0, 2.05, 0), Vector3(randf_range(-0.1, 0.1), 0.5, 0), 1.3, 0.22, 0.6, Color(0.8, 0.92, 1.0, 0.34), 0.2, 0.0, 0.5, 0.5)
		if randf() < 0.5:
			h.out().fly(Sprites.WISP, Sprites.FACE, hero + way * 0.3 + Vector3(0, 1.7, 0), way * 0.5 + Vector3(0, -0.15, 0), 0.9, 0.16, 0.5, Color(0.8, 0.92, 1.0, 0.3), 0.2, 0.0, 0.8, 0.5)
	_hum -= delta
	if clip == "idle" and _hum <= 0.0:
		_hum = 3.4
		h.say("dolap_ugultu")
	elif clip != "idle":
		_hum = maxf(_hum, 0.6)

func _blow(e: Dictionary, delta: float) -> void:
	h.rig().held_clip = "breath"
	var way: Vector3 = e["yon"]
	var from: Vector3 = h.main.player.position + way * 0.45 + Vector3(0, 0.95, 0)
	var long: float = e["uzun"]
	var rise: float = clampf(e["yas"] / 0.18, 0.0, 1.0) * clampf(e["left"] / 0.2, 0.0, 1.0)
	var cone: float = h.book.engine.n(e["id"], "koni", 0.5)
	var far := from + way * long * (0.5 + 0.5 * rise) - Vector3(0, 0.55, 0)
	for k in 2: # Biri yere yatık, biri kameraya dönük: hacmi olsun.
		var wide := long * tan(cone) * (1.9 if k == 0 else 1.2)
		var where: Transform3D = h.fx.between(from, far, wide)
		if k == 0:
			var along := far - from
			where = Transform3D(Basis(along, along.cross(Vector3.UP).normalized() * wide, Vector3.UP), (from + far) * 0.5 - Vector3(0, 0.35, 0))
		h.fx.now(Fx.BREATH, where, h.COLD, fmod(_time * 0.9 + 0.37 * k, 50.0), rise * (0.95 if k == 0 else 0.6), 0.2 + 0.5 * k)
	h.fx.now(Fx.GLOW, h.fx.facing(from, 1.5), h.WARM, 0.0, rise)
	if randf() < delta * 26.0:
		var side := way.rotated(Vector3.UP, randf_range(-cone, cone))
		h.out().fly(Sprites.SPARK, Sprites.FACE, from + side * 0.4, side * randf_range(5.0, 8.0), 0.6, 0.16, 0.08, Color(h.SNOW, 1.0), 1.0, 1.0, 0.8)

func _bolt(e: Dictionary) -> void:
	var at: Vector3 = e["pos"]
	var way: Vector3 = (e["vel"] as Vector3).normalized()
	var side := way.cross(Vector3.UP).normalized()
	match e["id"]:
		"SKL_143": # Küp yerde sekerek gider.
			var hop := absf(sin(e["left"] * 13.0 + at.x)) * 0.45
			var low := Vector3(at.x, 0.2 + hop, at.z)
			h.larder.put("buz_kupu", Transform3D(Basis(side, -_time * 11.0 - at.z), low))
			h.fx.now(Fx.GLOW, h.fx.flat(low, 1.0), h.COLD, 0.3, 0.7)
			h.fx.now(Fx.SLASH, h.fx.between(low - way * 0.9, low, 0.3), h.COLD, 0.25, 0.8)
		"SKL_161":
			h.larder.put("konserve", Transform3D(Basis(side, -_time * 14.0), at))
			h.fx.now(Fx.SLASH, h.fx.between(at - way * 1.3, at, 0.4), h.WARM, 0.2, 0.8)
			h.fx.now(Fx.SHADE, h.fx.flat(at, 0.6), Color.BLACK)
		_: # Dönen mermi: emayeden sıçramış ışık.
			h.fx.now(Fx.SLASH, h.fx.between(at - way * 1.6, at + way * 0.2, 0.7), h.ENAMEL)
			h.fx.now(Fx.GLOW, h.fx.facing(at, 0.9), h.COLD)

func _field(e: Dictionary, delta: float) -> void:
	var at: Vector3 = e["pos"]
	var wide: float = h.book.reach(e["id"]) * 2.0
	var age: float = e["yas"] - e["uyari"]
	var on: float = clampf(age / 0.35, 0.0, 1.0) * clampf(e["left"] / 0.7, 0.0, 1.0)
	match e["id"]:
		"SKL_144":
			h.fx.now(Fx.ICE, h.fx.flat(at, wide * 1.12, at.x), h.COLD, 1.0 - sqrt(on), 1.0)
			h.fx.now(Fx.HALO, h.fx.flat(at, wide), h.COLD, 0.0, 0.7 * on)
			if randf() < delta * 5.0:
				h.fog(at, 1, wide * 0.4, Vector3.ZERO, 0.22)
		"SKL_147":
			h.fx.now(Fx.ICE, h.fx.flat(at, wide * 1.1, at.x), h.COLD, 1.0 - sqrt(on), 1.0)
			h.fx.now(Fx.HALO, h.fx.flat(at, wide), h.SNOW, 0.0, 0.9 * on)
			h.fx.now(Fx.GLOW, h.fx.flat(at, wide * 1.15), Color(0.3, 0.55, 1.0), 0.2, 0.5 * on)
			for k in 3: # Gerçek kar: üst üste üç perde.
				h.fx.now(Fx.SNOW, h.fx.facing(at + Vector3(0, 1.2 + 0.7 * k, 0), wide * (1.15 - 0.15 * k)), h.SNOW, fmod(_time * (0.10 + 0.03 * k), 40.0), 0.9 * on, 0.31 * k)
			if randf() < delta * 8.0:
				var a := _time * 1.7 + randf()
				h.fog(at + Vector3(cos(a), 0, sin(a)) * wide * 0.36, 1, 0.5, Vector3(-sin(a), 0, cos(a)) * 3.0, 0.3)
			e["parla"] = float(e.get("parla", 0.0)) - delta
			if e["parla"] <= 0.0:
				e["parla"] = 0.3
				h.stage.flash(at + Vector3(0, 2.4, 0), h.COLD, 1.7 * on + 0.1, 1.2, wide)
				h.stage.gust(at, wide * 0.9, 0.8, 0.5)
		"SKL_164":
			h.fx.now(Fx.HALO, h.fx.flat(at, wide), h.ROT, 0.0, 0.6 * on)
			h.fx.now(Fx.GLOW, h.fx.flat(at, wide * 1.1), h.ROT, 0.3, 0.4 * on)
			if randf() < delta * 12.0:
				var spot := at + Vector3.RIGHT.rotated(Vector3.UP, randf() * TAU) * sqrt(randf()) * wide * 0.4
				h.out().fly(Sprites.MIST + randi() % 2, Sprites.FACE, spot + Vector3(0, 0.3, 0), Vector3(randf_range(-0.2, 0.2), 0.45, 0), 1.7, 0.9, 1.8, Color(0.5, 0.66, 0.28, 0.4) if randf() < 0.7 else Color(0.55, 0.3, 0.62, 0.4), 0.1, 0.0, 0.5, 0.4)
			if randf() < delta * 5.0: # Bir şey hâlâ fokurduyor.
				h.fx.ground(Fx.RING, at + Vector3(randf_range(-1, 1), 0, randf_range(-1, 1)) * wide * 0.25, 0.7, 0.35, h.ROT)
		"SKL_166": # Sofra serilir: örtü açılır, mum yanar, tabaklar buğulanır.
			var open: float = 1.0 - pow(1.0 - clampf(age / 0.4, 0.0, 1.0), 3.0)
			var shut: float = clampf(e["left"] / 0.35, 0.01, 1.0)
			h.larder.put("sofra", Transform3D(Basis.IDENTITY.scaled(Vector3(open * shut, 0.2 + 0.8 * open * shut, 0.15 + 0.85 * open * shut) * 1.35), at + Vector3(0, 0.03, 0)))
			h.fx.now(Fx.HEARTH, h.fx.flat(at, wide), h.WARM, 0.0, 0.55 * on)
			h.fx.now(Fx.GLOW, h.fx.flat(at, wide * 1.1), h.WARM, 0.25, (0.55 + 0.05 * sin(_time * 9.0)) * on)
			h.fx.now(Fx.GLOW, h.fx.facing(at + Vector3(0, 0.6, 0), 1.0 + 0.1 * sin(_time * 13.0)), h.WARM, 0.0, on)
			if randf() < delta * 4.0:
				h.out().fly(Sprites.WISP + randi() % 2, Sprites.FACE, at + Vector3(0.55 * (1.0 if randf() < 0.5 else -1.0), 0.35, 0.1), Vector3(0, 0.5, 0), 1.4, 0.25, 0.6, Color(1.0, 0.95, 0.85, 0.4), 0.2, 0.0, 0.4, 0.4)
			e["parla"] = float(e.get("parla", 0.0)) - delta
			if e["parla"] <= 0.0:
				e["parla"] = 0.4
				h.stage.flash(at + Vector3(0, 1.3, 0), h.WARM, 1.6 * on + 0.1, 1.0, wide)

func _boost(e: Dictionary, delta: float) -> void:
	var hero: Vector3 = h.main.player.position
	var fade: float = clampf(e["left"] / 0.4, 0.0, 1.0)
	match e["id"]:
		"SKL_151": # Kapalı: üstüne buz bağlar; açılmaya yakın içeriden ışık sızar.
			h.rig().held_clip = "guard"
			var near: float = 1.0 - clampf(e["left"] / maxf(h.book.engine.n(e["id"], "sure"), 0.1), 0.0, 1.0)
			h.fx.now(Fx.PLATE, h.fx.facing(hero + Vector3(0, 0.95, 0), 2.7 + 0.05 * sin(_time * (10.0 + 50.0 * near))), h.COLD, _time * 0.5, 0.9, 0.3)
			h.fx.now(Fx.HALO, h.fx.flat(hero, h.book.reach(e["id"]) * 2.0), h.COLD, 0.0, 0.25 + 0.65 * near)
			h.fx.now(Fx.GLOW, h.fx.facing(hero + Vector3(0, 0.95, 0), 1.0 + 1.6 * near), h.WARM, 0.0, near)
			if randf() < delta * 7.0:
				h.fog(hero, 1, 0.8)
		"SKL_153":
			for k in 2: # Tetikte: önünde ve arkasında birer emaye yüz döner.
				var a := _time * 1.3 + PI * k
				_panel(hero + Vector3(cos(a) * 0.95, 0.95, sin(a) * 0.95), a, 1.3, h.ENAMEL, 0.45 * fade)
		"SKL_156": # Ayna: üç parlak yüzey çevresinde döner.
			for k in 3:
				var a := _time * 2.1 + TAU * k / 3.0
				_panel(hero + Vector3(cos(a) * 1.15, 1.0, sin(a) * 1.15), a, 1.7, h.ENAMEL, 0.85 * fade)
			h.fx.now(Fx.HALO, h.fx.flat(hero, 3.4), h.ENAMEL, 0.0, 0.5 * fade)
		"SKL_163": # Süt bıyığı değil, süt rengi rüzgâr.
			h.fx.now(Fx.HALO, h.fx.flat(hero, 2.2), h.ENAMEL, 0.0, 0.5 * fade)
			if h.rig().anim.current_animation.begins_with("run"):
				var way := Vector3(h.main.player.facing.x, 0, h.main.player.facing.y)
				for side: float in [-0.4, 0.4]:
					var from := hero - way * 1.8 + way.rotated(Vector3.UP, PI / 2.0) * side
					h.fx.now(Fx.SLASH, h.fx.between(from + Vector3(0, 0.5, 0), from + way * 1.6 + Vector3(0, 0.55, 0), 0.34), h.ENAMEL, 0.2 + 0.2 * sin(_time * 14.0 + side * 9.0), 0.85, side)
		"SKL_160", "SKL_167":
			var big: bool = e["id"] == "SKL_167"
			h.fx.now(Fx.GLOW, h.fx.flat(hero, 4.4 if big else 2.6), h.WARM, 0.3, (0.6 if big else 0.4) * fade)
			if big:
				h.fx.now(Fx.HEARTH, h.fx.flat(hero, 3.0, _time * 0.25), h.WARM, 0.0, 0.7 * fade)
				if randf() < delta * 9.0:
					h.warmth(hero, 1)

func _panel(at: Vector3, yaw: float, size: float, color: Color, alpha: float) -> void:
	h.fx.now(Fx.PLATE, Transform3D(Basis(Vector3.UP, PI / 2.0 - yaw).scaled_local(Vector3(size, size, 1)), at), color, _time * 0.7, alpha, 0.2)

## Nöbet: ayağının altında tarikatın arması, çevresinde dönmeyen, yerinden oynamayan ışık.
func _watch(e: Dictionary, delta: float) -> void:
	var hero: Vector3 = h.main.player.position
	var on: float = clampf(e["yas"] / 0.4, 0.0, 1.0) * clampf(e["left"] / 0.5, 0.0, 1.0)
	var beat := 0.85 + 0.15 * sin(_time * 3.0)
	h.fx.now(Fx.HEARTH, h.fx.flat(hero, 3.6), h.WARM, 0.0, on)
	h.fx.now(Fx.HALO, h.fx.flat(hero, h.book.reach(e["id"]) * 2.0), h.WARM, 0.0, 0.8 * on)
	h.fx.now(Fx.GLOW, h.fx.flat(hero, 6.0), h.WARM, 0.3, 0.5 * on * beat)
	h.fx.now(Fx.PLATE, h.fx.facing(hero + Vector3(0, 1.05, 0), 3.0), h.WARM, _time * 0.35, 0.75 * on, 0.5)
	if randf() < delta * 7.0:
		h.warmth(hero, 1)
