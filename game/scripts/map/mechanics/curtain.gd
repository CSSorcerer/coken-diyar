extends "res://game/scripts/map/mechanics/kind.gd"
## Su perdesi (GDD 17): çatıdan dökülürken durmuş ince su. Mermiyi tutar, yürüyen geçer; soğuk yetenek onu dört saniyelik duvara çevirir.
## Hazırlık: perde titrer. An: mermi içine saplanıp asılı kalır. Çevre: balıklar yön değiştirir. İz: yerde ıslak hat. Ses: boğuk şlap, donan cam.
## Kahraman, canavar ve boss aynı kurala uyar. Perdeden geçenin ateşi söner.

const Water := preload("res://game/scripts/map/mechanics/water.gd")
const Status := preload("res://game/scripts/skills/status.gd")
const FOAM := Color(0.86, 1.0, 0.97)
const PANEL := 2.0 ## Bir parçanın eni.
const THICK := 0.24
const CLOSE := 0.5 ## Donmuş duvara bu kadar yaklaşılır.

var sites: Array[Dictionary] = [] ## {"at", "ek": hat yönü, "dik": geçiş yönü, "yari", "don", "titrer", "parca", "balik", "saplanan"}
var _sides := {} ## Kahramanın hangi yanda olduğu.

func place() -> void:
	Water.paint(land, "su_perdesi", 0.0)
	Water.paint(land, "birikinti", 2.0)
	var wide: int = land.room.grid.width
	var count := int(cfg["parca"])
	for guard in 200:
		if sites.size() >= int(cfg["sayi"]):
			return
		var along := Vector2i.RIGHT if rng.randf() < 0.72 else Vector2i.DOWN # Çoğu kameraya bakar.
		var list: Array[int] = land.pick(rng, 1, 0.0)
		if list.is_empty():
			return
		var step := along.y * wide + along.x
		var tiles := range(count).map(func(n: int) -> int: return list[0] + step * n)
		var row: int = list[0] / wide
		if not tiles.all(func(t: int) -> bool: return t < land.room.grid.state.size() and (along.y == 1 or t / wide == row) and land.free_tile(t)):
			continue
		var at: Vector3 = (land.room.tile_center(tiles[0]) + land.room.tile_center(tiles[-1])) * 0.5
		if sites.any(func(c: Dictionary) -> bool: return land.flat(c["at"], at) < 11.0):
			continue
		if guard < 120 and not _anchored(tiles, step): # Önce iki ucundan birini duvara dayayan yer aranır.
			continue
		_hang(at, along, tiles)

func _anchored(tiles: Array, step: int) -> bool:
	return [tiles[0] - step, tiles[-1] + step].any(func(t: int) -> bool: return t >= 0 and t < land.room.grid.state.size() and land.room.grid.state[t] in [land.TileGrid.SUTUN, land.TileGrid.BOSLUK])

func _hang(at: Vector3, along: Vector2i, tiles: Array) -> void:
	var line := Vector3(along.x, 0, along.y)
	var turn := Basis(Vector3.UP, 0.0 if along.x else -PI / 2.0)
	var c := {"at": at, "ek": line, "dik": Vector3(-line.z, 0, line.x), "yari": tiles.size() * land.room.tile_size * 0.5 + 0.1, "don": 0.0, "buz": 0.0, "titrer": 0.0,
		"t": rng.randf() * 9.0, "karo": tiles, "yon": turn, "parca": [], "balik": [], "saplanan": [], "bas": 1.0, "dondu": 1.0}
	for n in tiles.size():
		land.keep(tiles[n])
		var spot: Vector3 = land.room.tile_center(tiles[n])
		c["parca"].append(Water.put(land, "su_perdesi", spot, turn))
		c["balik"].append({"cizim": Water.fish(land, spot), "x": rng.randf_range(-0.6, 0.6), "y": rng.randf_range(0.7, 1.8), "boy": rng.randf_range(0.55, 0.9)})
	c["iz"] = Water.put(land, "birikinti", at + Vector3(0, 0.05, 0), turn.scaled_local(Vector3(c["yari"] * 1.05, 1.0, 0.55)))
	Water.show(land, c["iz"], at + Vector3(0, 0.05, 0), turn.scaled_local(Vector3(c["yari"] * 1.05, 1.0, 0.55)), Color(0, 1.0, 0.3))
	sites.append(c)

