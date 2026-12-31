extends "res://game/scripts/map/mechanics/kind.gd"
## Ayıklama salonunun zemini (MAP_030, BOS_005): yedi şerit, uyanan bantlar, inen baskı, çöken iki dış şerit. `turn(an)`: data/bosses `arena`
## satırının `an` alanı. Kural enemies/sorting_engine.gd'dedir; burada karo, taşıma ve makinenin salondaki parçaları vardır.

const Engine_ := preload("res://game/scripts/enemies/sorting_engine.gd")
const Hall := preload("res://game/scripts/map/sorting_hall.gd")
const Models := preload("res://game/scripts/map/models.gd")
const DROP := 0.16 ## Baskının iniş süresi; tam darbe anında değer.
const REST := 0.36
const LIFT := 0.85
const HIGH := 7.0
const AWAY := Vector3(0, -60, 0)

var awake := 0.0 ## 0: bantlar uyur, 1: 2. evreden beri uyanık.
var fallen := 0 ## Çatlayan sıra.
var _goal := 0.0
var _queue: Array[Dictionary] = [] ## {"t", "karo"}
var _roll := PackedFloat32Array()
var _hits := {} ## Şerit -> baskı ineli geçen süre.
var _nodes: Array[Node] = []
var _strips: MultiMesh
var _press: MultiMesh
var _letters: Node3D

func place() -> void:
	_roll.resize(Engine_.LANES)
	land.swarm.removed.connect(_removed)
	if land.room.painted == null:
		return
	var plane := PlaneMesh.new()
	plane.size = Vector2(Engine_.WIDE, Engine_.FRONT - Engine_.BACK)
	var mat := ShaderMaterial.new()
	mat.shader = load("res://game/shaders/serit.gdshader")
	plane.material = mat
	_strips = _crowd(plane, true)
	var paint := Models.paint(Models.SETS[land.room.painted.theme["takim"]])
	var wall := _crowd(Hall.cabinet(), false, paint)
	var post := _crowd(Hall.letters(), false, paint)
	_letters = _nodes.back()
	_press = _crowd(Hall.press(Engine_.FRONT - Engine_.BACK, Engine_.WIDE - 0.3), false, paint)
	for lane in Engine_.LANES:
		var x := Engine_.middle(lane)
		_strips.set_instance_transform(lane, Transform3D(Basis.IDENTITY, Vector3(x, 0.09, _mid())))
		wall.set_instance_transform(lane, Transform3D(Basis.IDENTITY, Vector3(x, 0, Engine_.BACK - 0.45)))
		post.set_instance_transform(lane, Transform3D(Basis.IDENTITY, Vector3(x, 0, Engine_.BACK - 0.45)))
		_press.set_instance_transform(lane, Transform3D(Basis.IDENTITY, AWAY))
	_paint_strips()

static func _mid() -> float:
	return (Engine_.FRONT + Engine_.BACK) * 0.5

## Yedi şeridin aynı parçası tek çizimdir.
func _crowd(mesh: Mesh, custom: bool, mat: Material = null) -> MultiMesh:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = custom
	mm.mesh = mesh
	mm.instance_count = Engine_.LANES
	var node := MultiMeshInstance3D.new()
	node.multimesh = mm
	node.material_override = mat
	if mat == null:
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		node.sorting_offset = -4.0 # Uyarı ve iz üstünde kalır.
	land.add_child(node)
	_nodes.append(node)
	return mm

## Çağrılacak memurların çizimi dövüşten önce kurulur: ilk çağrıda takılma olmasın.
func settle() -> void:
	if land.main:
		land.main.swarm_view.expect("ENM_037")

func clear() -> void:
	if land.swarm.removed.is_connected(_removed):
		land.swarm.removed.disconnect(_removed)
	for node in _nodes:
		node.queue_free()
	_nodes.clear()
	_queue.clear()

# --- Boss'un evresi ---

func turn(what: String) -> void:
	match what:
		"uyan": # Gözler boşalır, bantlar uyanır.
			_goal = 1.0
			if _letters:
				_letters.visible = false
		"coker":
			_shed()

## İki dış şerit sıra sıra düşer; şerit komşusuna bağlı kaldığı için zemin hep tek parçadır. Oraya basılınca iki karo içeride sağlam yer vardır.
func _shed() -> void:
	var b := Engine_.book(land.swarm)
	if b["dar"] > 0:
		return
	b["dar"] = 1
	var grid: RefCounted = land.room.grid
	for row in grid.height:
		var tiles: Array[int] = []
		for x: int in [0, 1, grid.width - 2, grid.width - 1]:
			tiles.append(row * grid.width + x)
		_queue.append({"t": row * float(cfg["cokme_ara_sn"]), "karo": tiles})
	for lane: int in [0, Engine_.LANES - 1]:
		land.swarm.did.emit("serit_coker", Vector3(Engine_.middle(lane), 0, _mid()), {"id": Engine_.ID, "serit": lane})
	if land.main: # Kıyıda kalan mektup içeri savrulur.
		for thing: Dictionary in land.main.get_node("Emanetler").things:
			var at: Vector3 = thing["at"]
			if absf(at.x) > Engine_.middle(5) + 1.0:
				thing["at"] = Vector3(signf(at.x) * Engine_.middle(5), at.y, at.z)
				thing["node"].position = thing["at"]

