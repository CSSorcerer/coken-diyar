extends RefCounted
## Nine'nin süren parçaları, her kare: açık çukur, mum, inen taş, topraktaki eller, tuz çemberi, güveler, çayın buğusu, yürüyen ruhlar. `h`: view_nine.gd.

const Fx := preload("res://game/scripts/skills/view_fx.gd")
const Sprites := preload("res://game/scripts/fx/sprites.gd")

var h: RefCounted
var _time := 0.0
var _name := 0.0

func draw(delta: float) -> void:
	_time += delta
	h.hits.draw(delta)
	_marks()
	_soil()
	for e: Dictionary in h.book.engine.live:
		match e["tur"]:
			"mermi":
				_flame(e)
			"alan":
				_field(e, delta)
			"kapan":
				_grave(e)
			"taret":
				_candle(e, delta)
			"yoldas":
				_ghost(e, delta)
			"aura":
				_moths(e, delta)
			"guclen":
				_boost(e, delta)

## Biriken toprak: her avuç eteğinin çevresinde filizli bir kesek olarak döner; beşi de dolunca hafifçe ışırlar.
func _soil() -> void:
	var hero: Vector3 = h.main.player.position
	var have: int = h.soil()
	for k in have:
		var a := _time * 0.9 + TAU * k / 5.0
		var at := hero + Vector3(cos(a) * 0.95, 0.22 + 0.05 * sin(_time * 2.3 + k * 1.3), sin(a) * 0.95)
		h.folk.put("kesek", Transform3D(Basis(Vector3.UP, a * 1.7).scaled(Vector3.ONE * 1.15), at))
		if have == 5:
			h.fx.now(Fx.GLOW, h.fx.facing(at, 0.8), h.GHOST, 0.2, 0.8)

## Adı söylenen: ayağının altında yavaş dönen papatya halkası.
func _marks() -> void:
	var swarm: RefCounted = h.main.swarm_view.swarm
	for i: int in swarm.count():
		if swarm.fx[i].has("isaret") and float(swarm.fx[i]["isaret"]["guc"]) > 0.11:
			for k in 5:
				var a := _time * 0.8 + TAU * k / 5.0
				h.folk.put("cicek", Transform3D(Basis(Vector3.UP, a).scaled(Vector3.ONE * 0.75), swarm.pos[i] + Vector3(cos(a), 0, sin(a)) * (0.75 + swarm.girth(i))))

func _flame(e: Dictionary) -> void:
	var at: Vector3 = e["pos"]
	var way: Vector3 = (e["vel"] as Vector3).normalized()
	h.fx.now(Fx.SLASH, h.fx.between(at - way * 1.1, at + way * 0.15, 0.45), h.GOLD)
	h.fx.now(Fx.GLOW, h.fx.facing(at, 0.9 + 0.1 * sin(_time * 30.0)), h.GOLD)
	h.fx.now(Fx.GLOW, h.fx.flat(at, 1.6), h.GOLD, 0.3, 0.6)

func pit(at: Vector3, wide: float, long: float, open: float, glow: Color, seed_ := 0.3) -> void:
	h.fx.now(Fx.PIT, Transform3D(Basis(Vector3.RIGHT, -PI / 2.0).scaled_local(Vector3(wide, long, 1)), Vector3(at.x, 0.12, at.z)), glow, open * 0.3, 1.0, seed_)

func heap(at: Vector3, wide: float, long: float, up: float) -> void:
	h.folk.put("set", Transform3D(Basis.IDENTITY.scaled(Vector3(wide, maxf(up, 0.02), long) * 0.5), at))

## Açık Mezar: düşen olmayınca bekler; dibinden serin ışık sızar, yaklaşan olunca kenarından toprak dökülür.
func _grave(e: Dictionary) -> void:
	var at: Vector3 = e["pos"]
	var open: float = clampf(e["yas"] / 0.3, 0.0, 1.0)
	pit(at, 1.5, 2.3, open * clampf(e["left"] / 0.4, 0.0, 1.0), h.GHOST, fmod(absf(at.x) * 0.37, 1.0))
	heap(at, 1.55, 2.4, open)
	h.fx.now(Fx.HALO, h.fx.flat(at, h.book.engine.n(e["id"], "tetik_m") * 2.4), h.GHOST, 0.0, 0.25 * open)

