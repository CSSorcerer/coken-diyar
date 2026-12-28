extends RefCounted
## Görev nesnesi nereye konur (keepsakes.gd). Tohuma bağlıdır; aynı bölgede yer değişmez.

const Furnisher := preload("res://game/scripts/map/furnisher.gd")
const TileGrid := preload("res://game/scripts/map/tile_grid.gd")
const APART := 9.0

var main: Node3D
var host: Node3D
var _road: Array[Vector3] = [] ## Giriş-çıkış yolu.
var _road_of := -1

## `mezar`: ayakta duran bir mezar taşının önü. `issiz`: girişten uzak, yoldan sapa bir yer. `yol`: giriş-çıkış yolunun kenarı,
## `total` nesne eşit aralıkla. `ray`: ray hatlarının makas başları. `merkez`: bölgenin ortasına en yakın, sırtını duvara verebilen karo.
func find(kind: String, nth := 0, total := 1) -> Vector3:
	var room: Node3D = main.room
	var rng := RandomNumberGenerator.new()
	rng.seed = main.map_seed + host.things.size() * 31 + 7
	var pool: Array[Vector3] = []
	match kind:
		"yol":
			return _by_road((nth + 0.5) / total)
		"ray":
			var switches := rails()
			return switches[nth]["node"].position if nth < switches.size() else _by_road((nth + 0.5) / total)
		"merkez":
			return _middle()
	if kind == "mezar" and room.painted:
		for cell: Vector2i in room.painted.props:
			for prop: Dictionary in room.painted.props[cell]:
				if String(prop["tur"]).begins_with("mezar"):
					pool.append(prop["at"] + (prop["durus"] as Basis).z.normalized() * 0.95)
	else:
		for i: int in room.grid.state.size():
			if room.tile_center(i).distance_to(main.start_at) > 22.0:
				pool.append(room.tile_center(i))
	pool = pool.filter(func(at: Vector3) -> bool: return _allowed(at))
	return pool[rng.randi_range(0, pool.size() - 1)] if not pool.is_empty() else Vector3.INF

## Bölgenin makaslı ray hatları (map/traps_rail.gd), hep aynı sırayla.
func rails() -> Array:
	return main.traps.list.filter(func(trap: Dictionary) -> bool: return trap.has("hat"))

func rail_trap(at: Vector3) -> Dictionary:
	for trap: Dictionary in rails():
		if trap["node"].position.distance_to(at) < 0.5:
			return trap
	return {}

func _allowed(at: Vector3) -> bool:
	var room: Node3D = main.room
	if absf(at.x) >= room.grid.width * room.tile_size * 0.5 or absf(at.z) >= room.grid.height * room.tile_size * 0.5:
		return false
	if not room.is_solid(at) or not room.solids.hit(at, 0.05).is_empty() or at.distance_to(main.start_at) < APART or at.distance_to(main.exit_at) < 4.0:
		return false
	# Bulunanların izi de yer tutar: aynı mezara iki kez gidilmez.
	return host.get_children().all(func(n: Node3D) -> bool: return n.position.distance_to(at) > APART or n.is_queued_for_deletion())

func road() -> Array[Vector3]:
	if _road_of == main.map_seed:
		return _road
	_road_of = main.map_seed
	_road.clear()
	if main.exit_at == Vector3.INF:
		return _road
	var f: RefCounted = Furnisher.new()
	f.grid = main.room.grid
	f._find_path(main.room.tile_at(main.start_at), main.room.tile_at(main.exit_at))
	for cell: Vector2i in f.walk:
		_road.append(f.center(cell))
	return _road

## Yolun `t` yerinin yanındaki boş karo; bulunmazsa yol boyunca ilerler.
func _by_road(t: float) -> Vector3:
	var way := road()
	var first := int(t * way.size())
	for step in way.size() * 2: # İlk turda yanan fenerin dibine konmaz.
		var mid := way[(first + step) % way.size()]
		if step < way.size() and main.room.painted.lanterns.any(func(lamp: Dictionary) -> bool: return lamp["yer"].distance_to(mid) < 5.0):
			continue
		for side: Vector3 in [Vector3(2, 0, 0), Vector3(-2, 0, 0), Vector3(0, 0, 2), Vector3(0, 0, -2)]:
			if not way.has(mid + side) and _allowed(mid + side) and not host.lit.has(mid + side):
				return mid + side
	return Vector3.INF

## Yol fenerinin kolu yola uzansın (derece).
func turn_at(at: Vector3) -> float:
	var best := Vector3.INF
	for spot in road():
		if best == Vector3.INF or spot.distance_squared_to(at) < best.distance_squared_to(at):
			best = spot
	return rad_to_deg(atan2(-(best.z - at.z), best.x - at.x)) if best != Vector3.INF else 0.0

## Önünü ya da kendisini örten süs var mı?
func _crowded(at: Vector3) -> bool:
	for list: Array in main.room.painted.props.values():
		for prop: Dictionary in list:
			var gap: Vector3 = prop["at"] - at
			if gap.z > -0.6 and Vector2(gap.x, gap.z).length() < 2.6:
				return true
	return false

func _middle() -> Vector3:
	var room: Node3D = main.room
	var best := Vector3.INF
	var score := INF
	for i: int in room.grid.state.size():
		var at: Vector3 = room.tile_center(i)
		if not _allowed(at):
			continue
		var back: int = i - room.grid.width
		var walled: bool = back >= 0 and room.grid.state[back] == TileGrid.SUTUN
		var cost := at.length() + (0.0 if walled else 12.0) + (9.0 if _crowded(at) else 0.0)
		if cost < score:
			score = cost
			best = at
	return best

## Biten görev o bölgenin tuzağını susturur (QST_016); yarım kalanın çevrilmiş makasları da çevrili durur.
func settle() -> void:
	for id: String in main.quests.state:
		var trap: String = main.quests.defs[id].get("sonuc", {}).get("tuzak_kapat", "")
		if trap == "" or not main.quests.maps_of(id).has(main.map_id):
			continue
		if main.quests.status(id) in ["hazir", "bitti"]:
			main.traps.close(trap)
		else:
			for rail: Dictionary in rails().slice(0, main.quests.progress(id)):
				main.traps.close(trap, rail["tile"])

## Işığa toplanmış olanlar: nesne kalkınca çevreden doğrulurlar, hepsi uyanıktır.
func wake_guards(guards: Dictionary, at: Vector3) -> void:
	var total := 0
	for enemy: String in guards:
		total += int(guards[enemy])
	var n := 0
	for enemy: String in guards:
		for k in int(guards[enemy]):
			var spot := at + Vector3(4.5, 0, 0).rotated(Vector3.UP, TAU * n / total)
			n += 1
			if not main.room.is_walkable(spot) or main.room.is_blocked(spot):
				spot = main.room.nearest_safe(spot)
			main.swarm_view.swarm.spawn(enemy, spot, 0.0, -1, 1 if n == 1 else 0)
	if total > 0:
		main.camera.shake(0.3)
		Audio.play("SFX_011", 1.3)
