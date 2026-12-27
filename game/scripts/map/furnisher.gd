extends RefCounted
## Bölgeyi tohumla döşer (GDD 15): süsler tek tek değil, sebebi olan küçük öbekler hâlinde konur.
## Çıktı satırı: [parça, x, z, dönüş (derece), ölçek, y, yatış]. Büyük parça yalnız `#` karoda durur.

const TileGrid := preload("res://game/scripts/map/tile_grid.gd")
const Groups := preload("res://game/scripts/map/prop_groups.gd")
const Rim := preload("res://game/scripts/map/rim.gd")
const SOLID := ["melek", "agac", "sutun", "sutun_kirik", "lahit", "lahit_kirik", "duvar_0", "duvar_1", "duvar_2", "duvar_3"] ## Yol keser.
const LAMP_EVERY := 5 ## Yol boyunca kaç karoda bir fener.
const SIDES: Array[Vector2i] = [Vector2i.RIGHT, Vector2i.LEFT, Vector2i.DOWN, Vector2i.UP]

var rng := RandomNumberGenerator.new()
var grid: RefCounted
var size := 2.0
var style := "" ## mezarlik | zindan | arena
var open_tiles := {} ## Süs konabilecek karolar.
var path := {} ## Giriş-çıkış yolu; büyük öbek konmaz.
var walk: Array[Vector2i] = []
var solid := {} ## `#` karodaki parça.
var out: Array = []
var _turns := {} ## Duvarın çeyrek dönüşü.

## `start` ve `exit` karo sırasıdır; çıkış yoksa -1.
static func run(rows: Array, tiles: RefCounted, tile_size: float, look: String, seed_value: int, start: int, exit: int) -> Array:
	var me := new()
	me.rng.seed = seed_value
	me.grid = tiles
	me.size = tile_size
	me.style = look
	for i: int in tiles.state.size():
		var cell := me.cell(i)
		if tiles.state[i] == TileGrid.SAGLAM and i != start and i != exit and (rows[cell.y] as String)[cell.x] != "T":
			me.open_tiles[cell] = true
	me._find_path(start, exit)
	me._stand_solids()
	me._light_path()
	Groups.place(me)
	Rim.place(me)
	return me.out

## Yalnız bölgenin dışı (kasaba: içini data/kasaba.json döşer).
static func surround(tiles: RefCounted, tile_size: float, look: String, seed_value: int) -> Array:
	var me := new()
	me.rng.seed = seed_value
	me.grid = tiles
	me.size = tile_size
	me.style = look
	Rim.place(me)
	return me.out

func cell(i: int) -> Vector2i:
	return Vector2i(i % grid.width, i / grid.width)

func state_at(at: Vector2i) -> int:
	if at.x < 0 or at.y < 0 or at.x >= grid.width or at.y >= grid.height:
		return -1
	return grid.state[at.y * grid.width + at.x]

func is_void(at: Vector2i) -> bool:
	return state_at(at) in [-1, TileGrid.BOSLUK]

func center(at: Vector2i) -> Vector3:
	return Vector3((at.x + 0.5 - grid.width * 0.5) * size, 0, (at.y + 0.5 - grid.height * 0.5) * size)

func put(part: String, at: Vector2i, x := 0.0, z := 0.0, turn := INF, scale := 0.0, y := 0.0, lean := 0.0) -> void:
	var spot := center(at)
	out.append([part, spot.x + x, spot.z + z, turn if turn != INF else rng.randf_range(0, 360), scale if scale > 0.0 else rng.randf_range(0.9, 1.1), y, lean])

func pick(kinds: Array) -> Variant:
	return kinds[rng.randi_range(0, kinds.size() - 1)]

func rubble() -> String:
	return "moloz_%d" % rng.randi_range(0, 4)

func chance(p: float) -> bool:
	return rng.randf() < p

func shuffled(cells: Array) -> Array:
	var list := cells.duplicate()
	for n in range(list.size() - 1, 0, -1):
		var k := rng.randi_range(0, n)
		var keep: Variant = list[n]
		list[n] = list[k]
		list[k] = keep
	return list

