extends RefCounted
## Mezarlığın dokunulan hikâyeleri (GDD 16). İlk yolda (MAP_009): on iki çift çizme ve boş kalan on üçüncü yer (1), adsız taş ve eğilen mumu (2).
## Çöken Mezarlık'ınkiler (3, 4, 6): tales_yard.gd.

const Sprites := preload("res://game/scripts/fx/sprites.gd")
const PAIRS := 12
const STEP := 0.47 ## İki çift arası (m).
const FLAT := 1.42 ## Yatan çizmenin açısı.
const BOOT := 1.05
const FROM_EXIT := 4.3 ## Çıkışın düğmesi 2,0 m, hikâyeninki 1,9 m tutar: iki daire birbirine değmesin.
const FROM_START := 3.8 ## Geçit taşı 1,6 m tutar.
const APART := 3.4 ## Başka hikâyeden ve görev nesnesinden uzaklık.

var t: RefCounted ## tales.gd
var boots: Array[Dictionary] = [] ## {"parca", "at", "yaw", "aci", "hiz", "yon", "bekle", "titre"}
var gap := Vector3.INF ## Boş kalan on üçüncü yer.
var stone := {} ## {"tas", "mum", "at", "egim", "zarf"}
var yard: RefCounted
var stood := false
var shed := 0 ## Kaç kez toz döküldü; sözü beklese de tozu beklemez.
var _dust := 0.4
var _was := Vector3.ZERO

func begin(host: RefCounted) -> void:
	t = host
	if t.land.room.painted.look != "mezarlik_yolu":
		yard = (load("res://game/scripts/map/mechanics/tales_yard.gd") as GDScript).new()
		yard.begin(t)
		return
	_was = t.land.player.position
	_stone()
	_boots()

func blow(at: Vector3, radius: float) -> void:
	if yard:
		yard.blow(at, radius)
	elif not boots.is_empty() and t.land.flat(at, boots[PAIRS]["at"]) < radius + 4.0:
		for boot in boots:
			if boot["yon"] == 0.0 and t.land.flat(at, boot["at"]) < radius + 0.25:
				_tip(boot, 1.0 if boot["at"].x >= at.x else -1.0)

## Düğme burada çıkabilir mi: çıkıştan, geçit taşından, görev nesnesinden ve öbür hikâyelerden uzak; önünde duracak yer süsle dolu değil.
static func suits(host: RefCounted, spot: Vector3) -> bool:
	var land: Node3D = host.land
	if land.flat(spot, land.main.exit_at) < FROM_EXIT or land.flat(spot, land.main.start_at) < FROM_START:
		return false
	if land.main.get_node("Emanetler").things.any(func(thing: Dictionary) -> bool: return land.flat(thing["at"], spot) < APART):
		return false
	if host.spots.any(func(other: Dictionary) -> bool: return land.flat(other["at"], spot) < APART):
		return false
	return land.ground(spot) and not land.room.is_blocked(spot) and land.room.solids.hit(spot).is_empty()

## `kind` türü sağlam süslerden önü kapalı olmayan, düğmesi (`ahead` m önünde) rahat çıkan, yola en yakını; uygunu yoksa {}.
static func pick(host: RefCounted, kind: String, ahead: float) -> Dictionary:
	var land: Node3D = host.land
	var way: Array = host.road()
	var best := {}
	var cost := INF
	for prop: Dictionary in host.props(kind):
		var front: Vector3 = prop["at"] + Vector3(0, 0, 2.0)
		if not land.ground(front) or land.room.is_blocked(front + Vector3(0, 0, 2.0)) or not suits(host, prop["at"] + Vector3(0, 0, ahead)):
			continue
		var gap: float = way.reduce(func(low: float, at: Vector3) -> float: return minf(low, land.flat(at, front)), INF)
		if not host._open_front(land.room.tile_at(front)): # Yan karoda sütun var: daha açığı varsa o seçilir, yoksa bu da olur.
			gap += 14.0
		if land.room.painted.lanterns.any(func(lamp: Dictionary) -> bool: return land.flat(lamp["yer"], front) < 2.2): # Fener direği hikâyeyi örtmesin.
			gap += 8.0
		if best.is_empty() or gap < cost:
			cost = gap
			best = prop
	return best

