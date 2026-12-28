extends "res://game/scripts/map/mechanics/kind.gd"
## Çatlayan buz (`cokme_gorunum: buz`): 06'daki çökme kuralının aynısı, yalnız görünüşü ve sesi buzdur. Karoyu bu dosya seçmez, düşürmez.
## Hazırlık: beyaz çatlak, turuncu kenar (karonunki). An: kırılır, su sıçrar. Çevre: komşuda ince çatlak. İz: donan su mat kalır. Ses: üç perde çatlama.
## Düşen kahraman donarak çıkar: iki saniye yavaşlar.

const MAX := 72

var _state := {} ## Karo -> {"hal", "t", "ses"}
var _water: MultiMesh
var _node: MultiMeshInstance3D
var _was := Vector3.ZERO

func place() -> void:
	if land.room.painted == null:
		return
	var quad := PlaneMesh.new()
	quad.size = Vector2.ONE * land.room.tile_size * 1.3
	_water = MultiMesh.new()
	_water.transform_format = MultiMesh.TRANSFORM_3D
	_water.use_colors = true
	_water.mesh = quad
	_water.instance_count = MAX
	_water.visible_instance_count = 0
	_node = MultiMeshInstance3D.new()
	_node.multimesh = _water
	_node.material_override = (load("res://game/scripts/map/air.gd") as GDScript).shader("buz", {"su": 1.0})
	_node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_node.custom_aabb = AABB(Vector3(-400, -60, -400), Vector3(800, 120, 800))
	_node.visible = false
	land.add_child(_node)

func clear() -> void:
	_state.clear()
	if _node:
		_node.queue_free()
		_node = null

func tick(delta: float) -> void:
	_plunge()
	var grid: RefCounted = land.room.grid
	for tile: int in _state.keys():
		if not grid.active.has(tile):
			if grid.state[tile] == land.TileGrid.SAGLAM:
				_froze(tile)
			_state.erase(tile)
	for tile: int in grid.active:
		var now: int = grid.state[tile]
		var one: Dictionary = _state.get_or_add(tile, {"hal": -1, "t": 0.0, "ses": 0})
		one["t"] += delta
		if one["hal"] != now:
			one["hal"] = now
			one["t"] = 0.0
			if now == land.TileGrid.DUSUYOR:
				_break(tile)
		if now == land.TileGrid.UYARI:
			_crackle(tile, one)
	if _node:
		_fill()

## Üç perde: ince, orta, derin. Her perdede çatlak bir kol daha uzar.
func _crackle(tile: int, one: Dictionary) -> void:
	var step: float = float(land.room.grid.cfg["uyari_sn"]) / 3.0
	if one["ses"] >= 3 or one["t"] < step * one["ses"]:
		return
	one["ses"] += 1
	var at: Vector3 = land.room.tile_center(tile)
	if near_hero(at, 13.0):
		land.say("buz_catlar_%d" % one["ses"], at)
	var s: Node3D = land.stage()
	if s and s.seen(at, 17.0):
		s.sprites.fly(Sprites.CRACK, Sprites.FLAT, at + Vector3(rng.randf_range(-0.3, 0.3), 0.13, rng.randf_range(-0.3, 0.3)), Vector3.ZERO, step * (4.0 - one["ses"]) + 0.1, 0.7, 1.5 + 0.35 * one["ses"], Color(0.92, 0.98, 1.0, 0.95), 0.55)
		s.sprites.burst(Sprites.CHIP, Sprites.TUMBLE, at, 2, 1.6, 0.6, 0.12, Color(0.8, 0.95, 1.0), 0.3)

func _break(tile: int) -> void:
	var at: Vector3 = land.room.tile_center(tile)
	land.say("buz_kirilir", at)
	var s: Node3D = land.stage()
	if s and s.seen(at, 17.0):
		s.sprites.burst(Sprites.CHIP, Sprites.TUMBLE, at + Vector3(0, 0.2, 0), 5, 3.4, 0.9, 0.26, Color(0.75, 0.93, 1.0), 0.35)
		s.sprites.burst(Sprites.DROP, Sprites.STREAK, at + Vector3(0, 0.1, 0), 6, 4.2, 0.7, 0.2, Color(0.55, 0.8, 0.95), 0.3, 11.0)
		for side: int in land.room.grid.neighbors(tile):
			if land.room.grid.state[side] == land.TileGrid.SAGLAM: # Komşuda ince çatlak kalır.
				s.sprites.mark(Sprites.CRACK, (at + land.room.tile_center(side)) * 0.5 + (land.room.tile_center(side) - at) * 0.12, 1.1, 16.0, Color(0.85, 0.96, 1.0, 0.6), rng.randf() * TAU)

## Ateş suyu açık tutar: kırılan karo geç donar.
func heat(at: Vector3, radius: float) -> void:
	for tile: int in land.tiles_within(at, radius, 1.0):
		if _state.has(tile) and land.room.grid.state[tile] == land.TileGrid.YOK and not _state[tile].has("isindi"):
			_state[tile]["isindi"] = true
			land.room.grid.time_left[tile] += float(cfg["ates_gecikme"])
			land.say("buz_erir", land.room.tile_center(tile))

func _froze(tile: int) -> void:
	var at: Vector3 = land.room.tile_center(tile)
	land.say("buz_donar", at)
	var s: Node3D = land.stage()
	if s and s.seen(at, 17.0):
		s.sprites.mark(Sprites.FROST, at, 2.3, 22.0, Color(0.75, 0.88, 0.98, 0.6), rng.randf() * TAU)

## Suyun yüzü: düşen karonun yerinde kara su açılır, geri gelirken kapanır.
func _fill() -> void:
	var used := 0
	for tile: int in _state:
		if used >= MAX or _state[tile]["hal"] == land.TileGrid.UYARI:
			continue
		var t: float = _state[tile]["t"]
		var open := 1.0
		if _state[tile]["hal"] == land.TileGrid.DUSUYOR:
			open = minf(t * 4.0, 1.0)
		elif _state[tile]["hal"] == land.TileGrid.INIYOR:
			open = maxf(1.0 - t * 1.6, 0.0)
		_water.set_instance_transform(used, Transform3D(Basis.IDENTITY, land.room.tile_center(tile) + Vector3(0, -0.55, 0)))
		_water.set_instance_color(used, Color(1.0, open, fposmod(tile * 0.618, 1.0), clampf(1.0 - t * 0.7, 0.0, 1.0)))
		used += 1
	_water.visible_instance_count = used
	_node.visible = used > 0

func _plunge() -> void:
	var p: Node3D = land.player
	var before := _was
	_was = p.position
	if p.is_dashing() or not land.inside(before) or land.flat(before, p.position) < 0.5 or land.room.is_walkable(before) or land.room.is_blocked(before):
		return
	p.afflict("solgun", float(cfg["yavas"]), float(cfg["yavas_sn"]))
	land.say("suya_duser", p.position)
	land.did.emit("suya_dustu", p.position, {})
	var s: Node3D = land.stage()
	if s:
		s.sprites.burst(Sprites.DROP, Sprites.STREAK, p.position + Vector3(0, 0.8, 0), 9, 3.2, 0.8, 0.2, Color(0.6, 0.85, 1.0), 0.3, 10.0)
		s.sprites.mark(Sprites.FROST, p.position, 1.8, 6.0, Color(0.8, 0.95, 1.0, 0.8))
