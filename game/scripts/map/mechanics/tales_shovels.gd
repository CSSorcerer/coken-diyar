extends RefCounted
## Kül Ocağı'nda iki kürek (GDD 16: 40): Silas'ınki ve çırağınınki. Büyüğü alınınca küçüğü yana yatar, savrulan külün altından çizilmiş bir seksek çıkar;
## son kareden sonra küçük adımlar uzaklaşır: çırak kaçmış. tales_brass.gd çağırır.
## Hazırlık: sapta bir parıltı. An: büyüğü kalkar, küçüğü devrilir. Çevre: kül savrulur. İz: seksek, adımlar, küle saplı büyük kürek. Ses: sap duvara sürter, demir taşa düşer.

const Sprites := preload("res://game/scripts/fx/sprites.gd")
const Models := preload("res://game/scripts/map/models.gd")
const Parts := preload("res://game/scripts/map/mechanics/tales_parts.gd")
const FROM := "MDL_105:sifa_kose" ## Küçük kürek şifa köşesinin duvarından ayrılır: yeni model inmez.
const BOX := AABB(Vector3(-1.09, -0.04, -0.6), Vector3(0.26, 1.02, 0.32))
const FOOT := Vector3(-0.95, 0.0, -0.36) ## Küreğin ağzı, kendi takımında.
const PART := "hikaye_kurek"
const GAME := "hikaye_seksek"
const BIG := 1.95
const SMALL := 1.2
const LEAN := Vector3(0, 0.05, 1.42) ## Duvarın önünde küreğin bastığı yer.
const BOARD := Vector3(0, 0.0, 1.95) ## Seksekin başladığı yer, duvara göre; +Z'ye uzanır.
const SQUARE := 0.42
const ROWS := [[1], [2], [3], [4, 5], [6], [7, 8]]
const RIM := 34
const DIGITS := {1: "bc", 2: "abged", 3: "abgcd", 4: "fgbc", 5: "afgcd", 6: "afgedc", 7: "abc", 8: "abcdefg"}
const SEGMENTS := {"a": [0, 0, 1, 0], "b": [1, 0, 1, 1], "c": [1, 1, 1, 2], "d": [0, 2, 1, 2], "e": [0, 1, 0, 2], "f": [0, 0, 0, 1], "g": [0, 1, 1, 1]}

var t: RefCounted ## tales.gd
var pair := {} ## {"at": duvar, "buyuk", "kucuk", "hal": "durur" | "alinir" | "bitti", "t", "tahta", "titrer", "adim": [...]}

func begin(host: RefCounted, walls: Array, taken: Array) -> void:
	t = host
	var land: Node3D = t.land
	var ways := Parts.reachable(land)
	var pool: Array = []
	for kind: String in walls:
		pool.append_array(t.props(kind).filter(func(p: Dictionary) -> bool: return _fits(p["at"], taken, ways)))
	if pool.is_empty():
		return
	var way: Array = t.road()
	pool.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return Parts.off(land, way, a["at"]) < Parts.off(land, way, b["at"])) # Yolda yürüyen görsün.
	_lean(pool[0]["at"])

## Önünde iki boş, sağlam ve varılan karo olan duvar; girişten, çıkıştan, resimlerden ve görev nesnelerinden uzak.
func _fits(at: Vector3, taken: Array, ways: Dictionary) -> bool:
	var land: Node3D = t.land
	for z: float in [2.0, 4.0]:
		var front := at + Vector3(0, 0, z)
		if not land.ground(front) or not land.free_tile(land.room.tile_at(front)) or not ways.has(land.room.tile_at(front)) or not land.room.solids.hit(front, 0.35).is_empty():
			return false
	return land.flat(at, land.main.start_at) > 7.0 and land.flat(at, land.main.exit_at) > 7.0 and Parts.clear_of(t, at + Vector3(0, 0, 2.0)) \
		and taken.all(func(o: Vector3) -> bool: return land.flat(o, at) > 4.0)

func _lean(at: Vector3) -> void:
	var layers: Node3D = t.land.room.painted.layers
	if not layers._sets.has(PART):
		layers.define(PART, Parts.split(Models.lit(FROM), BOX)[1], null, true)
		layers.define(GAME, board(), _chalk())
	for z: float in [2.0, 4.0]:
		t.land.keep(t.land.room.tile_at(at + Vector3(0, 0, z)), true)
	pair = {"at": at, "hal": "durur", "t": 0.0, "titrer": 0.0, "adim": []}
	pair["buyuk"] = t.lay(PART, _stand(0.32, BIG, 0.10), at + Vector3(0, 0, 2.0))
	pair["kucuk"] = t.lay(PART, _stand(-0.34, SMALL, -0.05), at + Vector3(0, 0, 2.0))
	t.add("KUREK", at + Vector3(0.1, 0, 2.1), func(_s: Dictionary) -> void: take(), func() -> bool: return pair["hal"] == "durur")