func _candle(e: Dictionary, delta: float) -> void:
	var at: Vector3 = e["pos"]
	var up: float = 1.0 - pow(1.0 - clampf(e["yas"] / 0.25, 0.0, 1.0), 3.0)
	var burnt: float = clampf(e["left"] / maxf(h.book.engine.n(e["id"], "sure"), 0.1), 0.0, 1.0) # Yandıkça kısalır.
	h.folk.put("mum", Transform3D(Basis(Vector3.UP, at.x * 2.0).scaled(Vector3(1.35, 1.35 * (0.55 + 0.45 * burnt), 1.35) * up), at))
	var tall := 1.35 * (0.55 + 0.45 * burnt) * 0.62
	var beat := 0.06 * sin(_time * 13.0 + at.x) + 0.04 * sin(_time * 29.0)
	h.fx.now(Fx.GLOW, h.fx.facing(at + Vector3(0, tall, 0), 1.5 + beat * 3.0), h.GOLD, 0.0, up)
	h.fx.now(Fx.GLOW, h.fx.flat(at, 4.2 + beat * 4.0), h.GOLD, 0.35, 0.6 * up)
	h.fx.now(Fx.HALO, h.fx.flat(at, h.book.engine.n(e["id"], "menzil_ates") * 2.0), h.GOLD, 0.0, 0.14 * up)
	if randf() < delta * 2.0:
		h.out().fly(Sprites.SPARK, Sprites.FACE, at + Vector3(0, tall, 0), Vector3(randf_range(-0.2, 0.2), 0.7, 0), 0.9, 0.12, 0.03, Color(h.GOLD, 1.0), 1.0, -0.1, 0.4, 3.0)

func _field(e: Dictionary, delta: float) -> void:
	var at: Vector3 = e["pos"]
	var wide: float = h.book.reach(e["id"]) * 2.0
	var age: float = e["yas"] - e["uyari"]
	var on: float = clampf(age / 0.35, 0.0, 1.0) * clampf(e["left"] / 0.6, 0.0, 1.0)
	match e["id"]:
		"SKL_181", "SKL_183", "SKL_187":
			if age < 0.0: # Uyarı: kabaran toprak ve büyüyen gölge.
				var near: float = clampf(e["yas"] / maxf(e["uyari"], 0.05), 0.0, 1.0)
				h.fx.now(Fx.SHADE, h.fx.flat(at, wide * (0.5 + 0.6 * near)), Color.BLACK, 0.0, near)
				h.fx.now(Fx.RING, h.fx.flat(at, wide * 1.1), h.EARTH, 0.55 * near, 0.7)
				if e["id"] == "SKL_183": # Taş yukarıdan döne döne iner.
					var high: float = (1.0 - near * near) * 7.0
					h.folk.put("tas", Transform3D(Basis(Vector3.BACK, 0.5 * (1.0 - near)).scaled(Vector3.ONE * 1.5), at + Vector3(0, high, 0)))
			elif e["id"] == "SKL_183":
				var sink: float = 1.0 - clampf(e["left"] / 0.5, 0.0, 1.0)
				var jolt := 0.10 * exp(-age * 7.0) * sin(age * 34.0)
				h.folk.put("tas", Transform3D(Basis(Vector3.BACK, jolt + 0.03).scaled(Vector3.ONE * 1.5), at - Vector3(0, 0.12 + 1.8 * sink, 0)))
				h.fx.now(Fx.HALO, h.fx.flat(at, 2.0), h.GHOST, 0.0, 0.5 * on)
				h.fx.now(Fx.SHADE, h.fx.flat(at, 2.4), Color.BLACK, 0.0, 0.8 * on)
				if randf() < delta * 1.5:
					h.motes(at, 1, h.GHOST, 0.4)
			elif e["id"] == "SKL_187":
				var open: float = 1.0 - pow(1.0 - clampf(age / 0.25, 0.0, 1.0), 3.0)
				var shut: float = clampf(e["left"] / 0.6, 0.0, 1.0)
				pit(at, wide * 1.05, wide * 1.05, open * shut, h.GHOST, 0.7)
				heap(at, wide * 1.12, wide * 1.12, open * (0.4 + 0.6 * shut) * 1.5)
				h.fx.now(Fx.HALO, h.fx.flat(at, wide * 1.2), h.GHOST, 0.0, 0.5 * on)
				if randf() < delta * 9.0:
					var a := randf() * TAU
					h.folk.clods(at + Vector3(cos(a), 0.2, sin(a)) * wide * 0.5, 1, 1.4, -Vector3(cos(a), 0, sin(a)), 0.7)
				if randf() < delta * 4.0:
					h.mist(at, 1, wide * 0.3, 0.7)
		"SKL_194":
			h.fx.now(Fx.HALO, h.fx.flat(at, wide), h.GHOST, 0.0, 0.7 * on)
			h.fx.now(Fx.GLOW, h.fx.flat(at, wide * 1.1), h.GHOST, 0.4, 0.3 * on)
			if randf() < delta * 9.0:
				var spot := at + Vector3.RIGHT.rotated(Vector3.UP, randf() * TAU) * sqrt(randf()) * wide * 0.46
				if h.main.room.is_walkable(spot):
					h.folk.hand(spot, randf() * TAU, 0.0, randf_range(0.8, 1.4), randf_range(1.0, 1.5))
					h.v._dust(spot, 1, 0.3)
			if randf() < delta * 3.0:
				h.mist(at, 1, wide * 0.4, 0.3)
		"SKL_203":
			h.fx.now(Fx.SALT, h.fx.flat(at, wide * 1.05), h.GOLD, clampf(e["yas"] / 0.45, 0.0, 1.0), clampf(e["left"] / 0.6, 0.0, 1.0), fmod(absf(at.x) * 0.31, 1.0))
			h.fx.now(Fx.GLOW, h.fx.flat(at, wide * 1.05), h.GOLD, 0.4, 0.22 * on)
			if randf() < delta * 6.0:
				var a := randf() * TAU
				h.out().fly(Sprites.SPARK, Sprites.FACE, at + Vector3(cos(a), 0.05, sin(a)) * wide * 0.48, Vector3(0, 0.8, 0), 0.8, 0.14, 0.03, Color(0.95, 0.97, 1.0, 1.0), 1.0, 0.0, 0.4, 2.0)

