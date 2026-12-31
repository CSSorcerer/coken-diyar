extends RefCounted
## Buz Madeni ve Ayaz Yolu'nun dokunulan hikâyeleri (GDD 16): havada durmuş kartopu (24), savrulurken donmuş lamba (26), boş kanarya kafesi (27),
## buzdaki iki el (28), taş yerine posta taşıyan vagon (29). Parçaları MDL_161'dedir, boyası madenin atlası. Durgun Damar'ınkiler tales_vein.gd'de (bunun üstüne kurulur).
## Kartopu ve eller yolda, kafes raylı madendedir; lamba ile vagon hangi bölgede dizildiyse orada.

const Sprites := preload("res://game/scripts/fx/sprites.gd")
const Models := preload("res://game/scripts/map/models.gd")
const Parts := preload("res://game/scripts/map/mechanics/tales_parts.gd")
const KIT := "MDL_161:"
const CART := "MDL_082:vagon" ## Çuvallı vagon: kaçak vagonun kendisi.
const SWITCHES := "QST_016"
const ICE := Color(0.82, 0.94, 1.0)
const GOLD := Color(1.0, 0.78, 0.42)
const PIVOT := Parts.PIVOT
const FLAME := Parts.FLAME
const TILT := 0.577 ## Donduğu açı (33 derece).
const SWING := 8.4 ## Salınımın bitmesi (sn): dört gidiş geliş.
const BEAT := 2.1
const HOOK := Vector3(0.55, 2.08, 0)
const THROW := Vector3(1.3, 1.5, 0.35) ## Kartopunun durduğu yer, sipere göre.
const FALL := 0.62
const GAP := 0.17 ## Parmakların arası (m, yarısı).

var t: RefCounted ## tales.gd
var balls: Array[Dictionary] = []
var lamps: Array[Dictionary] = []
var cages: Array[Dictionary] = []
var hands: Array[Dictionary] = []
var carts: Array[Dictionary] = []
var _spots: Array[Vector3] = []

func begin(host: RefCounted) -> void:
	t = host
	_lamps()
	_mail()
	if t.land.by.has("ray"):
		_cage(place(0.35, 0.5, false, [[Vector3.ZERO, 0.3]]))
	else:
		_snowball(place(0.3, 0.9, true, [[Vector3(-0.35, 0, 0), 0.7]], true))
		_hands(place(0.62, 1.0, true, [[Vector3(-0.7, 0, 0), 0.62], [Vector3(0.7, 0, 0), 0.62]], true))

# --- Yer ---

## Yola yakın, yolun dışında, çevresi boş karo. `wide`: çevresinde süs istemediği yarıçap; `flanks`: iki yanındaki karo da boş olmalı.
## `rounds`: çarpma daireleri [yer farkı, yarıçap]; `shut`: karo sütun gibi kapanır (yol bulucu içinden geçirmez). Karo hiç çökmez; bulunmazsa INF.
func place(share: float, wide: float, flanks := false, rounds: Array = [], shut := false) -> Vector3:
	var land: Node3D = t.land
	var way: Array = t.road()
	if way.is_empty():
		return Vector3.INF
	var aim: Vector3 = way[int((way.size() - 1) * share)]
	var ways := Parts.reachable(land)
	var pool: Array = ways.keys().filter(func(tile: int) -> bool: return ways.has(tile + land.room.grid.width)) # Önünde de durulur.
	pool.sort_custom(func(a: int, b: int) -> bool: return land.flat(land.room.tile_center(a), aim) < land.flat(land.room.tile_center(b), aim))
	for strict: bool in [true, false]:
		for tile: int in pool:
			var at: Vector3 = land.room.tile_center(tile)
			if (not flanks or ways.has(tile + 1)) and _fits(tile, at, wide if strict else wide * 0.6, flanks, strict) and _seat(tile, at, rounds, shut):
				_spots.append(at)
				land.keep(tile, true)
				return at
	return Vector3.INF

