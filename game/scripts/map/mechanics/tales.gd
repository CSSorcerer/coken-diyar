extends "res://game/scripts/map/mechanics/kind.gd"
## Bölgelerin dokunulan küçük hikâyeleri (GDD 16). Bölge mekaniği gibi çalışır ama oyunu değiştirmez; yanında durunca düğme çıkar.
## Hikâyeler iki dosyadadır: tales_city.gd (kedi, çamaşır, heykel), tales_brass.gd (emir, resimler, numara, zil, ayak izleri).
## Yeni bölge: SETS'e satır, `begin(host) tick(delta) draw(s, delta)` taşıyan dosya; istenirse `blow heat chill clear`. `struck` yazan dosyada (4. perde) saat duyulur.
## Büyük Saat da buradan duyulur: vurmaya yeltenir, vuramaz. Kahraman tek cümle söyler, ipteki çamaşır bir an sallanır.

const SETS := {"mezarlik": "tales_road", "zindan": "tales_crypt",
	"orman": "tales_forest", "kovuk": "tales_hollow", "okuma_halkasi": "tales_ring",
	"maden": "tales_mine", "damar": "tales_vein",
	"sehir": "tales_city", "ocak": "tales_brass", "kule": "tales_brass", "kayip": "tales_lost", "kadran_ustu": "tales_desk"}
const Parts := preload("res://game/scripts/map/mechanics/tales_parts.gd")
const Glow := preload("res://game/scripts/fx/glow.gd")

var spots: Array[Dictionary] = [] ## {"ad", "at", "is": Callable, "hazir": Callable?}: dokunulacak yerler.
var close := {} ## Yanında durulan; yoksa {}.
var tale: RefCounted ## Bölgenin hikâye dosyası.
var clock := 0.0
var _strike := 0.0
var _later: Array[String] = [] ## Ekrandaki söz bitince söylenecekler.

static func tells(look: Dictionary) -> bool:
	return SETS.has(look.get("duzen", ""))

func settle() -> void:
	if land.room.painted == null or not tells(land.room.painted.theme):
		return
	_strike = rng.randf_range(cfg["saat_ilk"][0], cfg["saat_ilk"][1])
	tale = (load("res://game/scripts/map/mechanics/%s.gd" % SETS[land.room.painted.theme["duzen"]]) as GDScript).new()
	tale.begin(self)

func clear() -> void:
	if tale and tale.has_method("clear"):
		tale.clear()
	spots.clear()
	close = {}
	tale = null
	_later.clear()

## Darbe, ateş ve soğuk hikâyeye de değer.
func blow(at: Vector3, radius: float) -> void:
	if tale and tale.has_method("blow"):
		tale.blow(at, radius)

func heat(at: Vector3, radius: float) -> void:
	if tale and tale.has_method("heat"):
		tale.heat(at, radius)

func chill(at: Vector3, radius: float) -> void:
	if tale and tale.has_method("chill"):
		tale.chill(at, radius)

func add(tag: String, at: Vector3, work: Callable, ready := Callable()) -> void:
	spots.append({"ad": tag, "at": at, "is": work, "hazir": ready})

func tick(delta: float) -> void:
	close = {}
	if tale == null or not land.active():
		return
	clock += delta
	var best: float = cfg["yakin"]
	for spot: Dictionary in spots:
		var gap: float = land.flat(spot["at"], land.player.position)
		if gap < best and (not (spot["hazir"] as Callable).is_valid() or spot["hazir"].call()):
			best = gap
			close = spot
	_strike -= delta
	if _strike <= 0.0 and tale.has_method("struck"):
		_strike = rng.randf_range(cfg["saat_ara"][0], cfg["saat_ara"][1])
		strike()
	tale.tick(delta)
	if not _later.is_empty() and not _busy():
		tell(_later.pop_front(), true)

func draw(s: Node3D, delta: float) -> void:
	if tale:
		tale.draw(s, delta)

func offer() -> String:
	return land.tr("TALE_%s_DO" % close["ad"]) if not close.is_empty() else ""

func use() -> void:
	if not close.is_empty():
		(close["is"] as Callable).call(close)

## Saat vurmaya yeltenir: tek boğuk vuruş, gerisi gelmez. Boss yenildiyse gerçekten vurur (ACT_4_CLOSE).
func strike() -> void:
	land.say("saat_yeltenir", land.player.position)
	var s: Node3D = land.stage()
	if s:
		s.shaken.emit(0.1)
	tale.struck()
	if land.main and not _busy() and rng.randf() < float(cfg["saat_soz"]):
		tell("%s_CHIME" % land.main.class_id)

