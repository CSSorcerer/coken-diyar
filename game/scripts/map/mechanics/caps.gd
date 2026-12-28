extends "res://game/scripts/map/mechanics/kind.gd"
## Zıplatan şapka (GDD 17): üstüne basan, bastığı yöne savrulur; boşluğu aşar, havada vurulmaz. İneceği yer her zaman sağlamdır ve önceden görünür.
## Hazırlık: şapka çöker. An: fırlatır. Çevre: spor döker, komşu şapkalar sallanır. İz: çukur yavaş dolar. Ses: derin "bom".
## Canavar da uçar; hücumda yuvarlanan seker. Ana yol hiçbir zaman şapkaya muhtaç değildir.

const DIRS: Array[Vector2i] = [Vector2i.RIGHT, Vector2i.LEFT, Vector2i.DOWN, Vector2i.UP]
const TURNS := [0.0, 0.2, -0.2, 0.4, -0.4, 0.65, -0.65]
const LONGS := [1.0, 0.88, 1.12, 0.74, 1.25, 0.6, 0.45]
const BLUE := Color(0.45, 0.85, 1.0)

var caps: Array[Dictionary] = [] ## {"at", "sus", "bekle", "t", "ezik", "sallan"}
var hero := {} ## Kahramanın uçuşu: {"from", "to", "t", "sure", "sapka", "son"}
var _aim := {} ## Görünen uçuş çizgisi: {"from", "to"}

func place() -> void:
	var grid: RefCounted = land.room.grid
	var want: int = cfg["sayi"]
	# Önce boşluğun iki yakası: karşısı sağlam olan kıyıya, karşılığıyla birlikte.
	var steps: int = roundi(float(cfg["mesafe"]) / land.room.tile_size)
	for tile in land.pick(rng, want * 2, 3.0, _on_brink.bind(steps)):
		if caps.size() + 1 >= want:
			break
		var ways := DIRS.filter(func(d: Vector2i) -> bool: return _across(tile, d, steps))
		if ways.is_empty(): # Karşı yakasına bu arada şapka kondu.
			continue
		var way: Vector2i = ways[0]
		var other: int = tile + way.x * steps + way.y * steps * grid.width
		if land.free_tile(tile) and _clear(other):
			put(tile)
			put(other)
	for tile in land.pick(rng, want - caps.size(), 5.0, func(t: int) -> bool: return _clear(t) and grid.neighbors(t).filter(land.free_tile).size() == 4):
		put(tile)

func _on_brink(tile: int, steps: int) -> bool:
	return DIRS.any(func(d: Vector2i) -> bool: return _across(tile, d, steps))

func _across(tile: int, way: Vector2i, steps: int) -> bool:
	var grid: RefCounted = land.room.grid
	var at := Vector2i(tile % grid.width, tile / grid.width)
	var far := at + way * steps
	if far.x < 0 or far.y < 0 or far.x >= grid.width or far.y >= grid.height or not land.free_tile(far.y * grid.width + far.x):
		return false
	var hole := false
	for n in range(1, steps):
		var state: int = grid.state[(at.y + way.y * n) * grid.width + at.x + way.x * n]
		if state == land.TileGrid.SUTUN:
			return false
		hole = hole or state == land.TileGrid.BOSLUK
	return hole

## Başka şapkanın dibinde değil mi?
func _clear(tile: int) -> bool:
	return land.free_tile(tile) and caps.all(func(c: Dictionary) -> bool: return land.flat(c["at"], land.room.tile_center(tile)) >= 5.0)

## Karoya şapka diker; boss evresi de çağırabilir (`rise`: yerden çıkarak).
func put(tile: int, rise := false) -> void:
	var at: Vector3 = land.room.tile_center(tile)
	land.keep(tile, true)
	land.swarm.springs.append(at)
	caps.append({"at": at, "sus": land.prop("ziplatan", at, rng.randf() * TAU, rng.randf_range(0.95, 1.08)), "bekle": 0.0, "t": rng.randf() * 9.0, "ezik": 1.0 if rise else 0.0, "sallan": 0.0})
	land.cost(self, caps.reduce(func(sum: Dictionary, c: Dictionary) -> Dictionary: return sum.merged({land.room.tile_at(c["at"]): float(cfg["yol_agirlik"])}), {}))

func clear() -> void:
	left()
	caps.clear()
	land.swarm.springs.clear()
	land.cost(self, {})

## Bölgeden çıkıldı: havada kalan kahraman yere bırakılır.
func left() -> void:
	if not hero.is_empty():
		hero.clear()
		land.player.carried = false
		land.player.position.y = 0.0

func affects(at: Vector3) -> Dictionary:
	for c in caps:
		if land.flat(c["at"], at) < float(cfg["dokunma"]):
			return {"sapka": c["at"]}
	return {}

