extends "res://game/scripts/map/mechanics/kind.gd"
## Spor bulutu (GDD 17): kese mektup tozunu kusar; bulutta kalan zehirlenir, ateş bulutu patlatır ve zincirler.
## Hazırlık: kese şişer. An: puf. Çevre: ot yatar, hayvan kaçar. İz: yerde sarı toz. Ses: solungaç, üç çeşit puf, boğuk gümleme.
## Kese vurulursa hemen kusar: bulut canavarın üstüne açılabilir. Mantardan olan canavar zehirden etkilenmez.

const DUST := Color(0.86, 0.68, 0.22)
const LIVE := 22.0

var sites: Array[Dictionary] = [] ## {"at", "sus", "hal": "" | "sis" | "bulut" | "fitil", "kalan", "t", "r"}
var _beat := 0.0

func place() -> void:
	for tile in land.pick(rng, int(cfg["sayi"]), 4.0, func(t: int) -> bool: return land.room.grid.neighbors(t).filter(land.free_tile).size() >= 3):
		var at: Vector3 = land.room.tile_center(tile) + Vector3(rng.randf_range(-0.25, 0.25), 0, rng.randf_range(-0.25, 0.25))
		land.keep(tile)
		sites.append({"at": at, "sus": land.prop("spor_kesesi", at, rng.randf_range(-0.4, 0.4), rng.randf_range(0.9, 1.08)), "hal": "", "kalan": rng.randf_range(1.0, float(cfg["aralik"][1])), "t": 0.0, "r": 0.0, "tohum": rng.randf() * TAU})

func clear() -> void:
	land.cost(self, {})
	sites.clear()

func clouds() -> Array[Dictionary]:
	return sites.filter(func(c: Dictionary) -> bool: return c["r"] > 0.0)

func _soothed(at: Vector3) -> bool:
	return land.calm.any(func(c: Dictionary) -> bool: return land.flat(c["at"], at) < c["r"])

func tick(delta: float) -> void:
	_beat -= delta
	for c in sites:
		var near := near_hero(c["at"], LIVE)
		c["t"] += delta
		c["kalan"] -= delta
		match c["hal"]:
			"":
				if c["kalan"] <= 0.0 and near and not _soothed(c["at"]):
					_swell(c, float(cfg["uyari"]))
			"sis":
				if c["kalan"] <= 0.0:
					_puff(c)
			"bulut":
				c["r"] = float(cfg["yaricap"]) * smoothstep(0.0, 0.45, c["t"]) * (1.0 if c["kalan"] > 0.5 else maxf(c["kalan"] / 0.5, 0.05))
				if c["kalan"] <= 0.0:
					_rest(c)
			"fitil":
				if c["kalan"] <= 0.0:
					_burst(c)
		if near:
			_pose(c)
	if _beat <= 0.0:
		_beat = float(cfg["ara"])
		_poison()

func _swell(c: Dictionary, time: float) -> void:
	c["hal"] = "sis"
	c["t"] = 0.0
	c["kalan"] = time
	land.say("kese_siser", c["at"])

func _puff(c: Dictionary) -> void:
	c["hal"] = "bulut"
	c["t"] = 0.0
	c["kalan"] = float(cfg["sure"])
	c["r"] = 0.1
	_costs()
	land.say("kese_puf", c["at"])
	land.did.emit("spor_puf", c["at"], {"yari": cfg["yaricap"]})
	var s: Node3D = land.stage()
	if s and s.seen(c["at"], 18.0):
		s.gust(c["at"], float(cfg["yaricap"]) * 2.2, 0.9)
		s.sprites.burst(Sprites.SPARK, Sprites.FACE, c["at"] + Vector3(0, 1.0, 0), 9, 2.6, 1.1, 0.16, DUST, 0.7, 1.5)
		s.sprites.mark(Sprites.PUFFRING, c["at"], 3.4, 26.0, Color(DUST.darkened(0.45), 0.75), rng.randf() * TAU, 0.0, 1.15)

func _rest(c: Dictionary) -> void:
	c["hal"] = ""
	c["r"] = 0.0
	c["kalan"] = rng.randf_range(cfg["aralik"][0], cfg["aralik"][1])
	_costs()

func _costs() -> void:
	var out := {}
	for c in clouds():
		out.merge(land.tiles_within(c["at"], float(cfg["yaricap"]), float(cfg["yol_agirlik"])))
	land.cost(self, out)