## Yola yakın, yan yana `count` boş karonun ortası: süssüz, önü açık, yolu kesmez. Bulunmazsa INF.
static func lot(host: RefCounted, share: float, count: int) -> Vector3:
	var land: Node3D = host.land
	var way: Array = host.road()
	if way.is_empty():
		return Vector3.INF
	var aim: Vector3 = way[int((way.size() - 1) * share)]
	var best := Vector3.INF
	var cost := INF
	for tile: int in land.room.grid.state.size():
		var at: Vector3 = land.room.tile_center(tile)
		var mid: Vector3 = at + Vector3((count - 1) * land.room.tile_size * 0.5, 0, 0)
		if land.flat(mid, aim) >= cost or tile % land.room.grid.width + count > land.room.grid.width:
			continue
		if range(count).all(func(n: int) -> bool: return _bare(host, tile + n, way)):
			best = mid
			cost = land.flat(mid, aim)
	if best != Vector3.INF:
		for n in count:
			land.keep(land.room.tile_at(best + Vector3((n - (count - 1) * 0.5) * land.room.tile_size, 0, 0)), true)
	return best

static func _bare(host: RefCounted, tile: int, way: Array) -> bool:
	var land: Node3D = host.land
	var at: Vector3 = land.room.tile_center(tile)
	return land.free_tile(tile) and not way.has(at) and suits(host, at) and land.flat(at, land.main.start_at) > 8.0 and land.flat(at, land.main.exit_at) > 6.0 \
		and land.room.painted.props.get(land.room.painted.cell(tile), []).is_empty() and land.room.solids.hit(at, 0.6).is_empty() and host._open_front(tile) \
		and land.room.painted.lanterns.all(func(lamp: Dictionary) -> bool: return land.flat(lamp["yer"], at) > 2.7) # Fener direği önünü kapatmasın.

# --- 1: çizmeler ---

func _boots() -> void:
	var middle := lot(t, 0.4, 3)
	if middle == Vector3.INF:
		return
	for n in PAIRS + 1:
		var at := middle + Vector3((n - PAIRS * 0.5) * STEP, 0.02, 0.1 + 0.1 * sin(n * 2.3))
		if n == PAIRS:
			gap = at
			break
		var yaw: float = t.rng.randf_range(-0.16, 0.16)
		for side: float in [-1.0, 1.0]: # Sahibinin yürüyüşü durur: kimi içe basar, kimi dışa.
			var pose := Transform3D(Basis(Vector3.UP, yaw + side * t.rng.randf_range(-0.05, 0.22)).scaled(Vector3.ONE * BOOT * t.rng.randf_range(0.93, 1.05)), at + Vector3(side * 0.094, 0, t.rng.randf_range(-0.03, 0.03)))
			boots.append({"parca": t.lay("MDL_153:cizme_%d" % [0, 1, 2, 0, 2, 1][n % 6], pose), "poz": pose, "at": pose.origin, "aci": 0.0, "hiz": 0.0, "yon": 0.0, "bekle": 0.0, "titre": 0.0})
	t.add("CIZME", gap + Vector3(0, 0, 0.35), func(_s: Dictionary) -> void: _stand())

## On üçüncü yer: durunca izi parlar, orada kalır.
func _stand() -> void:
	t.tell("TALE_CIZME_2" if stood else "TALE_CIZME_1")
	stood = true
	t.land.say("el_surer", gap)
	var s: Node3D = t.land.stage()
	if s:
		s.puff(gap, 4, 0.45, 0.3)
		s.flash(gap + Vector3(0, 0.6, 0), Color(1.0, 0.76, 0.4), 1.4, 0.9, 3.0)

func _tip(boot: Dictionary, way: float, wait := 0.0) -> void:
	if boot["yon"] == 0.0:
		boot["yon"] = way
		boot["bekle"] = wait

