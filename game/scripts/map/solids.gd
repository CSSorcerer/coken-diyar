extends RefCounted
## `#` karoda durmayan süslere yumuşak çarpma (GDD 06): mezar taşı, tezgâh, kuyu, parmaklık... Her süs birkaç dairedir.
## Kural: hiçbir daire yolu kapatamaz. Her karonun boş yeri tek parça kalır ve açık komşusuna geçer (kurulurken sınanır);
## kapatan daire çarpmaz olur. Böylece karo düzeyindeki yol bulma ve çökmenin güvenlik kuralı aynen doğrudur.

const TileGrid := preload("res://game/scripts/map/tile_grid.gd")
const PATH := "res://data/carpisma.json"
const CELL := 1.0 ## Arama ızgarası (m).
const SUB := 5 ## Bir karo, kenar başına bu kadar noktayla sınanır.
const LOOK := 3.0 ## Yürürken bu kadar ilerideki süsün yanından dolaşılır.
const FINE := 0.4 ## Dolaşma ızgarası.
const MARGIN := 1.8

static var _table := {}

var body := 0.3 ## Kahramanın ve canavarın yarı genişliği.
var dropped := 0 ## Yolu kapattığı için çarpmaz yapılan daire sayısı.
var _room: Node3D
var _near := {} ## Izgara hücresi -> oraya değebilen daireler.
var _count := 0
var _stop := Vector3.INF ## Son bulunan durak; ona hâlâ düz gidiliyorsa yeniden aranmaz.
var _stop_goal := Vector3.INF

static func table() -> Dictionary:
	if _table.is_empty():
		_table = JSON.parse_string(FileAccess.get_file_as_string(PATH))
	return _table

func count() -> int:
	return _count

## `props`: painted.props (hücre -> süsler).
func build(room: Node3D, props: Dictionary) -> void:
	_room = room
	_near.clear()
	_count = 0
	dropped = 0
	body = table()["govde"]
	var shapes: Dictionary = table()["parca"]
	var all: Array[Dictionary] = []
	for cell: Vector2i in props:
		for prop: Dictionary in props[cell]:
			for spot: Array in shapes.get(prop["tur"], []):
				var at: Vector3 = (prop["durus"] as Basis) * Vector3(spot[0], 0, spot[1]) + prop["at"]
				all.append({"x": at.x, "z": at.z, "r": float(spot[2]) * (prop["durus"] as Basis).get_scale().x, "prop": prop})
	for circle in all:
		_insert(circle)
	_open_ways()

## Süsü olmayan engel (kasabalı, sandık).
func add(at: Vector3, radius: float) -> void:
	_insert({"x": at.x, "z": at.z, "r": radius, "prop": {}})

func _insert(circle: Dictionary) -> void:
	_count += 1
	var reach: float = circle["r"] + 0.5
	for y in range(floori((circle["z"] - reach) / CELL), floori((circle["z"] + reach) / CELL) + 1):
		for x in range(floori((circle["x"] - reach) / CELL), floori((circle["x"] + reach) / CELL) + 1):
			_near.get_or_add(Vector2i(x, y), []).append(circle)

func _erase(circle: Dictionary) -> void:
	_count -= 1
	dropped += 1
	circle["yok"] = true
	for cell: Vector2i in _near:
		var list: Array = _near[cell]
		for n in range(list.size() - 1, -1, -1):
			if is_same(list[n], circle):
				list.remove_at(n)

func _around(x: float, z: float) -> Array:
	return _near.get(Vector2i(floori(x / CELL), floori(z / CELL)), [])

## Noktaya değen daire; yoksa {}. Kırılan süs artık durdurmaz.
func hit(at: Vector3, extra := 0.0) -> Dictionary:
	for circle: Dictionary in _around(at.x, at.z):
		if Vector2(at.x - circle["x"], at.z - circle["z"]).length() < circle["r"] + body + extra and not circle["prop"].has("kirik"):
			return circle
	return {}