## Daireleri koyar; komşu karolardan biri geçilmez olursa geri alır. Yol bulucu her açık karonun içinden geçilebildiğine güvenir (solids.gd _open_ways).
func _seat(tile: int, at: Vector3, rounds: Array, shut: bool) -> bool:
	var grid: RefCounted = t.land.room.grid
	var solids: RefCounted = t.land.room.solids
	var before: int = grid.state[tile]
	for one: Array in rounds:
		solids.add(at + one[0], one[1])
	if shut:
		grid.state[tile] = t.land.TileGrid.SUTUN
	for y in [-1, 0, 1]:
		for x in [-1, 0, 1]:
			var near: int = tile + x + y * grid.width
			if near >= 0 and near < grid.state.size() and solids._floor(near) and not solids.passable(near):
				grid.state[tile] = before
				for one: Array in rounds:
					solids._erase(solids.hit(at + one[0]))
				return false
	return true

func _fits(tile: int, at: Vector3, wide: float, flanks: bool, strict: bool) -> bool:
	var land: Node3D = t.land
	if not land.free_tile(tile) or t.road().has(at) or land.flat(at, land.main.start_at) < 7.0 or land.flat(at, land.main.exit_at) < 6.0:
		return false
	if not land.room.solids.hit(at, wide).is_empty() or not t._open_front(tile) or _spots.any(func(o: Vector3) -> bool: return land.flat(o, at) < 6.0):
		return false
	if land.main.get_node("Emanetler").things.any(func(thing: Dictionary) -> bool: return land.flat(thing["at"], at) < 3.0):
		return false
	for side: float in ([-2.0, 2.0] if flanks else []):
		if not land.ground(at + Vector3(side, 0, 0)) or not land.free_tile(land.room.tile_at(at + Vector3(side, 0, 0))):
			return false
	var ice: Dictionary = land.by["kaygan_buz"].tiles if land.by.has("kaygan_buz") else {}
	if strict and [Vector3.ZERO, Vector3(2, 0, 0), Vector3(-2, 0, 0)].any(func(off: Vector3) -> bool: return land.inside(at + off) and ice.has(land.room.tile_at(at + off))):
		return false # Kaygan buzun parlak yüzü üstüne çizilmesin.
	if not land.ground(at + Vector3(0, 0, 2.0)):
		return false
	if strict: # Yerdeki taşın, sarkıtın üstüne kurulmaz.
		for list: Array in land.room.painted.props.values():
			if list.any(func(p: Dictionary) -> bool: return land.flat(p["at"], at) < wide + 0.5):
				return false
	return land.room.grid.is_connected_without([tile] as Array[int])

## Parlayan yüzeyli parça tek çizim olsun diye katmana birleşik ağıyla tanıtılır.
func put(part: String, pose: Transform3D, on := Vector3.INF) -> Dictionary:
	var id := part if part.contains(":") else KIT + part
	if not t.land.room.painted.layers._sets.has(id):
		t.land.room.painted.layers.define(id, Models.lit(id), null, true)
	return t.lay(id, pose, on)

func stage() -> Node3D:
	return t.land.stage()

# --- 24: kartopu ---

## Siperin ardından atılmış top havada durur; dokununca atış kaldığı yerden biter.
func _snowball(at: Vector3) -> void:
	if at == Vector3.INF:
		return
	put("kar_siper", Transform3D(Basis.IDENTITY, at + Vector3(-0.35, 0, 0)))
	var ball := {"at": at + THROW, "hal": "asili", "t": 0.0, "parca": put("kartopu", Transform3D(Basis.IDENTITY, at + THROW), at)}
	balls.append(ball)
	t.add("KARTOPU", (ball["at"] as Vector3) * Vector3(1, 0, 1), func(_s: Dictionary) -> void: _drop(ball), func() -> bool: return ball["hal"] == "asili")

func _drop(ball: Dictionary) -> void:
	if ball["hal"] != "asili":
		return
	ball["hal"] = "duser"
	ball["t"] = 0.0
	Audio.event("buz_donar", ball["at"])
	var s := stage()
	if s: # Zaman geri geldi: ardında duran kar da dökülür.
		s.sprites.burst(Sprites.SPARK, Sprites.FACE, ball["at"], 5, 0.7, 0.5, 0.1, ICE, 0.8, 2.0)

