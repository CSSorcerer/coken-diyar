extends RefCounted
## Bölgeyi tohumla döşer (GDD 15): süsler tek tek değil, sebebi olan küçük öbekler hâlinde konur.
## Çıktı satırı: [parça, x, z, dönüş (derece), ölçek, y, yatış]. Büyük parça yalnız `#` karoda durur.

const TileGrid := preload("res://game/scripts/map/tile_grid.gd")
const Groups := preload("res://game/scripts/map/prop_groups.gd")
const Rim := preload("res://game/scripts/map/rim.gd")
const Forest := preload("res://game/scripts/map/forest_groups.gd")
const Mine := preload("res://game/scripts/map/mine_groups.gd")
const City := preload("res://game/scripts/map/groups_city.gd")
const Brass := preload("res://game/scripts/map/groups_brass.gd")
const Arena := preload("res://game/scripts/map/arena_groups.gd")
const Street := preload("res://game/scripts/map/street_groups.gd")
const LANDMARKS := {"dusen_sokak": Street, "orman": Forest, "maden": Mine, "sehir": City, "ocak": Brass, "kule": Brass, "tasnif": Arena}
const SOLID := ["melek", "agac", "sutun", "sutun_kirik", "lahit", "lahit_kirik", "duvar_0", "duvar_1", "duvar_2", "duvar_3",
	"kervan", "ev_yikik", "buz_sutun", "asansor", "makara", "kulube", "vagon_devrik", "kutsal_buz",
	"ev_cephe_0", "ev_cephe_1", "dalga_duvari_0", "dalga_duvari_1", "pazar_tezgahi", "heykel_ulak", "gemi_direk", "kayik_asili", "merdiven_mermer", "zincir_capa",
	"ocak_agzi", "zemberek_kutu", "can_buyuk", "kadran_cam", "merdiven_doner", "disli_orta", "ibre_buyuk"] ## Yol keser.
const WALLS := ["duvar_0", "duvar_1", "duvar_2", "duvar_3"]
## `#` karoda ne durur: "tek" yalnız, "bitisik" komşulu; "on" yüzü kameraya (+Z) dönük kalması gereken duvarlar.
const STANDS := {
	"mezarlik": {"tek": ["melek", "agac", "sutun", "sutun_kirik", "sutun_kirik"]},
	"zindan": {"tek": ["sutun", "sutun", "sutun_kirik", "lahit", "lahit_kirik"], "bitisik": WALLS},
	"orman": {"tek": ["sutun", "sutun", "agac", "sutun_kirik"], "bitisik": WALLS, "on": ["duvar_2", "duvar_3"]},
	"maden": {"tek": ["sutun", "buz_sutun", "sutun_kirik", "buz_sutun"], "bitisik": WALLS, "on": ["duvar_1", "duvar_3"]},
	"sehir": {"tek": ["sutun", "sutun_kirik", "sutun"], "bitisik": WALLS, "on": ["duvar_1", "duvar_3"]},
	"ocak": {"tek": ["sutun", "sutun", "sutun_kirik"], "bitisik": WALLS, "on": ["duvar_1", "duvar_2", "duvar_3"]},
	"kule": {"tek": ["sutun", "disli_orta", "sutun", "sutun_kirik"], "bitisik": ["duvar_2", "duvar_0", "duvar_1", "duvar_2"], "on": ["duvar_1", "duvar_2"]},
	"kovuk": {"tek": ["sutun", "sutun_kirik", "sutun"], "bitisik": ["duvar_0", "duvar_1", "duvar_0", "duvar_1", "duvar_3"], "on": ["duvar_1", "duvar_3"]}}
## Aynı takımın başka havası: kovuk ormanın, damar madenin öbeklerini kullanır ama kendine göre seçer (`mood`). Arenalar arena_groups.gd'dedir.
const BASE := {"kovuk": "orman", "damar": "maden"}
const LAMP_EVERY := 5 ## Yol boyunca kaç karoda bir fener.
const SIDES: Array[Vector2i] = [Vector2i.RIGHT, Vector2i.LEFT, Vector2i.DOWN, Vector2i.UP]