func _open(at: Vector3) -> bool:
	return _room.is_walkable(at) and not _room.is_blocked(at)

# --- Çarpma ---

## Adımdan sonraki yer: dairenin içine giren dışarı itilir ve yanından kayar. Boşluğa ya da sütuna asla itmez.
func slide(at: Vector3, move: Vector3) -> Vector3:
	var out := at
	for circle: Dictionary in _around(at.x, at.z):
		if circle["prop"].has("kirik"):
			continue
		var way := Vector2(out.x - circle["x"], out.z - circle["z"])
		var gap := way.length()
		var reach: float = circle["r"] + body
		if gap >= reach:
			continue
		var push := way / gap if gap > 0.01 else Vector2.RIGHT
		var step := Vector2(move.x, move.z)
		var away := push * minf(reach - gap, step.length() * 1.3 + 0.03)
		var into := -step.dot(push)
		var along := Vector2(-push.y, push.x)
		var side := signf(step.dot(along)) if absf(step.dot(along)) > step.length() * 0.05 else 1.0
		var moved := false
		if into > 0.0:
			for turn: float in [side, -side]:
				var next := out + _flat(away + along * turn * into * 0.9)
				if _open(next):
					out = next
					moved = true
					break
		if not moved and _open(out + _flat(away)):
			out += _flat(away)
	return out

## Canavar yol bulmaz: iki taşın arasına sıkışırsa ağır ağır üstünden aşar, arkasında takılı kalmaz.
func climb(before: Vector3, after: Vector3) -> Vector3:
	var out := slide(after, after - before)
	return out if out.distance_to(before) > after.distance_to(before) * 0.3 else before.lerp(after, 0.5)

func _flat(v: Vector2) -> Vector3:
	return Vector3(v.x, 0, v.y)

# --- Yol bulma ---

## Hedef süsün içindeyse onun yanındaki boş yer.
func rest(goal: Vector3, from: Vector3) -> Vector3:
	var circle := hit(goal)
	if circle.is_empty():
		return goal
	var center := Vector3(circle["x"], 0, circle["z"])
	var toward := Vector3(from.x, 0, from.z) - center
	var reach: float = circle["r"] + body + 0.04
	for n in 8:
		var turn: float = (n + 1) / 2 * (0.7 if n % 2 == 0 else -0.7)
		var spot := center + (toward.normalized() if toward.length() > 0.01 else Vector3.RIGHT).rotated(Vector3.UP, turn) * reach
		if _open(spot) and hit(spot, -0.02).is_empty():
			return spot
	return goal

## `from`dan `to`ya giderken önüne süs çıkıyorsa onun çevresinden dolaşan ilk durak; yol açıksa `to`.
func around(from: Vector3, to: Vector3) -> Vector3:
	var way := Vector3(to.x - from.x, 0, to.z - from.z)
	var ahead := from + way.limit_length(LOOK)
	if way.length() < 0.05 or free_line(from, ahead):
		return to
	if _stop_goal.distance_to(to) < 0.5 and from.distance_to(_stop) > 0.3 and free_line(from, _stop):
		return _stop
	# Yakın çevrede ince ızgara: yalnız önü kapalıyken kurulur.
	var star := AStarGrid2D.new()
	var low := Vector2i(floori((minf(from.x, ahead.x) - MARGIN) / FINE), floori((minf(from.z, ahead.z) - MARGIN) / FINE))
	var high := Vector2i(ceili((maxf(from.x, ahead.x) + MARGIN) / FINE), ceili((maxf(from.z, ahead.z) + MARGIN) / FINE))
	star.region = Rect2i(low, high - low + Vector2i.ONE)
	star.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	star.update()
	for y in range(low.y, high.y + 1):
		for x in range(low.x, high.x + 1):
			var at := Vector3(x * FINE, 0, y * FINE)
			if not _roomy(at) or not hit(at, -0.02).is_empty():
				star.set_point_solid(Vector2i(x, y))
	var start := Vector2i(roundi(from.x / FINE), roundi(from.z / FINE))
	star.set_point_solid(start, false)
	var steps := star.get_id_path(start, Vector2i(roundi(ahead.x / FINE), roundi(ahead.z / FINE)), true)
	for n in range(steps.size() - 1, 0, -1):
		var at := Vector3(steps[n].x * FINE, 0, steps[n].y * FINE)
		if n == 1 or free_line(from, at):
			_stop = at
			_stop_goal = to
			return at
	return to

