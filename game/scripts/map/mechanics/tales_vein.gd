extends "res://game/scripts/map/mechanics/tales_mine.gd"
## Durgun Damar'ın dokunulan hikâyeleri (GDD 16): içinde şafak kalmış buz (30) ve gece vardiyasının donmuş sofrası (31). Lamba ile posta vagonu madendeki gibidir (tales_mine.gd).
## Sofra QST_018 sürerken görevin kendi nesnesidir (quests/keepsakes.gd); görev yokken burada boş bekler, bitince tası ve buz çiçeğiyle durur.

const SOUP := "QST_018"
const HEN := "CHR_002"
const CROW := "SKL_103"
const SUN := Vector3(0, 0.55, 0.6) ## Bloktaki yarım güneş.
const SPOON := Vector3(0.15, 0.895, 0.4) ## Kıpırdayan kaşık: yirmi üçün biri, oyuncunun durduğu yanda.
const BLOOM := Vector3(0.25, 2.9, -0.1) ## Buz çiçeğinin asıldığı yer.
const POT := Vector3(0.2, 0.88, 0.05)

static var _halves: Array = [] ## [kaşıksız sofra, kaşık] ağları; bir kez ayrılır.

var dawn := {} ## {"at", "parla", "guc"}
var table := {} ## {"at", "dugum", "kasik", "hal": "soguk" | "bekler" | "icildi", "t", "cicek"}

func begin(host: RefCounted) -> void:
	t = host
	_lamps()
	_mail()
	_dawn(place(0.45, 1.0, true))
	if not t.land.main.quests.status(SOUP) == "aktif":
		_lay_table()

# --- 30: şafak ---

func _dawn(at: Vector3) -> void:
	if at == Vector3.INF:
		return
	put("safak_buzu", Transform3D(Basis.IDENTITY, at))
	t.land.room.solids.add(at + Vector3(0, 0, -0.15), 0.75)
	t.land.room.painted._light(at + SUN, 2.8, t.land.room.painted.layers.cell_of(at)) # Fener gibi ışıtır: karanlıkta görünür, ayazda ısıtır.
	dawn = {"at": at, "parla": 0.0, "guc": 0.0, "bekler": 0.0}
	t.add("OTUS" if t.land.main.class_id == HEN else "SAFAK", at + Vector3(0, 0, 1.2), func(_s: Dictionary) -> void:
		if t.land.main.class_id == HEN:
			Audio.event(CROW + "_salinir", t.land.player.position)
			_rise(1.0)
		else:
			_rise(0.45), func() -> bool: return dawn["bekler"] <= 0.0)
	t.land.main.skill_view.book.acted.connect(_heard)

## Tavuk Büyücüsü'nün ötüşü (SKL_103) de duyulur.
func _heard(what: String, at: Vector3, data: Dictionary) -> void:
	if what == "kullan" and data.get("id", "") == CROW and not dawn.is_empty() and dawn["bekler"] <= 0.0 and t.land.flat(at, dawn["at"]) < 7.0:
		_rise(1.0)

func _rise(power: float) -> void:
	dawn["guc"] = power
	dawn["parla"] = 1.0
	dawn["bekler"] = 2.0
	var at: Vector3 = dawn["at"] + SUN
	Audio.event("safak_isinir", at)
	t.tell("TALE_OTUS" if power >= 1.0 else "TALE_SAFAK")
	var s := stage()
	if s == null:
		return
	s.flash(at + Vector3(0, 0.6, 0.6), Color(1.0, 0.62, 0.28), 2.4 + 5.0 * power, 1.4 + 1.6 * power, 4.0 + 8.0 * power)
	s.sprites.burst(Sprites.PETAL, Sprites.FACE, at, 4 + int(10 * power), 1.0 + power, 1.8, 0.14, Color(1.0, 0.72, 0.36), 1.0, -0.6)
	if power >= 1.0: # Yarın bir an içeriden doğrulur: kar savrulur, ışık halka halka gider.
		s.gust(dawn["at"], 9.0, 0.8, 1.2)
		s.shaken.emit(0.06)
		for n in 3:
			s.later(0.16 * n, func() -> void: s.sprites.fly(Sprites.RING, Sprites.FLAT, dawn.get("at", at) + Vector3(0, 0.16, 0.4), Vector3.ZERO, 1.1, 0.8, 7.0 + n, Color(1.0, 0.7, 0.35, 0.6), 1.0))

# --- 31: sofra ---