var rng := RandomNumberGenerator.new()
var grid: RefCounted
var size := 2.0
var style := "" ## mezarlik | zindan | arena | orman | maden | sehir | okuma_halkasi | lamba_golu
var mood := "" ## Görünümün kendi adı: kovuk, damar; öbürlerinde `style` ile aynı.
var open_tiles := {} ## Süs konabilecek karolar.
var path := {} ## Giriş-çıkış yolu; büyük öbek konmaz.
var walk: Array[Vector2i] = []
var solid := {} ## `#` karodaki parça.
var out: Array = []
var _turns := {} ## Duvarın çeyrek dönüşü.

## `start` ve `exit` karo sırasıdır; çıkış yoksa -1.
static func run(rows: Array, tiles: RefCounted, tile_size: float, look: String, seed_value: int, start: int, exit: int) -> Array:
	var me := new()
	me.rng.seed = seed_value
	me.grid = tiles
	me.size = tile_size
	me.style = BASE.get(look, look)
	me.mood = look
	for i: int in tiles.state.size():
		var cell := me.cell(i)
		if tiles.state[i] == TileGrid.SAGLAM and i != start and i != exit and (rows[cell.y] as String)[cell.x] != "T" and not tiles.reserved.has(i):
			me.open_tiles[cell] = true
	me._find_path(start, exit)
	if LANDMARKS.has(me.style):
		LANDMARKS[me.style].landmarks(me)
	me._stand_solids()
	if look != "kovuk": # Kovukta fener yanmaz: tek ışık mantarlardır.
		me._light_path()
	Groups.place(me)
	Rim.place(me)
	return me.out

## Yalnız bölgenin dışı (kasaba: içini data/kasaba.json döşer).
static func surround(tiles: RefCounted, tile_size: float, look: String, seed_value: int) -> Array:
	var me := new()
	me.rng.seed = seed_value
	me.grid = tiles
	me.size = tile_size
	me.style = look
	me.mood = look
	Rim.place(me)
	return me.out

func cell(i: int) -> Vector2i:
	return Vector2i(i % grid.width, i / grid.width)

func state_at(at: Vector2i) -> int:
	if at.x < 0 or at.y < 0 or at.x >= grid.width or at.y >= grid.height:
		return -1
	return grid.state[at.y * grid.width + at.x]

func is_void(at: Vector2i) -> bool:
	return state_at(at) in [-1, TileGrid.BOSLUK]

func center(at: Vector2i) -> Vector3:
	return Vector3((at.x + 0.5 - grid.width * 0.5) * size, 0, (at.y + 0.5 - grid.height * 0.5) * size)

func put(part: String, at: Vector2i, x := 0.0, z := 0.0, turn := INF, scale := 0.0, y := 0.0, lean := 0.0) -> void:
	var spot := center(at)
	out.append([part, spot.x + x, spot.z + z, turn if turn != INF else rng.randf_range(0, 360), scale if scale > 0.0 else rng.randf_range(0.9, 1.1), y, lean])

func pick(kinds: Array) -> Variant:
	return kinds[rng.randi_range(0, kinds.size() - 1)]

func rubble() -> String:
	return "moloz_%d" % rng.randi_range(0, 4)

func chance(p: float) -> bool:
	return rng.randf() < p

func shuffled(cells: Array) -> Array:
	var list := cells.duplicate()
	for n in range(list.size() - 1, 0, -1):
		var k := rng.randi_range(0, n)
		var keep: Variant = list[n]
		list[n] = list[k]
		list[k] = keep
	return list

## Karonun boş komşuları; dört yön.
func open_sides(at: Vector2i) -> Array:
	return SIDES.filter(func(side: Vector2i) -> bool: return open_tiles.has(at + side))