func _break(tiles: Array[int]) -> void:
	var grid: RefCounted = land.room.grid
	var group: Array[int] = []
	for tile in tiles:
		if grid._can_collapse(tile):
			grid.gone[tile] = true
			group.append(tile)
	grid._warn(group, 1)
	fallen += 1
	land.room.warned.emit()

func _removed(_at: Vector3, data: Dictionary, _fell: bool) -> void:
	if data["id"] == Engine_.ID:
		rest()

## Makine sustu: sırası gelmemiş karo kalır, çatlamış ama düşmemiş olan tutunur, düşen geri gelir. Bundan sonra burada hiçbir karo çökmez:
## ganimetin ve merdivenin yolu açık kalır.
func rest() -> void:
	_queue.clear()
	_hits.clear()
	var grid: RefCounted = land.room.grid
	for tile: int in grid.active.keys():
		grid.gone.erase(tile)
		if grid.state[tile] == land.TileGrid.UYARI:
			grid.state[tile] = land.TileGrid.SAGLAM
			grid.active.erase(tile)
	for tile: int in grid.state.size():
		if grid.state[tile] != land.TileGrid.BOSLUK:
			grid.protected[tile] = true
	_goal = 0.0

# --- Taşıma ---

func affects(at: Vector3) -> Dictionary:
	var way := Engine_.flow(land.swarm, at)
	return {} if way == Vector3.ZERO else {"bant": way}

## Bant kimseyi boşluğa ya da duvara itmez.
func _push(at: Vector3, delta: float) -> Vector3:
	var way := Engine_.flow(land.swarm, at)
	if way == Vector3.ZERO:
		return way
	var ahead := at + way.normalized() * 0.7
	return way * delta if land.ground(ahead) and not land.room.is_blocked(ahead) else Vector3.ZERO

func stride(at: Vector3, move: Vector2, delta: float, rush: bool) -> Vector2:
	return move if rush else move + Vector2(0, _push(at, delta).z)

func pace(s: RefCounted, i: int, move: Vector3, delta: float) -> Vector3:
	return move if s.girth(i) > 0.0 or s.defs[s.kind[i]].has("ucar") else move + _push(s.pos[i], delta)

# --- Her kare ---

func tick(delta: float) -> void:
	for n in range(_queue.size() - 1, -1, -1):
		_queue[n]["t"] -= delta
		if _queue[n]["t"] <= 0.0:
			_break(_queue[n]["karo"])
			_queue.remove_at(n)
	awake = move_toward(awake, _goal, delta * 0.8)
	if _strips == null:
		return
	for lane in Engine_.LANES:
		_roll[lane] = fposmod(_roll[lane] + Engine_.flow(land.swarm, Vector3(Engine_.middle(lane), 0, 0)).z * delta, 2.0)
	_paint_strips()
	_aim()
	_drop(delta)

func _paint_strips() -> void:
	var b: Dictionary = land.swarm.packs.get(Engine_.KEY, {})
	var belt: Dictionary = b.get("bant", {})
	var lost := 0.0
	if fallen > 0:
		var grid: RefCounted = land.room.grid
		for row in range(1, grid.height):
			lost += float(grid.state[row * grid.width] in [land.TileGrid.DUSUYOR, land.TileGrid.YOK, land.TileGrid.BOSLUK]) / (grid.height - 1)
	for lane in Engine_.LANES:
		var way := 0.0 if belt.is_empty() else float(belt["yon"]) * (1.0 if lane % 2 else -1.0)
		var light := awake * (0.45 if belt.is_empty() else (0.7 + 0.3 * sin(float(belt["bek"]) * 22.0) if belt["bek"] > 0.0 else 1.0))
		_strips.set_instance_custom_data(lane, Color(light, _roll[lane], lost if lane in [0, Engine_.LANES - 1] else 0.0, way))

## Baskı darbeden az önce salınır, tam darbe anında değer.
func _aim() -> void:
	var s: RefCounted = land.swarm
	var i: int = s.kind.find(Engine_.ID)
	if i < 0 or not s.mind[i].has("hamle"):
		return
	var now: Dictionary = s.mind[i]["hamle"]
	if now["veri"]["tur"] != "tasnif" or float(now["ara"]) > 0.0:
		return
	var left := float(now["kalan"] if now["vurdu"] else now["left"])
	if left > 0.0 and left <= DROP:
		for lane: int in Engine_.lanes(s):
			if not now["altin"].has(lane) and not _hits.has(lane):
				_hits[lane] = DROP - left

func _drop(delta: float) -> void:
	for lane: int in _hits.keys():
		var t: float = _hits[lane]
		_hits[lane] = t + delta
		var y := HIGH * (1.0 - pow(t / DROP, 2.0)) if t < DROP else (0.0 if t < REST else HIGH * pow((t - REST) / (LIFT - REST), 2.0))
		_press.set_instance_transform(lane, Transform3D(Basis.IDENTITY, Vector3(Engine_.middle(lane), y, _mid()) if t < LIFT else AWAY))
		if t >= LIFT:
			_hits.erase(lane)
