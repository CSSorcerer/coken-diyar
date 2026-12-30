extends RefCounted
## Kayıp Eşya'nın rafları (GDD 17, MAP_022): diyarın kaybettiği her şey, her birinin yanında bir fiş. Yerleşim ve parçalar data/kayip.json'dadır;
## sözler TALE_K_<ad>. Küçük şeyler olay atlasının resimleridir (Sprites), büyükler takımların parçalarıdır; şemsiye burada kurulur.

const Sprites := preload("res://game/scripts/fx/sprites.gd")
const CELLS := {"corap": Sprites.SOCK, "anahtar": Sprites.KEY, "at": Sprites.HORSE, "foto": Sprites.PHOTO, "ekmek": Sprites.BREAD, "pul": Sprites.COIN, "ip": Sprites.STRING, "cam": Sprites.GLASS, "mektup": Sprites.LETTER, "zarf": Sprites.ENVELOPE, "tuy": Sprites.FEATHER, "isilti": Sprites.GLOW, "kirinti": Sprites.SPARK, "kus": Sprites.CROW_SIT}
const PAIR := "ES"
const UMBRELLA := "semsiye"

var t: RefCounted ## tales.gd
var shelves: Array[Dictionary] = [] ## {"ad", "at", "resim": [...], "okundu", "parla"}
var _made := false

func begin(host: RefCounted) -> void:
	t = host
	var land: Node3D = t.land
	var taken: Array[Vector3] = []
	var plan: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/kayip.json"))
	for shelf: Dictionary in plan["raflar"]:
		var at := _spot(taken, float(shelf.get("en", 1.1)), shelf["ad"] == PAIR)
		if at == Vector3.INF:
			continue
		taken.append(at)
		land.keep(land.room.tile_at(at))
		for part: Array in shelf.get("parca", []):
			_lay(part, at)
		if shelf.has("engel"):
			land.room.solids.add(at, float(shelf["engel"]))
		shelves.append({"ad": shelf["ad"], "at": at, "resim": shelf.get("resim", []), "okundu": false, "parla": 0.0, "ses": shelf.get("ses", "kagit_doner")})
		t.add("K_" + String(shelf["ad"]), at + Vector3(0, 0, float(shelf.get("on", 0.6))), _read.bind(shelves[-1]))
	_stacks(plan["yigin"], taken)

## Rafların arasını dolduran yığınlar: ayrılmamış dolaplar, kasalar, çuvallar, kapalı şemsiyeler. Yolu kesmez: çevresi boş karo ister.
func _stacks(plan: Dictionary, taken: Array[Vector3]) -> void:
	var land: Node3D = t.land
	var tiles: Array = range(land.room.grid.state.size())
	var left := int(plan["sayi"])
	for turn in tiles.size():
		var tile: int = tiles.pop_at(t.rng.randi_range(0, tiles.size() - 1))
		var at: Vector3 = land.room.tile_center(tile)
		if left <= 0:
			return
		if not land.free_tile(tile) or t.road().has(at) or land.flat(at, land.main.start_at) < 4.0 or not land.room.solids.hit(at, 0.7).is_empty() or taken.any(func(o: Vector3) -> bool: return land.flat(o, at) < 2.6):
			continue
		left -= 1
		taken.append(at)
		var pile: Array = plan["obek"][left % (plan["obek"] as Array).size()]
		for part: Array in pile:
			_lay(part, at)
		land.room.solids.add(at, float(plan["engel"]))

## Raflar birbirinden uzak; çift girişe en uzak yerde bekler.
func _spot(taken: Array[Vector3], wide: float, far: bool) -> Vector3:
	var land: Node3D = t.land
	for apart: float in [6.5, 5.0, 3.8]:
		var pool: Array[Vector3] = []
		for tile: int in land.room.grid.state.size():
			var at: Vector3 = land.room.tile_center(tile)
			if land.free_tile(tile) and t._open_front(tile) and land.flat(at, land.main.start_at) > 4.5 and land.room.solids.hit(at, wide).is_empty() and taken.all(func(o: Vector3) -> bool: return land.flat(o, at) >= apart):
				pool.append(at)
		if pool.is_empty():
			continue
		if far:
			pool.sort_custom(func(a: Vector3, b: Vector3) -> bool: return a.distance_to(land.main.start_at) > b.distance_to(land.main.start_at))
			return pool[0]
		return pool[t.rng.randi_range(0, pool.size() - 1)]
	return Vector3.INF

## Satır: [parça, x, y, z, dönüş (derece), ölçek].
func _lay(part: Array, at: Vector3) -> void:
	if part[0] == UMBRELLA and not _made:
		_made = true
		t.land.room.painted.layers.define(UMBRELLA, umbrella(), _cloth(), true)
	var pose := Transform3D(Basis(Vector3.UP, deg_to_rad(part[4])).scaled(Vector3.ONE * float(part[5])), at + Vector3(part[1], part[2], part[3]))
	if part[0] == UMBRELLA:
		pose.basis = pose.basis * Basis(Vector3.RIGHT, float(part[6]) if part.size() > 6 else 0.0)
	t.lay(part[0], pose, at)
	if float(part[5]) < 0.4: # Küçültülmüş ev en yalın ağa düşmesin: maket gibi dursun.
		t.land.room.painted.layers._known(part[0])["dugum"].lod_bias = 5.0