## Ruhlar: yere basmadan süzülür; fenerci önünü aydınlatır, komşular kahramanın çevresinde durur.
func _ghost(e: Dictionary, delta: float) -> void:
	var at: Vector3 = e["pos"]
	var lamp: bool = e["birim"] == "fenerci_ruh"
	var unit: String = "fenerci" if lamp else h.folk.FACES[int(e["sira"]) % 3]
	var clip := "idle"
	var time: float = e["omur"] + 0.37 * e["sira"]
	var rise := 0.0
	match e["hal"]:
		"dogus":
			rise = -1.6 * pow(1.0 - clampf(e["yas"] / 0.55, 0.0, 1.0), 2.0)
		"olu":
			clip = "die"
			time = e["yas"]
		"vur":
			clip = "attack"
			time = e["yas"]
		_:
			if e["yuru"] > 0.4:
				clip = "run"
				time = _time if lamp else e["omur"] + 0.13 * e["sira"] # Alay aynı adımla yürür.
			elif e["omur"] - float(e.get("vuruldu", -9.0)) < 0.3:
				clip = "hit"
				time = e["omur"] - e["vuruldu"]
	if e.get("klip", "") != clip:
		e["onceki"] = e.get("klip", clip)
		e["onceki_an"] = e.get("klip_an", time)
		e["klip"] = clip
		e["gecis"] = 0.0
	e["klip_an"] = time
	e["gecis"] = minf(e.get("gecis", 0.0) + delta * 7.0, 1.0)
	var fade: float = clampf(e["left"] / 0.5, 0.0, 1.0) * (1.0 - e["yas"] / 0.9 if e["hal"] == "olu" else 1.0)
	var tint: Color = Color(4.0, 5.0, 6.0, 0) if e["omur"] - float(e.get("vuruldu", -9.0)) < 0.08 else [Color(1, 1, 1, 0), Color(1.1, 1.05, 0.95, 0), Color(0.92, 1.05, 1.12, 0), Color(1.1, 0.95, 1.08, 0)][e["sira"] % 4]
	var size: float = [1.06, 0.98, 1.02, 1.1, 0.95][e["sira"] % 5]
	h.folk.unit(unit, Transform3D(Basis(Vector3.UP, e["yaw"]).scaled(Vector3.ONE * size * (0.4 + 0.6 * fade)), at + Vector3(0, rise, 0)), clip, time, e["onceki"], e["onceki_an"], e["gecis"], tint, fade)
	h.fx.now(Fx.GLOW, h.fx.flat(at, 1.7), h.GHOST, 0.2, 0.55 * fade)
	if lamp:
		var way := Vector3(sin(e["yaw"]), 0, cos(e["yaw"]))
		h.fx.now(Fx.GLOW, h.fx.facing(at + way * 0.62 + Vector3(0, 1.55, 0), 1.2 + 0.08 * sin(_time * 11.0 + e["sira"])), h.GOLD, 0.0, fade)
		h.fx.now(Fx.GLOW, h.fx.flat(at + way * 0.8, 3.0), h.GOLD, 0.3, 0.55 * fade)
	if randf() < delta * 1.2:
		h.mist(at, 1, 0.25, 0.25, 0.22)