func _find_path(start: int, exit: int) -> void:
	if exit < 0: return
	var star := AStarGrid2D.new()
	star.region = Rect2i(0, 0, grid.width, grid.height)
	star.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_NEVER
	star.update()
	for i: int in grid.state.size():
		star.set_point_solid(cell(i), grid.state[i] != TileGrid.SAGLAM)
	walk.assign(star.get_id_path(cell(start), cell(exit)))
	for at in walk:
		path[at] = true

## `#` karolar: bitişikse duvar (zindan, orman, maden), tekse sütun, lahit, heykel ya da ağaç. Komşular hep farklıdır.
## Önceden yer tutan büyük parça (`landmarks`) atlanır.
func _stand_solids() -> void:
	var plan: Dictionary = STANDS.get(mood, STANDS.get(style, STANDS["mezarlik"]))
	for i: int in grid.state.size():
		var at := cell(i)
		if grid.state[i] != TileGrid.SUTUN or solid.has(at):
			continue
		var wall: bool = plan.has("bitisik") and SIDES.any(func(side: Vector2i) -> bool: return state_at(at + side) == TileGrid.SUTUN)
		var kinds: Array = plan["bitisik" if wall else "tek"]
		if wall and plan.has("on") and state_at(at + Vector2i.DOWN) == TileGrid.SUTUN: # Önü kapalı: yüzündeki hikâye görünmez.
			kinds = kinds.filter(func(kind: String) -> bool: return not plan["on"].has(kind))
		var near: Array = []
		for side: Vector2i in SIDES + ([Vector2i(1, -1), Vector2i(-1, -1), Vector2i(2, 0), Vector2i(0, -2)] as Array[Vector2i]):
			near.append(solid.get(at + side, ""))
		var fresh := kinds.filter(func(kind: String) -> bool: return not near.has(kind))
		solid[at] = pick(fresh if not fresh.is_empty() else kinds)
		if not wall:
			_stand(at, solid[at])
		elif plan.has("on") and plan["on"].has(solid[at]):
			put(solid[at], at, 0, 0, 0.0, 1.0)
		else:
			_wall(at)

## Yatay iki dolu karo, başka komşusu yok ve önü açık: araba, ev ya da kulübe sığar. Sol karoları döner.
func wide_spots() -> Array:
	var list: Array = []
	for i: int in grid.state.size():
		var at := cell(i)
		var right := at + Vector2i.RIGHT
		if state_at(at) != TileGrid.SUTUN or state_at(right) != TileGrid.SUTUN or solid.has(at):
			continue
		var alone: bool = [Vector2i.LEFT, Vector2i.UP, Vector2i(2, 0), Vector2i(1, -1)].all(func(s: Vector2i) -> bool: return state_at(at + s) != TileGrid.SUTUN)
		if alone and open_tiles.has(at + Vector2i.DOWN) and open_tiles.has(right + Vector2i.DOWN):
			list.append(at)
	return shuffled(list)

## Yalnız duran, önü açık `#` karolar.
func lone_spots() -> Array:
	var list: Array = []
	for i: int in grid.state.size():
		var at := cell(i)
		if state_at(at) == TileGrid.SUTUN and not solid.has(at) and open_tiles.has(at + Vector2i.DOWN) and not SIDES.any(func(s: Vector2i) -> bool: return state_at(at + s) == TileGrid.SUTUN):
			list.append(at)
	return shuffled(list)