func _fly(ball: Dictionary, delta: float) -> void:
	ball["t"] += delta
	var k := minf(ball["t"] / FALL, 1.0)
	var at: Vector3 = ball["at"] + Vector3(1.05 * k, -(THROW.y - 0.12) * k * k, 0.12 * k)
	t.move(ball["parca"], Transform3D(Basis(Vector3.BACK, -k * 1.1), at))
	if k < 1.0:
		return
	ball["hal"] = "yerde"
	t.land.room.painted.layers.remove(ball["parca"])
	put("kar_cukur", Transform3D(Basis(Vector3.UP, 0.4), Vector3(at.x, 0.02, at.z)))
	Audio.event("kum_sizar", at)
	Audio.event("adim_toprak", at)
	var s := stage()
	if s:
		s.puff(at, 7, 0.7, 0.5, ICE, Vector3(0.5, 0.5, 0))
		s.sprites.burst(Sprites.GLOW, Sprites.FACE, at + Vector3(0, 0.15, 0), 12, 2.4, 0.6, 0.12, Color(0.9, 0.96, 1.0, 0.8), 0.4, 8.0)
	t.tell("TALE_KARTOPU")

# --- 26: lamba ---

func _lamps() -> void:
	var layers: Node3D = t.land.room.painted.layers
	for prop: Dictionary in t.props("sarkac_lamba"):
		var pose := Transform3D(prop["durus"], prop["at"])
		var lamp := {"sus": prop, "poz": pose, "hal": "donuk", "t": 0.0, "titrer": 0.0, "yag": pose * Vector3(PIVOT.x, 0, 0.1)}
		for light: Dictionary in t.land.room.painted.lanterns: # Alevin ışığı ve halesi onunla sallanır.
			if (light["yer"] as Vector3).distance_to(pose * (PIVOT + FLAME)) < 0.5:
				lamp["isik"] = light
				for item: Dictionary in layers._cells.get(light["hucre"], []):
					if is_same(item["tur"], layers._sets["hale"]) and (item["yer"] as Transform3D).origin.distance_to(light["yer"]) < 0.1:
						lamp["hale"] = item
		lamps.append(lamp)

## Vardiya yeniden işledi mi: bir makas çevrildi ya da görevi bitti.
func turned() -> bool:
	var q: RefCounted = t.land.main.quests
	return q.progress(SWITCHES) > 0 or q.status(SWITCHES) in ["hazir", "bitti"] or t.land.traps.list.any(func(trap: Dictionary) -> bool: return trap.has("hat") and trap.has("kapali"))

func _release(lamp: Dictionary) -> void:
	lamp["hal"] = "salinir"
	lamp["t"] = 0.0
	lamp["vuru"] = 0
	var prop: Dictionary = lamp["sus"]
	t.land.room.painted.layers.remove(prop["parca"])
	prop["parca"] = put("lamba_direk", lamp["poz"], prop["at"])
	lamp["parca"] = put("lamba_sarkac", _hung(lamp, TILT), prop["at"])
	var at: Vector3 = lamp["poz"] * PIVOT
	Audio.event("buz_kirilir", at)
	var s := stage()
	if s: # Zinciri tutan buz dökülür.
		s.sprites.burst(Sprites.GLASS, Sprites.TUMBLE, at + Vector3(0.2, -0.3, 0), 7, 1.8, 0.9, 0.14, ICE, 0.3, 9.0)
		s.puff(at + Vector3(0.2, -0.3, 0), 3, 0.6, 0.35, ICE)

func _hung(lamp: Dictionary, angle: float) -> Transform3D:
	return (lamp["poz"] as Transform3D) * Transform3D(Basis(Vector3.BACK, angle - TILT), PIVOT)

func _swing(lamp: Dictionary, delta: float) -> void:
	var before: float = lamp["t"]
	lamp["t"] += delta
	var now := minf(lamp["t"], SWING)
	var angle := TILT * pow(1.0 - now / SWING, 1.3) * cos(TAU * now / BEAT)
	var pose := _hung(lamp, angle)
	t.move(lamp["parca"], pose)
	var flame := pose * FLAME
	if lamp.has("isik"):
		lamp["isik"]["yer"] = flame
		lamp["isik"]["kayma"] = flame - t.land.room.painted.layers.center(lamp["isik"]["hucre"])
	if lamp.has("hale"):
		t.move(lamp["hale"], Transform3D(lamp["hale"]["durus"], flame))
	if int(now / (BEAT * 0.5)) > lamp["vuru"]:
		lamp["vuru"] += 1
		Audio.event("fener_sallanir", flame, -lamp["vuru"] * 1.2)
	var s := stage()
	if before < SWING - 1.5 and now >= SWING - 1.5 and s: # Son salınım: yağ damlar.
		s.sprites.fly(Sprites.DROP, Sprites.STREAK, flame + Vector3(0, -0.2, 0), Vector3(0, -0.6, 0), 0.5, 0.16, 0.16, Color(1.0, 0.7, 0.3), 0.6, 9.0)
		Audio.event("damla", flame)
	if before < SWING - 1.0 and now >= SWING - 1.0:
		lamp["yanar"] = true
		lamp["yag"] = Vector3(flame.x, 0.0, flame.z)
		Audio.event("alev_tutusur", lamp["yag"], -7.0)
		if s:
			s.flash(lamp["yag"] + Vector3(0, 0.5, 0), GOLD, 2.0, 0.7, 4.0)
			s.sprites.burst(Sprites.SPARK, Sprites.FACE, lamp["yag"] + Vector3(0, 0.15, 0), 6, 1.2, 0.7, 0.1, GOLD, 1.0, 3.0)
	if now >= SWING:
		lamp["hal"] = "durdu"
		t.tell("TALE_LAMBA")

