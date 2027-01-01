extends Node3D
## Yıkım (GDD 15): kırılan süs, düşen parça, toz, iz. Parçaları kurar ve ilerletir; olay bağları ruin_links.gd'de.
## Tuzakların çocuğudur: kasabaya girilince onlarla birlikte durur ve gizlenir. Kasabada yıkım yoktur.

signal shake(strength: float)
signal sound(id: String, pitch: float) ## Eski yol; yeni sesler `heard` ile gider.
signal heard(what: String, at: Vector3) ## Ses olayı (data/ses_olaylari.json) ve yeri.

const Kit := preload("res://game/scripts/wreck/wreck_kit.gd")
const Debris := preload("res://game/scripts/wreck/debris.gd")
const Puffs := preload("res://game/scripts/wreck/puffs.gd")
const Marks := preload("res://game/scripts/wreck/marks.gd")
const Fallers := preload("res://game/scripts/wreck/fallers.gd")
const Topple := preload("res://game/scripts/wreck/topple.gd")
const Breakables := preload("res://game/scripts/wreck/breakables.gd")
const Links := preload("res://game/scripts/wreck/ruin_links.gd")
const Stamps := preload("res://game/scripts/wreck/stamps.gd")
const Settings := preload("res://game/scripts/core/settings.gd")
const Graphics := preload("res://game/scripts/core/graphics.gd")
const FADE := 1.6 ## Eski iz bu sürede yere batar.

var cfg: Dictionary ## denge.json `yikim`.
var room: Node3D
var player: Node3D
var swarm: RefCounted
var alive := false ## Bölgenin yıkım takımı var mı (kasabada yok).
var kit: RefCounted
var rng := RandomNumberGenerator.new()
var debris := Debris.new()
var puffs := Puffs.new()
var marks := Marks.new()
var fallers := Fallers.new()
var topple := Topple.new()
var breakables := Breakables.new()
var links := Links.new()
var stamps := Stamps.new() ## Sütunun altından çıkan pul.
var traces: Array[Dictionary] = [] ## Yerdeki çatlak, toz ve taşlar; dolunca en eskisi solar.
var _fading: Array[Dictionary] = []
var _leaks: Array[Dictionary] = [] ## Üstten sızan toz ve kum.
var _level := -1

func setup(settings: Dictionary, tiles: Node3D, hero: Node3D, monsters: RefCounted) -> void:
	cfg = settings
	room = tiles
	player = hero
	swarm = monsters
	for part: Node3D in [debris, puffs, marks]:
		add_child(part)
		part.rng = rng
	fallers.cfg = cfg["iri"]
	fallers.invuln = cfg["dokunulmazlik_sn"]
	fallers.room = room
	fallers.player = player
	fallers.swarm = swarm
	fallers.rng = rng
	fallers.warned.connect(_warn)
	fallers.released.connect(_release)
	fallers.landed.connect(_land)
	fallers.lost.connect(func(piece: Dictionary) -> void: room.painted.layers.remove(piece["parca"]))
	breakables.w = self
	links.w = self
	stamps.w = self
	room.rebuilt.connect(reset)
	add_to_group("goruntu")
	reset(0)

## Parçanın ağı kaliteye, sayısı `Effects density` ayarına bağlıdır.
func _tier() -> int:
	return Settings.quality() * 10 + Graphics.level("parca")

func limit(what: String) -> int:
	return int(cfg["sinir"][what][Graphics.level("parca")])

## Bölge baştan kuruldu: hiçbir yıkıntı kalmaz.
func reset(seed_value: int) -> void:
	rng.seed = seed_value + 77
	for list: Array in [fallers.list, topple.list, traces, _fading, _leaks]:
		list.clear()
	breakables.clear()
	links.clear()
	stamps.clear(seed_value)
	alive = room.painted != null and room.painted.theme.has("yikim")
	if not alive:
		return
	_level = _tier()
	var look: Dictionary = room.painted.theme["yikim"]
	if kit == null or kit.id != look["takim"]:
		kit = Kit.new(look["takim"])
	kit.swap = look.get("yerine", {})
	topple.layers = room.painted.layers
	kit.ready_layers(room.painted.layers)
	var meshes: Array[Mesh] = []
	for n in Kit.variety("parca"):
		meshes.append(kit.mesh("parca_%d" % n))
	debris.setup(room, meshes, limit("ucan"), limit("yatan"))
	puffs.setup(limit("toz"), Color(look["toz"] as String))
	marks.setup(room, limit("leke"))

## Kalite değişince yalnız uçuşan ve yatan ufaklar yenilenir; yıkılan yerler durur.
func apply_quality() -> void:
	if not alive or _level == _tier():
		return
	_level = _tier()
	restock()

func restock() -> void:
	var meshes: Array[Mesh] = []
	for n in Kit.variety("parca"):
		meshes.append(kit.mesh("parca_%d" % n))
	debris.setup(room, meshes, limit("ucan"), limit("yatan"))
	puffs.setup(limit("toz"), puffs.tone)

func _process(delta: float) -> void:
	if alive:
		tick(delta)

