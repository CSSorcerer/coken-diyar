extends RefCounted
## 2. perdenin yolundaki dokunulan hikâyeler (GDD 16: 11-18). Üçü bölgenin kendi süsüne bağlıdır (kutu, pencere, araba); öbürlerinden bir kaçı
## tohumla seçilir: Spor Patikası korudan (tales_grove.gd) iki, Mantar Ormanı kasabanın kalanlarını (tales_chapel.gd) ve korudan birini gösterir.
## Parçalar MDL_156'dır; boyası orman takımınınkidir.

const Sprites := preload("res://game/scripts/fx/sprites.gd")
const Cut := preload("res://game/scripts/map/cut.gd")
const BLUE := Color(0.3, 0.72, 1.0)
const AMBER := Color(1.0, 0.68, 0.3)
const ATTIC := Vector3(-0.16, 1.09, 1.15) ## Yıkık evin tavan arası penceresi (forest_groups.gd).
const CELLAR := Vector3(0.6, 0.12, 1.72) ## Gömülü katın mavi ışığı.
const WHEEL := AABB(Vector3(-1.2, -0.2, 0.62), Vector3(1.05, 1.05, 0.24)) ## Arabanın ön tekeri: modeldeki yeri.
const HUB := Vector3(-0.67, 0.33, 0.74)
const TILT := -0.3 ## Araba arkaya yatmış: ön tekeri boşta.
const BOXES := 3
const FRONT := {"LEVHA": 0.9, "ASIK": 0.7, "UYUYAN": 0.5, "CAN": 1.3, "CESME": 1.3} ## Düğmenin hikâyeye uzaklığı.
const SOLID := {"LEVHA": [[Vector3.ZERO, 0.42]], "ASIK": [[Vector3(-0.72, 0, 0), 0.3], [Vector3(0.72, 0, 0), 0.3]], "UYUYAN": []} ## Küçüklerin engelleri; burada olmayan karosunu doldurur.
const WAX := Color(2.4, 0.45, 0.35) ## Mühür balmumu: 1'in üstü boyayı bu renge çeker (boya.gdshaderinc).

var t: RefCounted ## tales.gd
var told: Array[String] = [] ## Bu bölgede görünen hikâyeler (sınama ve resim aracı).
var parts: Array[RefCounted] = [] ## Seçilen öbekler.
var boxes: Array[Dictionary] = []
var windows: Array[Dictionary] = []
var carts: Array[Dictionary] = []
var _way: Array = [] ## Girişten varılan karolar.

func begin(host: RefCounted) -> void:
	t = host
	_boxes()
	_windows()
	_carts()
	var grove: RefCounted = load("res://game/scripts/map/mechanics/tales_grove.gd").new()
	var chapel: RefCounted = load("res://game/scripts/map/mechanics/tales_chapel.gd").new()
	var wood: Array = ["LEVHA", "ASIK", "UYUYAN"]
	wood.remove_at(t.rng.randi_range(0, 2))
	var wide: bool = t.land.main.map_id == "MAP_002"
	var plan: Array = ["CAN", "CESME", wood[t.rng.randi_range(0, 1)]] if wide else wood
	var way: Array = t.road()
	for part: RefCounted in [grove, chapel]:
		part.t = t
		parts.append(part)
	for n in plan.size():
		_raise(plan[n], (n + 0.75) / (plan.size() + 0.5), way)
	for spare: String in ["LEVHA", "ASIK", "UYUYAN"]: # Dar tohumda en az üç hikâye.
		if told.size() < 3 and not told.has(spare):
			_raise(spare, t.rng.randf_range(0.2, 0.8), way)

func _raise(name_: String, share: float, way: Array) -> void:
	var at := _site(name_, share, way)
	if at != Vector3.INF:
		t.land.keep(t.land.room.tile_at(at))
		(parts[1] if name_ in ["CAN", "CESME"] else parts[0]).raise(name_, at)
		told.append(name_)