# --- 27: kafes ---

func _cage(at: Vector3) -> void:
	if at == Vector3.INF:
		return
	var pose := Transform3D(Basis(Vector3.UP, t.rng.randf_range(-0.25, 0.25)), at)
	put("kafes_aski", pose)
	var hook := pose * HOOK
	cages.append({"at": hook, "yaw": pose.basis, "hal": "asili", "t": 0.0, "bekler": 0.0, "hazir": true, "parca": put("kafes", Transform3D(pose.basis, hook), at)})

func _sing(cage: Dictionary) -> void:
	cage["hazir"] = false
	cage["bekler"] = 9.0
	cage["t"] = 2.6
	Audio.event("kafes_nota", cage["at"])
	_notes(cage["at"] + Vector3(0, -0.6, 0.2), [0.0, 0.36, 0.74])
	t.tell("TALE_KAFES", true)

## Her nota için kafesten bir ışık zerresi çıkar; kuş yoktur, sesi uçar.
func _notes(at: Vector3, times: Array) -> void:
	var s := stage()
	if s == null:
		return
	for n in times.size():
		s.later(times[n], func() -> void:
			s.sprites.fly(Sprites.FEATHER, Sprites.TUMBLE, at, Vector3(0.35 * (n - 1), 0.9 + 0.2 * n, 0.3), 1.7, 0.24, 0.1, Color(1.0, 0.85, 0.35), 0.9, 0.2, 0.6, 1.5)
			s.sprites.fly(Sprites.RING, Sprites.FACE, at, Vector3.ZERO, 0.6, 0.2, 1.1 + 0.25 * n, Color(1.0, 0.85, 0.4, 0.6), 1.0))

func _break(cage: Dictionary) -> void:
	cage["hal"] = "duser"
	cage["t"] = 0.0
	Audio.event("kafes_cinlar", cage["at"])

func _fall(cage: Dictionary, delta: float) -> void:
	cage["t"] += delta
	var k := minf(cage["t"] / 0.42, 1.0)
	var low: Vector3 = (cage["at"] as Vector3) * Vector3(1, 0, 1) + Vector3(0.62, 0.3, 0.45)
	var at: Vector3 = (cage["at"] as Vector3).lerp(low, k)
	at.y = lerpf(cage["at"].y, low.y, k * k)
	var squash := Vector3.ONE.lerp(Vector3(0.72, 0.94, 1.05), k)
	t.move(cage["parca"], Transform3D((cage["yaw"] as Basis) * Basis(Vector3.BACK, -1.75 * k) * Basis.from_scale(squash), at))
	if k < 1.0:
		return
	cage["hal"] = "kirik"
	Audio.event("kafes_cinlar", at)
	Audio.event("buz_kirilir", at)
	var s := stage()
	if s:
		s.sprites.burst(Sprites.GLASS, Sprites.TUMBLE, at, 8, 2.2, 1.0, 0.13, ICE, 0.3, 9.0)
		s.puff(at * Vector3(1, 0, 1), 4, 0.8, 0.4, ICE)
		s.shaken.emit(0.05)
		s.later(0.75, func() -> void:
			Audio.event("kafes_son_nota", at)
			_notes(at + Vector3(-0.4, 0.2, 0), [0.0, 0.27])
			t.tell("TALE_KAFES_SON"))

# --- 28: eller ---