## Yanından hızla geçince en yakını devrilir, gerisi sırayla ona uyar.
func _rush() -> void:
	var here: Vector3 = t.land.player.position
	for boot in boots:
		if boot["yon"] == 0.0 and t.land.flat(boot["at"], here) < 1.25:
			var way := signf(here.x - _was.x) if absf(here.x - _was.x) > 0.01 else 1.0
			for other in boots:
				if (other["at"].x - boot["at"].x) * way >= -0.3:
					_tip(other, way, absf(other["at"].x - boot["at"].x) * 0.16)
			t.tell("TALE_CIZME_DEVRIK")
			return

func _lean(delta: float) -> void:
	for boot in boots:
		if boot["yon"] != 0.0 and boot["aci"] < FLAT:
			boot["bekle"] -= delta
			if boot["bekle"] > 0.0:
				continue
			boot["hiz"] += (9.0 * sin(boot["aci"]) + 2.2) * delta
			boot["aci"] = minf(boot["aci"] + boot["hiz"] * delta, FLAT)
			_pose(boot, boot["aci"])
			if boot["aci"] >= FLAT:
				t.land.say("cizme_devrilir", boot["at"])
				var s: Node3D = t.land.stage()
				if s:
					s.puff(boot["at"] + Vector3(boot["yon"] * 0.35, 0, 0), 2, 0.3, 0.32)
		elif boot["titre"] > 0.0:
			boot["titre"] = maxf(boot["titre"] - delta, 0.0)
			if boot["yon"] == 0.0:
				_pose(boot, sin(boot["titre"] * 34.0) * 0.09 * boot["titre"], 1.0)

func _pose(boot: Dictionary, angle: float, way := 0.0) -> void:
	var base: Transform3D = boot["poz"]
	var side: float = way if way != 0.0 else boot["yon"]
	var pivot := base.origin + Vector3(side * 0.1, 0, 0)
	var turn := Basis(Vector3.BACK, -side * angle)
	t.move(boot["parca"], Transform3D(turn * base.basis, pivot + turn * (base.origin - pivot) + Vector3(0, 0.05 * sin(minf(absf(angle), FLAT)), 0)))

## Yaklaşınca birinden toz dökülür: içinden biri az önce çıkmış gibi.
func _shed(delta: float) -> void:
	_dust -= delta
	if _dust > 0.0 or t.land.flat(gap, t.land.player.position) > 6.5:
		return
	_dust = t.rng.randf_range(3.5, 7.0)
	var up := boots.filter(func(b: Dictionary) -> bool: return b["yon"] == 0.0)
	if up.is_empty():
		return
	up.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return t.land.flat(a["at"], t.land.player.position) < t.land.flat(b["at"], t.land.player.position))
	var boot: Dictionary = up[t.rng.randi_range(0, mini(5, up.size() - 1))]
	boot["titre"] = 0.7
	shed += 1
	t.tell("TALE_CIZME", true)
	t.land.say("kum_sizar", boot["at"])
	var s: Node3D = t.land.stage()
	if s:
		for n in 7:
			s.later(n * 0.07, func() -> void: s.sprites.fly(Sprites.MIST, Sprites.FACE, boot["at"] + Vector3(s.rng.randf_range(-0.05, 0.05), 0.62, 0.1), Vector3(s.rng.randf_range(-0.25, 0.25), 0.25, 0.3), 1.2, 0.12, 0.42, Color(0.78, 0.74, 0.68, 0.5), 0.1, 1.6, 1.0))

# --- 2: adsız taş ---

func _stone() -> void:
	var at := lot(t, 0.7, 1)
	if at == Vector3.INF:
		return
	var painted: Node3D = t.land.room.painted
	painted.furnish([["mezar_3", at.x - 0.1, at.z - 0.35, -4.0, 1.12], ["mumlar", at.x + 0.72, at.z + 0.2, 40.0, 1.1]])
	var here: Array = painted.props[painted.layers.cell_of(at)]
	stone = {"tas": here[-2], "mum": here[-1], "at": at, "egim": Vector2.ZERO, "zarf": {}}
	t.add("TAS", at + Vector3(-0.1, 0, 0.55), func(_s: Dictionary) -> void:
		t.land.say("el_surer", at)
		t.tell("SIGN_03"), func() -> bool: return not stone["tas"].has("kirik"))
	t.add("TAS_ZARF", at + Vector3(0.1, 0, 0.75), func(_s: Dictionary) -> void:
		t.land.say("mektup_sacilir", at)
		t.tell("TALE_TAS_ZARF"), func() -> bool: return not stone["zarf"].is_empty())

