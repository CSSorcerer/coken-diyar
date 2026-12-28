extends RefCounted
## Fareyle yürürken boşluk ve sütunların etrafından dolaşan yol. `ground`: TileRoom.

const MARGIN := 0.35 ## Gövdenin yarı genişliği.

## `to` için şimdi yürünecek nokta. Yol yoksa hedefe en yakın yere götürür; önündeki süsün yanından dolaşır.
static func next_point(ground: Object, from: Vector3, to: Vector3) -> Vector3:
	var solids: RefCounted = ground.get("solids")
	if solids == null:
		return _next_tile(ground, from, to)
	return solids.around(from, _next_tile(ground, from, solids.rest(to, from)))

static func _next_tile(ground: Object, from: Vector3, to: Vector3) -> Vector3:
	if is_clear(ground, from, to):
		return to
	var grid: RefCounted = ground.grid
	var star := AStarGrid2D.new()
	star.region = Rect2i(0, 0, grid.width, grid.height)
	star.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	star.update()
	for i: int in grid.state.size():
		if not ground.is_walkable(ground.tile_center(i)):
			star.set_point_solid(Vector2i(i % grid.width, i / grid.width))
	var a: int = ground.tile_at(from)
	var b: int = ground.tile_at(to)
	star.set_point_solid(Vector2i(a % grid.width, a / grid.width), false)
	var cells := star.get_id_path(Vector2i(a % grid.width, a / grid.width), Vector2i(b % grid.width, b / grid.width), true)
	# Düz gidilebilen en uzak durak.
	for n in range(cells.size() - 1, 0, -1):
		var at: Vector3 = ground.tile_center(cells[n].y * grid.width + cells[n].x)
		if n == 1 or is_clear(ground, from, at):
			return at
	return from

## İki nokta arası gövde genişliğinde boş mu?
static func is_clear(ground: Object, from: Vector3, to: Vector3) -> bool:
	var way := Vector3(to.x - from.x, 0, to.z - from.z)
	var side := way.normalized().rotated(Vector3.UP, PI / 2) * MARGIN
	var steps := maxi(ceili(way.length() / 0.4), 1)
	for n in range(1, steps + 1):
		var at := from + way * (float(n) / steps)
		for offset: Vector3 in [Vector3.ZERO, side, -side]:
			if not ground.is_walkable(at + offset):
				return false
	return true
