extends RefCounted
## Fareyle yürürken boşluk ve sütunların etrafından dolaşan yol. `ground`: TileRoom.
## Pahalı karoya (`ground.costly`: spor bulutu, zıplatan şapka) gerek yoksa basılmaz; tıklanan yer orasıysa gidilir.

const TileGrid := preload("res://game/scripts/map/tile_grid.gd")
const MARGIN := 0.35 ## Gövdenin yarı genişliği.

static var _star: AStarGrid2D ## Son yol ağı. Kurulduğu karolar aşağıdadır; her aramada şimdikilerle karşılaştırılır (_net).
static var _state := PackedByteArray()
static var _costly := {}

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
	# Aynı karo: komşu duvarın köşesine değen gövde yerinde kalmasın, karonun içi düz yürünür.
	return to if ground.tile_at(from) == ground.tile_at(to) else from

## Karo yolu; yol yoksa en yakına kadar.
static func _cells(ground: Object, from: Vector3, to: Vector3) -> Array[Vector2i]:
	var grid: RefCounted = ground.grid
	var star := _net(grid, {} if ground.get("costly") == null else ground.costly)
	var a: int = ground.tile_at(from)
	var b: int = ground.tile_at(to)
	var start := Vector2i(a % grid.width, a / grid.width)
	var shut := star.is_point_solid(start)
	star.set_point_solid(start, false)
	var path := star.get_id_path(start, Vector2i(b % grid.width, b / grid.width), true)
	star.set_point_solid(start, shut)
	return path

## Karoların yol ağı. Haber beklemez: karo durumu ve pahalı karolar içerikçe karşılaştırılır, yalnız değişen göz yenilenir.
## Böylece çöken, geri gelen, kasabayla değişen zemin kendiliğinden doğrudur.
static func _net(grid: RefCounted, costly: Dictionary) -> AStarGrid2D:
	var region := Rect2i(0, 0, grid.width, grid.height)
	if _star == null or _star.region != region or _state.size() != grid.state.size():
		_star = AStarGrid2D.new()
		_star.region = region
		_star.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
		_star.update()
		_state.resize(grid.state.size())
		_state.fill(TileGrid.SAGLAM)
		_costly = {}
	if _state != grid.state:
		for i: int in _state.size():
			if _state[i] != grid.state[i]:
				_star.set_point_solid(Vector2i(i % region.size.x, i / region.size.x), grid.state[i] != TileGrid.SAGLAM and grid.state[i] != TileGrid.UYARI)
		_state = grid.state.duplicate()
	if _costly != costly:
		for tile: int in _costly:
			_star.set_point_weight_scale(Vector2i(tile % region.size.x, tile / region.size.x), 1.0)
		for tile: int in costly:
			_star.set_point_weight_scale(Vector2i(tile % region.size.x, tile / region.size.x), 1.0 + float(costly[tile]))
		_costly = costly.duplicate()
	return _star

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