func _hands(at: Vector3) -> void:
	if at == Vector3.INF:
		return
	put("buz_cukur", Transform3D(Basis.IDENTITY, at))
	var pair := {"at": at, "catlak": 0, "t": 0.0, "bekler": 0.0, "sol": put("el", _arm(at, -1.0, GAP), at), "sag": put("el", _arm(at, 1.0, GAP), at)}
	hands.append(pair)
	t.add("ELLER", at + Vector3(0, 0, 1.45), func(_s: Dictionary) -> void: _knock(pair), func() -> bool: return pair["catlak"] < 2)

## Kolun duruşu: parmak ucu ortadan `gap` kadar uzakta.
func _arm(at: Vector3, side: float, gap: float) -> Transform3D:
	return Transform3D(Basis(Vector3.UP, side * PI * 0.5) * Basis(Vector3.BACK, 0.25 * side), at + Vector3(side * (0.24 + gap), 0.23, 0.03 * side))

func _knock(pair: Dictionary) -> void:
	if pair["catlak"] >= 2 or pair["bekler"] > 0.0:
		return
	pair["catlak"] += 1
	pair["bekler"] = 0.45
	Audio.event("buz_catlar_1" if pair["catlak"] == 1 else "buz_boydan", pair["at"])
	var s := stage()
	if s:
		s.sprites.burst(Sprites.GLASS, Sprites.TUMBLE, pair["at"] + Vector3(0, 0.25, 0), 4 + 4 * pair["catlak"], 1.6, 0.7, 0.1, ICE, 0.4, 9.0)
		s.puff(pair["at"], 3, 0.9, 0.3, ICE)
		s.shaken.emit(0.04 * pair["catlak"])
	if pair["catlak"] == 1:
		t.tell("TALE_ELLER_1")

func _reach(pair: Dictionary, delta: float) -> void:
	var before: float = pair["t"]
	pair["t"] = minf(before + delta / 1.5, 1.0)
	var gap := lerpf(GAP, -0.015, smoothstep(0.15, 1.0, pair["t"]))
	t.move(pair["sol"], _arm(pair["at"], -1.0, gap))
	t.move(pair["sag"], _arm(pair["at"], 1.0, gap))
	if before < 1.0 and pair["t"] >= 1.0:
		Audio.event("isinir", pair["at"])
		var s := stage()
		if s:
			s.flash(pair["at"] + Vector3(0, 0.7, 0), GOLD, 1.8, 1.2, 3.5)
			s.sprites.burst(Sprites.MIST, Sprites.FACE, pair["at"] + Vector3(0, 0.25, 0), 4, 0.4, 1.6, 0.6, Color(0.95, 0.97, 1.0, 0.35), 0.4, -0.3)
		t.tell("TALE_ELLER")

# --- 29: posta vagonu ---

## Kopuk rayda kalmış vagonlardan yola en yakını (hangi yanından yaklaşılırsa düğmesi çıkar): yükü cevher değil, yukarı hiç çıkmayan mektuplar.
func _mail() -> void:
	var best := {}
	var way: Array = t.road()
	var ways := Parts.reachable(t.land)
	for prop: Dictionary in t.props("vagon"):
		if Parts.stand_by(t.land, ways, prop["at"], 1.45) == Vector3.INF or not Parts.clear_of(t, prop["at"]): # Yanına varılmayan ya da başka düğmeye değen vagon cevherli kalır.
			continue
		if best.is_empty() or _off(way, prop["at"]) < _off(way, best["at"]):
			best = prop
	if best.is_empty():
		return
	t.land.room.painted.layers.remove(best["parca"])
	best["parca"] = put(CART, Transform3D(best["durus"], best["at"]), best["at"])
	var cart := {"sus": best, "hal": "dik", "t": 0.0, "titrer": 0.0, "darbe": 0, "bekler": 0.0, "mektup": [], "yan": 1.0}
	carts.append(cart)
	t.add("CUVAL", best["at"], func(_s: Dictionary) -> void: _tip(cart), func() -> bool: return cart["hal"] == "dik")

func _off(way: Array, at: Vector3) -> float:
	var best := INF
	for spot: Vector3 in way:
		best = minf(best, t.land.flat(spot, at))
	return best