## `from`dan `way` yönüne inilecek yer: önce tam mesafe, olmazsa yakını ve yan açılar. Hiçbiri yoksa olduğu yer.
func landing(from: Vector3, way: Vector3) -> Vector3:
	for turn: float in TURNS:
		for long: float in LONGS:
			var to := from + way.rotated(Vector3.UP, turn) * float(cfg["mesafe"]) * long
			if fair(to) and _open_sky(from, to):
				return to
	return from

## İnilebilir mi: sağlam, süssüz, tuzaksız ve başka şapkanın üstü değil; kenarına da düşülmez.
func fair(to: Vector3) -> bool:
	for off: Vector3 in [Vector3.ZERO, Vector3(0.45, 0, 0), Vector3(-0.45, 0, 0), Vector3(0, 0, 0.45), Vector3(0, 0, -0.45)]:
		if not land.ground(to + off):
			return false
	return land.room.solids.hit(to).is_empty() and not land.traps.danger(to) and caps.all(func(c: Dictionary) -> bool: return land.flat(c["at"], to) > 1.1)

func _open_sky(from: Vector3, to: Vector3) -> bool:
	for n in range(1, 8):
		if land.room.is_blocked(from.lerp(to, n / 8.0)):
			return false
	return true

func tick(delta: float) -> void:
	_aim.clear()
	_fly_hero(delta)
	_fly_monsters(delta)
	for c in caps:
		c["t"] += delta
		c["bekle"] = maxf(c["bekle"] - delta, 0.0)
		c["sallan"] = maxf(c["sallan"] - delta, 0.0)
		if hero.get("sapka") != c or hero["t"] >= 0.0:
			c["ezik"] = move_toward(c["ezik"], 0.0, delta * (0.8 if c["bekle"] <= 0.0 else 9.0))
		if not near_hero(c["at"]):
			continue
		_step_on(c)
		var bend: float = 0.04 * sin(c["t"] * 2.0) + 0.16 * c["sallan"] * sin(c["t"] * 17.0)
		land.pose(c["sus"], 1.0 + 0.16 * c["ezik"] - bend * 0.4, 1.0 - 0.62 * c["ezik"] + bend)

func _step_on(c: Dictionary) -> void:
	var p: Node3D = land.player
	var gap: float = land.flat(p.position, c["at"])
	if hero.is_empty() and not p.is_dashing() and gap < float(cfg["gorunme"]):
		var way := Vector3(p.facing.x, 0, p.facing.y)
		var to_cap: Vector3 = c["at"] - p.position
		if gap > 0.35:
			way = Vector3(to_cap.x, 0, to_cap.z).normalized()
		if gap < float(cfg["dokunma"]) and c["bekle"] <= 0.0 and p.health.hp > 0.0:
			_launch(c, Vector3(p.facing.x, 0, p.facing.y))
		elif _aim.is_empty() or gap < land.flat(p.position, _aim["from"]):
			_aim.assign({"from": c["at"], "to": landing(c["at"], way), "yakin": 1.0 - gap / float(cfg["gorunme"])})
	if c["bekle"] > 0.0:
		return
	var s: RefCounted = land.swarm
	for i: int in s.count():
		if not s.awake[i] or s.falling[i] > 0.0 or s.mind[i].has("havada") or s.mind[i].has("gizli") or s.girth(i) > 0.0 or s.defs[s.kind[i]].has("ucar") or land.flat(s.pos[i], c["at"]) > float(cfg["dokunma"]):
			continue
		if s.phase[i] == 2 and s.defs[s.kind[i]].has("hucum_hizi"): # Hücumda yuvarlanan sekerek yön değiştirir.
			if s.defs[s.kind[i]].has("sekme"): # Kütük kendi seker (enemies/act2_log.gd, `swarm.springs`).
				continue
			var out: Vector3 = (s.pos[i] - c["at"]) * Vector3(1, 0, 1)
			s.aim[i] = (s.aim[i] as Vector3).bounce(out.normalized()) if out.length() > 0.05 else -s.aim[i]
			s.did.emit("seker", s.pos[i], {"id": s.kind[i]})
			_boom(c)
			return
		var way: Vector3 = (p.position - s.pos[i]) * Vector3(1, 0, 1)
		var to := landing(c["at"], way.normalized() if way.length() > 0.3 else Vector3.BACK)
		s.mind[i]["havada"] = {"from": s.pos[i], "to": to, "t": -float(cfg["coker"]), "sure": float(cfg["sure"]) * 1.15}
		_boom(c)
		return

func _launch(c: Dictionary, way: Vector3) -> void:
	var p: Node3D = land.player
	hero = {"from": p.position, "to": landing(c["at"], way), "t": -float(cfg["coker"]), "sure": float(cfg["sure"]), "sapka": c, "son": p.position}
	p.carried = true
	p.push = Vector3.ZERO
	if land.main:
		land.main.mouse.stop()
	land.say("sapka_coker", c["at"])

