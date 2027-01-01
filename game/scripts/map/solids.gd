extends RefCounted
## `#` karoda durmayan süslere yumuşak çarpma (GDD 06): mezar taşı, tezgâh, kuyu, parmaklık... Her süs birkaç dairedir.
## Kural: hiçbir daire yolu kapatamaz. Her karonun boş yeri tek parça kalır ve açık komşusuna geçer (kurulurken sınanır);
## kapatan daire çarpmaz olur. Böylece karo düzeyindeki yol bulma ve çökmenin güvenlik kuralı aynen doğrudur.

const TileGrid := preload("res://game/scripts/map/tile_grid.gd")
const Detour := preload("res://game/scripts/map/detour.gd")
const PATH := "res://data/carpisma.json"
const CELL := 1.0 ## Arama ızgarası (m).
const SUB := 5 ## Bir karo, kenar başına bu kadar noktayla sınanır.
const FULL := (1 << SUB * SUB) - 1 ## Karonun bütün noktaları boş.
const WEST := 1 | 1 << 5 | 1 << 10 | 1 << 15 | 1 << 20 ## Karonun ilk sütunu.
const EAST := WEST << 4
const NORTH := 31 ## İlk sırası.
const LOOK := 3.0 ## Yürürken bu kadar ilerideki süsün yanından dolaşılır.
const SLIP := 0.015 ## Yol ararken göz yumulan değme; büyürse gövdenin sığmadığı aralık yol sanılır.

static var _table := {}

var body := 0.3 ## Kahramanın ve canavarın yarı genişliği.
var dropped := 0 ## Yolu kapattığı için çarpmaz yapılan daire sayısı.
var _room: Node3D
var _near := {} ## Izgara hücresi -> oraya değebilen daireler.
var _count := 0
var _whole := false ## Bölgenin süsleri kuruldu: sonra konan yalnız kendi çevresini sınar (`grow`).
var detour := Detour.new() ## Süslerin arasından kurulu yol.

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
	detour.solids = weakref(self)
	detour.room = room
	detour.plan.clear()
	_count = 0
	dropped = 0
	body = table()["govde"]
	_whole = not props.is_empty()
	for cell: Vector2i in props:
		for prop: Dictionary in props[cell]:
			for circle in _rounds_of(prop):
				_insert(circle)
	_open_ways()

## Bölge kurulduktan sonra konan süsler (hikâye, görev ışığı): yalnız yenilerin daireleri eklenir ve değdikleri karolarla komşuları sınanır.
## Bütün bölgeyi yeniden kurmak girişte 20-30 ms takılmaydı ve elle konan engelleri (`add`, `place`) siliyordu.
func grow(room: Node3D, props: Dictionary) -> void:
	if not _whole or _room != room:
		build(room, props)
		return
	detour.plan.clear()
	var tiles := {}
	for cell: Vector2i in props:
		for prop: Dictionary in props[cell]:
			if prop.has("engeli"):
				continue
			for circle in _rounds_of(prop):
				_insert(circle)
				for dot: Vector2i in _dots(circle):
					tiles[dot.x] = true
	for rim in 2: # Önce sınanacak komşular, sonra onların da baktığı karolar.
		for tile: int in tiles.keys():
			for next: int in _room.grid.neighbors(tile):
				tiles[next] = rim == 0 or tiles.has(next) and tiles[next]
	var free := PackedInt32Array()
	free.resize(_room.grid.state.size())
	free.fill(FULL)
	var order := tiles.keys()
	order.sort()
	for tile: int in order:
		for n in SUB * SUB:
			if not hit(_spot(tile, n % SUB, n / SUB)).is_empty():
				free[tile] &= ~(1 << n)
	_clear_ways(order.filter(func(tile: int) -> bool: return tiles[tile]), free)

