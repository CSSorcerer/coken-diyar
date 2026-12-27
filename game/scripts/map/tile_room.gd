extends MultiMeshInstance3D
## Bir odanın karoları: çizim (MultiMesh), çökme zamanlaması, dünya <-> karo.

signal warned
signal fell

const Models := preload("res://game/scripts/map/models.gd")
const Decor := preload("res://game/scripts/map/decor.gd")
const Painted := preload("res://game/scripts/map/painted.gd")
const TileGrid := preload("res://game/scripts/map/tile_grid.gd")
const WARN_COLOR := Color(1.0, 0.55, 0.15)
const FALL_DEPTH := 7.0

var grid := TileGrid.new()
var tile_size := 2.0
var interval := 8.0 ## Çökme aralığı; 0: çökmeyen bölge.
var target: Node3D
var tint := Color.WHITE ## Bölge rengi.
var elapsed := 0.0
var _next_collapse := 0.0
var _drawn := {}
var decor: Node3D
var look := "" ## Boyanmış takım; boşsa eski görünüm.
var painted: Node3D

func build(rows: Array, karo_cfg: Dictionary, collapse_every: float, seed_value: int) -> float:
	for child in get_children():
		child.free()
	decor = Decor.new()
	_drawn.clear()
	grid.setup(rows, karo_cfg, seed_value)
	tile_size = karo_cfg["boyut_m"]
	interval = collapse_every
	_next_collapse = interval

	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = Models.mesh("MDL_006")
	mm.instance_count = grid.width * grid.height
	multimesh = mm
	painted = null
	if look != "":
		painted = Painted.new()
		add_child(painted)
		painted.setup(self)
		mm.instance_count = 0
	add_child(decor)
	for i in grid.state.size():
		_draw_tile(i)
		if grid.state[i] == TileGrid.SUTUN and painted == null:
			_add_pillar(i)
	return grid.width * tile_size * 0.5

func tile_center(i: int) -> Vector3:
	var x := (i % grid.width + 0.5 - grid.width * 0.5) * tile_size
	var z := (i / grid.width + 0.5 - grid.height * 0.5) * tile_size
	return Vector3(x, 0.0, z)

func tile_at(pos: Vector3) -> int:
	var x := clampi(floori(pos.x / tile_size + grid.width * 0.5), 0, grid.width - 1)
	var y := clampi(floori(pos.z / tile_size + grid.height * 0.5), 0, grid.height - 1)
	return y * grid.width + x

func is_blocked(pos: Vector3) -> bool:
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
	return s == TileGrid.SAGLAM or s == TileGrid.UYARI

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
	var pos := tile_center(i)
	var light := (i % grid.width + i / grid.width) % 2 == 0
	var color := Color(0.42, 0.46, 0.65) if light else Color(0.34, 0.38, 0.55)
	var scale_value := 1.0
	var heat := 0.0 ## Çökmek üzere olan karonun kenar parıltısı.
	var t := grid.time_left[i]
	match grid.state[i]:
		TileGrid.UYARI:
			var urgency := 1.0 - t / float(grid.cfg["uyari_sn"])
			color = color.lerp(WARN_COLOR, 0.5 + 0.5 * urgency)
			heat = 0.45 + 0.55 * urgency
			pos.x += sin(elapsed * 47.0 + i) * 0.07 * (0.4 + urgency)
			pos.z += cos(elapsed * 53.0 + i) * 0.07 * (0.4 + urgency)
		TileGrid.DUSUYOR:
			var down := 1.0 - t / float(grid.cfg["dusme_sn"])
			color = WARN_COLOR.darkened(down * 0.7)
			pos.y -= down * down * FALL_DEPTH
			heat = 1.0 - down
		TileGrid.INIYOR:
			var up := t / float(grid.cfg["inis_sn"])
			pos.y -= up * up * FALL_DEPTH
		TileGrid.YOK, TileGrid.BOSLUK:
			scale_value = 0.0
	if painted:
		painted.draw(i, pos, scale_value > 0.0, heat)
		decor.follow(i, pos, scale_value > 0.0)
		return
	multimesh.set_instance_transform(i, Transform3D(Basis(Vector3.UP, (i * 7 % 4) * PI / 2).scaled(Vector3.ONE * scale_value), pos))
	multimesh.set_instance_color(i, color * tint)
	decor.follow(i, pos, scale_value > 0.0)

func _add_pillar(i: int) -> void:
	var pillar := MeshInstance3D.new()
	pillar.mesh = Models.mesh("MDL_007")
	pillar.position = tile_center(i)
	add_child(pillar)

## Süsleri sağlam karolara dağıtır.
func decorate(ratio: float, seed_value: int) -> void:
	var tiles: Array[int] = []
	var centers: Array[Vector3] = []
	for i in grid.state.size():
		if grid.state[i] == TileGrid.SAGLAM:
			tiles.append(i)
			centers.append(tile_center(i))
	decor.scatter(tiles, centers, ratio, seed_value)