## Gövde genişliğinde boşluk ve sütundan uzak mı?
func _roomy(at: Vector3) -> bool:
	return _open(at + Vector3(0.2, 0, 0.2)) and _open(at + Vector3(-0.2, 0, 0.2)) and _open(at + Vector3(0.2, 0, -0.2)) and _open(at + Vector3(-0.2, 0, -0.2))

func free_line(from: Vector3, to: Vector3) -> bool:
	var steps := maxi(ceili(from.distance_to(to) / 0.2), 1)
	for n in range(1, steps + 1):
		var at := from.lerp(to, float(n) / steps)
		if not _open(at) or not hit(at, -0.05).is_empty():
			return false
	return true

# --- Kapanan yolu açma ---

func _spot(tile: int, x: int, y: int) -> Vector3:
	var part: float = _room.tile_size / SUB
	return _room.tile_center(tile) + Vector3((x - (SUB - 1) * 0.5) * part, 0, (y - (SUB - 1) * 0.5) * part)

func _floor(tile: int) -> bool:
	return not _room.grid.state[tile] in [TileGrid.SUTUN, TileGrid.BOSLUK]

## Kötü karo kalmayana kadar o karonun en büyük dairesi kaldırılır.
func _open_ways() -> void:
	for tile: int in _room.grid.state.size():
		if not _floor(tile):
			continue
		for guard in 12:
			var touching := touching_tile(tile)
			if touching.is_empty() or passable(tile):
				break
			var worst: Dictionary = touching[0]
			for circle in touching:
				if circle["r"] > worst["r"]:
					worst = circle
			_erase(worst)

func touching_tile(tile: int) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for y in SUB:
		for x in SUB:
			var circle := hit(_spot(tile, x, y))
			if not circle.is_empty() and not out.any(func(c: Dictionary) -> bool: return is_same(c, circle)):
				out.append(circle)
	return out

## Karonun boş noktaları tek parça mı ve her açık komşuya geçit var mı?
func passable(tile: int) -> bool:
	var free := {}
	for y in SUB:
		for x in SUB:
			if hit(_spot(tile, x, y)).is_empty():
				free[Vector2i(x, y)] = true
	if free.is_empty():
		return false
	var stack: Array = [free.keys()[0]]
	var seen := {stack[0]: true}
	while not stack.is_empty():
		var at: Vector2i = stack.pop_back()
		for side: Vector2i in [Vector2i.RIGHT, Vector2i.LEFT, Vector2i.DOWN, Vector2i.UP]:
			if free.has(at + side) and not seen.has(at + side):
				seen[at + side] = true
				stack.append(at + side)
	if seen.size() < free.size():
		return false
	for next: int in _room.grid.neighbors(tile):
		if _floor(next) and not _gate(tile, next, free):
			return false
	return true

func _gate(tile: int, next: int, free: Dictionary) -> bool:
	var step: int = next - tile
	for n in SUB:
		var here := Vector2i(SUB - 1 if step == 1 else 0, n) if absi(step) == 1 else Vector2i(n, SUB - 1 if step > 0 else 0)
		var there := Vector2i(SUB - 1 - here.x, here.y) if absi(step) == 1 else Vector2i(here.x, SUB - 1 - here.y)
		if free.has(here) and hit(_spot(next, there.x, there.y)).is_empty():
			return true
	return false
