extends SceneTree
## Gerçek sürü ve yetenek koduyla dövüş benzetimi (GDD 14): `godot --headless --script tools/denge_dovus.gd`.
## Her seviyede, her ağaç için birkaç öbekle dövüşür: süre, kaybedilen can oranı, sıradan canavara gereken vuruş.
## Oyuncu yerine kaba bir akıl oynar (vurur, dibine gelen olunca geri çekilir); sayılar mutlak değil, karşılaştırma içindir.

const STEP := 1.0 / 30.0
const LEVELS := {1: 0.7, 6: 1.0, 12: 1.6, 18: 2.4, 24: 3.4, 30: 4.6} ## Seviye -> bölge gücü (sonraki bölümler tahmindir).
const PACKS := {"Tümsek": ["ENM_001", 6], "Gözcü": ["ENM_002", 4], "Toslayan": ["ENM_003", 3], "Geri Dönen": ["ENM_004", 3], "Yasçı": ["ENM_005", 1], "Güve": ["ENM_006", 5]}
const BUILDS := {
	"yalnız asa": [],
	"fener": ["SKL_019", "SKL_030", "SKL_032", "SKL_033", "SKL_020", "SKL_034", "SKL_035", "SKL_036"],
	"teslimat": ["SKL_001", "SKL_041", "SKL_042", "SKL_043", "SKL_022", "SKL_040", "SKL_045", "SKL_046"],
	"yol": ["SKL_002", "SKL_052", "SKL_051", "SKL_024", "SKL_055", "SKL_050", "SKL_053", "SKL_056"],
}

var db: Node
var kit: GDScript

func _init() -> void:
	db = load("res://game/scripts/core/db.gd").new()
	db.reload()
	kit = load("res://tests/bolum_yetenek.gd")
	print("%-11s %3s  %s" % ["ağaç", "sv", "  ".join(PACKS.keys().map(func(k: String) -> String: return "%-14s" % k))])
	for build: String in BUILDS:
		for level: int in LEVELS:
			var cells := PackedStringArray()
			for pack: String in PACKS:
				var time := 0.0
				var loss := 0.0
				for seed_ in 3:
					var out := _fight(build, level, PACKS[pack], seed_)
					time += out[0] / 3.0
					loss += out[1] / 3.0
				cells.append("%5.1fsn %%%-3d    " % [time, roundi(loss * 100.0)])
			print("%-11s %3d  %s" % [build, level, "  ".join(cells)])
	var a := _hero(1, "yalnız asa")
	for level: int in [1, 6, 12]:
		a = _hero(level, "yalnız asa")
		var hit: float = a["arsenal"].damage(a["arsenal"].weapon("WPN_001"))
		var rows := PackedStringArray()
		for pack: String in PACKS:
			var d: Dictionary = db.get_data(PACKS[pack][0])
			rows.append("%s %d" % [pack, ceili(float(d["can"]) * a["s"].toughness * LEVELS[level] / (hit * (1.0 - float(d["direnc"].get("fiziksel", 0.0)))))])
		print("asa vuruşu, seviye %d: %s" % [level, ", ".join(rows)])
	quit()

func _hero(level: int, build: String) -> Dictionary:
	var s: RefCounted = load("res://game/scripts/enemies/swarm.gd").new()
	s.defs = db.all("ENM_")
	s.ground = kit.Yard.new()
	s.power = LEVELS[level]
	s.toughness = JSON.parse_string(FileAccess.get_file_as_string("res://data/denge.json"))["dusman_can_carpan"]
	var p: Node3D = load("res://game/scripts/player/player.gd").new()
	p.setup(db.get_data("CHR_001"), 400.0)
	var h: RefCounted = load("res://game/scripts/core/hero.gd").new()
	var arsenal: RefCounted = load("res://game/scripts/weapons/arsenal.gd").new()
	h.setup(db.get_data("CHR_001"), JSON.parse_string(FileAccess.get_file_as_string("res://data/denge.json")), arsenal.stats, p.health)
	p.stats = arsenal.stats
	arsenal.defs = db.all("WPN_")
	arsenal.swarm = s
	arsenal.give("WPN_001")
	# Eşya tahmini: silah hasarı, zırh ve biraz can seviyeyle gelir.
	arsenal.stats.gear = {"silah_hasari": level * 0.8, "savunma": level * 0.35, "can": level * 0.02}
	h.level = level
	h.points = (level - 1) * 5
	for k in h.points:
		h.spend(["ceviklik", "canlilik", "enerji"][k % 3])
	var b: RefCounted = load("res://game/scripts/skills/skill_book.gd").new()
	for id: String in db.registry:
		if id.begins_with("SKL_") and db.registry[id]["status"] == "active":
			b.skills[id] = db.get_data(id)
	b.hero = h
	b.vitals = p.health
	b.stats = arsenal.stats
	b.swarm = s
	b.room = s.ground
	b.player = p
	h.skill_points = level - 1
	while h.skill_points > 0:
		var any := false
		for id: String in BUILDS[build]:
			any = b.learn(id) or any
		if not any:
			for id: String in ["SKL_022", "SKL_031", "SKL_030", "SKL_042", "SKL_051"]: # Eksik ön koşullar.
				any = (build != "yalnız asa" and b.skills[id]["agac"] == build and b.learn(id)) or any
		if not any:
			break
	h.refresh()
	p.health.hp = p.health.max_hp
	p.health.mana = p.health.max_mana
	return {"s": s, "p": p, "b": b, "arsenal": arsenal}

func _fight(build: String, level: int, pack: Array, seed_: int) -> Array:
	seed(seed_)
	var w := _hero(level, build)
	var s: RefCounted = w["s"]
	var p: Node3D = w["p"]
	var b: RefCounted = w["b"]
	s.rng.seed = seed_ * 31 + 5
	for k in int(pack[1]):
		s.spawn(pack[0], Vector3(8, 0, 0) + Vector3(s.rng.randf_range(-1.5, 1.5), 0, s.rng.randf_range(-1.5, 1.5)), 0.0, 0)
		if pack[0] == "ENM_004":
			load("res://game/scripts/enemies/act1.gd").bury(s, s.count() - 1)
	if pack[0] == "ENM_005":
		for k in 4:
			s.spawn("ENM_001", Vector3(9, 0, k - 2.0), 0.0, 0)
	s.wake(0)
	var lost := 0.0
	var time := 0.0
	while time < 60.0 and s.count() > 0:
		time += STEP
		var near: Array[Vector3] = s.nearest(p.position, 7.0, 1)
		var way := Vector2.ZERO
		if not near.is_empty():
			var out: Vector3 = p.position - near[0]
			if out.length() < 2.0:
				way = Vector2(out.x, out.z).normalized().rotated(0.6)
			if fmod(time, 0.6) < STEP: # İnsan gibi: arka arkaya, tek tek.
				for slot in 4:
					if b.use(slot, p.position, -out.normalized()):
						break
		elif s.count() > 0:
			way = Vector2(s.pos[0].x - p.position.x, s.pos[0].z - p.position.z).normalized() * 0.8
		p.step(STEP, way, false)
		w["arsenal"].tick(STEP, p.position, not near.is_empty() and way == Vector2.ZERO or fmod(time, 1.0) < 0.5)
		b.tick(STEP, p.position)
		var before: float = p.health.hp
		s.Harm.strike_hero(p, s, s.tick(STEP, p.position, 0.0), 0.5)
		lost += maxf(before - p.health.hp, 0.0)
		p.health.hp = p.health.max_hp
	var ratio: float = lost / p.health.max_hp
	b.clear()
	p.free()
	return [time, ratio]
