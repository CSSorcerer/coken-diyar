extends "res://game/scripts/map/mechanics/kind.gd"
## Düşen sokak (MAP_031, BOS_006): boss'un evresiyle bozulan yer. `turn(an)`: data/bosses `arena` satırının `an` alanı. `fener`: fenerlerin yarısı
## peş peşe söner, Ulak yeniden yakabilir (dark.gd). `halka`: dış halka parsel parsel düşer. Davet sürerken sokağın ışığı çekilir.

const House := preload("res://game/scripts/enemies/stray_house.gd")

var plots := 0 ## Düşen parsel (sınama).
var seat := Vector3.INF ## Evin oturduğu yer (fx/deaths_house.gd).
var gloom := 0.0 ## Davetin kararması, 0-1.
var _queue: Array[Dictionary] = [] ## Sırası gelince olacak: {"t", "fener"} ya da {"t", "karo"}.

func clear() -> void:
	_queue.clear()
	gloom = 0.0
	seat = Vector3.INF

func turn(what: String) -> void:
	match what:
		"fener":
			_lamps_out()
		"halka":
			_break_off()

# --- 2. evre: fenerler ---

func _lamps_out() -> void:
	var dark: RefCounted = land.open("karanlik", {"fener_oran": 1.0, "yakma_sn": cfg["yakma_sn"]})
	if dark.lamps.is_empty():
		dark.settle()
	var standing: Array = dark.lamps.filter(func(one: Dictionary) -> bool: return not one["sus"].has("kirik") and not one["sus"].has("sonuk"))
	standing.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return _angle(a["sus"]["at"]) < _angle(b["sus"]["at"]))
	var out := maxi(standing.size() - int(cfg["kalan_fener"]), 0)
	for n in out: # Biri söner biri kalır: sokağın hiçbir yanı büsbütün kararmaz.
		_queue.append({"t": n * float(cfg["fener_ara_sn"]), "fener": standing[mini(n * 2, standing.size() - 1)]["sus"]})

func _angle(at: Vector3) -> float:
	return fposmod(atan2(at.z, at.x), TAU)

func _snuff(prop: Dictionary) -> void:
	if prop.has("kirik") or prop.has("sonuk"):
		return
	var dark: RefCounted = land.by["karanlik"]
	dark._douse(prop)
	dark._dress(prop, dark.BARE)
	land.swarm.did.emit("fener_soner", prop["at"], {"id": House.ID})

# --- 3. evre: dış halka ---

func rim(tile: int) -> bool:
	var grid: RefCounted = land.room.grid
	var x: int = tile % grid.width
	var y: int = tile / grid.width
	return mini(mini(x, grid.width - 1 - x), mini(y, grid.height - 1 - y)) < int(cfg["halka"])

## Halkanın karoları hemen "gidici" sayılır (davet ışığı oraya düşmez), sonra sokağın çevresini dolanarak parsel parsel kopar.
func _break_off() -> void:
	var grid: RefCounted = land.room.grid
	var parts := {}
	for tile: int in grid.state.size():
		if grid.state[tile] == land.TileGrid.SAGLAM and rim(tile) and not grid.protected.has(tile):
			grid.gone[tile] = true
			parts.get_or_add(int(_angle(land.room.tile_center(tile)) / TAU * 10.0), []).append(tile)
	var order: Array = parts.keys()
	order.sort()
	for n in order.size():
		_queue.append({"t": n * float(cfg["parsel_sn"]), "karo": parts[order[n]], "kez": 0})

func _fall(job: Dictionary) -> void:
	var grid: RefCounted = land.room.grid
	var group: Array[int] = []
	group.assign((job["karo"] as Array).filter(func(tile: int) -> bool: return grid._can_collapse(tile)))
	if group.is_empty():
		return
	var went: Array[int] = grid._warn(group, 1)
	if not went.is_empty():
		plots += int(job["kez"] == 0)
		land.room.warned.emit()
		land.swarm.did.emit("sokak_coker", land.room.tile_center(went[0]), {"id": House.ID, "karo": went.size()})
	var left: Array = (job["karo"] as Array).filter(func(tile: int) -> bool: return grid._can_collapse(tile))
	if not left.is_empty() and job["kez"] < 5: # Yolu koparacak olan, komşusu düşünce yeniden denenir.
		_queue.append({"t": 0.9, "karo": left, "kez": job["kez"] + 1})

func tick(delta: float) -> void:
	for n in range(_queue.size() - 1, -1, -1):
		var job := _queue[n]
		job["t"] -= delta
		if job["t"] <= 0.0:
			_queue.remove_at(n)
			if job.has("fener"):
				_snuff(job["fener"])
			else:
				_fall(job)

## Ölen evin ağırlığı üstündeki karodan kalkmaz: çöküş durur, kalan sokak kalır (fx/deaths_house.gd).
func rest(house: Vector3) -> void:
	seat = house
	for job in _queue:
		for tile: int in job.get("karo", []):
			land.room.grid.gone.erase(tile)
	_queue.clear()

## Yol, evin oturduğu yerde açılmaz: ona en uzak köşelerden biri (core/road.gd).
func way_out(wanted: Vector3) -> Vector3:
	if seat == Vector3.INF or land.flat(wanted, seat) > 4.5:
		return wanted
	var best := wanted
	for tile: int in land.room.grid.state.size():
		var at: Vector3 = land.room.tile_center(tile)
		if land.room.grid.state[tile] == land.TileGrid.SAGLAM and not land.room.grid.gone.has(tile) and land.flat(at, land.main.start_at) > 5.0 and land.flat(at, seat) > land.flat(best, seat):
			best = at
	return best

# --- Davetin karanlığı ---

func draw(_s: Node3D, delta: float) -> void:
	var goal: float = House.dusk(land.swarm)
	if gloom == 0.0 and goal == 0.0:
		return
	gloom = move_toward(gloom, goal, delta * (1.6 if goal > 0.0 else 1.1))
	if land.main == null or not land.active():
		return
	var theme: Dictionary = land.room.painted.theme
	var keep := 1.0 - float(cfg["karart"]) * smoothstep(0.0, 1.0, gloom)
	var night := 1.0 # Karanlık türü her karede kendi payını yazar; davet onun üstüne biner.
	var moon := 1.0
	if land.by.has("karanlik"):
		var dark: RefCounted = land.by["karanlik"]
		night = lerpf(1.0, float(dark.cfg["ortam_kat"]), dark.gloom)
		moon = lerpf(1.0, float(dark.cfg["ortam_kat"]) * 0.6, dark.gloom)
	(land.main.get_node("Ortam") as WorldEnvironment).environment.ambient_light_energy = float(theme["ortam"]["guc"]) * night * keep
	var share: float = 0.75 if preload("res://game/scripts/core/settings.gd").quality() < 1 else 0.24 # atmosphere.gd ile aynı pay.
	(land.main.get_node("Isik") as DirectionalLight3D).light_energy = share * float(theme["ay"]["guc"]) * moon * keep
	for lamp: Dictionary in land.room.painted.lanterns:
		lamp["guc"] = 1.0 - 0.7 * smoothstep(0.0, 1.0, gloom)
