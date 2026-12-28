extends Node3D
## Bölge mekaniği çatısı (GDD 17): haritanın `mekanik` listesini okur, tür başına bir dosya çalıştırır. Kahraman, canavar ve boss aynı kurala uyar.
## Tuzakların çocuğudur: kasabada onlarla birlikte durur. Yol bulma `room.costly`, döşeme `grid.reserved` üstünden saygı gösterir.

signal heard(what: String, at: Vector3) ## Ses olayı ve yeri (sound_events.gd kendiliğinden bağlar).
signal did(what: String, at: Vector3, data: Dictionary) ## Oyun olayı: görev ve canavar beyni dinleyebilir.

const TileGrid := preload("res://game/scripts/map/tile_grid.gd")
const KINDS := {"spor_bulutu": "spores", "ziplatan_sapka": "caps", "parlak_mantar": "glowcaps", "kaygan_buz": "ice", "buz_cokmesi": "cracking", "ray": "rails",
	"karanlik": "dark", "ruzgar": "wind", "durgun_balon": "still", "soguk": "chill"}

static var _rules := {}

var main: Node ## Testte boş olabilir.
var room: Node3D
var player: Node3D
var swarm: RefCounted
var traps: Node3D
var by := {} ## Tür -> çalışan mekanik.
var calm: Array[Dictionary] = [] ## Spor bulutunun oluşmadığı yerler: {"at", "r"} (yakılan yol feneri, QST_010).
var _costs := {} ## Kaynak -> {karo: ağırlık}.
var _taken := {} ## T, giriş ve çıkış karoları.
var _settled := false
var _hooked := false

static func rules() -> Dictionary:
	if _rules.is_empty():
		_rules = JSON.parse_string(FileAccess.get_file_as_string("res://data/mekanik.json"))
	return _rules

## Karolar ve tuzaklar kurulunca, süslerden önce çağrılır (main.gd load_map).
func build(main_node: Node, map: Dictionary, rows: Array, seed_value: int) -> void:
	main = main_node
	_wipe()
	var dice := RandomNumberGenerator.new()
	dice.seed = seed_value
	for y in rows.size():
		for x in (rows[y] as String).length():
			if (rows[y] as String)[x] == "T":
				_taken[y * (rows[y] as String).length() + x] = true
	_hook()
	_gate()
	var list: Array = (map.get("mekanik", []) as Array).duplicate()
	if map.get("cokme_gorunum", "") == "buz":
		list.append({"tur": "buz_cokmesi"})
	list.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a["tur"] == "ray" and b["tur"] != "ray") # Ray düz hat ister, önce o seçer.
	for row: Dictionary in list:
		open(row["tur"], row, dice)

## Bir türü çalıştırır; bilinmeyen tür (sonraki perdeler) sessizce atlanır. Varsa onu döndürür.
func open(kind: String, row := {}, dice: RandomNumberGenerator = null) -> RefCounted:
	if by.has(kind) or not KINDS.has(kind):
		return by.get(kind)
	if dice == null:
		dice = RandomNumberGenerator.new()
		dice.seed = 7
	var made: RefCounted = (load("res://game/scripts/map/mechanics/%s.gd" % KINDS[kind]) as GDScript).new()
	by[kind] = made
	made.setup(self, (rules()[kind] as Dictionary).merged(row, true), dice)
	if _settled:
		made.settle()
	return made

func _wipe() -> void:
	for kind: RefCounted in by.values():
		kind.clear()
	by.clear()
	calm.clear()
	_costs.clear()
	_taken.clear()
	room.costly.clear()
	_settled = false

## Oyunun olaylarına bir kez bağlanır.
func _hook() -> void:
	player.terrain = self
	swarm.land = self
	if _hooked or main == null:
		return
	_hooked = true
	main.town.entered.connect(func() -> void:
		for kind: RefCounted in by.values():
			if kind.has_method("left"):
				kind.left())
	(func() -> void:
		var book: RefCounted = main.skill_view.book
		book.landed.connect(func(at: Vector3, radius: float, _how: String) -> void: blow(at, radius))
		book.burned.connect(func(at: Vector3) -> void: heat(at, 0.9))
		book.acted.connect(func(_what: String, at: Vector3, data: Dictionary) -> void:
			if book.skills.get(data.get("id", ""), {}).get("hasar_turu", "") == "ates":
				heat(at, float(data.get("yari", 1.2))))).call_deferred()
	traps.fired.connect(func(at: Vector3, id: String, _tile: int) -> void:
		if id == "TRP_002" or traps.defs[id].get("tur", "") == "ates":
			heat(at, 1.0))

