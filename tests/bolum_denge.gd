extends RefCounted
## T-F16'da ölçerken bulunan hataların sınamaları: harita kenarı, kayıt, bölge değişimi.

var t: SceneTree ## tests/run.gd

func _room(look := "") -> Node3D:
	var room: Node3D = (load("res://game/scripts/map/tile_room.gd") as GDScript).new()
	var rows: Array = []
	for y in 9:
		rows.append(".".repeat(9))
	room.build(rows, JSON.parse_string(FileAccess.get_file_as_string("res://data/denge.json"))["karo"], 0.0, 3, look)
	return room

## Harita dışı yürünmez: kenar karosu sağlam diye canavar dışarı itilip vurulmaz kalıyordu.
func test_harita_kenari_duvardir() -> void:
	var room := _room()
	t.check(room.is_walkable(Vector3(8.9, 0, 0)) and not room.is_blocked(Vector3(8.9, 0, 0)), "kenar karosu yürünür olmalı")
	for at: Vector3 in [Vector3(9.1, 0, 0), Vector3(0, 0, -9.1), Vector3(-40, 0, 40)]:
		t.check(not room.is_walkable(at) and room.is_blocked(at), "harita dışı yürünüyor: %s" % at)
	var s: RefCounted = t._swarm()
	s.ground = room
	s.spawn("ENM_001", Vector3(8.5, 0, 0), 0.0)
	for k in 240:
		s.walk(0, 1.0 / 60.0, Vector3(20, 0, 0), 1.0)
	t.check(s.pos[0].x < 9.0, "canavar haritadan çıktı: %s" % s.pos[0])
	room.free()

## Fareyle yürüyen kahraman mezarların arasında takılmaz (eskiden her yedi yoldan biri takılıyordu).
func test_fareyle_yuruyus_takilmaz() -> void:
	var db: Node = t._db()
	var walker: GDScript = load("res://tools/yuru_dene.gd")
	for id: String in ["MAP_009", "MAP_001"]:
		for s: int in [1]:
			var stuck: Array = walker.walk(db, t.root, id, s)
			t.check(stuck.is_empty(), "takıldı: " + "\n".join(stuck.slice(0, 3)))
	db.free()

class Brood:
	func put(_what: String, _at: Transform3D) -> void: pass

class Paint:
	func sprite(_a: Variant, _b: Variant, _c: Variant, _d: Variant, _e: Variant) -> void: pass
	func ground(_a: Variant, _b: Variant, _c: Variant, _d: Variant, _e: Variant) -> void: pass

class Hen:
	extends RefCounted
	const DOWNY := Color.WHITE
	const DAWN := Color.WHITE
	var bits: Array[Dictionary] = []
	var brood := Brood.new()
	var fx := Paint.new()
	func shells(at: Vector3, _n: int, _p: float, _s: float) -> void: # view_hen.gd gibi: sınır aşılınca eskiler atılır.
		bits.append({"tur": "kabuk", "at": at, "vel": Vector3.ZERO, "left": 3.0, "yas": 0.0, "spin": 0.0, "axis": Vector3.UP, "size": 1.0})
		while bits.size() > 20:
			bits.pop_front()
	func feathers(_a: Vector3, _b: int, _c: float, _d: Vector3, _e: float) -> void: pass

## Yumurtalar çatlarken kabuk sınırı aşılır ve liste kısalır: çizim listenin dışına bakmamalı.
func test_yumurta_kabugu_sinirinda_hata_yok() -> void:
	var hen := Hen.new()
	for k in 60:
		hen.bits.append({"tur": "yumurta", "at": Vector3.ZERO, "left": 0.01, "yas": 0.0, "yaw": 0.0})
	var bits: RefCounted = load("res://game/scripts/skills/view_hen_bits.gd").new()
	bits.h = hen
	bits.draw(0.02)
	t.check(bits._time > 0.0 and hen.bits.all(func(b: Dictionary) -> bool: return b["tur"] == "kabuk"), "kırılan yumurta kaldı")