func _boom(c: Dictionary) -> void:
	c["bekle"] = float(cfg["bekleme"])
	c["ezik"] = maxf(c["ezik"], 0.8)
	for other in caps:
		if other != c and land.flat(other["at"], c["at"]) < 9.0:
			other["sallan"] = 1.0
	land.say("sapka_firlatir", c["at"])
	land.did.emit("sapka", c["at"], {})
	var s: Node3D = land.stage()
	if s and s.seen(c["at"], 18.0):
		s.gust(c["at"], 4.5, 1.0)
		s.shaken.emit(0.12)
		s.sprites.burst(Sprites.SPARK, Sprites.FACE, c["at"] + Vector3(0, 0.5, 0), 12, 4.2, 1.2, 0.2, BLUE, 1.0, 3.0)
		s.sprites.fly(Sprites.PUFFRING, Sprites.FLAT, c["at"] + Vector3(0, 0.3, 0), Vector3.ZERO, 0.5, 0.8, 4.4, BLUE, 1.0)
		s.puff(c["at"], 5, 1.2, 0.4, Color(0.5, 0.7, 0.9))

func _fly_hero(delta: float) -> void:
	if hero.is_empty():
		return
	var p: Node3D = land.player
	if land.flat(p.position, hero["son"]) > 2.5 or p.health.hp <= 0.0: # Başka yere taşındı: uçuş biter.
		left()
		return
	var before: float = hero["t"]
	hero["t"] += delta
	if hero["t"] < 0.0:
		hero["sapka"]["ezik"] = 1.0 + hero["t"] / float(cfg["coker"])
		return
	if before < 0.0:
		_boom(hero["sapka"])
	var k: float = minf(hero["t"] / float(hero["sure"]), 1.0)
	p.position = (hero["from"] as Vector3).lerp(hero["to"], k)
	p.position.y = 4.0 * float(cfg["yukseklik"]) * k * (1.0 - k)
	hero["son"] = p.position
	if k < 1.0:
		return
	# Uçarken karo düştüyse en yakın sağlam yere iner: iniş hep adildir.
	var end: Vector3 = hero["to"]
	hero.clear()
	p.position = end if land.ground(end) else land.room.nearest_safe(end)
	p.last_solid = p.position
	p.carried = false
	_touch_down(p.position)

func _touch_down(at: Vector3) -> void:
	land.say("sapka_inis", at)
	var s: Node3D = land.stage()
	if s and s.seen(at, 18.0):
		s.puff(at, 6, 1.4)
		s.gust(at, 2.6, 0.7)
		s.shaken.emit(0.1)

func _fly_monsters(delta: float) -> void:
	var s: RefCounted = land.swarm
	for i: int in s.count():
		if not s.mind[i].has("havada"):
			continue
		var f: Dictionary = s.mind[i]["havada"]
		f["t"] += delta
		var k: float = clampf(f["t"] / float(f["sure"]), 0.0, 1.0)
		s.pos[i] = (f["from"] as Vector3).lerp(f["to"], k)
		s.pos[i].y = 4.0 * float(cfg["yukseklik"]) * k * (1.0 - k)
		if k >= 1.0:
			s.mind[i].erase("havada")
			s.pos[i] = f["to"]
			if s.home[i].distance_to(f["to"]) > s.LEASH * 0.6:
				s.home[i] = f["to"]
			_touch_down(f["to"])

func draw(s: Node3D, _delta: float) -> void:
	var path := hero if not hero.is_empty() else _aim
	if path.is_empty():
		return
	var from: Vector3 = path["from"]
	var to: Vector3 = path["to"]
	var bright: float = 0.9 if not hero.is_empty() else clampf(0.25 + float(path["yakin"]), 0.0, 0.9)
	var clock: float = s.sprites.clock
	if from.distance_to(to) > 0.5:
		for n in range(1, 11): # Mektuptan uçuş çizgisi: şapka, içindeki yazının gideceği yeri gösterir.
			var k := fposmod(n / 10.0 + clock * 0.25, 1.0)
			s.sprites.now(Sprites.GLOW, Sprites.FACE, from.lerp(to, k) + Vector3(0, 0.3 + 4.0 * float(cfg["yukseklik"]) * k * (1.0 - k), 0), 0.34, 0.0, Color(BLUE, minf(bright * (0.4 + sin(k * PI)), 1.0)), 1.0)
	s.sprites.now(Sprites.RING, Sprites.FLAT, to + Vector3(0, 0.13, 0), 1.7 + 0.1 * sin(clock * 5.0), 0.0, Color(BLUE, bright), 1.0, clock)
	s.sprites.now(Sprites.RIPPLE, Sprites.FLAT, to + Vector3(0, 0.12, 0), 0.9 + fposmod(clock, 1.0) * 1.2, 0.0, Color(BLUE, bright * (1.0 - fposmod(clock, 1.0))), 1.0)