## Sonraki bölgenin merdiveni bölgenin havasına uyar: kovuğun kök basamağı, madenin buz merdiveni (gorunum.json `mekanik.merdiven`).
func _gate() -> void:
	if main == null or room.painted == null:
		return
	var id: String = room.painted.theme.get("mekanik", {}).get("merdiven", "MDL_036:merdiven")
	if main.exit_marker.get_meta("parca", "MDL_036:merdiven") == id:
		return
	for old in main.exit_marker.get_children():
		if old is MeshInstance3D:
			old.free()
	var made: Node3D = room.painted.layers.Models.build(id.get_slice(":", 0), [id.get_slice(":", 1)])
	made.get_child(0).reparent(main.exit_marker, false)
	made.free()
	main.exit_marker.set_meta("parca", id)

func active() -> bool:
	return main == null or not main.town.inside

func _process(delta: float) -> void:
	tick(delta)

func tick(delta: float) -> void:
	if by.is_empty():
		return
	if not _settled:
		_settled = true
		for kind: RefCounted in by.values():
			kind.settle()
	for kind: RefCounted in by.values():
		kind.tick(delta)
	if main:
		for shot: Dictionary in main.arsenal_view.arsenal.shots:
			blow(shot["pos"], 0.35)
	for shot: Dictionary in swarm.shots:
		if (shot.get("nasil", {}) as Dictionary).get("tur", "") == "ates":
			heat(shot["pos"], 0.3)

func draw(stage: Node3D, delta: float) -> void:
	for kind: RefCounted in by.values():
		kind.draw(stage, delta)

# --- Kurallar ---

## O yerde geçerli olan her şey tek sözlükte: canavar beyni, boss ve yetenek sorabilir.
func affects(at: Vector3) -> Dictionary:
	var out := {}
	for kind: RefCounted in by.values():
		out.merge(kind.affects(at))
	return out

func heat(at: Vector3, radius: float) -> void:
	for kind: RefCounted in by.values():
		kind.heat(at, radius)

func blow(at: Vector3, radius: float) -> void:
	for kind: RefCounted in by.values():
		kind.blow(at, radius)
	traps.poke(at, radius)

## Kahramanın adımı (player.gd): kayma, rüzgâr, durgunluk, ayaz.
func stride(move: Vector2, delta: float, rush: bool) -> Vector2:
	if not active():
		return move
	for kind: RefCounted in by.values():
		move = kind.stride(player.position, move, delta, rush)
	return move

## Canavarın adımı (enemies/steps.gd).
func pace(s: RefCounted, i: int, move: Vector3, delta: float) -> Vector3:
	for kind: RefCounted in by.values():
		move = kind.pace(s, i, move, delta)
	return move

## Hücum gibi adımı kendi hesaplayan hareketin hız çarpanı.
func drag(at: Vector3) -> float:
	return float((by["durgun_balon"].affects(at) as Dictionary).get("yavas", 1.0)) if by.has("durgun_balon") else 1.0

## Yakılan yol feneri çevresini kalıcı temizler (QST_010).
func soothe(at: Vector3, radius: float) -> void:
	calm.append({"at": at, "r": radius})

## Yerde kısa süre kaygan kalan leke (kırılan buz, donan su).
func slick(at: Vector3, radius: float, time: float) -> void:
	open("kaygan_buz", {"oran": 0.0}).spill(at, radius, time)

# --- Yerleşim araçları ---