func _rounds_of(prop: Dictionary) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	prop["engeli"] = true
	for spot: Array in (table()["parca"] as Dictionary).get(prop["tur"], []):
		var at: Vector3 = (prop["durus"] as Basis) * Vector3(spot[0], 0, spot[1]) + prop["at"]
		out.append({"x": at.x, "z": at.z, "r": float(spot[2]) * (prop["durus"] as Basis).get_scale().x, "prop": prop})
	return out

## Süsü olmayan engel (kasabalı, sandık).
func add(at: Vector3, radius: float) -> Dictionary:
	var circle := {"x": at.x, "z": at.z, "r": radius, "prop": {}}
	_insert(circle)
	return circle

## Sonradan konan süsün engelleri: [[yer, yarıçap], ...]. Karoların boş yeri bölünür ya da komşuya geçit kapanırsa hiçbiri konmaz, false döner:
## yol bulma karo düzeyinde geçilir sandığı yere kahramanı sokup bırakırdı.
func place(list: Array) -> bool:
	var made: Array[Dictionary] = []
	var tiles := {}
	for row: Array in list:
		var at: Vector3 = row[0]
		made.append({"x": at.x, "z": at.z, "r": float(row[1]), "prop": {}})
		_insert(made[-1])
		for z in range(-2, 3):
			for x in range(-2, 3):
				var near: Vector3 = at + Vector3(x, 0, z) * _room.tile_size * 0.5
				if not _room.outside(near) and _floor(_room.tile_at(near)):
					tiles[_room.tile_at(near)] = true
	if tiles.keys().all(func(tile: int) -> bool: return passable(tile)):
		return true
	for circle in made:
		_erase(circle)
	return false

func _insert(circle: Dictionary) -> void:
	_count += 1
	for cell in _cells(circle):
		_near.get_or_add(cell, []).append(circle)

func _corner(circle: Dictionary) -> Vector2i:
	return Vector2i(floori((circle["x"] - circle["r"] - 0.5) / CELL), floori((circle["z"] - circle["r"] - 0.5) / CELL))

## Dairenin kayıtlı olduğu arama hücreleri.
func _cells(circle: Dictionary) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	var low := _corner(circle)
	for y in range(low.y, floori((circle["z"] + circle["r"] + 0.5) / CELL) + 1):
		for x in range(low.x, floori((circle["x"] + circle["r"] + 0.5) / CELL) + 1):
			out.append(Vector2i(x, y))
	return out

func _erase(circle: Dictionary) -> void:
	_count -= 1
	dropped += 1
	circle["yok"] = true
	for cell in _cells(circle):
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

func near_free(from: Vector3, to: Vector3) -> bool:
	var way := Vector3(to.x - from.x, 0, to.z - from.z)
	return way.length() < 0.05 or free_line(from, from + way.limit_length(LOOK))

func free_line(from: Vector3, to: Vector3) -> bool:
	var steps := maxi(ceili(from.distance_to(to) / 0.2), 1)
	for n in range(1, steps + 1):
		var at := from.lerp(to, float(n) / steps)
		if not _open(at) or not hit(at, -SLIP).is_empty():
			return false
	return true

# --- Kapanan yolu açma ---

func _spot(tile: int, x: int, y: int) -> Vector3:
	var part: float = _room.tile_size / SUB
	return _room.tile_center(tile) + Vector3((x - (SUB - 1) * 0.5) * part, 0, (y - (SUB - 1) * 0.5) * part)

func _floor(tile: int) -> bool:
	return not _room.grid.state[tile] in [TileGrid.SUTUN, TileGrid.BOSLUK]

## Kötü karo kalmayana kadar o karonun en büyük dairesi kaldırılır. Her karonun 25 noktası tek sayının bitleridir (1: boş):
## bölgeye girişte bütün harita sınanır, `passable` ile aynı sonucu çok daha ucuza verir.
func _open_ways() -> void:
	if _count == 0:
		return
	_clear_ways(range(_room.grid.state.size()), _free_dots())