## İki karoluk boşluğun üstüne gerçekten yürünen köprü: altındaki karolar yol sayılır ve hiç çökmez.
func bridge(part: String, most: int) -> void:
	for i: int in shuffled(range(grid.state.size())):
		if most <= 0:
			return
		var at := cell(i)
		for way: Vector2i in [Vector2i.RIGHT, Vector2i.DOWN]:
			var side := Vector2i(way.y, way.x)
			if not (open_tiles.has(at - way) and open_tiles.has(at + way * 2)) or state_at(at) != TileGrid.BOSLUK or state_at(at + way) != TileGrid.BOSLUK:
				continue
			if [at + side, at - side, at + way + side, at + way - side].any(func(c: Vector2i) -> bool: return state_at(c) == TileGrid.SUTUN) or not [at + side, at - side].any(is_void):
				continue
			for n in 2:
				var tile: int = (at.y + way.y * n) * grid.width + at.x + way.x * n
				grid.state[tile] = TileGrid.SAGLAM
				grid.protected[tile] = true
				grid.reserved[tile] = true
				grid.floor_count += 1
			put(part, at, way.x * size * 0.5, way.y * size * 0.5, (0.0 if way.x else 90.0) + rng.randf_range(-3, 3), 1.0)
			open_tiles.erase(at - way)
			open_tiles.erase(at + way * 2)
			most -= 1
			break

## İki karoluk yapıyı koyar; yüzü kameraya (+Z) dönüktür.
func wide(part: String, at: Vector2i, back: float, swing: float, scale: float) -> void:
	solid[at] = part
	solid[at + Vector2i.RIGHT] = part
	put(part, at, size * 0.5, back, rng.randf_range(-swing, swing), scale)

## Işık yalnız fenerde kendiliğindendir; öbür alevlere ayrı kayıt gerekir. `flame`: parçanın kendi içindeki yeri.
func glow(flame: Vector3, power := 0.8) -> void:
	var prop: Array = out.back()
	var spot := Vector3(prop[1], prop[5], prop[2]) + (Basis(Vector3.UP, deg_to_rad(prop[3])) * flame) * float(prop[4])
	out.append(["isik", spot.x, spot.z, 0.0, power, spot.y])

## Duvar parçası çeyrek döner; aynı çeşit yan yana gelirse dönüşü komşusununkinden farklıdır.
func _wall(at: Vector2i) -> void:
	var turns := [0, 1, 2, 3]
	for side in SIDES:
		if solid.get(at + side) == solid[at]:
			turns.erase(_turns.get(at + side, -1))
	_turns[at] = pick(turns)
	put(solid[at], at, 0, 0, 90.0 * _turns[at], 1.0)

func _stand(at: Vector2i, kind: String) -> void:
	if kind == "melek":
		# Yas tutan melek yola bakar.
		put(kind, at, 0, 0, rng.randf_range(-35, 35))
	elif style in ["orman", "maden", "sehir"]:
		put(kind, at, 0, 0, rng.randf_range(-40, 40) if kind != "sutun" else INF)
	elif style in ["ocak", "kule"]: # Üstünde saat olan yüz kameraya bakar.
		put(kind, at, 0, 0, rng.randf_range(-12, 12), 1.0)
	elif kind.begins_with("lahit"):
		put(kind, at, 0, 0, rng.randf_range(-14, 14), rng.randf_range(0.94, 1.04))
	else:
		put(kind, at)

## Fenerler giriş ile çıkış arasında aralıklı durur: ışık oyuncuyu yola çeker. Kolu yola uzanır.
func _light_path() -> void:
	for n in range(2, walk.size(), LAMP_EVERY):
		var best := Vector2i(-1, -1)
		var road := walk[n]
		for k: int in [n, n - 1, n + 1]:
			if k >= walk.size() or best.x >= 0:
				continue
			for side: Vector2i in shuffled(open_sides(walk[k])):
				if not path.has(walk[k] + side):
					best = walk[k] + side
					road = walk[k]
					break
		if best.x < 0:
			continue
		lamp(best, Vector2(road - best))
		if chance(0.35):
			put(rubble(), best, rng.randf_range(-0.7, 0.7), rng.randf_range(-0.7, 0.7))

func lamp(at: Vector2i, toward: Vector2) -> void:
	var way := toward.normalized()
	put("fener", at, -way.x * 0.45, -way.y * 0.45, rad_to_deg(atan2(-way.y, way.x)) + rng.randf_range(-14, 14), rng.randf_range(0.95, 1.08))
	open_tiles.erase(at)