## Karonun boş komşuları; dört yön.
func open_sides(at: Vector2i) -> Array:
	return SIDES.filter(func(side: Vector2i) -> bool: return open_tiles.has(at + side))

func _find_path(start: int, exit: int) -> void:
	if exit < 0:
		return
	var star := AStarGrid2D.new()
	star.region = Rect2i(0, 0, grid.width, grid.height)
	star.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_NEVER
	star.update()
	for i: int in grid.state.size():
		star.set_point_solid(cell(i), grid.state[i] != TileGrid.SAGLAM)
	walk.assign(star.get_id_path(cell(start), cell(exit)))
	for at in walk:
		path[at] = true

## `#` karolar: bitişikse duvar (zindan), tekse sütun, lahit, heykel ya da ağaç. Komşular hep farklıdır.
func _stand_solids() -> void:
	for i: int in grid.state.size():
		if grid.state[i] != TileGrid.SUTUN:
			continue
		var at := cell(i)
		var joined := SIDES.any(func(side: Vector2i) -> bool: return state_at(at + side) == TileGrid.SUTUN)
		var kinds: Array
		if style == "zindan":
			kinds = ["duvar_0", "duvar_1", "duvar_2", "duvar_3"] if joined else ["sutun", "sutun", "sutun_kirik", "lahit", "lahit_kirik"]
		else:
			kinds = ["melek", "agac", "sutun", "sutun_kirik", "sutun_kirik"]
		var near: Array = []
		for side: Vector2i in SIDES + ([Vector2i(1, -1), Vector2i(-1, -1), Vector2i(2, 0), Vector2i(0, -2)] as Array[Vector2i]):
			near.append(solid.get(at + side, ""))
		var fresh := kinds.filter(func(kind: String) -> bool: return not near.has(kind))
		solid[at] = pick(fresh if not fresh.is_empty() else kinds)
		if joined and style == "zindan":
			_wall(at)
		else:
			_stand(at, solid[at])

## Duvar parçası çeyrek döner; aynı çeşit yan yana gelirse dönüşü komşusununkinden farklıdır.
func _wall(at: Vector2i) -> void:
	var turns := [0, 1, 2, 3]
	for side in SIDES:
		if solid.get(at + side) == solid[at]:
			turns.erase(_turns.get(at + side, -1))
	_turns[at] = pick(turns)
	put(solid[at], at, 0, 0, 90.0 * _turns[at], 1.0)

func _stand(at: Vector2i, kind: String) -> void:
	if kind == "melek":
		# Yas tutan melek yola bakar.
		put(kind, at, 0, 0, rng.randf_range(-35, 35))
	elif kind.begins_with("lahit"):
		put(kind, at, 0, 0, rng.randf_range(-14, 14), rng.randf_range(0.94, 1.04))
	else:
		put(kind, at)

## Fenerler giriş ile çıkış arasında aralıklı durur: ışık oyuncuyu yola çeker. Kolu yola uzanır.
func _light_path() -> void:
	for n in range(2, walk.size(), LAMP_EVERY):
		var best := Vector2i(-1, -1)
		var road := walk[n]
		for k: int in [n, n - 1, n + 1]:
			if k >= walk.size() or best.x >= 0:
				continue
			for side: Vector2i in shuffled(open_sides(walk[k])):
				if not path.has(walk[k] + side):
					best = walk[k] + side
					road = walk[k]
					break
		if best.x < 0:
			continue
		lamp(best, Vector2(road - best))
		if chance(0.35):
			put(rubble(), best, rng.randf_range(-0.7, 0.7), rng.randf_range(-0.7, 0.7))

func lamp(at: Vector2i, toward: Vector2) -> void:
	var way := toward.normalized()
	put("fener", at, -way.x * 0.45, -way.y * 0.45, rad_to_deg(atan2(-way.y, way.x)) + rng.randf_range(-14, 14), rng.randf_range(0.95, 1.08))
	open_tiles.erase(at)