func flat(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()

func inside(at: Vector3) -> bool:
	return absf(at.x) < room.grid.width * room.tile_size * 0.5 and absf(at.z) < room.grid.height * room.tile_size * 0.5

func ground(at: Vector3) -> bool:
	return inside(at) and room.is_solid(at)

func free_tile(tile: int) -> bool:
	return room.grid.state[tile] == TileGrid.SAGLAM and not _taken.has(tile) and not room.grid.protected.has(tile) and not room.grid.reserved.has(tile)

## Döşeyici bu karoya süs koymaz; `firm`: karo hiç çökmez.
func keep(tile: int, firm := false) -> void:
	room.grid.reserved[tile] = true
	if firm:
		room.grid.protected[tile] = true

## Birbirinden en az `apart` karo uzak, koşulu sağlayan `count` boş karo.
func pick(dice: RandomNumberGenerator, count: int, apart: float, wanted := Callable()) -> Array[int]:
	var pool: Array[int] = []
	for tile: int in room.grid.state.size():
		if free_tile(tile) and (not wanted.is_valid() or wanted.call(tile)):
			pool.append(tile)
	var out: Array[int] = []
	while out.size() < count and not pool.is_empty():
		var n := dice.randi_range(0, pool.size() - 1)
		var tile := pool[n]
		pool[n] = pool[-1]
		pool.pop_back()
		var at: Vector3 = room.tile_center(tile)
		if out.all(func(t: int) -> bool: return flat(room.tile_center(t), at) >= apart * room.tile_size):
			out.append(tile)
	return out

## Mekaniğin süsü: bölgenin çiziminde durur, süslere çarpma ve yıkım onu da görür.
func prop(part: String, at: Vector3, yaw := 0.0, size := 1.0) -> Dictionary:
	if room.painted == null:
		return {"tur": part.get_slice(":", part.get_slice_count(":") - 1), "at": at}
	var layers: Node3D = room.painted.layers
	var place: Vector2i = layers.cell_of(at)
	var basis := Basis(Vector3.UP, yaw).scaled(Vector3.ONE * size)
	var out := {"tur": part.get_slice(":", part.get_slice_count(":") - 1), "at": at, "durus": basis, "hucre": place, "parca": layers.add(part, at, basis, Color.WHITE, place)}
	room.painted.props[place] = room.painted.props.get(place, []) + [out]
	return out

## Süsün boyunu ve yerini oynatır (şişen kese, çöken şapka).
func pose(thing: Dictionary, wide: float, high: float, lift := 0.0) -> void:
	if thing.has("parca"):
		room.painted.layers.move(thing["parca"], Transform3D((thing["durus"] as Basis) * Basis.from_scale(Vector3(wide, high, wide)), (thing["at"] as Vector3) + Vector3(0, lift, 0)))

## `source`un pahalı karoları değişti: fareyle yürüyen onların çevresinden dolaşır.
func cost(source: Variant, tiles: Dictionary) -> void:
	if tiles.is_empty():
		_costs.erase(source)
	else:
		_costs[source] = tiles
	room.costly.clear()
	for list: Dictionary in _costs.values():
		for tile: int in list:
			room.costly[tile] = maxf(room.costly.get(tile, 0.0), list[tile])

func tiles_within(at: Vector3, radius: float, weight: float) -> Dictionary:
	var out := {}
	var reach: float = ceili(radius / room.tile_size) * room.tile_size
	var z: float = -reach
	while z <= reach:
		var x: float = -reach
		while x <= reach:
			var spot := at + Vector3(x, 0, z)
			if inside(spot):
				var tile: int = room.tile_at(spot)
				if flat(room.tile_center(tile), at) <= radius + 0.6:
					out[tile] = weight
			x += room.tile_size
		z += room.tile_size
	return out

## Bölgenin görünümündeki parça (gorunum.json `mekanik`): dosyası kendi perdesinin paketindedir.
func look(what: String) -> String:
	return room.painted.theme["mekanik"][what] if room.painted else what

func ruin() -> Node3D:
	for child in traps.get_children():
		if child.has_method("tile_crack") and child.alive:
			return child
	return null

func stage() -> Node3D:
	return main.get_node_or_null("Olaylar") if main else null

func say(what: String, at: Vector3) -> void:
	heard.emit(what, at)