func clear() -> void:
	land.cost(self, {})
	sites.clear()
	_sides.clear()

func _off(c: Dictionary, at: Vector3) -> float:
	return (at - (c["at"] as Vector3)).dot(c["dik"])

func _along(c: Dictionary, at: Vector3) -> float:
	return absf((at - (c["at"] as Vector3)).dot(c["ek"]))

func frozen(c: Dictionary) -> bool:
	return c["don"] > 0.0

func tick(delta: float) -> void:
	for n in sites.size():
		var c := sites[n]
		if not near_hero(c["at"], 24.0):
			continue
		c["t"] += delta * (1.0 - 0.95 * c["buz"])
		c["titrer"] = maxf(c["titrer"] - delta * 1.6, 0.0)
		var before: float = c["don"]
		c["don"] = maxf(before - delta, 0.0)
		c["buz"] = move_toward(c["buz"], 1.0 if frozen(c) else 0.0, delta * (7.0 if frozen(c) else 2.5))
		if before > 0.0 and not frozen(c):
			_thaw(c)
		c["dondu"] = move_toward(c["dondu"], c["bas"], delta * 5.0)
		_shots(c, land.swarm.shots, "dir", delta)
		if land.main:
			_shots(c, land.main.arsenal_view.arsenal.shots, "vel", delta)
		for k in range(c["saplanan"].size() - 1, -1, -1):
			c["saplanan"][k]["t"] -= delta if not frozen(c) else 0.0
			if c["saplanan"][k]["t"] <= 0.0:
				c["saplanan"].remove_at(k)
		_walk(n, c)
		_pose(c)

## Perdeye değen mermi içinde kalır; donmuş perdede parçalanır.
func _shots(c: Dictionary, list: Array, key: String, delta: float) -> void:
	for n in range(list.size() - 1, -1, -1):
		var shot: Dictionary = list[n]
		var at: Vector3 = shot["pos"]
		var was: Vector3 = at - (shot[key] as Vector3) * float(shot.get("speed", 1.0)) * delta
		var crossed := _off(c, at) * _off(c, was) < 0.0
		if crossed: # Düşük karede bir adımda öte yana geçen de perdede kalır.
			at = was.lerp(at, _off(c, was) / (_off(c, was) - _off(c, at)))
		if absf(_off(c, at)) > THICK or _along(c, at) > c["yari"]:
			continue
		if not crossed and (shot[key] as Vector3).dot(c["dik"]) * _off(c, at) > 0.0 and absf(_off(c, at)) > 0.1: # İçinden doğan mermi çıkıp gider.
			continue
		list.remove_at(n)
		_ripple(c, 0.7)
		if frozen(c):
			land.say("perde_buz_seker", at)
			_chips(at, 5)
			continue
		c["saplanan"].append({"yer": Vector3(at.x, clampf(at.y, 0.7, 1.6), at.z), "t": float(cfg["asili"]), "renk": Color(1.0, 0.82, 0.45) if key == "vel" else Color(0.45, 1.0, 0.7)})
		land.say("perde_tutar", at)

## Titreşim ve balıkların dönüşü.
func _ripple(c: Dictionary, power: float) -> void:
	if c["titrer"] < 0.3:
		c["bas"] = -c["bas"]
	c["titrer"] = maxf(c["titrer"], power)

func _walk(n: int, c: Dictionary) -> void:
	var at: Vector3 = land.player.position
	var side := signf(_off(c, at)) if _along(c, at) < c["yari"] and absf(_off(c, at)) < 1.5 else 0.0
	if side != 0.0 and _sides.get(n, 0.0) == -side:
		_through(c, at)
	_sides[n] = side

func _through(c: Dictionary, at: Vector3) -> void:
	_ripple(c, 1.0)
	Status.end(land.player.fx, "yanik")
	land.say("perde_gecilir", at)
	land.did.emit("perdeden_gecti", at, {})
	var s: Node3D = land.stage()
	if s:
		s.sprites.burst(Sprites.DROP, Sprites.STREAK, at + Vector3(0, 1.1, 0), 9, 3.0, 0.7, 0.12, FOAM, 0.5, 8.0)
		s.sprites.mark(Sprites.RIPPLE, at, 1.5, 12.0, Color(0.1, 0.3, 0.32, 0.8), rng.randf() * TAU)

