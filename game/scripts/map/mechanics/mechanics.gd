extends "res://game/scripts/map/mechanics/placing.gd"
## Bölge mekaniği çatısı (GDD 17): haritanın `mekanik` listesini okur, tür başına bir dosya çalıştırır. Kahraman, canavar ve boss aynı kurala uyar.
## Tuzakların çocuğudur: kasabada onlarla birlikte durur. Yol bulma `room.costly`, döşeme `grid.reserved` üstünden saygı gösterir.

signal heard(what: String, at: Vector3) ## Ses olayı ve yeri (sound_events.gd kendiliğinden bağlar).
signal did(what: String, at: Vector3, data: Dictionary) ## Oyun olayı: görev ve canavar beyni dinleyebilir.

const KINDS := {"spor_bulutu": "spores", "ziplatan_sapka": "caps", "parlak_mantar": "glowcaps", "kaygan_buz": "ice", "buz_cokmesi": "cracking", "ray": "rails",
	"karanlik": "dark", "ruzgar": "wind", "durgun_balon": "still", "soguk": "chill", "buz_ada": "floes",
	"asili_dalga": "hanging", "su_perdesi": "curtain",
	"bant": "belt", "kul_yagmuru": "ash", "durus": "halt", "cark": "cogs", "hikaye": "tales", "kadran": "dial_fall",
	"tasnif": "sorting_floor", "sokak": "lost_street"}
const FIRST := ["ray", "bant", "cark"]
const Floes := preload("res://game/scripts/map/mechanics/floes.gd")

static var _rules := {}

var player: Node3D
var swarm: RefCounted
var by := {} ## Tür -> çalışan mekanik.
var calm: Array[Dictionary] = [] ## Spor bulutunun oluşmadığı yerler: {"at", "r"} (yakılan yol feneri, QST_010).
var _settled := false
var _hooked := false

## Sahne kapanırken: bölgenin hikâyesi ile dosyası birbirini tutar; bağ kesilmezse bellekte kalırlar.
func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		for kind: RefCounted in by.values():
			if "tale" in kind:
				kind.spots.clear()
				kind.close = {}
				kind.tale = null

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
	list.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a["tur"] in FIRST and not b["tur"] in FIRST) # Düz hat ve geniş yer isteyen önce seçer.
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
	swarm.did.connect(func(what: String, at: Vector3, data: Dictionary) -> void:
		if what == "arena":
			_sprout(data)
		elif what == "balyoz":
			Floes.smash(self, at))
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
				heat(at, float(data.get("yari", 1.2)))
			elif book.skills.get(data.get("id", ""), {}).get("hasar_turu", "") == "buz":
				chill(at, float(data.get("yari", 1.6))))).call_deferred()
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

## Boss evresinin bitirdikleri (boss_moves.gd): sönen fenerin yerine parlak mantar, çöken kenardan kaçış için zıplatan şapka.
func _sprout(data: Dictionary) -> void:
	match data["tur"]: # Ustabaşı: lambalar söner, göl beş adaya bölünür.
		"karanlik":
			Floes.darken(self, data)
		"buz_kir":
			Floes.shatter(self, data)
		"kadran_isigi", "saat_cok", "kadran_kir": # Son arena.
			open("kadran").turn(data["tur"])
		"tasnif", "sokak": # Ek bosslar: `an` evrenin değişikliği.
			open(data["tur"]).turn(data["an"])
	var kind: String = data.get("yerine", data.get("birakir", ""))
	if not KINDS.has(kind):
		return
	var made := open(kind, {"sayi": 0})
	for at: Vector3 in data["yerler"]:
		var tile: int = room.tile_at(at)
		if free_tile(tile):
			if kind == "ziplatan_sapka":
				made.put(tile, true)
			else:
				made._grow(tile)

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

## Soğuk değdi (yetenek): asılı su donar.
func chill(at: Vector3, radius: float) -> void:
	for kind: RefCounted in by.values():
		kind.chill(at, radius)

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

func say(what: String, at: Vector3) -> void:
	heard.emit(what, at)