## Hikâyenin yeri: yolun o payına en yakın boş karo. Çan ve çeşme karosunu doldurur, karo sütun sayılır (yol bulma da öyle bilir) ve bölgeyi bölmez;
## küçüklerin engeli ancak geçit kapatmıyorsa konur (solids.gd place). Önündeki karoya girişten varılır.
func _site(name_: String, share: float, way: Array) -> Vector3:
	var land: Node3D = t.land
	var room: Node3D = land.room
	var aim: Vector3 = way[int((way.size() - 1) * share)]
	var pool: Array = []
	for tile: int in room.grid.state.size():
		var at: Vector3 = room.tile_center(tile)
		if land.free_tile(tile) and not way.has(at) and land.flat(at, land.main.start_at) > 8.0 and land.flat(at, land.main.exit_at) > 6.0 and t._open_front(tile):
			pool.append(at)
	pool.sort_custom(func(a: Vector3, b: Vector3) -> bool: return land.flat(a, aim) < land.flat(b, aim))
	for wide: float in [1.5, 1.05, 0.7]: # Kalabalık tohumda daha dar yere razı olunur.
		for at: Vector3 in pool:
			if not room.solids.hit(at, wide).is_empty() or _open_spot(at, [Vector3(0, 0, FRONT[name_])]) == Vector3.INF:
				continue
			var tile: int = room.tile_at(at)
			if not SOLID.has(name_):
				if land.main.swarm_view.swarm.pos.all(func(p: Vector3) -> bool: return land.flat(p, at) > 2.2) and room.grid.is_connected_without([tile] as Array[int]):
					room.grid.state[tile] = land.TileGrid.SUTUN
					_way.erase(tile)
					return at
			elif room.solids.place((SOLID[name_] as Array).map(func(row: Array) -> Array: return [at + row[0], row[1]])):
				return at
	return Vector3.INF

func clear() -> void:
	for part in parts:
		part.clear()

func blow(at: Vector3, radius: float) -> void:
	for part in parts:
		part.blow(at, radius)
	for one in windows:
		if one["perde"] < 0.0 and t.land.flat(one["at"], at) < radius + 0.8:
			_shut(one)
	for one in boxes:
		if not one["kopuk"] and t.land.flat(one["at"], at) < radius + 0.2:
			_pick({}, one)

## Kısılan, sönen ya da kuruyan parça.
static func dim(host: RefCounted, item: Dictionary, share: float, tone := Color.WHITE) -> void:
	item["renk"] = Color(tone.r * share, tone.g * share, tone.b * share)
	item["tur"]["ak"] = false
	host.move(item, item["yer"])

# --- 11: mühür mantarı ---

func _boxes() -> void:
	var pool: Array = t.props("posta_kutusu")
	while pool.size() > BOXES:
		pool.remove_at(t.rng.randi_range(0, pool.size() - 1))
	for prop: Dictionary in pool:
		var side: float = 0.62 if t.rng.randf() < 0.5 else -0.62
		var at := _open_spot(prop["at"], [Vector3(side, 0, 0.42), Vector3(-side, 0, 0.42), Vector3(0, 0, 0.8)])
		if at == Vector3.INF:
			continue
		var pose := Transform3D((Basis(Vector3.UP, t.rng.randf_range(-0.3, 0.3)) * Basis(Vector3.RIGHT, 0.3)).scaled(Vector3.ONE * 1.25), at)
		var one := {"at": at, "parca": t.lay("MDL_156:muhur_mantar", pose, prop["at"]), "kopuk": false, "guc": 1.0, "yazilan": 1.0, "no": boxes.size()}
		boxes.append(one)
		dim(t, one["parca"], 1.0, WAX)
		t.add("KUTU", at, _pick.bind(one), func() -> bool: return not one["kopuk"])
	if not boxes.is_empty():
		told.append("KUTU")

## Kahramanın basabildiği ilk yer: sağlam, süse değmeyen ve girişten karo karo varılan.
func _open_spot(from: Vector3, offs: Array) -> Vector3:
	var room: Node3D = t.land.room
	if _way.is_empty():
		_way = [room.tile_at(room.nearest_safe(t.land.main.start_at))]
		var seen := {_way[0]: true}
		for tile: int in _way: # Liste gezilirken büyür.
			for next: int in room.grid.neighbors(tile):
				if not seen.has(next) and room.is_walkable(room.tile_center(next)) and not room.is_blocked(room.tile_center(next)):
					seen[next] = true
					_way.append(next)
	for off: Vector3 in offs:
		var at := from + off
		if t.land.ground(at) and room.solids.hit(at, 0.05).is_empty() and _way.has(room.tile_at(at)):
			return at
	return Vector3.INF

