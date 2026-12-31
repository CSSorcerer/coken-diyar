extends RefCounted
## Odaların kalıcı delikleri: canavar kendi aklıyla düşmez, oyuncu yine düşürebilir (GDD 03).

const Swarm := preload("res://game/scripts/enemies/swarm.gd")
const Builder := preload("res://game/scripts/map/map_builder.gd")
const DT := 1.0 / 30.0

var t: SceneTree ## tests/run.gd

func _json(path: String) -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string("res://data/" + path))

func _room(rows: Array, seed_value := 1) -> Node3D:
	var room: Node3D = (load("res://game/scripts/map/tile_room.gd") as GDScript).new()
	room.build(rows, _json("denge.json")["karo"], 0.0, seed_value)
	return room

func _swarm(room: Node3D, seed_value: int) -> RefCounted:
	var s := Swarm.new()
	for id: String in ["ENM_001", "ENM_002", "ENM_003", "ENM_004", "ENM_005"]:
		s.defs[id] = _json("enemies/%s.json" % id)
	s.ground = room
	s.solids = room.solids
	s.rng.seed = seed_value
	return s

## 9x5 karo, ortadaki sütun (x -1..1) delik: Toslayan solda, köprü altta.
func _split() -> Node3D:
	return _room(["...._....", "...._....", "...._....", "...._....", "........."])

## Vuran yokken delikli odada düşen olmaz. Kahraman tohumlu bir yolda yalnız yürür; delik dibinde hücumdan çekilmez.
func test_bosluk_kendiliginden_yutmaz() -> void:
	var map := _json("maps/MAP_001.json")
	for id: String in ["ROM_001", "ROM_005"]:
		var one: Array = _json("rooms/%s.json" % id)["izgara"]
		var rows: Array = []
		for ry in 3:
			for y in 12:
				rows.append(String(Builder.transform(one, ry, false)[y]).repeat(3))
		var room := _room(rows)
		var s := _swarm(room, 7)
		var hero: Vector3 = room.nearest_safe(Vector3.ZERO)
		s.populate(map["obek"], map["dusmanlar"], hero)
		for i: int in s.count():
			s.awake[i] = 1
		var fell: Array = []
		s.removed.connect(func(at: Vector3, d: Dictionary, down: bool) -> void:
			if down:
				fell.append([d["id"], at]))
		for n in int(20.0 / DT): # Yerinde durur: hücumun hedefi hep sağlam zemindir.
			s.tick(DT, hero, 0.0)
		t.check(s.count() > 60 and fell.is_empty(), "%s: vuran yokken %d canavar düştü: %s" % [id, fell.size(), str(fell.slice(0, 4))])
		room.free()

func test_toslayan_deligin_ustunden_hucum_etmez() -> void:
	var room := _split()
	var s := _swarm(room, 3)
	s.spawn("ENM_003", Vector3(-3, 0, -2), 0.0, 0)
	s.awake[0] = 1
	var charged := false
	for n in int(6.0 / DT):
		s.tick(DT, Vector3(2.2, 0, -2), 0.0)
		if s.count() == 0:
			break
		charged = charged or s.phase[0] != 0 and s.pos[0].x < -1.0 and s.pos[0].z < 2.0
	t.check(s.count() == 1 and not charged, "Toslayan deliğe hücum etti")
	room.free()

## Oyuncunun hilesi durur: deliğin kıyısında bekleyip çekilen kahraman Toslayan'ı düşürür.
func test_deligin_kiyisinda_cekilen_toslayani_dusurur() -> void:
	var room := _split()
	var s := _swarm(room, 3)
	var fell := [0]
	s.removed.connect(func(_a: Vector3, _d: Dictionary, down: bool) -> void: fell[0] += int(down))
	s.spawn("ENM_003", Vector3(-6, 0, -2), 0.0, 0)
	s.awake[0] = 1
	var hero := Vector3(-1.5, 0, -2)
	for n in int(8.0 / DT):
		if s.count() > 0 and s.phase[0] == 2:
			hero = Vector3(-1.5, 0, 2.5) # Yön kilitlendi, yana çekildi.
		s.tick(DT, hero, 0.0)
	t.check(fell[0] == 1, "kıyıda çekilince Toslayan düşmedi")
	room.free()

## Toslayan arkadaşını deliğe savurmaz; oyuncunun itmesi ve çöken zemin düşürür.
func test_itme_ve_cokme_dusurur() -> void:
	var room := _split()
	var s := _swarm(room, 3)
	s.spawn("ENM_003", Vector3(-2.0, 0, -2), 0.0, 0)
	s.spawn("ENM_001", Vector3(-1.2, 0, -2), 0.0, 0)
	s.Brain._shove(s, 0, DT)
	t.check(room.is_walkable(s.pos[1]) and s.fx[1].has("sersem"), "Toslayan arkadaşını deliğe attı: %s" % s.pos[1])
	var fell := [0]
	s.removed.connect(func(_a: Vector3, _d: Dictionary, down: bool) -> void: fell[0] += int(down))
	var hen: RefCounted = (load("res://tests/bolum_tavuk.gd") as GDScript).new()
	hen.t = t
	var w: Array = hen._world("SKL_126", 1) # İten yetenek (`bosluga_iter`).
	var pushed: RefCounted = w[0]
	pushed.ground = room
	w[1].room = room
	pushed.removed.connect(func(_a: Vector3, _d: Dictionary, down: bool) -> void: fell[0] += int(down))
	hen._dummy(pushed, Vector3(-1.5, 0, -2))
	w[1].use(0, Vector3(-3, 0, -2), Vector3.RIGHT)
	for n in 60:
		pushed.tick(1.0 / 60.0, Vector3(-3, 0, -2), 0.0)
	t.check(fell[0] == 1, "itilen canavar deliğe düşmedi")
	hen._end(w)
	fell[0] = 0
	s.clear()
	s.spawn("ENM_003", Vector3(-5, 0, 0), 0.0, 0)
	var tile: Array[int] = [room.tile_at(s.pos[0])]
	t.check(not room.grid.crack(tile).is_empty(), "karo çatlamadı")
	s.fx[0]["sersem"] = {"guc": 1.0, "sure": 9.0, "left": 9.0}
	for n in int(6.0 / DT):
		room.grid.tick(DT)
		s.tick(DT, Vector3(7, 0, 4), 0.0)
	t.check(fell[0] == 1, "çöken karo canavarı düşürmedi")
	room.free()