func affects(at: Vector3) -> Dictionary:
	for c in sites:
		if absf(_off(c, at)) < 0.6 and _along(c, at) < c["yari"]:
			return {"perde": true, "duvar": frozen(c)}
	return {}

# --- Soğuk ---

func chill(at: Vector3, radius: float) -> void:
	for c in sites:
		if absf(_off(c, at)) > radius + 0.4 or _along(c, at) > c["yari"] + radius:
			continue
		if not frozen(c):
			land.say("perde_donar", c["at"])
			_chips(c["at"] + Vector3(0, 1.2, 0), 8)
		c["don"] = float(cfg["don_sn"])
	_costs()

## Donmuş perdelerin hepsi yolu ağırlaştırır.
func _costs() -> void:
	var tiles := {}
	for c in sites:
		for tile: int in c["karo"] if frozen(c) else []:
			tiles[tile] = float(cfg["yol_agirlik"])
	land.cost(self, tiles)

func heat(at: Vector3, radius: float) -> void:
	for c in sites:
		if frozen(c) and absf(_off(c, at)) < radius + 0.3 and _along(c, at) < c["yari"] + radius:
			c["don"] = 0.0
			_thaw(c)

func _thaw(c: Dictionary) -> void:
	_costs()
	_ripple(c, 1.0)
	land.say("perde_cozulur", c["at"])

func _chips(at: Vector3, count: int) -> void:
	var s: Node3D = land.stage()
	if s and s.seen(at, 18.0):
		s.sprites.burst(Sprites.CHIP, Sprites.TUMBLE, at, count, 3.0, 0.9, 0.16, Color(0.8, 0.96, 1.0), 0.4)

## Donmuş perdenin içinden geçilmez; boyunca kayılır.
func _stop(at: Vector3, move: Vector3) -> Vector3:
	for c in sites:
		if not frozen(c) or _along(c, at + move) > c["yari"]:
			continue
		var off := _off(c, at)
		var into := move.dot(c["dik"])
		if off * into < 0.0 and absf(off + into) < CLOSE or off * (off + into) < 0.0:
			move -= (c["dik"] as Vector3) * into
	return move

func stride(at: Vector3, move: Vector2, _delta: float, _rush: bool) -> Vector2:
	var out := _stop(at, Vector3(move.x, 0, move.y))
	return Vector2(out.x, out.z)

func pace(s: RefCounted, i: int, move: Vector3, _delta: float) -> Vector3:
	for c in sites:
		if c["titrer"] < 0.2 and absf(_off(c, s.pos[i])) < 0.3 and _along(c, s.pos[i]) < c["yari"]:
			_ripple(c, 0.8)
			Status.end(s.fx[i], "yanik")
	return _stop(s.pos[i], move)

# --- Görüntü ---

func _pose(c: Dictionary) -> void:
	for n in c["parca"].size():
		var item: Dictionary = c["parca"][n]
		if item.is_empty():
			return
		var spot: Vector3 = land.room.tile_center(c["karo"][n])
		Water.show(land, item, spot, c["yon"], Color(c["buz"], c["titrer"], 0.2 * n))
		var f: Dictionary = c["balik"][n]
		var swim: float = sin(c["t"] * 0.5 + n * 2.0) * 0.25
		var at: Vector3 = spot + (c["ek"] as Vector3) * (f["x"] + swim) + Vector3(0, f["y"] + 0.05 * sin(c["t"] + n), 0) + (c["dik"] as Vector3) * 0.16
		var face := Basis(Vector3.UP, (1.0 - c["dondu"] * (1.0 if n % 2 else -1.0)) * PI / 2.0 + 0.12 * sin(c["t"] * 2.2 + n))
		land.room.painted.layers.move(f["cizim"], Transform3D(((c["yon"] as Basis) * face).scaled(Vector3.ONE * f["boy"]), at))

func draw(s: Node3D, _delta: float) -> void:
	for c in sites:
		for k: Dictionary in c["saplanan"]: # Işığı içinde ağır ağır söner.
			var glow := minf(k["t"], 1.0)
			s.sprites.now(Sprites.GLOW, Sprites.FACE, k["yer"], 0.9, 0.0, Color(k["renk"], 0.75 * glow), 0.9)
			s.sprites.now(Sprites.RING, Sprites.FACE, k["yer"], 0.35 + 0.5 * (float(cfg["asili"]) - k["t"]) / float(cfg["asili"]), 0.0, Color(FOAM, 0.4 * glow), 0.6)
