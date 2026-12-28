extends "res://game/scripts/map/mechanics/kind.gd"
## Kaygan buz (GDD 17): ivme ve fren azalır, atılma uzar; ateş onu altı saniye eritip sıradan zemin yapar. Boşluğa kendiliğinden kaydırmaz.
## Hazırlık: içinde ışık yüzen parlak yüzey. An: kayma. Çevre: kar savrulur. İz: iki şeritli tırnak izi. Ses: buz gıcırtısı.
## Çizimi tek katmandır (buz.gdshader); komşu karolarla birleşir. Kırılan sarkıt ve donan su da kısa süre kaygan leke bırakır.

const LAYER := "buz"
const HEIGHT := 0.075
const SIDES: Array[Vector2i] = [Vector2i(0, -1), Vector2i(1, -1), Vector2i(1, 0), Vector2i(1, 1), Vector2i(0, 1), Vector2i(-1, 1), Vector2i(-1, 0), Vector2i(-1, -1)]

var tiles := {} ## Karo -> {"su": erimiş kalma süresi, "parca": çizim}
var spills: Array[Dictionary] = [] ## Geçici lekeler: {"at", "r", "left", "t"}
var _slide := Vector2.ZERO ## Kahramanın kayma hızı.
var _on := false
var _scratch := 0.0
var _creak := 0.0

func place() -> void:
	if land.room.painted:
		var quad := PlaneMesh.new()
		quad.size = Vector2.ONE * land.room.tile_size * 1.02
		var mat: ShaderMaterial = (load("res://game/scripts/map/air.gd") as GDScript).shader("buz")
		mat.render_priority = -1
		var theme: Dictionary = land.room.painted.theme
		var air: Color = Color(theme["ortam"]["renk"] as String) * (float(theme["ortam"]["guc"]) * 2.2) + Color(theme["ay"]["renk"] as String) * (float(theme["ay"]["guc"]) * 0.4)
		mat.set_shader_parameter("hava", Vector3(minf(air.r, 1.0), minf(air.g, 1.0), minf(air.b, 1.0)))
		land.room.painted.layers.define(LAYER, quad, mat)
	var grid: RefCounted = land.room.grid
	var want := int(grid.floor_count * float(cfg["oran"]))
	for guard in 60:
		if tiles.size() >= want:
			break
		var seeds: Array[int] = land.pick(rng, 1, 0.0, func(t: int) -> bool: return not tiles.has(t))
		if seeds.is_empty():
			break
		var blob: Array[int] = grid._grow(seeds[0], rng.randi_range(int(cfg["leke"][0]), int(cfg["leke"][1])))
		for tile in blob:
			if land.free_tile(tile) and not tiles.has(tile):
				tiles[tile] = {"su": 0.0}
	for tile: int in tiles:
		_paint(tile)

func clear() -> void:
	tiles.clear()
	spills.clear()
	_slide = Vector2.ZERO

func _paint(tile: int) -> void:
	if land.room.painted == null:
		return
	var grid: RefCounted = land.room.grid
	var at := Vector2i(tile % grid.width, tile / grid.width)
	var mask := 0
	for n in SIDES.size():
		var near := at + SIDES[n]
		if near.x >= 0 and near.y >= 0 and near.x < grid.width and near.y < grid.height and tiles.has(near.y * grid.width + near.x):
			mask |= 1 << n
	# Renk kanalı: komşular, erime, tohum.
	tiles[tile]["parca"] = land.room.painted.layers.add(LAYER, land.room.tile_center(tile) + Vector3(0, HEIGHT, 0), Basis.IDENTITY, Color(mask / 255.0, 0.0, fposmod(tile * 0.618, 1.0)), at)

func _tint(tile: int) -> void:
	if tiles[tile].has("parca"):
		var item: Dictionary = tiles[tile]["parca"]
		item["renk"].g = clampf(minf(tiles[tile]["su"], 1.0), 0.0, 1.0)
		land.room.painted.layers.move(item, item["yer"])

func spill(at: Vector3, radius: float, time: float) -> void:
	spills.append({"at": at, "r": radius, "left": time, "t": 0.0, "sure": time})

func slippery(at: Vector3) -> bool:
	for one in spills:
		if land.flat(one["at"], at) < one["r"]:
			return true
	if tiles.is_empty() or not land.inside(at):
		return false
	var tile: int = land.room.tile_at(at)
	return tiles.has(tile) and tiles[tile]["su"] <= 0.0 and land.room.is_walkable(at)

func affects(at: Vector3) -> Dictionary:
	return {"kaygan": float(cfg["ivme"])} if slippery(at) else {}