func _pick(_spot: Dictionary, one: Dictionary) -> void:
	one["kopuk"] = true
	t.land.say("fisilti", one["at"])
	t.land.say("mantar_soner", one["at"])
	t.move(one["parca"], Transform3D((one["parca"]["yer"] as Transform3D).basis.scaled(Vector3(0.8, 0.16, 0.8)), one["at"])) # Dibi kalır, bir daha ışımaz.
	dim(t, one["parca"], 0.1)
	t.tell("TALE_KUTU_%d" % (int(one["no"]) + 1))
	var s: Node3D = t.land.stage()
	if s:
		s.sprites.fly(Sprites.LETTER, Sprites.TUMBLE, one["at"] + Vector3(0, 0.5, 0), Vector3(0.3, 1.5, 0.2), 2.6, 0.32, 0.3, Color(0.8, 0.92, 1.0), 0.35, 1.5, 1.6, 2.0)
		s.sprites.burst(Sprites.SPARK, Sprites.FACE, one["at"] + Vector3(0, 0.4, 0), 8, 1.6, 0.9, 0.14, BLUE, 1.0, 2.0)
		s.flash(one["at"] + Vector3(0, 0.6, 0), BLUE, 2.0, 0.6, 4.0)

func _shy(one: Dictionary, delta: float) -> void:
	var gap: float = t.land.flat(one["at"], t.land.player.position)
	var goal := smoothstep(1.0, 4.2, gap) * 0.85 + 0.15
	if gap < 2.6 and not one["kopuk"]:
		t.tell("SIGN_05", true)
	one["guc"] = move_toward(one["guc"], goal, delta * (2.2 if goal < one["guc"] else 0.7))
	if absf(one["guc"] - one["yazilan"]) > 0.03:
		one["yazilan"] = one["guc"]
		dim(t, one["parca"], maxf(one["guc"], 0.5), WAX)

# --- 12: pencereler ---

func _windows() -> void:
	for prop: Dictionary in t.props("ev_yikik"):
		var basis: Basis = prop["durus"]
		var glass: Vector3 = prop["at"] + basis * ATTIC
		var pane := glass + Vector3(0, 0.24, 0.05) ## Lamba pencerenin altında durur, cam üstündedir.
		var lamps: Array = t.land.room.painted.lanterns.filter(func(l: Dictionary) -> bool: return (l["yer"] as Vector3).distance_to(glass) < 0.6)
		var door := _open_spot(prop["at"], [basis * Vector3(0.1, 0, 2.35), basis * Vector3(-0.8, 0, 2.35), basis * Vector3(0.1, 0, 2.9), basis * Vector3(-1.0, 0, 3.1)])
		if door == Vector3.INF:
			continue
		var one := {"at": door, "cam": pane, "ev": prop["at"], "yon3": basis.orthonormalized(), "kumas": [], "mavi": prop["at"] + basis * CELLAR, "lamba": {} if lamps.is_empty() else lamps[0], "hale": _halo(glass), "sira": t.rng.randf_range(1.5, 4.0), "golge": -1.0, "yon": 1.0, "perde": -1.0, "parla": 0.0}
		windows.append(one)
		t.add("PENCERE", door, func(_s: Dictionary) -> void: _shut(one), func() -> bool: return one["perde"] < 0.0)
	if not windows.is_empty():
		told.append("PENCERE")

func _halo(at: Vector3) -> Dictionary:
	var layers: Node3D = t.land.room.painted.layers
	for list: Array in layers._cells.values():
		for item: Dictionary in list:
			if (item["yer"] as Transform3D).origin.distance_to(at) < 0.3 and layers._sets.has("hale") and is_same(item["tur"], layers._sets["hale"]):
				return item
	return {}

## Cama vuruldu: içerideki perdeyi çeker, ışık bir çizgiye iner; aşağıdaki mavi ışık cevap verir. Perde bir daha açılmaz.
func _shut(one: Dictionary) -> void:
	one["perde"] = 0.0
	one["parla"] = 1.0
	one["golge"] = -1.0
	one["kumas"] = []
	for side in 2:
		one["kumas"].append(t.lay("MDL_156:perde", _cloth(one, side), one["ev"]))
	t.land.say("isik_tahtaya", one["at"])
	t.land.say("orman_kagit", one["at"])
	t.tell("TALE_PENCERE")