func _busy() -> bool:
	return land.main != null and land.main.has_node("Emanetler") and land.main.get_node("Emanetler").busy()

## Ekranın altındaki hikâye satırı. `once`: kahramanın yolunda bir kez, kendiliğinden söylenir; dokunuşun sözünü kesmez, bitmesini bekler.
func tell(key: String, once := false) -> void:
	if land.main == null or not land.main.has_node("Emanetler"):
		return
	if once and _busy():
		if not _later.has(key) and not land.main.hero.journey.heard.has(key):
			_later.append(key)
		return
	if once and not land.main.hero.journey.mark(land.main.hero.journey.heard, key):
		return
	if land.tr(key) != key:
		land.main.get_node("Emanetler").tell(land.tr(key))

func beaten() -> bool:
	return land.main != null and land.main.hero.journey.bosses.has("BOS_004")

## Ayakta duran `kind` türü süsler, yer sırasıyla: aynı tohumda hep aynı sıra.
func props(kind: String) -> Array:
	var out: Array = []
	for list: Array in land.room.painted.props.values():
		out.append_array(list.filter(func(p: Dictionary) -> bool: return p["tur"] == kind and land.inside(p["at"]) and not p.has("kirik")))
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a["at"].z * 1000.0 + a["at"].x < b["at"].z * 1000.0 + b["at"].x)
	return out

## Parçayı bölgenin çizimine ekler; karosuyla birlikte düşer. `on`: karosunu taşıyan süsün yeri.
func lay(part: String, pose: Transform3D, on := Vector3.INF) -> Dictionary:
	var layers: Node3D = land.room.painted.layers
	return layers.add(part, pose.origin, pose.basis, Color.WHITE, layers.cell_of(pose.origin if on == Vector3.INF else on))

func move(item: Dictionary, pose: Transform3D) -> void:
	land.room.painted.layers.move(item, pose)

## Yola yakın ama yolun dışında, çevresi boş bir karo; yoksa INF.
## `rounds`: kurulacak şeyin çarpma daireleri; komşu karoyu tıkayacak yer seçilmez (tales_parts.gd seat).
func corner(way: Array, share: float, wide: float, rounds: Array = []) -> Vector3:
	var aim: Vector3 = way[int((way.size() - 1) * share)]
	var pool: Array = range(land.room.grid.state.size()).filter(func(tile: int) -> bool:
		var at: Vector3 = land.room.tile_center(tile)
		return land.free_tile(tile) and not way.has(at) and land.flat(at, land.main.start_at) >= 8.0 and land.flat(at, land.main.exit_at) >= 6.0 and land.room.solids.hit(at, wide).is_empty() and _open_front(tile))
	return seated(pool, func(at: Vector3) -> float: return land.flat(at, aim), rounds)

## Karolardan `cost`u en küçük olup daireleri kimseyi tıkamayan; yoksa INF.
func seated(pool: Array, cost: Callable, rounds: Array) -> Vector3:
	while not pool.is_empty():
		var best: int = pool[0]
		var least: float = cost.call(land.room.tile_center(best))
		for tile: int in pool:
			var price: float = cost.call(land.room.tile_center(tile))
			if price < least:
				least = price
				best = tile
		if rounds.is_empty() or Parts.seat(land, best, rounds):
			return land.room.tile_center(best)
		pool.erase(best)
	return Vector3.INF

## Kamera tarafı açık mı: önündeki sütun hikâyeyi örtmesin.
func _open_front(tile: int) -> bool:
	var grid: RefCounted = land.room.grid
	var x: int = tile % grid.width
	var y: int = tile / grid.width
	for way: Vector2i in [Vector2i(0, 1), Vector2i(0, 2), Vector2i(-1, 1), Vector2i(1, 1), Vector2i(-1, 0), Vector2i(1, 0)]:
		var at := Vector2i(x, y) + way
		if at.x >= 0 and at.y >= 0 and at.x < grid.width and at.y < grid.height and grid.state[at.y * grid.width + at.x] == land.TileGrid.SUTUN:
			return false
	return true

func road() -> Array:
	return land.main.get_node("Emanetler").spots.road()