func _grave(delta: float) -> void:
	var here: Vector3 = t.land.player.position
	var wind := Vector2((here.x - _was.x), (here.z - _was.z)) / maxf(delta, 0.001) # Geçenin rüzgârı.
	var near := clampf(1.0 - t.land.flat(here, stone["mum"]["at"]) / 3.2, 0.0, 1.0)
	stone["egim"] = (stone["egim"] as Vector2).lerp(wind.limit_length(6.0) * near * 0.16, minf(delta * 5.0, 1.0))
	var candle: Dictionary = stone["mum"]
	if not candle.has("sonuk") and not candle.has("kirik"):
		var size := (candle["durus"] as Basis).get_scale().x
		t.move(candle["hale"], Transform3D(Basis.from_scale(Vector3.ONE * 1.5 * size), candle["at"] + Vector3(stone["egim"].x * 0.3, 0.34, stone["egim"].y * 0.3)))
	if stone["tas"].has("kirik"):
		var slip: Dictionary = stone["zarf"]
		if slip.is_empty():
			slip.merge({"t": 0.0, "parca": t.lay("MDL_153:zarf_bos", Transform3D(Basis.IDENTITY, stone["at"]))})
			t.tell("TALE_TAS_KIRIK")
			t.land.say("mektup_sacilir", stone["at"])
		if slip["t"] < 1.0: # Kırılan taşın altından öne kayar.
			slip["t"] = minf(slip["t"] + delta / 0.9, 1.0)
			var k: float = smoothstep(0.0, 1.0, slip["t"])
			t.move(slip["parca"], Transform3D(Basis(Vector3.UP, 0.2 + 0.5 * k).scaled(Vector3.ONE * 1.15), stone["at"] + Vector3(0.1 * k, 0.05 + 0.4 * sin(k * PI), -0.2 + 0.85 * k)))

func tick(delta: float) -> void:
	if yard:
		yard.tick(delta)
		return
	if not boots.is_empty():
		_shed(delta)
		if t.land.player.is_dashing():
			_rush()
		_lean(delta)
	if not stone.is_empty():
		_grave(delta)
	_was = t.land.player.position

func draw(s: Node3D, delta: float) -> void:
	if yard:
		yard.draw(s, delta)
		return
	if gap != Vector3.INF and s.seen(gap, 13.0): # Kimsenin durmadığı yer: iki soluk taban izi.
		var warm := 0.75 if stood else 0.4 + 0.12 * sin(t.clock * 1.8)
		var tone := Color(1.0, 0.8, 0.45, warm) if stood else Color(0.75, 0.85, 1.0, warm)
		for side: float in [-1.0, 1.0]:
			s.sprites.now(Sprites.SOLE, Sprites.FLAT, gap + Vector3(side * 0.115, 0.1, 0.05), 0.46, 0.0, tone, 0.7, PI + side * 0.12)
	if stone.is_empty() or not s.seen(stone["at"], 14.0):
		return
	var tomb: Dictionary = stone["tas"]
	if not tomb.has("kirik"): # Tırnak izi.
		s.sprites.now(Sprites.CLAW, Sprites.FACE, tomb["at"] + Vector3(0.0, 1.02, 0.34), 0.42, 0.0, Color(0.85, 0.9, 1.0, 0.6), 0.5, 1.45)
	var candle: Dictionary = stone["mum"]
	if not candle.has("sonuk") and not candle.has("kirik"): # Alev geçenin ardından eğilir.
		var bend: Vector2 = stone["egim"]
		s.sprites.now(Sprites.TONGUE, Sprites.FACE, candle["at"] + Vector3(0.05 + bend.x * 0.16, 0.56, bend.y * 0.12), 0.34 + 0.03 * sin(t.clock * 11.0), 0.0, Color(1.0, 0.74, 0.34, 0.95), 1.0, -bend.x * 1.3 + 0.06 * sin(t.clock * 7.0))