## Kese soluk alır; uyarıda titreyerek şişer, kusunca buruşur ve ağır ağır dolar.
func _pose(c: Dictionary) -> void:
	var wide := 1.0 + 0.02 * sin(c["t"] * 1.7 + c["tohum"])
	match c["hal"]:
		"sis":
			var k: float = clampf(c["t"] / float(cfg["uyari"]), 0.0, 1.0)
			wide = 1.0 + 0.34 * k * k + 0.03 * k * sin(c["t"] * 34.0)
		"bulut":
			wide = lerpf(0.72, 0.9, minf(c["t"] / float(cfg["sure"]), 1.0)) + 0.3 * maxf(0.0, 0.2 - c["t"])
	land.pose(c["sus"], wide, 0.45 + 0.55 * wide if wide < 1.0 else 1.0 + (wide - 1.0) * 0.7)

func _immune(s: RefCounted, i: int) -> bool:
	return s.defs[s.kind[i]].has("ucar") or Harm.resist(s, i, "zehir") >= 0.5

func _poison() -> void:
	var list := clouds()
	if list.is_empty():
		return
	var power: float = float(cfg["zehir"][0]) * land.swarm.power
	for c in list:
		if land.flat(land.player.position, c["at"]) < c["r"] and not land.player.is_dashing():
			land.player.afflict("zehir", float(cfg["zehir"][0]) * land.swarm.damage_power, cfg["zehir"][1])
			break
	for i: int in land.swarm.count():
		if land.swarm.awake[i] and land.swarm.falling[i] <= 0.0 and not _immune(land.swarm, i) and _at(land.swarm.pos[i], list):
			Harm.afflict(land.swarm, i, "zehir", power, cfg["zehir"][1])

func _at(at: Vector3, list: Array[Dictionary]) -> bool:
	for c in list:
		if land.flat(at, c["at"]) < c["r"]:
			return true
	return false

func affects(at: Vector3) -> Dictionary:
	return {"spor": true} if _at(at, clouds()) else {}

## Uyanık canavar kendi ayağıyla buluta girmez, kıyısından dolaşır; içindeyse çıkar.
func pace(s: RefCounted, i: int, move: Vector3, _delta: float) -> Vector3:
	for c in sites:
		if c["r"] <= 0.0:
			continue
		var out: Vector3 = s.pos[i] - c["at"]
		out.y = 0.0
		var gap := out.length()
		if gap > c["r"] + 0.5 or gap < c["r"] - 0.1 or gap < 0.05 or _immune(s, i):
			continue
		out /= gap
		var inward := -move.dot(out)
		if inward > 0.0:
			var side := Vector3(-out.z, 0, out.x)
			move += out * inward + side * (inward * (1.0 if move.dot(side) >= 0.0 else -1.0))
	return move

## Ateş: içinde ya da değen bulut kısa fitilden sonra patlar; patlama yanındakini de tutuşturur. Şişen kese de tutuşur.
func heat(at: Vector3, radius: float) -> void:
	for c in sites:
		if c["hal"] in ["bulut", "sis"] and land.flat(at, c["at"]) < maxf(c["r"], 0.6) + radius:
			c["hal"] = "fitil"
			c["kalan"] = float(cfg["fitil"])
			c["t"] = 0.0
			c["r"] = maxf(c["r"], 0.8)
			land.say("spor_tutusur", c["at"])

func blow(at: Vector3, radius: float) -> void:
	for c in sites:
		if c["hal"] == "" and c["kalan"] < float(cfg["aralik"][0]) and land.flat(at, c["at"]) < radius + 0.45:
			_swell(c, 0.3)

