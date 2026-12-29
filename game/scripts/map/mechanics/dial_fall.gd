extends "res://game/scripts/map/mechanics/kind.gd"
## Son arena (MAP_021, BOS_004): camdan kadranı süren ve bozan kural. Müdürün masası on ikinin üstündedir: saat o yüzden on ikiyi vuramaz;
## masa, kapı ve altlarındaki karolar hiç düşmez. 2. evrede rakamlar sırayla yanar, 3. evrede kasnak saat saat dökülür, 4. evrede cam kırılır:
## göbek ile onu saatin dört yanına bağlayan kollar köprü kalır. Dönen kolların kuralı enemies/last_master.gd'dedir; burada yalnız çizilir.

const Dial := preload("res://game/scripts/map/dial.gd")
const DESK := Vector3(0, 0, -10)
const DOOR := Vector3(0, 0, -12)

var hours := 0 ## Dökülen saat dilimi (sınama ve ses).
var _queue: Array[Dictionary] = [] ## {"t", "karo", "saat"}: sırası gelince çatlayacak dilimler.
var _goal := {} ## Kadranın yürüyen değerleri: ad -> [hedef, saniyede değişim].
var _lit := 0
var _office := {} ## Masanın ve kapının hiç düşmeyen karoları.

func place() -> void:
	for z: float in [DOOR.z, DESK.z, DESK.z + 2.0]:
		for x: float in [-2.0, 0.0, 2.0]:
			_hold(Vector3(x, 0, z))
	for x: float in [-4.0, 4.0]:
		_hold(Vector3(x, 0, DESK.z))

func _hold(at: Vector3) -> void:
	var tile: int = land.room.tile_at(at)
	if tile >= 0 and land.free_tile(tile): # Bu arenada hepsi boştur; başka bölgede tuzağın üstüne yazmaz.
		_office[tile] = true
		land.keep(tile, true)

## Masanın, kapının ve çanın karosuna basılmaz. Döşeyici dolu karoya duvar dikmesin diye süslerden sonra yazılır.
func settle() -> void:
	var grid: RefCounted = land.room.grid
	for at: Vector3 in [DESK, DESK + Vector3(-4, 0, 0), DOOR, DOOR + Vector3(-2, 0, 0), DOOR + Vector3(2, 0, 0)]:
		grid.state[land.room.tile_at(at)] = land.TileGrid.SUTUN

func clear() -> void:
	_queue.clear()
	Dial.pace = 1.0

## Boss'un evresi (mechanics.gd `_sprout`).
func turn(what: String) -> void:
	match what:
		"kadran_isigi":
			_goal["isik"] = [0.9, 0.7]
			_goal["yanan"] = [12.0, 12.0 / float(cfg["rakam_sn"])]
		"saat_cok":
			_free_start()
			for hour in 12: # I'den başlar, XII en son: masanın iki yanı.
				_queue.append({"t": hour * float(cfg["saat_sn"]), "karo": slice(hour + 1), "saat": hour + 1})
		"kadran_kir":
			_free_start()
			_goal["kirik"] = [1.0, 0.6]
			_goal["isik"] = [0.55, 0.3]
			var rings := {}
			for tile: int in land.room.grid.state.size():
				if land.room.grid.state[tile] == land.TileGrid.SAGLAM and not stays(tile):
					rings.get_or_add(int(far(tile) * 0.5), []).append(tile)
			var order: Array = rings.keys()
			order.sort()
			order.reverse()
			for n in order.size(): # Kıyıdan göbeğe.
				_queue.append({"t": n * float(cfg["halka_sn"]), "karo": rings[order[n]], "saat": 0})

## Müdür diz çöktü: saat de kırılmayı bırakır. Sırası gelmemiş dilimler kalır, çatlamış ama düşmemiş karo tutunur, düşen geri gelir;
## yoksa altındaki karo sonradan düşer ve koliye bir daha yürünemezdi. Bundan sonra bu bölgede hiçbir karo çökmez.
func rest() -> void:
	_queue.clear()
	var grid: RefCounted = land.room.grid
	for tile: int in grid.active.keys():
		grid.gone.erase(tile)
		if grid.state[tile] == land.TileGrid.UYARI:
			grid.state[tile] = land.TileGrid.SAGLAM
			grid.active.erase(tile)
	for tile: int in grid.state.size():
		if grid.state[tile] != land.TileGrid.BOSLUK:
			grid.protected[tile] = true

func far(tile: int) -> float:
	return land.flat(land.room.tile_center(tile), Vector3.ZERO)