## Perdenin iki kanadı kenardan ortaya sürülür.
func _cloth(one: Dictionary, side: int) -> Transform3D:
	var shut := smoothstep(0.0, 1.0, one["perde"])
	var hand := side * 2.0 - 1.0
	return Transform3D((one["yon3"] as Basis) * Basis.from_scale(Vector3(lerpf(0.35, 0.92, shut), 0.95, 1.0)), (one["cam"] as Vector3) + (one["yon3"] as Basis) * Vector3(hand * lerpf(0.42, 0.2, shut), 0.25, 0.1))

func _watch(one: Dictionary, delta: float) -> void:
	one["parla"] = move_toward(one["parla"], 0.0, delta * 0.35)
	if one["perde"] >= 0.0:
		if one["perde"] < 1.0:
			one["perde"] = minf(one["perde"] + delta / 0.5, 1.0)
			for side in 2:
				t.move(one["kumas"][side], _cloth(one, side))
			if not (one["lamba"] as Dictionary).is_empty():
				one["lamba"]["guc"] = 1.0 - 0.85 * float(one["perde"])
			if not (one["hale"] as Dictionary).is_empty():
				var share := 1.0 - 0.9 * float(one["perde"])
				one["hale"]["renk"] = Color(share, share, share)
				one["hale"]["tur"]["ak"] = false
				t.move(one["hale"], one["hale"]["yer"])
		return
	if one["golge"] >= 0.0:
		one["golge"] += delta / 1.9
		if one["golge"] >= 1.0:
			one["golge"] = -1.0
			one["sira"] = t.rng.randf_range(4.5, 9.0)
			t.tell("TALE_GOLGE", true)
		return
	one["sira"] -= delta
	if one["sira"] <= 0.0:
		one["golge"] = 0.0
		one["yon"] = -one["yon"]

func _draw_window(s: Node3D, one: Dictionary) -> void:
	var glass: Vector3 = one["cam"]
	if one["golge"] >= 0.0: # Biri pencerenin önünden geçer: başı ve omzu.
		var k: float = one["golge"]
		var dark := sin(k * PI)
		s.sprites.now(Sprites.SOUL, Sprites.FACE, glass + Vector3((k - 0.5) * 0.62 * float(one["yon"]), 0.02 + 0.02 * sin(k * 21.0), 0.12), 0.62, 0.0, Color(0.03, 0.02, 0.04, 0.95 * dark), 0.0, 0.0)
	if one["perde"] >= 0.0: # Perdenin arasında kalan ışık çizgisi.
		s.sprites.now(Sprites.BEAM, Sprites.FACE, glass + Vector3(0, 0, 0.18), 0.42, 0.0, Color(AMBER, 0.35 + 0.06 * sin(t.clock * 5.0)), 1.0, 0.0)
	var blue := 0.28 + 0.06 * sin(t.clock * 1.1) + 0.7 * float(one["parla"])
	s.sprites.now(Sprites.GLOW, Sprites.FACE, one["mavi"], 1.3 + 0.7 * float(one["parla"]), 0.0, Color(BLUE, blue), 1.0, 0.0)

# --- 13: devrik araba ---

func _carts() -> void:
	var layers: Node3D = t.land.room.painted.layers
	for prop: Dictionary in t.props("kervan"):
		if not prop.has("parca"):
			continue
		if not layers._sets.has("kervan_teker"): # Teker pişmiş modelden bir kez kesilir.
			var made := Cut.out(layers._known("kervan")["mm"].mesh, WHEEL, HUB)
			if (made["parca"] as ArrayMesh).get_surface_count() == 0: # Düşük kalitenin yalın ağında teker ayrılmamış olabilir.
				made = Cut.out(layers.Models.mesh(layers.kit + ":kervan"), WHEEL, HUB)
			layers.define("kervan_teker", made["parca"], null, true)
			layers.define("kervan_govde", made["kalan"], null, true)
		var pose := Transform3D((prop["durus"] as Basis) * Basis(Vector3.RIGHT, TILT), prop["at"] + Vector3(0, 0.06, 0))
		layers.remove(prop["parca"])
		prop["parca"] = layers.add("kervan_govde", pose.origin, pose.basis, Color.WHITE, prop["hucre"])
		prop["durus"] = pose.basis
		var hub := pose * Transform3D(Basis.IDENTITY, HUB)
		var one := {"at": prop["at"], "mil": hub, "teker": layers.add("kervan_teker", hub.origin, hub.basis, Color.WHITE, prop["hucre"]), "aci": 0.0, "hiz": 0.0, "sira": t.rng.randf_range(1.0, 3.0), "ruzgar": 0.0, "yon": 1.0, "zarf": []}
		for n in 6:
			one["zarf"].append({"at": prop["at"] + Vector3(t.rng.randf_range(-1.6, 1.8), 0.13, t.rng.randf_range(1.5, 2.5)), "aci": t.rng.randf() * TAU, "ayar": t.rng.randf_range(0.6, 1.3)})
		_horse(prop)
		carts.append(one)
		t.add("ARABA", prop["at"] + Vector3(-0.6, 0, 1.9), _push.bind(one))
	if not carts.is_empty():
		told.append("ARABA")