func _cloth() -> Material:
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.roughness = 0.95
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	return mat

## Sekiz dilimli açık şemsiye: sarkan etekli, telleri koyu, ucu ve sapı ahşap.
static func umbrella() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var tip := Vector3(0, 1.18, 0)
	for k in 8:
		var a := TAU * k / 8.0
		var b := TAU * (k + 1) / 8.0
		var tone := Color("5a2630") if k % 2 else Color("6e4a34")
		var rings: Array = []
		for r: Array in [[0.0, 1.18], [0.42, 1.02], [0.74, 0.72]]:
			rings.append([Vector3(cos(a) * r[0], r[1], sin(a) * r[0]), Vector3(cos(b) * r[0], r[1], sin(b) * r[0])])
		var fold := (rings[2][0] as Vector3).lerp(rings[2][1], 0.5) * Vector3(0.93, 1.0, 0.93) + Vector3(0, 0.07, 0)
		_tri(st, tip, rings[1][1], rings[1][0], tone.lightened(0.12))
		for face: Array in [[rings[1][0], rings[1][1], fold], [rings[1][0], fold, rings[2][0]], [rings[1][1], rings[2][1], fold]]:
			_tri(st, face[0], face[1], face[2], tone if face[2] == fold else tone.darkened(0.25))
	for k in 6: # Sap.
		var a := TAU * k / 6.0
		var b := TAU * (k + 1) / 6.0
		var low := [Vector3(cos(a) * 0.025, 0.0, sin(a) * 0.025), Vector3(cos(b) * 0.025, 0.0, sin(b) * 0.025)]
		_tri(st, low[0], low[1], low[1] + Vector3(0, 1.28, 0), Color("3a2618"))
		_tri(st, low[0], low[1] + Vector3(0, 1.28, 0), low[0] + Vector3(0, 1.28, 0), Color("3a2618"))
	st.generate_normals()
	return st.commit()

static func _tri(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, tone: Color) -> void:
	for v: Vector3 in [a, b, c]:
		st.set_color(tone)
		st.set_smooth_group(-1)
		st.add_vertex(v)

func _read(_spot_: Dictionary, shelf: Dictionary) -> void:
	shelf["okundu"] = true
	shelf["parla"] = 1.0
	Audio.event(shelf["ses"], shelf["at"])
	var s: Node3D = t.land.stage()
	if s:
		s.sprites.burst(Sprites.SPARK, Sprites.FACE, shelf["at"] + Vector3(0, 0.7, 0), 5, 0.8, 0.8, 0.1, Color(1.0, 0.86, 0.5), 1.0, 0.6)
	if shelf["ad"] == PAIR:
		_pair(shelf)
	else:
		t.tell("TALE_K_" + String(shelf["ad"]))

## Çorabın eşi: bir kez, yanına bir koli bırakılır.
func _pair(shelf: Dictionary) -> void:
	var main: Node = t.land.main
	if not main.hero.journey.mark(main.hero.journey.heard, "TALE_K_ES"):
		t.tell("TALE_K_ES_SON")
		return
	t.tell("TALE_K_ES")
	var at: Vector3 = main.room.nearest_safe(shelf["at"] + Vector3(0, 0, 1.6))
	main.ground_loot.drop({"tur": "esya", "esya": main.loot.make_item("benzersiz")}, at)
	main.ground_loot.drop({"tur": "altin", "miktar": 24 * maxi(int(main.Hero.Difficulty.coin * 8.0), 1)}, at + Vector3(0.6, 0, 0.3))
	main.save_game()

func struck() -> void: # Burada saat vurmaz; kaybolmuş dakika kutusunda bir an kıpırdar.
	for shelf in shelves:
		if shelf["ad"] == "DAKIKA":
			shelf["parla"] = 1.0

func tick(delta: float) -> void:
	for shelf in shelves:
		shelf["parla"] = move_toward(shelf["parla"], 0.0, delta * 0.6)

## Küçük şeyler: [resim, x, y, z, boy, açı]. Okunmamış raf ılık ışır, okununca söner.
func draw(s: Node3D, _delta: float) -> void:
	for shelf in shelves:
		if not s.seen(shelf["at"], 15.0):
			continue
		var at: Vector3 = shelf["at"]
		var glow := (0.0 if shelf["okundu"] else 0.3 + 0.08 * sin(t.clock * 2.0 + at.x)) + float(shelf["parla"]) * 0.5
		if glow > 0.02:
			s.sprites.now(Sprites.GLOW, Sprites.FLAT, at + Vector3(0, 0.04, 0.3), 2.3, 0.0, Color(1.0, 0.8, 0.48, glow), 1.0, 0.0)
		for thing: Array in shelf["resim"]:
			s.sprites.now(CELLS[thing[0]], Sprites.FACE, at + Vector3(thing[1], float(thing[2]) + (0.02 * sin(t.clock * 1.3 + float(thing[1]) * 9.0) if thing[2] > 0.5 else 0.0), thing[3]), thing[4], 0.0, Color(1.0, 0.95, 0.86) if shelf["ad"] != PAIR or thing[0] != "corap" or thing[1] < 0.0 or t.land.main.hero.journey.heard.has("TALE_K_ES") else Color(1, 1, 1, 0.0), 0.35, thing[5])