func _burst(c: Dictionary) -> void:
	var wide: float = float(cfg["yaricap"]) * float(cfg["patlama_kat"])
	var at: Vector3 = c["at"]
	_rest(c)
	var power: float = land.swarm.power
	land.swarm.damage_area(at, wide, float(cfg["patlama_canavar"]) * power, "ates")
	if land.flat(land.player.position, at) < wide and not land.player.is_dashing():
		land.player.health.damage(float(cfg["patlama_hasar"]) * land.swarm.damage_power, 0.6, false, "ates")
	land.say("spor_patlar", at)
	land.did.emit("spor_patlar", at, {"yari": wide})
	heat(at, wide - 0.3)
	var w: Node3D = land.ruin()
	if w:
		w.breakables.strike(at, wide * 0.7, w.cfg["guc"]["koli"], Vector3.INF, true)
		w.marks.add(w.marks.SCORCH, at, Vector2.ONE * wide * 1.5, w.marks.COOL)
		w.puffs.embers(at + Vector3(0, 0.5, 0), 10, 3.6)
		w.puffs.dust(at, 6, wide * 0.7, Vector3.ZERO, 0.5)
		w.shake.emit(0.3)
	var s: Node3D = land.stage()
	if s:
		s.flash(at + Vector3(0, 1.4, 0), Color(1.0, 0.62, 0.2), 5.0, 0.45, wide * 2.4)
		s.gust(at, wide * 2.4, 1.4)
		for n in 7:
			var way := Vector3.RIGHT.rotated(Vector3.UP, TAU * n / 7.0)
			s.sprites.fly(Sprites.TONGUE + n % 2, Sprites.FACE, at + way * wide * 0.35 + Vector3(0, 0.6, 0), way * wide * 1.3 + Vector3(0, 1.2, 0), 0.55, 1.6, 2.6, Color(1.0, 0.66, 0.25), 1.0, 0.0, 2.4)
		s.sprites.fly(Sprites.PUFFRING, Sprites.FLAT, at + Vector3(0, 0.15, 0), Vector3.ZERO, 0.5, 1.0, wide * 2.3, Color(1.0, 0.75, 0.35), 1.0)

func draw(s: Node3D, _delta: float) -> void:
	for c in sites:
		if c["hal"] == "" or not s.seen(c["at"], 19.0):
			continue
		var at: Vector3 = c["at"]
		var t: float = c["t"]
		if c["hal"] == "sis":
			# Ağızlardan sızan toz ve yerde büyüyen soluk halka: nereye yayılacağı bellidir.
			var k: float = clampf(t / float(cfg["uyari"]), 0.0, 1.0)
			s.sprites.now(Sprites.RING, Sprites.FLAT, at + Vector3(0, 0.13, 0), float(cfg["yaricap"]) * 2.0 * (0.55 + 0.45 * k), 0.0, Color(1.0, 0.62, 0.18, 0.3 + 0.5 * k), 0.8)
			for n in 3:
				var up := fposmod(t * 1.6 + n * 0.33, 1.0)
				s.sprites.now(Sprites.MIST + n % 2, Sprites.FACE, at + Vector3(sin(n * 2.1) * 0.25, 0.95 + up * 0.7, cos(n * 2.1) * 0.2), 0.5 + up * 0.5, 0.0, Color(DUST, 0.5 * (1.0 - up)), 0.25, n + t)
			continue
		var r: float = c["r"]
		var hot: bool = c["hal"] == "fitil"
		var tone := Color(1.0, 0.55, 0.15) if hot else DUST
		var thick: float = minf(r / float(cfg["yaricap"]), 1.0)
		s.sprites.now(Sprites.RING, Sprites.FLAT, at + Vector3(0, 0.13, 0), r * 2.05, 0.0, Color(1.0, 0.66, 0.2, 0.5 * thick), 0.6)
		for n in 8:
			var a: float = c["tohum"] + n * 0.785 + t * (0.22 if n % 2 else -0.16)
			var far: float = r * (0.62 if n % 2 else 0.3)
			s.sprites.now(Sprites.MIST + n % 2, Sprites.FACE, at + Vector3(cos(a) * far, 0.55 + 0.22 * sin(t * 1.1 + n * 1.9), sin(a) * far), r * 1.15, 0.0, Color(tone.darkened(0.1 * (n % 3)), 0.42 * thick), 1.0 if hot else 0.22, a)
		for n in 5: # İçinde dönen harf parıltıları: toz, mürekkeptendir.
			var b: float = c["tohum"] * 2.0 + n * 1.26 + t * 0.7
			s.sprites.now(Sprites.RUNE + n % 2 if n < 2 else Sprites.SPARK, Sprites.FACE, at + Vector3(cos(b) * r * 0.7, 0.5 + fposmod(t * 0.35 + n * 0.2, 1.0) * 1.3, sin(b) * r * 0.7), 0.2, 0.0, Color(1.0, 0.86, 0.45, 0.8 * thick), 0.9, b)