## At arabanın önünde diz çökmüş; yer yoksa bir adım öteye konur.
func _horse(prop: Dictionary) -> void:
	for off: Vector3 in [Vector3(3.4, 0, 0.7), Vector3(3.4, 0, 1.6), Vector3(3.0, 0, 2.2), Vector3(-3.0, 0, 1.6), Vector3(-2.8, 0, 2.4)]:
		var at: Vector3 = prop["at"] + off
		var tile: int = t.land.room.tile_at(at) if t.land.inside(at) else -1
		if tile < 0 or not t.land.free_tile(tile) or t.road().has(t.land.room.tile_center(tile)) or not t.land.room.solids.hit(at, 0.45).is_empty() or not t.land.room.solids.place([[at, 0.5]]):
			continue
		t.land.prop("MDL_156:at_mantar", at, (PI if off.x > 0.0 else 0.0) + t.rng.randf_range(-0.25, 0.25), 1.15)
		return

func _push(_spot: Dictionary, one: Dictionary) -> void:
	one["hiz"] = 9.0
	t.land.say("kovuk_gicirdar", one["at"])
	t.tell("TALE_ARABA")

func _roll(one: Dictionary, delta: float) -> void:
	one["sira"] -= delta
	if one["sira"] <= 0.0: # Kimse dokunmadan bir esinti: teker yarım döner, zarflar sürünür.
		one["sira"] = t.rng.randf_range(5.0, 9.0)
		one["hiz"] = maxf(one["hiz"], 3.2)
		one["ruzgar"] = 1.6
		one["yon"] = -one["yon"]
		t.land.say("orman_kagit", one["at"])
	if one["hiz"] > 0.02:
		one["aci"] += float(one["hiz"]) * delta
		one["hiz"] *= exp(-delta * 0.9)
		if one["hiz"] < 0.25: # Son anda bir geri sallanıp durur.
			one["hiz"] = 0.0
		t.move(one["teker"], (one["mil"] as Transform3D) * Transform3D(Basis(Vector3.BACK, -float(one["aci"])), Vector3.ZERO))
	if one["ruzgar"] > 0.0:
		one["ruzgar"] -= delta
		for paper: Dictionary in one["zarf"]:
			var step: Vector3 = Vector3(one["yon"], 0, 0.15 * sin(t.clock * 3.0 + paper["aci"])) * float(paper["ayar"]) * sin(clampf(one["ruzgar"] / 1.6, 0.0, 1.0) * PI) * delta * 0.9
			if t.land.ground(paper["at"] + step):
				paper["at"] += step
				paper["aci"] += delta * 1.4 * float(one["yon"])

# --- Her kare ---

func tick(delta: float) -> void:
	for one in boxes:
		if not one["kopuk"] and t.near_hero(one["at"], 12.0):
			_shy(one, delta)
	for one in windows:
		if t.near_hero(one["at"], 11.0):
			_watch(one, delta)
	for one in carts:
		if t.near_hero(one["at"], 12.0):
			_roll(one, delta)
	for part in parts:
		part.tick(delta)

func draw(s: Node3D, delta: float) -> void:
	for one in boxes:
		if not one["kopuk"] and s.seen(one["at"], 13.0):
			s.sprites.now(Sprites.GLOW, Sprites.FACE, one["at"] + Vector3(0, 0.42, 0.05), 1.2, 0.0, Color(BLUE, 0.55 * float(one["guc"])), 1.0, 0.0)
	for one in windows:
		if s.seen(one["at"], 13.0):
			_draw_window(s, one)
	for one in carts:
		if s.seen(one["at"], 13.0):
			for paper: Dictionary in one["zarf"]:
				s.sprites.now(Sprites.ENVELOPE, Sprites.FLAT, paper["at"], 0.34, 0.0, Color(0.95, 0.88, 0.74), 0.12, paper["aci"])
	for part in parts:
		part.draw(s, delta)