func tick(delta: float) -> void:
	_creak -= delta
	for n in range(spills.size() - 1, -1, -1):
		spills[n]["left"] -= delta
		spills[n]["t"] += delta
		if spills[n]["left"] <= 0.0:
			spills.remove_at(n)
	for tile: int in tiles:
		if tiles[tile]["su"] > 0.0:
			tiles[tile]["su"] -= delta
			if tiles[tile]["su"] < 1.0:
				_tint(tile)
			if tiles[tile]["su"] <= 0.0 and near_hero(land.room.tile_center(tile), 12.0):
				land.say("buz_donar", land.room.tile_center(tile))

func heat(at: Vector3, radius: float) -> void:
	for tile: int in land.tiles_within(at, radius, 1.0):
		if tiles.has(tile):
			if tiles[tile]["su"] <= 0.0:
				land.say("buz_erir", land.room.tile_center(tile))
				var s: Node3D = land.stage()
				if s:
					s.puff(land.room.tile_center(tile), 3, 1.0, 0.35, Color(0.8, 0.9, 1.0), Vector3(0, 0.8, 0))
			tiles[tile]["su"] = float(cfg["erime"])
			_tint(tile)
	for one in spills:
		if land.flat(one["at"], at) < one["r"] + radius:
			one["left"] = minf(one["left"], 0.2)

## Ayak yere tutunamaz: istenen hıza yavaş varılır, dururken de kayılır. Kenarda kendi isteği değilse durur.
func stride(at: Vector3, move: Vector2, delta: float, rush: bool) -> Vector2:
	var on := slippery(at)
	if not on or delta <= 0.0:
		_on = false
		_slide = move / delta if delta > 0.0 else Vector2.ZERO
		return move
	if rush:
		_slide = move / delta * 0.45
		return move * float(cfg["atilma_kat"])
	if not _on:
		_on = true
	var wish := move / delta
	_slide = _slide.move_toward(wish, float(cfg["tutunma"]) * float(cfg["ivme"]) * delta)
	var out := _slide * delta
	var ahead := at + Vector3(_slide.x, 0, _slide.y).normalized() * 0.45
	if not land.ground(ahead) and wish.dot(_slide) < _slide.length_squared() * 0.5:
		_slide = Vector2.ZERO
		return Vector2.ZERO
	var skid := (_slide - wish).length()
	_scratch += out.length()
	if skid > 1.6 and _creak <= 0.0:
		_creak = 0.55
		land.say("buz_gicirdar", at)
	if skid > 1.2 and _scratch > 0.42:
		_scratch = 0.0
		_trail(at, Vector3(_slide.x, 0, _slide.y))
	return out

func _trail(at: Vector3, way: Vector3) -> void:
	var s: Node3D = land.stage()
	if s == null:
		return
	var yaw := atan2(way.x, way.z)
	var side := Vector3(cos(yaw), 0, -sin(yaw)) * 0.13
	for n: float in [-1.0, 1.0]:
		s.sprites.mark(Sprites.CLAW, at + side * n, 0.42, 9.0, Color(0.86, 0.95, 1.0, 0.7), yaw)
	s.sprites.fly(Sprites.MIST, Sprites.FACE, at + Vector3(0, 0.15, 0), -way * 0.25 + Vector3(0, 0.6, 0), 0.6, 0.35, 0.8, Color(0.9, 0.96, 1.0, 0.4), 0.0, 0.0, 2.0)

func pace(s: RefCounted, i: int, move: Vector3, delta: float) -> Vector3:
	if delta <= 0.0 or s.defs[s.kind[i]].has("ucar") or not slippery(s.pos[i]):
		if s.mind[i].has("kayma"):
			s.mind[i].erase("kayma")
		return move
	var grip := float(cfg["tutunma"]) * float(cfg["ivme"]) * 0.6
	var slide: Vector3 = (s.mind[i].get("kayma", move / delta) as Vector3).move_toward(move / delta, grip * delta)
	s.mind[i]["kayma"] = slide
	return slide * delta

func draw(s: Node3D, _delta: float) -> void:
	for one in spills:
		if s.seen(one["at"], 16.0):
			var fade: float = minf(minf(one["t"] * 5.0, one["left"] * 1.5), 1.0)
			s.sprites.now(Sprites.FROST, Sprites.FLAT, one["at"] + Vector3(0, 0.12, 0), one["r"] * 2.2, 0.0, Color(0.72, 0.92, 1.0, 0.85 * fade), 0.5, one["r"] * 7.0)