func _build() -> Node3D:
	var node: Node3D = Models.build("MDL_104", ["vardiya_masasi"])
	t.land.add_child(node)
	return node

## Görev almamış ya da bitirmiş olana sofra yine de oradadır.
func _lay_table() -> void:
	var main: Node = t.land.main
	var at: Vector3 = main.get_node("Emanetler").spots._middle()
	if at == Vector3.INF or _spots.any(func(o: Vector3) -> bool: return t.land.flat(o, at) < 4.0):
		at = place(0.5, 1.2, true)
	if at == Vector3.INF:
		return
	_spots.append(at)
	var node := _build()
	node.position = at
	main.room.protect(at)
	_adopt(node, at)
	table["kendi"] = true
	if main.quests.status(SOUP) in ["hazir", "bitti"]: # Çorba içildi: tas, dönük kaşık ve tavandaki çiçek kalmıştır.
		var pot: Node3D = Models.build("MDL_104", ["corba_tasi"])
		pot.transform = Transform3D(Basis.from_scale(Vector3.ONE * 0.62), POT)
		node.add_child(pot)
		table["hal"] = "icildi"
		table["t"] = 99.0
		_stir(1.0)
		_open(1.0)
	t.add("KASIK", at + Vector3(0, 0, 1.3), func(_s: Dictionary) -> void:
		Audio.event("raf_titrer", at, -6.0)
		t.tell("TALE_KASIK_SON" if table["hal"] == "icildi" else "TALE_KASIK"), func() -> bool: return not table.is_empty())

## Sofranın ağından tek kaşığı ayırır: yirmi üçün biri kıpırdayabilsin.
func _adopt(node: Node3D, at: Vector3) -> void:
	var whole: MeshInstance3D = node.get_node("vardiya_masasi")
	if _halves.is_empty():
		_halves = split(whole.mesh, AABB(SPOON + Vector3(-0.08, -0.011, -0.12), Vector3(0.16, 0.1, 0.27)))
	whole.mesh = _halves[0]
	var spoon := MeshInstance3D.new()
	spoon.name = "Kasik"
	spoon.mesh = _halves[1]
	node.add_child(spoon)
	table = {"at": at, "dugum": node, "kasik": spoon, "hal": "soguk", "t": 0.0}

## [kutunun dışında kalan üçgenler, bütün köşeleri kutuda olanlar]; köşeler ortaktır.
static func split(mesh: Mesh, box: AABB) -> Array:
	var arrays := mesh.surface_get_arrays(0)
	var spots: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var index: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
	var lists: Array[PackedInt32Array] = [PackedInt32Array(), PackedInt32Array()]
	for n in range(0, index.size(), 3):
		var inside: bool = box.has_point(spots[index[n]]) and box.has_point(spots[index[n + 1]]) and box.has_point(spots[index[n + 2]])
		lists[int(inside)].append_array(index.slice(n, n + 3))
	var out: Array = []
	for list in lists:
		var made := ArrayMesh.new()
		if not list.is_empty():
			arrays[Mesh.ARRAY_INDEX] = list
			made.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, [], {}, mesh.surface_get_format(0) & (Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT))
			made.surface_set_material(0, mesh.surface_get_material(0))
		out.append(made)
	return out

## Kaşık kalkar, döner, ters yana bırakılır. `k`: 0..1.
func _stir(k: float) -> void:
	var lift := sin(k * PI) * 0.1
	var turn := Basis(Vector3.UP, 2.5 * smoothstep(0.1, 0.9, k)) * Basis(Vector3.BACK, 0.25 * sin(k * TAU * 3.0) * (1.0 - k))
	table["kasik"].transform = Transform3D(turn, SPOON + Vector3(0.12 * k, lift, 0.03 * k)) * Transform3D(Basis.IDENTITY, -SPOON)

func _open(k: float) -> void:
	var pose := Transform3D(Basis(Vector3.UP, 1.2 * k).scaled(Vector3.ONE * maxf(1.15 * k, 0.01)), table["at"] + BLOOM)
	if table.has("cicek"):
		t.move(table["cicek"], pose)
	else:
		table["cicek"] = put("buz_cicegi", pose, table["at"])

