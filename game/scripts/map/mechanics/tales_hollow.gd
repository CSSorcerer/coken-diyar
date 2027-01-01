extends RefCounted
## Kovuk'un hikâyeleri (GDD 16): yanına fener konan on ikinci ulak sonraki gelişlerde de oradadır (19; bulunuşu QST_013'tür, quests/keepsakes.gd);
## duvarda boy çizikleri: fener yaklaşınca aşağıdan yukarı parlar, en üste kahramanınki eklenir ve kalır (20).

const Sprites := preload("res://game/scripts/fx/sprites.gd")
const QUEST := "QST_013"
const MARK := "TALE_BOY" ## Kayıttaki iz: kahramanın çiziği.
const LINES := 9
const LOW := 0.5 ## En alttaki çizik ve aralığı (m, MDL_156 boy_tahtasi).
const GAP := 0.13
const TALL := {"CHR_001": 1.72, "CHR_002": 1.67, "CHR_003": 1.93, "CHR_004": 1.68, "CHR_005": 1.84} ## Kahramanın çiziği (m).
const FRONT := Vector3(0, 0, 1.2) ## Tahtanın setin önündeki yeri.
const COLD := 0.28 ## Fener uzakken çiziğin parlaklığı.

var t: RefCounted ## tales.gd
var told: Array[String] = []
var runner := Vector3.INF ## Bulunmuş ulağın yeri; yoksa INF.
var board := {}

func begin(host: RefCounted) -> void:
	t = host
	_runner()
	_board()

# --- 19: on ikinci ulak ---

func _runner() -> void:
	if t.land.main.quests.progress(QUEST) < 1:
		return
	runner = t.land.main.get_node("Emanetler").spots.find("merkez")
	if runner == Vector3.INF:
		return
	var data: Dictionary = t.land.main.quests.defs[QUEST]["nesne"]
	t.land.prop("%s:%s" % data["parca"], runner)
	t.land.prop("%s:%s" % data["sonra"], runner)
	t.land.main.room.painted.furnish([["isik", runner.x + data["isik"][0], runner.z + data["isik"][2], 0, 0.8, data["isik"][1]]])
	t.land.room.protect(runner)
	told.append("ULAK")
	t.add("ULAK", runner + Vector3(0, 0, 0.6), _sit)

func _sit(_spot: Dictionary) -> void:
	t.land.say("orman_soluk", runner)
	t.tell("TALE_ULAK")

# --- 20: boy çizikleri ---

func _board() -> void:
	var way: Array = t.road()
	var best := {}
	var cost := INF
	for kind: String in ["duvar_0", "duvar_2", "duvar_3", "duvar_1"]:
		for wall: Dictionary in t.props(kind):
			var front: Vector3 = wall["at"] + Vector3(0, 0, 2)
			if not t.land.inside(front) or not t.land.free_tile(t.land.room.tile_at(front)) or not t.land.room.solids.hit(wall["at"] + Vector3(0, 0, 1.9), 0.0).is_empty():
				continue
			var far: float = way.map(func(p: Vector3) -> float: return t.land.flat(p, front)).min()
			var price := far + (4.0 if kind != "duvar_0" else 0.0) + (30.0 if t.land.flat(front, t.land.main.start_at) < 7.0 else 0.0) # Kapısı, penceresi olan sete az konur.
			if price < cost:
				cost = price
				best = wall
	if best.is_empty():
		return
	var pose := Transform3D(Basis(Vector3.BACK, t.rng.randf_range(-0.04, 0.04)) * Basis(Vector3.RIGHT, -0.12), best["at"] + FRONT)
	t.lay("MDL_156:boy_tahtasi", pose, best["at"])
	board = {"at": best["at"] + Vector3(0, 0, 1.75), "poz": pose, "ev": best["at"], "cizik": [], "isik": [], "yazilan": [], "t": 1.0, "boy": {}}
	for n in LINES:
		var size := Vector3(0.75 - 0.1 * (n % 3), 0.8, 1.0)
		board["cizik"].append(t.lay("MDL_156:centik", pose * Transform3D(Basis.from_scale(size), Vector3(-0.24 + 0.2 * size.x, LOW + n * GAP, 0.044)), best["at"]))
		board["isik"].append(COLD)
		board["yazilan"].append(-1.0)
	told.append("BOY")
	if t.land.main.hero.journey.heard.has(MARK):
		_own()
	t.add("BOY", board["at"], _measure, func() -> bool: return (board["boy"] as Dictionary).is_empty())