func _tip(cart: Dictionary) -> void:
	if cart["hal"] != "dik":
		return
	cart["hal"] = "devrilir"
	cart["t"] = 0.0
	var side: Vector3 = (cart["sus"]["durus"] as Basis).z
	# Kameraya yakın yana devrilir; orası boşluksa öbür yana.
	cart["yan"] = 1.0 if side.z + side.x * 0.1 >= 0.0 else -1.0
	if _room_for(cart["sus"], -cart["yan"]) > _room_for(cart["sus"], cart["yan"]) + 2: # Mektuplar boşluğa saçılmasın.
		cart["yan"] *= -1.0
	var aim: Vector3 = cart["sus"]["at"] + side * cart["yan"] * 1.7
	var other: Vector3 = cart["sus"]["at"] - side * cart["yan"] * 1.7
	if not t.land.ground(aim) or (absf(side.x) > absf(side.z) and _crowded(aim) and t.land.ground(other) and not _crowded(other)): # Dikey hatta yanındaki cevherin üstüne değil, boş yana.
		cart["yan"] *= -1.0
	Audio.event("ray_titrer", cart["sus"]["at"], -4.0)

## O yana devrilirse saçılan mektupların kaçı yerde kalır?
func _room_for(prop: Dictionary, yan: float) -> int:
	return range(8).filter(func(n: int) -> bool: return t.land.ground(_letter(prop, yan, n))).size()

func _letter(prop: Dictionary, yan: float, n: int) -> Vector3:
	return prop["at"] + (prop["durus"] as Basis).z * yan * (1.5 + 0.28 * (n % 3)) + (prop["durus"] as Basis).x * (0.36 * (n - 3.5))

func _crowded(at: Vector3) -> bool:
	return t.land.room.painted.props.values().any(func(list: Array) -> bool: return list.any(func(p: Dictionary) -> bool: return t.land.flat(p["at"], at) < 1.0))

func _topple(cart: Dictionary, delta: float) -> void:
	cart["t"] += delta
	var prop: Dictionary = cart["sus"]
	var k := minf(cart["t"] / 0.7, 1.0)
	var side: float = cart["yan"]
	var edge := Vector3(0, 0.08, 0.46 * side)
	var turn := Basis(Vector3.RIGHT, side * 1.42 * k * k)
	t.move(prop["parca"], Transform3D(prop["durus"], prop["at"]) * Transform3D(turn, edge) * Transform3D(Basis.IDENTITY, -edge))
	if k < 1.0:
		return
	cart["hal"] = "devrik"
	var out: Vector3 = (prop["durus"] as Basis).z * side
	var mouth: Vector3 = prop["at"] + out * 1.3 + Vector3(0, 0.4, 0)
	Audio.event("vagon_durur", prop["at"])
	Audio.event("mektup_sacilir", mouth)
	var s := stage()
	if s:
		s.shaken.emit(0.14)
		s.puff(mouth * Vector3(1, 0, 1), 6, 1.2, 0.45, ICE)
		s.sprites.burst(Sprites.ENVELOPE, Sprites.TUMBLE, mouth, 10, 2.6, 1.8, 0.3, Color(0.95, 0.9, 0.78), 0.1, 4.0, out, 1.0)
	for n in 8: # Saçılan mektuplar yerde kalır; öndeki okunur.
		var at: Vector3 = _letter(prop, side, n)
		if t.land.ground(at):
			cart["mektup"].append([Vector3(at.x, 0.13, at.z), 0.46 + 0.06 * (n % 3), n * 1.9, Sprites.LETTER if n % 3 == 1 else Sprites.ENVELOPE])
	var ways := Parts.reachable(t.land)
	var read: Vector3 = prop["at"] # Hiçbirinin yanında durulmuyorsa vagonun yanından okunur.
	for one: Array in cart["mektup"]:
		if t.land.room.solids.hit(one[0], 0.36).is_empty() and ways.has(t.land.room.tile_at(one[0])):
			read = one[0]
			if cart["mektup"].find(one) >= cart["mektup"].size() / 2:
				break
	t.add("CUVAL_OKU", read * Vector3(1, 0, 1), func(_s: Dictionary) -> void:
		Audio.event("kagit_doner", read)
		t.tell("TALE_CUVAL_OKU"))
	t.tell("TALE_CUVAL")

# --- Darbe ---