func tick(delta: float) -> void:
	links.tick(delta)
	fallers.tick(delta)
	for piece in fallers.list:
		if piece.has("parca"):
			var turn := Basis(piece["eksen"], piece["left"] * 5.0)
			room.painted.layers.move(piece["parca"], Transform3D(turn, piece["at"] + Vector3(0, piece["y"] + 0.4, 0)))
	topple.tick(delta)
	breakables.tick(delta)
	stamps.tick(delta)
	for n in range(_leaks.size() - 1, -1, -1):
		var leak := _leaks[n]
		leak["left"] -= delta
		leak["next"] -= delta
		if leak["next"] <= 0.0:
			leak["next"] = rng.randf_range(0.1, 0.22)
			var at: Vector3 = leak["at"] + Vector3(rng.randf_range(-0.4, 0.4), 0, rng.randf_range(-0.4, 0.4))
			if rng.randf() < 0.45:
				puffs.trickle(at)
			else:
				debris.launch(at, Vector3(rng.randf_range(-0.5, 0.5), -leak["at"].y * 0.7, rng.randf_range(-0.5, 0.5)), 0.5)
		if leak["left"] <= 0.0:
			_leaks.remove_at(n)
	debris.tick(delta)
	puffs.tick(delta)
	marks.tick(delta)
	for n in range(_fading.size() - 1, -1, -1):
		var item := _fading[n]
		item["solma"] += delta
		var t: float = item["solma"] / FADE
		if t >= 1.0:
			room.painted.layers.remove(item)
			_fading.remove_at(n)
		else:
			var to: Transform3D = item["yer"]
			room.painted.layers.move(item, Transform3D(to.basis, to.origin - Vector3(0, delta * 0.3, 0)))

# --- Ortak araçlar (collapse.gd, breakables.gd, ruin_links.gd) ---

func inside(at: Vector3) -> bool:
	return absf(at.x) < room.grid.width * room.tile_size * 0.5 and absf(at.z) < room.grid.height * room.tile_size * 0.5

## Üstünde iz kalabilecek zemin mi?
func standing(at: Vector3) -> bool:
	return inside(at) and room.is_walkable(at)

func chips(at: Vector3, count: int, way: Vector3) -> void:
	debris.scatter(at, count, 2.6, way, 0.9, 0.15)

func leak(at: Vector3, time: float) -> void:
	_leaks.append({"at": at, "left": time, "next": 0.0})

## Yere kalıcı parça bırakır. `keep`: büyük yıkıntı, solmaz.
func trace(part: String, at: Vector3, yaw: float, size := 1.0, keep := false) -> void:
	if at == Vector3.INF or not standing(at):
		return
	if part in ["catlak", "toz_yigini"]:
		part += "_%d" % rng.randi_range(0, Kit.variety(part) - 1)
	var item: Dictionary = room.painted.layers.add(kit.name_of(part), Vector3(at.x, 0.02, at.z), Basis(Vector3.UP, yaw).scaled(Vector3.ONE * size))
	if keep:
		return
	traces.append(item)
	if traces.size() > limit("iz"):
		var old: Dictionary = traces.pop_front()
		old["solma"] = 0.0
		_fading.append(old)

## Görünen çatlak: karonun dayanımını değiştirmez.
func crack(at: Vector3) -> void:
	trace("catlak", at, rng.randf() * TAU, rng.randf_range(0.9, 1.25))

## Gerçek çatlak: yalnız çöken bölgede ve güvenlik kuralından geçerse karo düşer (tile_grid.gd).
func tile_crack(at: Vector3) -> void:
	if inside(at) and rng.randf() < float(cfg["iri"]["catlat_sans"]):
		room.crack(room.tile_center(room.tile_at(at)), 0.1)

# --- Düşen büyük parça ---

func _warn(piece: Dictionary) -> void:
	marks.add(marks.SHADOW, piece["at"], Vector2.ONE * float(cfg["iri"]["yaricap"]) * 2.2, cfg["iri"]["uyari_sn"], rng.randf() * TAU)
	leak(piece["at"] + Vector3(0, 8.0, 0), 0.75)
	piece["tur"] = "iri_%d" % rng.randi_range(0, Kit.variety("iri") - 1)
	piece["eksen"] = Vector3(rng.randf_range(-1, 1), 0.2, rng.randf_range(-1, 1)).normalized()
	heard.emit("tas_gevser", piece["at"])

func _release(piece: Dictionary) -> void:
	piece["parca"] = room.painted.layers.add(kit.name_of(piece["tur"]), piece["at"] + Vector3(0, Fallers.HEIGHT, 0), Basis.IDENTITY)

func _land(piece: Dictionary) -> void:
	var at: Vector3 = piece["at"]
	room.painted.layers.remove(piece["parca"])
	crack(at + Vector3(rng.randf_range(-0.6, 0.6), 0, rng.randf_range(-0.6, 0.6)))
	trace(piece["tur"] + "_kirik", at, rng.randf() * TAU, rng.randf_range(0.9, 1.05))
	debris.scatter(at + Vector3(0, 0.3, 0), 18, 4.8, Vector3.ZERO, 1.3)
	puffs.dust(at, 7, 1.7, Vector3.ZERO, 0.6)
	marks.add(marks.RING, at, Vector2.ONE * 6.0, 0.6, 0.0, puffs.tone)
	breakables.strike(at, float(cfg["iri"]["yaricap"]), cfg["guc"]["iri"])
	tile_crack(at)
	shake.emit(0.34)
	heard.emit("iri_tas", at)