## `x`: duvar boyunca yeri, `size`: boyu, `tilt`: yana eğimi. Ağzı yerde, sapı duvarda.
func _stand(x: float, size: float, tilt: float) -> Transform3D:
	return _pose(pair["at"] + LEAN + Vector3(x, 0, 0), Basis(Vector3.BACK, tilt), size)

static func _pose(foot: Vector3, turn: Basis, size: float) -> Transform3D:
	return Transform3D(turn.scaled(Vector3.ONE * size), foot) * Transform3D(Basis.IDENTITY, -FOOT)

func take() -> void:
	if pair.is_empty() or pair["hal"] != "durur":
		return
	pair["hal"] = "alinir"
	pair["t"] = 0.0
	Audio.event("el_surer", pair["at"] + LEAN)
	Audio.event("yonga", pair["at"] + LEAN)
	t.tell("TALE_KUREK")

## Darbe: kürekler duvarda tıngırdar.
func blow(at: Vector3, radius: float) -> void:
	if not pair.is_empty() and pair["hal"] == "durur" and pair["titrer"] <= 0.0 and t.land.flat(at, pair["at"] + LEAN) < radius + 0.7:
		pair["titrer"] = 0.5
		Audio.event("zincir", pair["at"] + LEAN)

func tick(delta: float) -> void:
	if pair.is_empty():
		return
	if pair["titrer"] > 0.0 and pair["hal"] == "durur":
		pair["titrer"] = maxf(pair["titrer"] - delta, 0.0)
		var beat: float = 0.05 * sin(t.clock * 55.0) * pair["titrer"]
		t.move(pair["buyuk"], _stand(0.32, BIG, 0.10 + beat))
		t.move(pair["kucuk"], _stand(-0.34, SMALL, -0.05 - beat))
	if pair["hal"] == "alinir":
		_play(delta)

func _play(delta: float) -> void:
	var before: float = pair["t"]
	pair["t"] += delta
	var now: float = pair["t"]
	var s: Node3D = t.land.stage()
	var foot: Vector3 = pair["at"] + LEAN
	# Büyük kürek kalkar, sekseğin yanına küle saplanır.
	var k := smoothstep(0.0, 1.0, minf(now / 1.0, 1.0))
	var from := foot + Vector3(0.32, 0, 0)
	var to: Vector3 = pair["at"] + BOARD + Vector3(0.86, -0.12, 0.55)
	t.move(pair["buyuk"], _pose(from.lerp(to, k) + Vector3(0, sin(k * PI) * 0.55, 0), Basis(Vector3.UP, -0.7 * k) * Basis(Vector3.BACK, lerpf(0.10, -0.16, k)) * Basis(Vector3.RIGHT, 0.3 * k), BIG))
	if before < 1.0 and now >= 1.0:
		Audio.event("nine_kazar", to)
		if s:
			s.puff(to * Vector3(1, 0, 1), 4, 0.6, 0.4)
			s.shaken.emit(0.04)
	# Küçüğü dayanağını yitirir: yana yatar, bir kez seker.
	var f := clampf((now - 0.45) / 0.6, 0.0, 1.0)
	var fall := f * f * 1.5 - (0.12 * sin((now - 1.05) / 0.25 * PI) if now > 1.05 and now < 1.3 else 0.0)
	t.move(pair["kucuk"], _pose(foot + Vector3(-0.34, 0.02 + 0.05 * f, 0.06 * f), Basis(Vector3.BACK, -0.05 + fall), SMALL))
	if before < 1.05 and now >= 1.05:
		Audio.event("dis_takirdar", foot)
		Audio.event("kul_iner", foot)
		if s: # Külü kaldırır: altındaki çizgiler görünür.
			s.gust(pair["at"] + BOARD, 5.0, 0.6)
			for n in 5:
				s.puff(pair["at"] + BOARD + Vector3(0, 0, 0.55 * n), 2, 0.7, 0.4)
			s.sprites.burst(Sprites.CHIP, Sprites.TUMBLE, foot + Vector3(-0.8, 0.1, 0.2), 5, 1.4, 0.8, 0.07, Color(0.5, 0.46, 0.42), 0.0, 8.0)
		pair["tahta"] = t.lay(GAME, _drawn(0.01), pair["at"] + Vector3(0, 0, 2.0))
	if pair.has("tahta") and before < 2.3:
		t.move(pair["tahta"], _drawn(clampf((now - 1.05) / 1.1, 0.01, 1.0)))
	if before < 2.2 and now >= 2.2:
		_run_away()
	if now >= 3.8:
		pair["hal"] = "bitti"
		t.tell("TALE_SEKSEK")