func blow(at: Vector3, radius: float) -> void:
	var land: Node3D = t.land
	for ball in balls:
		if ball["hal"] == "asili" and land.flat(at, ball["at"]) < radius + 0.35:
			_drop(ball)
	for lamp in lamps: # Makas çevrilmeden buz bırakmaz: yalnız titrer, kırağı dökülür.
		if lamp["hal"] == "donuk" and lamp["titrer"] <= 0.0 and land.flat(at, lamp["sus"]["at"]) < radius + 0.6:
			lamp["titrer"] = 0.6
			Audio.event("buz_gicirdar", lamp["sus"]["at"])
			var s := stage()
			if s:
				s.sprites.burst(Sprites.SPARK, Sprites.FACE, lamp["poz"] * (PIVOT + FLAME * 0.5), 4, 0.6, 0.7, 0.08, ICE, 0.7, 4.0)
	for cage in cages:
		if cage["hal"] == "asili" and land.flat(at, cage["at"]) < radius + 0.4:
			_break(cage)
	for pair in hands:
		if land.flat(at, pair["at"]) < radius + 0.75:
			_knock(pair)
	for cart in carts: # Ağır darbe devirir; mermi üçüncüde.
		if cart["hal"] == "dik" and cart["bekler"] <= 0.0 and land.flat(at, cart["sus"]["at"]) < radius + 0.8:
			cart["bekler"] = 0.3
			cart["titrer"] = 0.5
			cart["darbe"] += 3 if radius >= 1.0 else 1
			if cart["darbe"] >= 3:
				_tip(cart)

# --- Her kare ---

func tick(delta: float) -> void:
	var land: Node3D = t.land
	for ball in balls:
		if ball["hal"] == "duser":
			_fly(ball, delta)
	for lamp in lamps:
		lamp["titrer"] = maxf(lamp["titrer"] - delta, 0.0)
		if lamp["hal"] == "salinir":
			_swing(lamp, delta)
		elif lamp["hal"] == "donuk" and t.near_hero(lamp["sus"]["at"], 8.0) and turned():
			_release(lamp)
	for cage in cages:
		_hang(cage, delta)
	for pair in hands:
		pair["bekler"] = maxf(pair["bekler"] - delta, 0.0)
		if pair["catlak"] >= 2 and pair["t"] < 1.0:
			_reach(pair, delta)
	for cart in carts:
		cart["bekler"] = maxf(cart["bekler"] - delta, 0.0)
		if cart["hal"] == "devrilir":
			_topple(cart, delta)
		elif cart["hal"] == "dik":
			_tremble(cart, delta)

func _hang(cage: Dictionary, delta: float) -> void:
	if cage["hal"] == "duser":
		_fall(cage, delta)
	if cage["hal"] != "asili":
		return
	cage["bekler"] = maxf(cage["bekler"] - delta, 0.0)
	var gap: float = t.land.flat(cage["at"], t.land.player.position)
	if gap > 5.5 and cage["bekler"] <= 0.0:
		cage["hazir"] = true
	elif gap < 3.0 and cage["hazir"]:
		_sing(cage)
	if cage["t"] > 0.0:
		cage["t"] = maxf(cage["t"] - delta, 0.0)
		var k: float = cage["t"] / 2.6
		t.move(cage["parca"], Transform3D((cage["yaw"] as Basis) * Basis(Vector3.BACK, sin((1.0 - k) * TAU * 2.0) * 0.16 * k), cage["at"]))

## Kaçak vagon yakından geçerken çuvallar titrer: posta posta olanı tanır.
func _tremble(cart: Dictionary, delta: float) -> void:
	var prop: Dictionary = cart["sus"]
	if t.near_hero(prop["at"], 14.0):
		for trap: Dictionary in t.land.traps.list:
			if trap.has("hat") and trap["phase"] == "cikti" and t.land.flat(t.land.traps.Rail.cart_at(trap), prop["at"]) < 9.0:
				if cart["titrer"] <= 0.0:
					Audio.event("mektup_sacilir", prop["at"])
				cart["titrer"] = 0.5
	if cart["titrer"] <= 0.0:
		return
	cart["titrer"] = maxf(cart["titrer"] - delta, 0.0)
	var k: float = minf(cart["titrer"] * 3.0, 1.0)
	var jolt := Basis(Vector3.RIGHT, 0.035 * k * sin(t.clock * 53.0)) * Basis(Vector3.BACK, 0.025 * k * sin(t.clock * 41.0))
	t.move(prop["parca"], Transform3D((prop["durus"] as Basis) * jolt, prop["at"] + Vector3(0, 0.02 * k * absf(sin(t.clock * 47.0)), 0)))
	var s := stage()
	if s and t.rng.randf() < delta * 5.0:
		s.sprites.fly(Sprites.ENVELOPE, Sprites.TUMBLE, prop["at"] + Vector3(0, 1.4, 0), Vector3(t.rng.randf_range(-1, 1), 1.6, 0.8), 1.8, 0.28, 0.28, Color(0.9, 0.86, 0.74), 0.1, 3.0, 1.0, 3.0)