## Yerden kendiliğinden toplanan mana iksiri kemeri doldurup can iksirine yer bırakmamazlık etmez.
func test_mana_iksiri_kemeri_doldurmaz() -> void:
	var loot: Node3D = (load("res://game/scripts/items/ground_loot.gd") as GDScript).new()
	var bag: RefCounted = load("res://game/scripts/items/inventory.gd").new()
	bag.belt_size = 4
	loot.inventory = bag
	loot.player = Node3D.new()
	t.root.add_child(loot)
	for k in 5:
		loot.drop({"tur": "iksir", "cins": "mana"}, Vector3.ZERO)
	loot.collect_near()
	t.check(bag.potions("mana") == 2 and loot.drops.size() == 3, "mana iksiri: %d" % bag.potions("mana"))
	for k in 3:
		loot.drop({"tur": "iksir", "cins": "can"}, Vector3.ZERO)
	loot.collect_near()
	t.check(bag.potions("can") == 2, "can iksirine yer kalmadı")
	loot.player.free()
	loot.free()

class Stage:
	extends Node
	var player := Node3D.new()

## Görünüm hafızası daha ilk çizimden önce yazılmış canavar (4. perde yönünü yazar) sesi durdurmaz.
func test_cizilmeden_yazilan_gorunum_sesi_bozmaz() -> void:
	var s: RefCounted = t._swarm()
	s.spawn("ENM_001", Vector3(1, 0, 0), 0.0)
	s.look[0]["face"] = 1.0
	var sounds: RefCounted = load("res://game/scripts/fx/creature_sounds.gd").new()
	sounds.main = Stage.new()
	sounds.swarm = s
	sounds.tick(1.0)
	t.check(not s.look[0].has("ses_at"), "çizilmemiş canavar dinlendi")
	sounds.main.player.free()
	sounds.main.free()

## Zor denemede her boss'un kendi çarpanı uygulanır; Normal'e dokunulmaz.
func test_boss_perde_carpani() -> void:
	var rule: GDScript = load("res://game/scripts/core/difficulty.gd")
	var db: Node = t._db()
	var plain: Dictionary = db.all("BOS_")
	var was: String = rule.now
	rule.now = "normal"
	t.check(rule.quicken(plain) == plain, "Normal değişmemeli")
	for tier: String in ["kabus", "cehennem"]:
		rule.now = tier
		var out: Dictionary = rule.quicken(plain)
		for id: String in rule.rules()[tier]["boss_perde"]:
			var own: Dictionary = rule.rules()[tier]["boss_perde"][id]
			t.check(is_equal_approx(out[id]["can"], float(plain[id]["can"]) * own["can"]) and is_equal_approx(out[id]["hasar"], float(plain[id]["hasar"]) * own["hasar"]), "%s %s çarpanı" % [tier, id])
	rule.now = was
	db.free()

class Field:
	extends Node
	var room: Node3D
	var map_seed := 1

class Mute:
	extends Node
	func event(_a: String, _b := Vector3.INF, _c := 0.0, _d := 1.0) -> void: pass

## Karo inerken küçük bir bölgeye geçmek ses gözcüsünü durdurmaz.
func test_karo_inerken_bolge_degisimi() -> void:
	var watch: RefCounted = load("res://game/scripts/fx/sound_watch.gd").new()
	var main := Field.new()
	var quiet := Mute.new()
	watch.audio = quiet
	watch.main = main
	main.room = _room()
	watch._grid = main.map_seed
	watch._landing = {80: true, 9000: true} # 9000: önceki büyük haritanın karosu.
	main.map_seed = 2 # Oyunda karo nesnesi aynı kalır, içi yeniden kurulur; bölge tohumundan tanınır.
	watch._tiles()
	t.check(watch._landing.is_empty(), "eski bölgenin karoları kaldı")
	main.room.free()
	quiet.free()
	main.free()