## Güveler: fenerin ışığına toplanır, her biri kendi yolunda döner; ışığa değdikçe parlarlar.
func _moths(e: Dictionary, delta: float) -> void:
	var hero: Vector3 = h.main.player.position
	var on: float = clampf(e["yas"] / 0.5, 0.0, 1.0) * clampf(e["left"] / 0.6, 0.0, 1.0)
	var wide: float = h.book.reach(e["id"])
	h.fx.now(Fx.HALO, h.fx.flat(hero, wide * 2.0), h.GOLD, 0.0, 0.55 * on)
	for k in 12:
		var a := _time * (1.5 + 0.13 * (k % 5)) * (1.0 if k % 3 else -1.0) + k * 1.7
		var far := wide * (0.32 + 0.6 * fmod(k * 0.618, 1.0)) * (0.3 + 0.7 * on)
		var spot := hero + Vector3(cos(a) * far, 0.75 + 0.7 * fmod(k * 0.37, 1.0) + 0.2 * sin(_time * 3.1 + k), sin(a) * far)
		var way := Vector3(-sin(a), 0.15 * cos(_time * 3.1 + k), cos(a)) * (1.0 if k % 3 else -1.0)
		var turn := Basis.looking_at(way.normalized(), Vector3.UP).scaled(Vector3.ONE * 1.12 * on)
		var flap := 0.25 + 0.75 * sin(_time * 24.0 + k * 2.1)
		h.folk.put("kanat", Transform3D(turn * Basis(Vector3.BACK, flap), spot))
		h.folk.put("kanat", Transform3D(turn * Basis.from_scale(Vector3(-1, 1, 1)) * Basis(Vector3.BACK, flap), spot))
		if k % 2 == 0:
			h.fx.now(Fx.GLOW, h.fx.facing(spot, 0.7), h.GOLD, 0.1, 0.8 * on)
	if randf() < delta * 8.0: # Kanattan dökülen pul.
		var a := randf() * TAU
		h.out().fly(Sprites.SPARK, Sprites.FACE, hero + Vector3(cos(a), 0.0, sin(a)) * wide * 0.7 + Vector3(0, 1.1, 0), Vector3(0, -0.5, 0), 1.1, 0.12, 0.03, Color(h.GOLD, 1.0), 1.0, 0.0, 0.4, 4.0)

func _boost(e: Dictionary, delta: float) -> void:
	var hero: Vector3 = h.main.player.position
	var fade: float = clampf(e["left"] / 0.4, 0.0, 1.0)
	match e["id"]:
		"SKL_200":
			h.fx.now(Fx.GLOW, h.fx.flat(hero, 2.4), h.TEA, 0.3, 0.5 * fade)
			if randf() < delta * 5.0:
				h.out().fly(Sprites.WISP + randi() % 2, Sprites.FACE, hero + Vector3(randf_range(-0.25, 0.25), 1.35, 0), Vector3(randf_range(-0.1, 0.1), 0.55, 0), 1.3, 0.18, 0.55, Color(1.0, 0.93, 0.84, 0.4), 0.2, 0.0, 0.4, 0.5)
		"SKL_201": # Azarı hâlâ havada: karşısındakinin eli gevşek.
			h.fx.now(Fx.HALO, h.fx.flat(hero, 2.4), h.GOLD, 0.0, 0.5 * fade)
		"SKL_207": # Daha Değil: ayağının altında kendi yeri; henüz boş.
			pit(hero, 1.2, 1.9, 0.75 * fade, h.GOLD, 0.15)
			h.fx.now(Fx.HALO, h.fx.flat(hero, 3.0), h.GOLD, 0.0, 0.8 * fade)
			for k in 6:
				var a := _time * 0.5 + TAU * k / 6.0
				h.folk.put("cicek", Transform3D(Basis(Vector3.UP, a), hero + Vector3(cos(a), 0, sin(a)) * 1.25))