func _drawn(k: float) -> Transform3D:
	return Transform3D(Basis.from_scale(Vector3(1.0, 1.0, k)), pair["at"] + BOARD + Vector3(-0.15, 0.115, 0))

## Karelerde tek ayak, çift karede iki ayak; sonra yola doğru koşar adım, boşluğa varmadan biter.
func _run_away() -> void:
	var start: Vector3 = pair["at"] + BOARD + Vector3(-0.15, 0.13, 0)
	for row in ROWS.size():
		var z := (row + 0.62) * SQUARE
		for side: float in ([-0.5, 0.5] if ROWS[row].size() == 2 else [0.0]):
			pair["adim"].append([start + Vector3(side * SQUARE, 0, z), PI])
	for n in 7:
		var at := start + Vector3(0.1 * (1 if n % 2 else -1), 0, (ROWS.size() + 0.8) * SQUARE + 0.42 * n)
		if not t.land.ground(at) or not t.land.room.solids.hit(at, 0.0).is_empty():
			return
		pair["adim"].append([at, PI])

func draw(s: Node3D) -> void:
	if pair.is_empty() or not s.seen(pair["at"] + BOARD, 13.0):
		return
	if pair["hal"] == "durur": # Çok tutulmuş sap ışır.
		s.sprites.now(Sprites.SPARK, Sprites.FACE, pair["at"] + LEAN + Vector3(0.24, 1.72, -0.2), 0.16, 0.0, Color(1.0, 0.8, 0.45, 0.35 + 0.25 * sin(t.clock * 2.1)), 1.0, 0.4)
	for step: Array in pair["adim"]:
		s.sprites.now(Sprites.SOLE, Sprites.FLAT, step[0], 0.24, 0.0, Color(0.9, 0.82, 0.7, 0.55), 0.15, step[1])

# --- Seksek ---

static func _chalk() -> Material:
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.roughness = 1.0
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	return mat

## Küle parmakla çizilmiş kareler ve rakamlar: tek ağ. Başı (0, 0), +Z'ye uzanır; rakamlar oyuncudan okunur.
static func board() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var long := ROWS.size() * SQUARE
	var rim := PackedVector2Array()
	for n in RIM: # Kül yatağı: kenarı düzensiz.
		var a := TAU * n / RIM
		var r := 1.0 + 0.07 * sin(n * 2.3) + 0.06 * sin(n * 5.1 + 1.0)
		rim.append(Vector2(cos(a) * 0.68 * r, long * 0.5 + sin(a) * long * 0.6 * r))
	for n in RIM:
		for p: Vector2 in [Vector2(0, long * 0.5), rim[n], rim[(n + 1) % RIM]]:
			_dot(st, Vector3(p.x, -0.008, p.y), Color("23242a") if n % 2 else Color("1c1d22"))
	for row in ROWS.size():
		for n in ROWS[row].size():
			var x: float = (n - ROWS[row].size() * 0.5) * SQUARE
			var z: float = row * SQUARE
			var shake := 0.012 * sin(row * 5.0 + n * 3.0)
			for edge: Array in [[0, 0, 1, 0], [1, 0, 1, 1], [1, 1, 0, 1], [0, 1, 0, 0]]:
				_line(st, Vector2(x + edge[0] * SQUARE + shake, z + edge[1] * SQUARE), Vector2(x + edge[2] * SQUARE, z + edge[3] * SQUARE + shake), 0.035)
			for key: String in DIGITS[ROWS[row][n]]:
				var d: Array = SEGMENTS[key]
				_line(st, Vector2(x + 0.16 + d[0] * 0.10, z + 0.11 + d[1] * 0.10), Vector2(x + 0.16 + d[2] * 0.10, z + 0.11 + d[3] * 0.10), 0.026)
	return st.commit()

static func _line(st: SurfaceTool, a: Vector2, b: Vector2, wide: float) -> void:
	var way := (b - a).normalized()
	var side := Vector2(-way.y, way.x) * wide * 0.5
	a -= way * wide * 0.4
	b += way * wide * 0.4
	for p: Vector2 in [a + side, b + side, b - side, a + side, b - side, a - side]:
		_dot(st, Vector3(p.x, 0.0, p.y), Color("f2ecdf"))

static func _dot(st: SurfaceTool, at: Vector3, tone: Color) -> void:
	st.set_normal(Vector3.UP)
	st.set_color(tone)
	st.add_vertex(at)
