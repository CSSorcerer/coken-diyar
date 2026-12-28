extends Node3D
## Bölge mekaniğinin yerleşim araçları: boş karo seçer, süs koyup oynatır, yol bulmaya pahalı karoyu bildirir. Çatı mechanics.gd'dir.

const TileGrid := preload("res://game/scripts/map/tile_grid.gd")

var main: Node ## Testte boş olabilir.
var room: Node3D
var traps: Node3D
var _costs := {} ## Kaynak -> {karo: ağırlık}.
var _taken := {} ## T, giriş ve çıkış karoları.

func flat(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()

func inside(at: Vector3) -> bool:
	return absf(at.x) < room.grid.width * room.tile_size * 0.5 and absf(at.z) < room.grid.height * room.tile_size * 0.5

func ground(at: Vector3) -> bool:
	return inside(at) and room.is_solid(at)

func free_tile(tile: int) -> bool:
	return room.grid.state[tile] == TileGrid.SAGLAM and not _taken.has(tile) and not room.grid.protected.has(tile) and not room.grid.reserved.has(tile)

## Döşeyici bu karoya süs koymaz; `firm`: karo hiç çökmez.
func keep(tile: int, firm := false) -> void:
	room.grid.reserved[tile] = true
	if firm:
		room.grid.protected[tile] = true

## Birbirinden en az `apart` karo uzak, koşulu sağlayan `count` boş karo.
func pick(dice: RandomNumberGenerator, count: int, apart: float, wanted := Callable()) -> Array[int]:
	var pool: Array[int] = []
	for tile: int in room.grid.state.size():
		if free_tile(tile) and (not wanted.is_valid() or wanted.call(tile)):
			pool.append(tile)
	var out: Array[int] = []
	while out.size() < count and not pool.is_empty():
		var n := dice.randi_range(0, pool.size() - 1)
		var tile := pool[n]
		pool[n] = pool[-1]
		pool.pop_back()
		var at: Vector3 = room.tile_center(tile)
		if out.all(func(t: int) -> bool: return flat(room.tile_center(t), at) >= apart * room.tile_size):
			out.append(tile)
	return out

## Mekaniğin süsü: bölgenin çiziminde durur, süslere çarpma ve yıkım onu da görür.
func prop(part: String, at: Vector3, yaw := 0.0, size := 1.0) -> Dictionary:
	if room.painted == null:
		return {"tur": part.get_slice(":", part.get_slice_count(":") - 1), "at": at}
	var layers: Node3D = room.painted.layers
	var place: Vector2i = layers.cell_of(at)
	var basis := Basis(Vector3.UP, yaw).scaled(Vector3.ONE * size)
	var out := {"tur": part.get_slice(":", part.get_slice_count(":") - 1), "at": at, "durus": basis, "hucre": place, "parca": layers.add(part, at, basis, Color.WHITE, place)}
	room.painted.props[place] = room.painted.props.get(place, []) + [out]
	return out

## Süsün boyunu ve yerini oynatır (şişen kese, çöken şapka).
func pose(thing: Dictionary, wide: float, high: float, lift := 0.0) -> void:
	if thing.has("parca"):
		room.painted.layers.move(thing["parca"], Transform3D((thing["durus"] as Basis) * Basis.from_scale(Vector3(wide, high, wide)), (thing["at"] as Vector3) + Vector3(0, lift, 0)))

## `source`un pahalı karoları değişti: fareyle yürüyen onların çevresinden dolaşır.
func cost(source: Variant, tiles: Dictionary) -> void:
	if tiles.is_empty():
		_costs.erase(source)
	else:
		_costs[source] = tiles
	room.costly.clear()
	for list: Dictionary in _costs.values():
		for tile: int in list:
			room.costly[tile] = maxf(room.costly.get(tile, 0.0), list[tile])

func tiles_within(at: Vector3, radius: float, weight: float) -> Dictionary:
	var out := {}
	var reach: float = ceili(radius / room.tile_size) * room.tile_size
	var z: float = -reach
	while z <= reach:
		var x: float = -reach
		while x <= reach:
			var spot := at + Vector3(x, 0, z)
			if inside(spot):
				var tile: int = room.tile_at(spot)
				if flat(room.tile_center(tile), at) <= radius + 0.6:
					out[tile] = weight
			x += room.tile_size
		z += room.tile_size
	return out

## Bölgenin görünümündeki parça (gorunum.json `mekanik`): dosyası kendi perdesinin paketindedir.
func look(what: String) -> String:
	return room.painted.theme["mekanik"][what] if room.painted else what

func ruin() -> Node3D:
	for child in traps.get_children():
		if child.has_method("tile_crack") and child.alive:
			return child
	return null

func stage() -> Node3D:
	return main.get_node_or_null("Olaylar") if main else null
