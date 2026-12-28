extends "res://game/scripts/map/mechanics/kind.gd"
## Zemindeki dev çark (GDD 17): 3x3 karoyu kaplar, üstündekini döndürür. Komşu çark ters döner. Zaman durunca o da durur.
## Hazırlık: diş atlar, bütün çark irkilir. An: döner. Çevre: komşusu ters döner. İz: yağ halkası. Ses: düzenli takırtı.

const OIL := Color(0.03, 0.022, 0.02, 0.75)

var wheels: Array[Dictionary] = [] ## {"at", "yon": 1/-1, "a": açı, "sus", "atla", "itme"}
var _clack := 0.0

func place() -> void:
	var grid: RefCounted = land.room.grid
	var spots: Array[int] = []
	for tile: int in grid.state.size():
		if _fits(tile):
			spots.append(tile)
	while wheels.size() < int(cfg["sayi"]) and not spots.is_empty():
		# Önce bir öncekinin komşusu (dişleri birbirine geçer), sonra uzak bir yer.
		var last: Vector3 = wheels[-1]["at"] if wheels.size() % 2 == 1 else Vector3.INF
		var pool := spots.filter(func(t: int) -> bool: return last != Vector3.INF and absf(land.flat(land.room.tile_center(t), last) - 6.0) < 0.1)
		var beside := not pool.is_empty()
		if not beside:
			pool = spots.filter(func(t: int) -> bool: return wheels.all(func(w: Dictionary) -> bool: return land.flat(land.room.tile_center(t), w["at"]) > 11.0))
		if pool.is_empty():
			break
		var tile: int = pool[rng.randi_range(0, pool.size() - 1)]
		_seat(tile, -float(wheels[-1]["yon"]) if beside else (1.0 if rng.randf() < 0.5 else -1.0))
		spots = spots.filter(_fits)

func _block(tile: int) -> Array[int]:
	var w: int = land.room.grid.width
	var out: Array[int] = []
	for y in [-1, 0, 1]:
		for x in [-1, 0, 1]:
			out.append(tile + y * w + x)
	return out

func _fits(tile: int) -> bool:
	var grid: RefCounted = land.room.grid
	var x: int = tile % grid.width
	var y: int = tile / grid.width
	return x > 0 and y > 0 and x < grid.width - 1 and y < grid.height - 1 and _block(tile).all(land.free_tile)

func _seat(tile: int, way: float) -> void:
	for one in _block(tile):
		land.keep(one, true)
	var at: Vector3 = land.room.tile_center(tile)
	wheels.append({"at": at, "yon": way, "a": rng.randf() * TAU, "sus": land.prop("disli_buyuk", at + Vector3(0, 0.03, 0)), "atla": rng.randf_range(cfg["atlama"][0], cfg["atlama"][1]), "itme": 0.0})

func clear() -> void:
	wheels.clear()

func wheel_at(at: Vector3) -> Dictionary:
	for w in wheels:
		if land.flat(w["at"], at) < float(cfg["yaricap"]):
			return w
	return {}

func affects(at: Vector3) -> Dictionary:
	var w := wheel_at(at)
	return {} if w.is_empty() else {"cark": float(w["yon"]) * float(cfg["hiz"])}

func _held() -> bool:
	return land.by.has("durus") and land.by["durus"].held()

## Çark bu karede kaç radyan döner: diş atlarken bir an geri çeker, sonra atılır.
func _turn(w: Dictionary, delta: float) -> float:
	var jerk := 0.0
	if w["itme"] > 0.0:
		jerk = -0.8 if w["itme"] > 0.35 else 3.2 * w["itme"] / 0.35
	return float(w["yon"]) * (float(cfg["hiz"]) + jerk) * delta * land_pace()

func land_pace() -> float:
	return land.by["durus"].pace_now() if land.by.has("durus") else 1.0

func _carry(at: Vector3, delta: float) -> Vector3:
	var w := wheel_at(at)
	if w.is_empty() or _held():
		return Vector3.ZERO
	var off: Vector3 = (at - w["at"]) * Vector3(1, 0, 1)
	var next := off.rotated(Vector3.UP, _turn(w, delta))
	return next - off if not land.room.is_blocked(w["at"] + next) else Vector3.ZERO

func stride(at: Vector3, move: Vector2, delta: float, rush: bool) -> Vector2:
	if rush:
		return move
	var add := _carry(at, delta)
	return move + Vector2(add.x, add.z)

func pace(s: RefCounted, i: int, move: Vector3, delta: float) -> Vector3:
	return move if s.girth(i) > 0.0 or s.defs[s.kind[i]].has("ucar") else move + _carry(s.pos[i], delta)

func tick(delta: float) -> void:
	_clack -= delta * land_pace()
	for w in wheels:
		if _held():
			continue
		w["a"] += _turn(w, delta)
		w["itme"] = maxf(w["itme"] - delta, 0.0)
		if not near_hero(w["at"], 24.0):
			continue
		if land.room.painted:
			land.room.painted.layers.move(w["sus"]["parca"], Transform3D(Basis(Vector3.UP, w["a"]), w["sus"]["at"]))
		w["atla"] -= delta
		if w["atla"] <= 0.0:
			w["atla"] = rng.randf_range(cfg["atlama"][0], cfg["atlama"][1])
			w["itme"] = 0.5
			_skip(w)
		if _clack <= 0.0 and near_hero(w["at"], 11.0):
			_clack = float(cfg["ses_ara"])
			land.say("cark_takirdar", w["at"])

func _skip(w: Dictionary) -> void:
	if near_hero(w["at"], 13.0):
		land.say("cark_atlar", w["at"])
	var s: Node3D = land.stage()
	if s == null or not s.seen(w["at"], 15.0):
		return
	var a := rng.randf() * TAU
	var tooth: Vector3 = w["at"] + Vector3(cos(a), 0.06, sin(a)) * Vector3(2.85, 1, 2.85)
	s.sprites.burst(Sprites.SPARK, Sprites.STREAK, tooth, 7, 3.4, 0.5, 0.11, Color(1.0, 0.78, 0.4), 1.0, 9.0)
	s.puff(tooth, 2, 0.5)
	s.sprites.mark(Sprites.PUFFRING, w["at"] + Vector3(cos(a), 0, sin(a)) * 3.0, 1.1, 30.0, OIL, a) # Diş her atladığında biraz yağ kusar.

func draw(s: Node3D, _delta: float) -> void:
	for w in wheels:
		if s.seen(w["at"], 17.0): # Kenarı ışığı yakalar: basınca döneceği uzaktan bellidir.
			s.sprites.now(Sprites.RING, Sprites.FLAT, w["at"] + Vector3(0, 0.17, 0), 6.1, 0.0, Color(1.0, 0.78, 0.42, 0.30 + 0.35 * w["itme"]), 0.7, w["a"])