func _own() -> void:
	board["boy"] = t.lay("MDL_156:centik", _own_pose(board["t"]), board["ev"])

func _own_pose(k: float) -> Transform3D:
	var size := maxf(1.15 * k, 0.02)
	return board["poz"] * Transform3D(Basis.from_scale(Vector3(size, 1.3, 1.0)), Vector3(-0.26 + 0.2 * size, TALL.get(t.land.main.class_id, 1.75), 0.046))

## Sırtını tahtaya verir; çizik soldan sağa kazınır ve bir daha silinmez.
func _measure(_spot: Dictionary) -> void:
	board["t"] = 0.0
	_own()
	t.land.main.hero.journey.mark(t.land.main.hero.journey.heard, MARK)
	t.tell(MARK)
	t.land.say("isik_tahtaya", board["at"])
	t.land.say("kovuk_gicirdar", board["at"])
	var s: Node3D = t.land.stage()
	if s:
		s.sprites.burst(Sprites.CHIP, Sprites.TUMBLE, _own_pose(0.5).origin + Vector3(0, 0, 0.1), 6, 1.2, 0.9, 0.08, Color(0.85, 0.7, 0.5), 0.0, 7.0, Vector3.BACK)
		s.flash(_own_pose(0.5).origin + Vector3(0, 0, 0.5), Color(1.0, 0.75, 0.4), 1.6, 0.8, 3.5)

func tick(delta: float) -> void:
	if board.is_empty() or not t.near_hero(board["at"], 12.0):
		return
	var gap: float = t.land.flat(board["at"], t.land.player.position)
	var lit := smoothstep(5.0, 1.8, gap) * (LINES + 1.0) # Işık yaklaştıkça çizikler aşağıdan yukarı uyanır.
	if gap < 2.6:
		t.tell("TALE_BOY_ISIK", true)
	for n in LINES:
		board["isik"][n] = move_toward(board["isik"][n], maxf(clampf(lit - n, 0.0, 1.0), COLD), delta * 2.2)
		if absf(board["isik"][n] - board["yazilan"][n]) > 0.03:
			board["yazilan"][n] = board["isik"][n]
			var item: Dictionary = board["cizik"][n]
			var g: float = board["isik"][n]
			item["renk"] = Color(g, g, g)
			item["tur"]["ak"] = false
			t.move(item, item["yer"])
	if board["t"] < 1.0:
		board["t"] = minf(board["t"] + delta / 0.7, 1.0)
		t.move(board["boy"], _own_pose(board["t"]))

func draw(s: Node3D, _delta: float) -> void:
	if board.is_empty() or not s.seen(board["at"], 13.0):
		return
	for n in LINES:
		var power: float = (board["isik"][n] - COLD) / (1.0 - COLD)
		if power > 0.05:
			s.sprites.now(Sprites.GLOW, Sprites.FACE, board["poz"] * Vector3(-0.08, LOW + n * GAP, 0.1), 0.42, 0.0, Color(1.0, 0.72, 0.35, 0.4 * power * (0.85 + 0.15 * sin(t.clock * 3.0 - n * 0.7))), 1.0, 0.0)
	if not (board["boy"] as Dictionary).is_empty():
		s.sprites.now(Sprites.GLOW, Sprites.FACE, _own_pose(1.0).origin + Vector3(0, 0, 0.1), 0.75, 0.0, Color(1.0, 0.6, 0.3, 0.45 + 0.1 * sin(t.clock * 2.0)), 1.0, 0.0)
