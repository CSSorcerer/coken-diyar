extends "res://game/scripts/map/mechanics/kind.gd"
## Ustabaşı'nın arenası (BOS_003, GDD 17): balyozun çatlattığı buz, 2. evrede sönen lambalar, 3. evrede kırılan göl.
## Göl beş adaya bölünür: ortada geniş bir ada, dört köşede L biçimli birer ada; her köşe ortaya iki karoluk buz köprüsüyle bağlıdır. Raylar çökmez.
## Adalar suyun üstünde ağır ağır sallanır (yalnız görüntü).

const Settings := preload("res://game/scripts/core/settings.gd")

var _isle := {} ## Karo -> ada (0 orta, 1-4 köşe).
var _t := 0.0

# --- Olaylar (mechanics.gd `_sprout` çağırır) ---

## 2. evre: lambalar kararır, birbirinden uzak `kalan_fener` tanesi yanık kalır. Sönen, yanında bir an durunca yeniden yanar (dark.gd).
static func darken(at_land: Node3D, data: Dictionary) -> void:
	var dark: RefCounted = at_land.open("karanlik", {"fener_oran": 1.0, "yakma_sn": data["yakma_sn"]})
	if dark.lamps.is_empty():
		dark.settle()
	var standing: Array = dark.lamps.filter(func(one: Dictionary) -> bool: return not one["sus"].has("kirik") and not one["sus"].has("sonuk"))
	var kept: Array = []
	while kept.size() < mini(int(data["kalan_fener"]), standing.size()): # Her seferinde kalanlara en uzak olan.
		var best: Dictionary = {}
		var far := -1.0
		for one: Dictionary in standing:
			var gap := 99.0 if kept.is_empty() else INF
			for other: Dictionary in kept:
				gap = minf(gap, at_land.flat(one["sus"]["at"], other["sus"]["at"]))
			if gap > far and not kept.has(one):
				far = gap
				best = one
		kept.append(best)
	for one: Dictionary in standing:
		if not kept.has(one):
			dark._douse(one["sus"])
			dark._dress(one["sus"], dark.BARE)
			at_land.say("fener_soner", one["sus"]["at"])

## 3. evre: dış halkaları feedback.gd düşürür; burada kanallar açılır. Güvenlik kuralı (tile_grid.gd) sağlam yolu korur.
static func shatter(at_land: Node3D, _data: Dictionary) -> void:
	var grid: RefCounted = at_land.room.grid
	var gone: Array[int] = []
	for tile: int in grid.state.size():
		if isle(grid, tile) < 0 and grid._can_collapse(tile):
			grid.gone[tile] = true
			gone.append(tile)
	grid._warn(gone, 1)
	at_land.room.warned.emit()
	at_land.open("buz_ada")

## Balyoz indi: altındaki ve yanındaki buz çatlar, düşer, sonra yeniden donar.
static func smash(at_land: Node3D, at: Vector3) -> void:
	if not at_land.inside(at):
		return
	var tiles: Array[int] = [at_land.room.tile_at(at)]
	tiles.append_array(at_land.room.grid.neighbors(tiles[0]))
	if not at_land.room.grid.crack(tiles).is_empty():
		at_land.room.warned.emit()

## Karonun adası; kanalsa -1. Ortadan sayılır: |x| ya da |y| 3 olan halka kanaldır, dört köprü dışında.
static func isle(grid: RefCounted, tile: int) -> int:
	var x: int = tile % grid.width - grid.width / 2
	var y: int = tile / grid.width - grid.height / 2
	var ring := maxi(absi(x), absi(y))
	if ring <= 2:
		return 0
	var corner: int = 1 + int(x > 0) + 2 * int(y > 0)
	if ring == 3:
		var bridge: bool = (y == -3 and x in [-2, -1]) or (x == 3 and y in [-2, -1]) or (y == 3 and x in [1, 2]) or (x == -3 and y in [1, 2])
		return 0 if bridge else -1
	return -1 if x == 0 or y == 0 else corner

# --- Sallanma ---

func settle() -> void:
	for tile: int in land.room.grid.state.size():
		var which := isle(land.room.grid, tile)
		if which > 0:
			_isle[tile] = which

func clear() -> void:
	_isle.clear()

func draw(_s: Node3D, delta: float) -> void:
	_t += delta
	if Settings.quality() < 1 or land.room.painted == null:
		return
	var grid: RefCounted = land.room.grid
	for tile: int in _isle:
		if grid.state[tile] == land.TileGrid.SAGLAM and not grid.active.has(tile):
			var n: int = _isle[tile]
			var at: Vector3 = land.room.tile_center(tile)
			var lean := sin(_t * 0.8 + n * 1.7) # Ada kendi ortasından eğilir: bir kenarı inerken öbürü çıkar.
			at.y = 0.045 * sin(_t * 1.1 + n * 2.1) + 0.006 * lean * (at.x * (1.0 if n % 2 else -1.0) + at.z)
			land.room.painted.draw(tile, at, true, 0.0)
