extends RefCounted
## Fareyle yürürken boşluk ve sütunların etrafından dolaşan yol. `ground`: TileRoom.
## Pahalı karoya (`ground.costly`: spor bulutu, zıplatan şapka) gerek yoksa basılmaz; tıklanan yer orasıysa gidilir.

const MARGIN := 0.35 ## Gövdenin yarı genişliği.

## `to` için şimdi yürünecek nokta. Yol yoksa hedefe en yakın yere götürür; önündeki süsün yanından dolaşır.
static func next_point(ground: Object, from: Vector3, to: Vector3) -> Vector3:
	var solids: RefCounted = ground.get("solids")
	if solids == null:
		return _next_tile(ground, from, to)
	var on_plan: Vector3 = solids.detour.follow(from, to)
	if on_plan != Vector3.INF:
		return on_plan
	var next := _next_tile(ground, from, solids.rest(to, from))
	if solids.near_free(from, next):
		return next
	return solids.detour.around(from, to, next, _cells(ground, from, to)) # Taş var: karo yolundan, süslerin arasından.

static func _next_tile(ground: Object, from: Vector3, to: Vector3) -> Vector3:
	var costly: Dictionary = {} if ground.get("costly") == null else ground.costly
	var wary := not costly.is_empty()
	if is_clear(ground, from, to, _shunned(ground, from, to) if wary else {}):
		return to
	var cells := _cells(ground, from, to)
	# Düz gidilebilen en uzak durak.
	for n in range(cells.size() - 1, 0, -1):
		var at: Vector3 = ground.tile_center(cells[n].y * ground.grid.width + cells[n].x)
		if n == 1 or is_clear(ground, from, at, _shunned(ground, from, at) if wary else {}):
			return at
	return to if ground.tile_at(from) == ground.tile_at(to) else from # Duvara yaslıyken gövde payı düz yolu kapalı sayar; aynı karonun içi hep açıktır.

## Karo yolu; yol yoksa en yakına kadar.
static func _cells(ground: Object, from: Vector3, to: Vector3) -> Array[Vector2i]:
	var costly: Dictionary = {} if ground.get("costly") == null else ground.costly
	var grid: RefCounted = ground.grid
	var star := AStarGrid2D.new()
	star.region = Rect2i(0, 0, grid.width, grid.height)
	star.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	star.update()
	for i: int in grid.state.size():
		if not ground.is_walkable(ground.tile_center(i)):
			star.set_point_solid(Vector2i(i % grid.width, i / grid.width))
	for tile: int in costly:
		star.set_point_weight_scale(Vector2i(tile % grid.width, tile / grid.width), 1.0 + float(costly[tile]))
	var a: int = ground.tile_at(from)
	var b: int = ground.tile_at(to)
	star.set_point_solid(Vector2i(a % grid.width, a / grid.width), false)
	return star.get_id_path(Vector2i(a % grid.width, a / grid.width), Vector2i(b % grid.width, b / grid.width), true)

## Düz giderken basılmaması gereken pahalı karolar: durulan ve varılan yer sayılmaz.
static func _shunned(ground: Object, from: Vector3, to: Vector3) -> Dictionary:
	var out: Dictionary = ground.costly.duplicate()
	out.erase(ground.tile_at(from))
	out.erase(ground.tile_at(to))
	return out

## İki nokta arası gövde genişliğinde boş mu? `shun`: üstünden geçilmek istenmeyen karolar.
static func is_clear(ground: Object, from: Vector3, to: Vector3, shun := {}) -> bool:
	var way := Vector3(to.x - from.x, 0, to.z - from.z)
	var side := way.normalized().rotated(Vector3.UP, PI / 2) * MARGIN
	var steps := maxi(ceili(way.length() / 0.4), 1)
	for n in range(1, steps + 1):
		var at := from + way * (float(n) / steps)
		for offset: Vector3 in [Vector3.ZERO, side, -side]:
			if not ground.is_walkable(at + offset) or (not shun.is_empty() and shun.has(ground.tile_at(at + offset))):
				return false
	return true