func _clear_ways(tiles: Array, free: PackedInt32Array) -> void:
	for tile: int in tiles:
		if free[tile] == FULL or not _floor(tile):
			continue
		for guard in 12:
			if free[tile] == FULL or _passes(tile, free):
				break
			var touching := touching_tile(tile)
			var worst: Dictionary = touching[0]
			for circle in touching:
				if circle["r"] > worst["r"]:
					worst = circle
			_erase(worst)
			_refresh(worst, free)

## Karo -> boş noktalarının bitleri (y * SUB + x).
func _free_dots() -> PackedInt32Array:
	var free := PackedInt32Array()
	free.resize(_room.grid.state.size())
	free.fill(FULL)
	# Nokta hesabı `_dots` ve `_spot`unkidir, açık yazıldı: girişte binden çok daire, on binden çok nokta sınanır.
	var across: int = _room.grid.width
	var part: float = _room.tile_size / SUB
	var wide: int = across * SUB
	var high: int = _room.grid.height * SUB
	for cell: Vector2i in _near:
		for circle: Dictionary in _near[cell]:
			if circle["prop"].has("kirik") or cell != _corner(circle): # Her daire bir kez, ilk hücresinde.
				continue
			var reach: float = (circle["r"] + body) / part
			var x: float = circle["x"] / part + wide * 0.5 - 0.5
			var z: float = circle["z"] / part + high * 0.5 - 0.5
			for j in range(maxi(ceili(z - reach), 0), mini(floori(z + reach), high - 1) + 1):
				var half := reach * reach - (j - z) * (j - z)
				for i in range(maxi(ceili(x - reach), 0), mini(floori(x + reach), wide - 1) + 1):
					if (i - x) * (i - x) < half:
						@warning_ignore("integer_division")
						free[j / SUB * across + i / SUB] &= ~(1 << (j % SUB * SUB + i % SUB))
	return free

## Dairenin değebileceği noktalar: (karo, bit).
func _dots(circle: Dictionary) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	var part: float = _room.tile_size / SUB
	var wide: int = _room.grid.width * SUB
	var high: int = _room.grid.height * SUB
	var x: float = circle["x"] / part + wide * 0.5 - 0.5 # Nokta sırası: 0 haritanın ilk noktası.
	var z: float = circle["z"] / part + high * 0.5 - 0.5
	var reach: float = (circle["r"] + body) / part + 0.01
	for j in range(maxi(ceili(z - reach), 0), mini(floori(z + reach), high - 1) + 1):
		for i in range(maxi(ceili(x - reach), 0), mini(floori(x + reach), wide - 1) + 1):
			@warning_ignore("integer_division")
			out.append(Vector2i(j / SUB * _room.grid.width + i / SUB, j % SUB * SUB + i % SUB))
	return out

## Kalkan dairenin noktaları yeniden sınanır: altında başka daire olabilir.
func _refresh(circle: Dictionary, free: PackedInt32Array) -> void:
	for dot: Vector2i in _dots(circle):
		if hit(_spot(dot.x, dot.y % SUB, dot.y / SUB)).is_empty():
			free[dot.x] |= 1 << dot.y

## `passable`ın bitlerle hâli.
func _passes(tile: int, free: PackedInt32Array) -> bool:
	var own := free[tile]
	if own == 0:
		return false
	var part := own & -own
	while true:
		var wider := (part | part << SUB | part >> SUB | (part & ~EAST) << 1 | (part & ~WEST) >> 1) & own
		if wider == part:
			break
		part = wider
	if part != own:
		return false
	for next: int in _room.grid.neighbors(tile):
		if not _floor(next):
			continue
		var gate := 0
		match next - tile:
			1: gate = own >> (SUB - 1) & free[next] & WEST
			-1: gate = own & free[next] >> (SUB - 1) & WEST
			_: gate = (own >> SUB * (SUB - 1) & free[next] if next > tile else own & free[next] >> SUB * (SUB - 1)) & NORTH
		if gate == 0:
			return false
	return true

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