func _supper(delta: float) -> void:
	var before: float = table["t"]
	table["t"] += delta
	var now: float = table["t"]
	var at: Vector3 = table["at"]
	var s := stage()
	if s and now < 6.0 and t.rng.randf() < delta * 14.0: # Buhar dümdüz yükselir: burada hava kıpırdamaz.
		s.sprites.fly(Sprites.MIST, Sprites.FACE, at + POT + Vector3(t.rng.randf_range(-0.12, 0.12), 0.2, 0), Vector3(0, 1.05, 0), 1.9, 0.25, 0.7, Color(1.0, 0.94, 0.84, 0.4), 0.5)
	if now >= 0.9 and now < 2.6:
		if before < 0.9:
			Audio.event("raf_titrer", at + SPOON)
			if s:
				s.sprites.burst(Sprites.SPARK, Sprites.FACE, at + SPOON, 5, 0.6, 0.7, 0.08, GOLD, 1.0, 2.0)
		_stir((now - 0.9) / 1.7)
	elif before < 2.6 and now >= 2.6:
		_stir(1.0)
		Audio.event("buz_donar", at + SPOON)
	if now >= 2.2 and before < 5.4:
		_open(smoothstep(2.2, 5.2, now))
		if before < 2.2:
			Audio.event("durgun_nota", at + BLOOM)
	if before < 5.4 and now >= 5.4:
		if s:
			s.flash(at + BLOOM + Vector3(0, -0.4, 0.6), ICE, 2.2, 1.0, 5.0)
			s.sprites.burst(Sprites.SPARK, Sprites.FACE, at + BLOOM + Vector3(0, -0.4, 0), 10, 1.2, 1.4, 0.12, ICE, 1.0, 1.0)
		t.tell("TALE_CICEK")

func tick(delta: float) -> void:
	super(delta)
	if not dawn.is_empty():
		dawn["bekler"] = maxf(dawn["bekler"] - delta, 0.0)
		dawn["parla"] = move_toward(dawn["parla"], 0.0, delta * (0.22 if dawn["guc"] >= 1.0 else 0.4))
	var main: Node = t.land.main
	for thing: Dictionary in main.get_node("Emanetler").things: # Görevin sofrası geldi: bekleyen boş sofra yerini ona bırakır.
		if thing["id"] == SOUP and thing["node"].has_node("Parca") and (table.is_empty() or table.has("kendi")):
			if not table.is_empty():
				table["dugum"].queue_free()
			_adopt(thing["node"].get_node("Parca"), thing["at"])
			table["hal"] = "bekler"
	if table.is_empty():
		return
	if table["hal"] == "bekler" and main.quests.status(SOUP) in ["hazir", "bitti"]:
		table["hal"] = "icildi"
	if table["hal"] == "icildi" and table["t"] < 7.0:
		_supper(delta)

func draw(s: Node3D, delta: float) -> void:
	super(s, delta)
	if not dawn.is_empty() and s.seen(dawn["at"], 15.0):
		var at: Vector3 = dawn["at"] + SUN
		var glow: float = 0.3 + 0.06 * sin(t.clock * 1.3) + float(dawn["parla"]) * float(dawn["guc"]) * 0.7
		s.sprites.now(Sprites.GLOW, Sprites.FACE, at, 1.5 + 1.6 * glow, 0.0, Color(1.0, 0.58, 0.22, glow), 1.0)
		s.sprites.now(Sprites.GLOW, Sprites.FLAT, dawn["at"] + Vector3(0, 0.13, 0.7), 3.0 + 2.0 * glow, 0.0, Color(1.0, 0.55, 0.2, glow * 0.8), 1.0)
		if dawn["parla"] > 0.0:
			s.sprites.now(Sprites.RAYS, Sprites.FACE, at + Vector3(0, 0.1, 0.1), 1.6 + 3.4 * float(dawn["guc"]) * float(dawn["parla"]), 0.0, Color(1.0, 0.72, 0.36, 0.8 * float(dawn["parla"])), 1.0, t.clock * 0.15)
	if not table.is_empty() and table.has("cicek") and s.seen(table["at"], 14.0):
		s.sprites.now(Sprites.GLOW, Sprites.FACE, table["at"] + BLOOM + Vector3(0, -0.25, 0.1), 1.6, 0.0, Color(0.55, 0.85, 1.0, 0.25 + 0.06 * sin(t.clock * 1.8)), 1.0)

func clear() -> void:
	super()
	if not dawn.is_empty() and t.land.main.skill_view.book.acted.is_connected(_heard):
		t.land.main.skill_view.book.acted.disconnect(_heard)
	if table.has("kendi"):
		table["dugum"].queue_free()
	dawn = {}
	table = {}
