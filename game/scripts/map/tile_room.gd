extends Node3D
## Bir bölgenin karoları: çökme zamanlaması, dünya <-> karo.

signal warned
signal fell
signal rebuilt(seed_value: int) ## Bölge baştan kuruldu: yıkım izleri de silinir.

const Painted := preload("res://game/scripts/map/painted.gd")
const Solids := preload("res://game/scripts/map/solids.gd")


const Models := preload("res://game/scripts/map/models.gd")
const Theme_ := preload("res://game/scripts/map/theme.gd")
const TileGrid := preload("res://game/scripts/map/tile_grid.gd")
const FALL_DEPTH := 7.0

var grid := TileGrid.new()
var solids := Solids.new() ## Süslere çarpma; süsler dizilince kurulur.
var tile_size := 2.0
var interval := 8.0 ## Çökme aralığı; 0: çökmeyen bölge.
var target: Node3D
var elapsed := 0.0
var costly := {} ## Karo -> ağırlık: yol bulma çevresinden dolaşır (spor bulutu, zıplatan şapka).
var _next_collapse := 0.0
var _drawn := {}
var painted: Node3D ## Görünüm (painted.gd).

## `look`: data/gorunum.json'daki görünüm; boşsa yalnız kurallar kurulur (testler).
func build(rows: Array, karo_cfg: Dictionary, collapse_every: float, seed_value: int, look := "") -> void:
	for child in get_children():
		child.free()
	_drawn.clear()
	grid.setup(rows, karo_cfg, seed_value)
	tile_size = karo_cfg["boyut_m"]
	interval = collapse_every
	_next_collapse = interval

	painted = null
	solids.build(self, {})
	if look != "":
		var theme: Dictionary = Theme_.of(look)
		if look != "kasaba": # Kasaba kurulurken bölge ayaktadır. Düşen sokak da kasabanın takımıyla kurulur ama bölgedir: öncekinin takımı düşmeli.
			Models.hold([theme["takim"], theme.get("yikim", {}).get("takim", "")])
		painted = Painted.new()
		add_child(painted)
		painted.setup(self, look)
	rebuilt.emit(seed_value)

func tile_center(i: int) -> Vector3:
	var x := (i % grid.width + 0.5 - grid.width * 0.5) * tile_size
	var z := (i / grid.width + 0.5 - grid.height * 0.5) * tile_size
	return Vector3(x, 0.0, z)

func tile_at(pos: Vector3) -> int:
	var x := clampi(floori(pos.x / tile_size + grid.width * 0.5), 0, grid.width - 1)
	var y := clampi(floori(pos.z / tile_size + grid.height * 0.5), 0, grid.height - 1)
	return y * grid.width + x

## Haritanın dışı duvardır: tile_at kenar karosunu verdiği için ayrıca sorulur (canavar dışarı itilip vurulmaz oluyordu).
func outside(pos: Vector3) -> bool:
	return absf(pos.x) >= grid.width * tile_size * 0.5 or absf(pos.z) >= grid.height * tile_size * 0.5

func is_blocked(pos: Vector3) -> bool:
	if outside(pos):
		return true
	return grid.state[tile_at(pos)] == TileGrid.SUTUN

## Yarıçaptaki karoları çatlatır (yalnız çöken bölgede).
func crack(at: Vector3, radius: float) -> void:
	if interval <= 0.0:
		return
	var tiles: Array[int] = [tile_at(at)]
	for n in grid.neighbors(tiles[0]):
		if tile_center(n).distance_to(Vector3(at.x, 0, at.z)) <= radius:
			tiles.append(n)
	if not grid.crack(tiles).is_empty():
		warned.emit()

## Hiç çökmeyecek karo (geçit, merdiven).
func protect(at: Vector3) -> void:
	grid.protected[tile_at(at)] = true

## `from`a en uzak sağlam karo: bölge çıkışı.
func farthest(from: Vector3) -> Vector3:
	var best := from
	for i in grid.state.size():
		if grid.state[i] == TileGrid.SAGLAM and tile_center(i).distance_to(from) > best.distance_to(from):
			best = tile_center(i)
	return best

func is_walkable(pos: Vector3) -> bool:
	var s := grid.state[tile_at(pos)]
	if outside(pos):
		return false
	return s == TileGrid.SAGLAM or s == TileGrid.UYARI

## Odanın kalıcı deliği mi? Çöken karo sayılmaz: onu canavar önceden göremez.
func is_pit(pos: Vector3) -> bool:
	return not outside(pos) and grid.state[tile_at(pos)] == TileGrid.BOSLUK

func is_solid(pos: Vector3) -> bool:
	return grid.state[tile_at(pos)] == TileGrid.SAGLAM

func nearest_safe(pos: Vector3) -> Vector3:
	var best := pos
	var best_distance := INF
	for i in grid.state.size():
		if grid.state[i] == TileGrid.SAGLAM:
			var d := tile_center(i).distance_squared_to(pos)
			if d < best_distance:
				best_distance = d
				best = tile_center(i)
	return best

## Oyuncudan en az `min_distance` uzakta sağlam bir karo; yoksa en uzağı.
func spawn_point(rng: RandomNumberGenerator, from: Vector3, min_distance: float) -> Vector3:
	var far: Array[Vector3] = []
	var best := from
	for i in grid.state.size():
		if grid.state[i] == TileGrid.SAGLAM:
			var at := tile_center(i)
			if at.distance_to(from) >= min_distance:
				far.append(at)
			elif at.distance_to(from) > best.distance_to(from):
				best = at
	return far[rng.randi_range(0, far.size() - 1)] if not far.is_empty() else best

func _process(delta: float) -> void:
	elapsed += delta
	var warning: Array[int] = []
	for i: int in grid.active:
		if grid.state[i] == TileGrid.UYARI:
			warning.append(i)
	grid.tick(delta)
	for i in warning:
		if grid.state[i] == TileGrid.DUSUYOR:
			fell.emit()
			break
	_next_collapse -= delta
	if interval > 0.0 and _next_collapse <= 0.0 and target:
		_next_collapse = interval
		if not grid.try_collapse(tile_at(target.position)).is_empty():
			warned.emit()
	# Yalnız hareketli karolar (ve az önce yerine oturanlar) güncellenir.
	for i: int in _drawn.keys():
		if not grid.active.has(i):
			_draw_tile(i)
			_drawn.erase(i)
	for i: int in grid.active:
		_draw_tile(i)
		_drawn[i] = true

func _draw_tile(i: int) -> void:
	if painted == null:
		return
	var pos := tile_center(i)
	var heat := 0.0 ## Çökmek üzere olan karonun kenar parıltısı.
	var t := grid.time_left[i]
	match grid.state[i]:
		TileGrid.UYARI:
			var urgency := 1.0 - t / float(grid.cfg["uyari_sn"])
			heat = 0.45 + 0.55 * urgency
			pos.x += sin(elapsed * 47.0 + i) * 0.07 * (0.4 + urgency)
			pos.z += cos(elapsed * 53.0 + i) * 0.07 * (0.4 + urgency)
		TileGrid.DUSUYOR:
			var down := 1.0 - t / float(grid.cfg["dusme_sn"])
			pos.y -= down * down * FALL_DEPTH
			heat = 1.0 - down
		TileGrid.INIYOR:
			var up := t / float(grid.cfg["inis_sn"])
			pos.y -= up * up * FALL_DEPTH
	painted.draw(i, pos, grid.state[i] != TileGrid.YOK and grid.state[i] != TileGrid.BOSLUK, heat)