func draw(s: Node3D, _delta: float) -> void:
	var out: Sprites = s.sprites
	for ball in balls:
		if ball["hal"] == "asili" and s.seen(ball["at"], 13.0): # Gölgesi yerde, çevresinde durmuş kar tanesi.
			out.now(Sprites.MIST, Sprites.FLAT, (ball["at"] as Vector3) * Vector3(1, 0, 1) + Vector3(0, 0.12, 0), 0.6, 0.0, Color(0.0, 0.02, 0.06, 0.65), 0.0)
			out.now(Sprites.RING, Sprites.FACE, ball["at"], 0.62 + 0.05 * sin(t.clock * 2.0), 0.0, Color(ICE, 0.25 + 0.12 * sin(t.clock * 2.0)), 0.8)
			for n in 4:
				out.now(Sprites.SPARK, Sprites.FACE, ball["at"] + Vector3(-0.35 - 0.2 * n, 0.12 - 0.1 * n, 0.1 * (n % 2)), 0.1, 0.0, Color(ICE, 0.35 + 0.3 * sin(t.clock * 1.7 + n)), 1.0, 0.4)
	for lamp in lamps:
		if lamp.get("yanar", false) and s.seen(lamp["yag"], 13.0): # Damlayan yağ yerde küçük bir alevle yanar.
			var beat := 0.85 + 0.15 * sin(t.clock * 13.0) * sin(t.clock * 7.0)
			out.now(Sprites.MIST, Sprites.FLAT, lamp["yag"] + Vector3(0, 0.12, 0), 0.75, 0.0, Color(0.03, 0.02, 0.01, 0.85), 0.0)
			out.now(Sprites.TONGUE + int(t.clock * 7.0) % 2, Sprites.FACE, lamp["yag"] + Vector3(0, 0.34, 0), 0.6 * beat, 0.0, Color(1.0, 0.72, 0.3), 1.0)
			out.now(Sprites.GLOW, Sprites.FLAT, lamp["yag"] + Vector3(0, 0.14, 0), 1.8 * beat, 0.0, Color(1.0, 0.6, 0.25, 0.4), 1.0)
	for pair in hands:
		if not s.seen(pair["at"], 14.0):
			continue
		var top: Vector3 = pair["at"] + Vector3(0, 0.4, 0)
		for x: float in [-0.62, 0.62]: # Üstlerindeki buz.
			out.now(Sprites.FROST, Sprites.FLAT, top + Vector3(x, 0, 0), 1.5, 0.0, Color(0.6, 0.86, 1.0, 0.3), 0.5, x)
		for n: int in pair["catlak"]:
			out.now(Sprites.CRACK, Sprites.FLAT, top + Vector3(0.55 - 1.05 * n, 0.02, 0.12), 1.1 + 0.3 * n, 0.0, Color(0.85, 0.95, 1.0, 0.5), 0.3, 0.7 + n * 2.1)
		if pair["t"] >= 1.0: # Parmakların değdiği yerde buz bulanıktır.
			out.now(Sprites.MIST, Sprites.FLAT, top + Vector3(0, 0.03, 0), 0.75, 0.0, Color(0.95, 0.97, 1.0, 0.5), 0.5)
			out.now(Sprites.GLOW, Sprites.FLAT, top + Vector3(0, 0.04, 0), 0.9, 0.0, Color(GOLD, 0.3 + 0.06 * sin(t.clock * 1.6)), 1.0)
	for cart in carts:
		if not cart["mektup"].is_empty() and s.seen(cart["sus"]["at"], 14.0):
			for one: Array in cart["mektup"]:
				out.now(one[3], Sprites.FLAT, one[0], one[1], 0.0, Color(1.0, 0.95, 0.82), 0.45, one[2])

func clear() -> void:
	for list: Array in [balls, lamps, cages, hands, carts]:
		list.clear()