## O saatin dilimindeki kasnak karoları (12: masanın iki yanı).
func slice(hour: int) -> Array:
	var out: Array = []
	for tile: int in land.room.grid.state.size():
		var at: Vector3 = land.room.tile_center(tile)
		if land.room.grid.state[tile] != land.TileGrid.BOSLUK and far(tile) > float(cfg["kasnak_m"]) and posmod(roundi(atan2(at.x, -at.z) / TAU * 12.0), 12) == hour % 12:
			out.append(tile)
	return out

## Son evrede ayakta kalan: göbek ve dört kol.
func stays(tile: int) -> bool:
	var at: Vector3 = land.room.tile_center(tile)
	if far(tile) <= float(cfg["gobek_m"]) or _office.has(tile):
		return true
	return (absf(at.x) < 0.5 or absf(at.z) < 0.5 or (at.z < 0.0 and absf(at.x) < 2.5)) and far(tile) < float(cfg["kasnak_m"])

## Odanınkinden başka korunan karo kalmaz: merdivenin karosu düşer (ölüp dönen artık göbekte uyanır), kıyıda kalmış mektup göbeğe savrulur.
## Yoksa tek korunan karo ada olur ve güvenlik kuralı bütün çöküşü durdurur.
func _free_start() -> void:
	var grid: RefCounted = land.room.grid
	for tile: int in grid.protected.keys():
		if not _office.has(tile):
			grid.protected.erase(tile)
	if land.main == null:
		return
	land.main.start_at = Vector3(0, 0, 4)
	for thing: Dictionary in land.main.get_node("Emanetler").things:
		if land.flat(thing["at"], Vector3.ZERO) > float(cfg["gobek_m"]):
			thing["at"] = (thing["at"] as Vector3).normalized() * (float(cfg["gobek_m"]) - 1.6)
			thing["node"].position = thing["at"]

func tick(delta: float) -> void:
	for n in range(_queue.size() - 1, -1, -1):
		var job := _queue[n]
		job["t"] -= delta
		if job["t"] <= 0.0:
			_queue.remove_at(n)
			_break(job)
	for what: String in _goal.keys():
		var next := move_toward(Dial.read(what), float(_goal[what][0]), float(_goal[what][1]) * delta)
		Dial.put(what, next)
		if what == "yanan" and int(next) > _lit:
			_lit = int(next)
			land.say("rakam_yanar", Dial.numeral_at(_lit))
			land.did.emit("rakam_yanar", Dial.numeral_at(_lit), {"saat": _lit})
		if is_equal_approx(next, float(_goal[what][0])):
			_goal.erase(what)
	_hands()

func _break(job: Dictionary) -> void:
	var grid: RefCounted = land.room.grid
	var group: Array[int] = []
	for tile: int in job["karo"]:
		if grid._can_collapse(tile):
			grid.gone[tile] = true
			group.append(tile)
	grid._warn(group, 1)
	var left: Array = (job["karo"] as Array).filter(func(tile: int) -> bool: return grid._can_collapse(tile))
	if not left.is_empty() and int(job.get("kez", 0)) < 3: # Yolu koparacak olan, komşusu düşünce yeniden denenir.
		_queue.append({"t": 1.6, "karo": left, "saat": 0, "kez": int(job.get("kez", 0)) + 1})
	if job["saat"] > 0:
		hours = job["saat"]
		land.say("saat_dusuyor", Dial.numeral_at(hours))
		land.did.emit("saat_dusuyor", Dial.numeral_at(hours), {"saat": hours})
	land.room.warned.emit()

## Kollar ve önlerindeki turuncu yol: bir saniye sonra nerede olacakları.
func _hands() -> void:
	var last: GDScript = land.swarm.Moves.Last
	var angle: Dictionary = last.REST.duplicate()
	var warn := {"akrep": 0.0, "yelkovan": 0.0}
	var b: Dictionary = last.book(land.swarm) if land.swarm.packs.has(last.KEY) else {}
	for hand: Dictionary in b.get("kol", []):
		angle[hand["ad"]] = hand["aci"]
		warn[hand["ad"]] = float(hand["hiz"]) * clampf(1.0 - float(hand["bek"]) * 0.9, 0.0, 1.0)
	for what: String in angle:
		Dial.put(what, fposmod(float(angle[what]) + PI, TAU) - PI)
	Dial.put("uyari", warn["akrep"])
	Dial.put("uyari_y", warn["yelkovan"])
	Dial.pace = 0.0 if float(b.get("dur", 0.0)) > 0.0 else 1.0
