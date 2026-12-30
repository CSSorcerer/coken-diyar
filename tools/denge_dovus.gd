extends SceneTree
## Gerçek sürü, silah darbesi (blows.gd) ve yetenek koduyla dövüş benzetimi (GDD 14):
## `godot --headless --script tools/denge_dovus.gd -- [ağaç] [tekrar]`. Her basamakta her ağaç birkaç öbekle ve arenada boss'la dövüşür:
## süre, kaybedilen can oranı, sıradan canavara gereken asa vuruşu. Eşya: ganimet_sim.py'nin bölge sonu ortalaması.
## 2. ve 3. perde: ilk değişken `perde2`, `perde3` ya da `perde4` olur (`-- perde2 [ağaç] [tekrar]`); açılmamış harita taslaktan okunur.
## Kâbus ve Cehennem'in 1. perdesi: `-- [perde2-4] kabus` ya da `-- [perde2-4] cehennem [ağaç] [tekrar]`; eşya loot.gd'den atılır, her yuvada birkaç düşüşün iyisi kuşanılır.
## Oyuncu yerine kaba bir akıl oynar (vurur, dibine gelen olunca çekilir, boss gölgesinden kaçar); karşılaştırma içindir.

const STEP := 1.0 / 30.0
const LATE := { ## 2. perde: eşya 13. seviye ortalamasından büyütülür.
	10: ["MAP_012", 0.9], 12: ["MAP_002", 1.1], 14: ["MAP_013", 1.3], 15: ["MAP_014", 1.4],
}
const LATE_PACKS := {"Şapkacık": ["ENM_010", 6], "Çan": ["ENM_011", 1], "Kökayak": ["ENM_012", 2], "Güvercin": ["ENM_013", 4], "Kütük": ["ENM_014", 1], "Ödünç Ses": ["ENM_015", 2]}
const LATE3 := { ## 3. perde: eşya aynı eğimle büyür.
	16: ["MAP_016", 1.5], 17: ["MAP_003", 1.6], 18: ["MAP_017", 1.7], 19: ["MAP_018", 1.8],
}
const LATE_PACKS3 := {"Vardiyacı": ["ENM_020", 5], "Yutan": ["ENM_021", 3], "Kanarya": ["ENM_022", 2], "Vagon": ["ENM_023", 1], "At": ["ENM_024", 2], "Sarkıt": ["ENM_025", 2]}
const LATE4 := { ## 4. perde.
	20: ["MAP_004", 1.9], 22: ["MAP_006", 2.0], 23: ["MAP_005", 2.1],
}
const LATE_PACKS4 := {"Memur": ["ENM_030", 5], "Fener": ["ENM_031", 3], "Hamal": ["ENM_032", 2], "Kâtip": ["ENM_033", 3], "Cüruf": ["ENM_034", 2], "Tıkırdak": ["ENM_035", 4], "Saniye": ["ENM_036", 2]}
const HARD := { ## Zorluk -> seviye -> [harita, eşya seviyesi]. İlk satır önceki denemenin sonundan getirilenle girer.
	"kabus": {26: ["MAP_009", 27], 28: ["MAP_001", 29], 30: ["MAP_007", 31]}, "cehennem": {46: ["MAP_009", 45], 48: ["MAP_001", 47], 50: ["MAP_007", 49]},
}
const Outfit := preload("res://tools/kusam.gd")
const Difficulty := preload("res://game/scripts/core/difficulty.gd")
var hard := false
var STAGES := { ## Seviye -> bölge ve ortalama eşya.
	2: ["MAP_009", {"savunma": 2.0, "silah_hasari": 1.0}],
	4: ["MAP_009", {"savunma": 4.6, "silah_hasari": 2.5, "zehir_hasar": 1.6, "isik_hasar": 1.2, "hasar": 0.09, "can": 0.14}],
	7: ["MAP_001", {"savunma": 12.0, "silah_hasari": 3.2, "zehir_hasar": 4.0, "isik_hasar": 2.3, "ates_hasar": 1.0, "hasar": 0.13, "can": 0.2}],
	10: ["MAP_001", {"savunma": 20.0, "silah_hasari": 3.8, "zehir_hasar": 7.0, "isik_hasar": 3.4, "ates_hasar": 1.7, "buz_hasar": 1.0, "hasar": 0.18, "can": 0.27, "yetenek_hasar": 0.07}],
	13: ["MAP_007", {"savunma": 24.0, "silah_hasari": 6.2, "zehir_hasar": 6.5, "isik_hasar": 6.0, "ates_hasar": 4.5, "buz_hasar": 0.5, "hasar": 0.15, "can": 0.36, "yetenek_hasar": 0.11}],
	20: ["MAP_007", {"savunma": 38.0, "silah_hasari": 11.0, "zehir_hasar": 9.0, "isik_hasar": 9.0, "ates_hasar": 8.0, "buz_hasar": 3.0, "hasar": 0.25, "can": 0.5, "yetenek_hasar": 0.18}, 2.4],
	27: ["MAP_007", {"savunma": 52.0, "silah_hasari": 17.0, "zehir_hasar": 13.0, "isik_hasar": 13.0, "ates_hasar": 12.0, "buz_hasar": 6.0, "hasar": 0.35, "can": 0.65, "yetenek_hasar": 0.25}, 3.6],
} ## Üçüncü değer: haritanın gücü yerine geçer (2. ve 3. bölümün taslak güçleri; eşya aynı eğimle uzatıldı).
var BOSS := ["BOS_001", 13, "MAP_008"]
var PACKS := {"Tümsek": ["ENM_001", 6], "Gözcü": ["ENM_002", 4], "Toslayan": ["ENM_003", 3], "Geri Dönen": ["ENM_004", 3], "Yasçı": ["ENM_005", 1], "Güve": ["ENM_006", 5]}
const BUILDS := {
	"yalnız asa": [],
	"fener": ["SKL_019", "SKL_030", "SKL_032", "SKL_033", "SKL_020", "SKL_034", "SKL_035", "SKL_036"],
	"teslimat": ["SKL_001", "SKL_041", "SKL_042", "SKL_043", "SKL_022", "SKL_040", "SKL_045", "SKL_046"],
	"yol": ["SKL_002", "SKL_052", "SKL_051", "SKL_024", "SKL_055", "SKL_050", "SKL_053", "SKL_056"],
	"yalnız gaga asası": [],
	"safak": ["SKL_100", "SKL_102", "SKL_101", "SKL_104", "SKL_105", "SKL_106", "SKL_107", "SKL_103"],
	"kulucka": ["SKL_110", "SKL_112", "SKL_111", "SKL_115", "SKL_113", "SKL_116", "SKL_114", "SKL_117"],
	"tuy": ["SKL_120", "SKL_121", "SKL_122", "SKL_125", "SKL_123", "SKL_124", "SKL_126", "SKL_127"],
	"yalnız maşa": [],
	"soguk": ["SKL_140", "SKL_142", "SKL_141", "SKL_143", "SKL_144", "SKL_145", "SKL_146", "SKL_147"],
	"kapak": ["SKL_150", "SKL_152", "SKL_154", "SKL_151", "SKL_153", "SKL_155", "SKL_156", "SKL_157"],
	"kiler": ["SKL_160", "SKL_161", "SKL_164", "SKL_162", "SKL_163", "SKL_165", "SKL_166", "SKL_167"],
	"yalnız kürek": [],
	"kurek": ["SKL_180", "SKL_182", "SKL_181", "SKL_185", "SKL_183", "SKL_186", "SKL_184", "SKL_187"],
	"gomu": ["SKL_190", "SKL_192", "SKL_191", "SKL_193", "SKL_194", "SKL_195", "SKL_196", "SKL_197"],
	"eski": ["SKL_200", "SKL_201", "SKL_202", "SKL_204", "SKL_203", "SKL_205", "SKL_206", "SKL_207"],
	"yalnız ibre": [],
	"saniye": ["SKL_220", "SKL_222", "SKL_221", "SKL_223", "SKL_225", "SKL_224", "SKL_226", "SKL_227"],
	"zemberek": ["SKL_230", "SKL_232", "SKL_235", "SKL_231", "SKL_234", "SKL_233", "SKL_236", "SKL_237"],
	"keske": ["SKL_240", "SKL_242", "SKL_244", "SKL_245", "SKL_243", "SKL_246", "SKL_241", "SKL_247"],
}
const HEN := ["yalnız gaga asası", "safak", "kulucka", "tuy"] ## Tavuk Büyücü'nün ağaçları.
const KNIGHT := ["yalnız maşa", "soguk", "kapak", "kiler"] ## Şövalye'nin: dibine girer, çekilmez, iyileşmesi kayıptan düşer.
const GRANNY := ["yalnız kürek", "kurek", "gomu", "eski"] ## Nine'nin: Şövalye gibi dibine girer; toprağı yetenekle harcar.
const CLOCK := ["yalnız ibre", "saniye", "zemberek", "keske"] ## Saatçi'nin; borcu canından öder.
const CLOCK_NEAR := ["yalnız ibre", "saniye"] ## İbreyle dibine girer; ötekiler sarkaç asayla uzaktan kurar.
const SLOTS := { ## 20. seviyeden sonra dört yuvada duranlar (önce büyük olan denenir).
	"fener": ["SKL_033", "SKL_032", "SKL_030", "SKL_019"], "teslimat": ["SKL_043", "SKL_041", "SKL_001", "SKL_042"], "yol": ["SKL_052", "SKL_051", "SKL_002", "SKL_053"],
	"safak": ["SKL_107", "SKL_106", "SKL_104", "SKL_100"], "kulucka": ["SKL_116", "SKL_110", "SKL_113", "SKL_111"], "tuy": ["SKL_126", "SKL_123", "SKL_124", "SKL_120"],
	"soguk": ["SKL_147", "SKL_146", "SKL_141", "SKL_140"], "kapak": ["SKL_151", "SKL_154", "SKL_150", "SKL_156"], "kiler": ["SKL_160", "SKL_166", "SKL_164", "SKL_161"],
	"kurek": ["SKL_187", "SKL_186", "SKL_181", "SKL_180"], "gomu": ["SKL_196", "SKL_194", "SKL_191", "SKL_190"], "eski": ["SKL_206", "SKL_204", "SKL_203", "SKL_200"],
	"saniye": ["SKL_227", "SKL_223", "SKL_221", "SKL_220"], "zemberek": ["SKL_237", "SKL_236", "SKL_230", "SKL_234"], "keske": ["SKL_246", "SKL_243", "SKL_240", "SKL_244"],
}

var db: Node
var kit: GDScript

func _init() -> void:
	db = load("res://game/scripts/core/db.gd").new()
	db.reload()
	kit = load("res://tests/bolum_yetenek.gd")
	var args := Array(OS.get_cmdline_user_args())
	if args.size() > 0 and args[0] in ["perde2", "perde3", "perde4"]:
		_late(int((args.pop_front() as String).right(1)))
	if args.size() > 0 and HARD.has(args[0]):
		Difficulty.now = args.pop_front()
		hard = true
		STAGES = HARD[Difficulty.now] if BOSS[0] == "BOS_001" else _later_hard()
		BOSS[1] = STAGES.keys()[-1]
	var tries := int(args[1]) if args.size() > 1 else 3
	if OS.has_environment("BOSS"): # Yalnız boss satırları: BOSS=1.
		PACKS = {}
		STAGES = {BOSS[1]: STAGES.get(BOSS[1], STAGES.values()[-1])}
	print("%-17s %3s  %s" % ["ağaç", "sv", "  ".join((PACKS.keys() + ["Şampiyon", "Boss"]).map(func(k: String) -> String: return "%-12s" % k))])
	for build: String in BUILDS:
		if args.size() > 0 and args[0] != "hepsi" and args[0] != build:
			continue
		for level: int in STAGES:
			var cells := PackedStringArray()
			for pack: String in PACKS:
				cells.append(_cell(build, level, PACKS[pack], tries, 0))
			if not PACKS.is_empty():
				cells.append(_cell(build, level, [PACKS.values()[-1][0], 1], tries, 1))
			if level >= 10 and (BOSS[0] == "BOS_001" or level == BOSS[1]):
				cells.append(_cell(build, BOSS[1], [BOSS[0], 1], tries, 0))
			print("%-17s %3d  %s" % [build, level, "  ".join(cells)])
	for level: int in STAGES if not hard and not PACKS.is_empty() else {}:
		var w := _hero(level, "yalnız asa")
		var rows := PackedStringArray()
		for pack: String in PACKS:
			var hits := 0
			for k in 20:
				w["s"].clear()
				w["s"].spawn(PACKS[pack][0], Vector3(3, 0, 0), 0.0)
				while w["s"].count() > 0:
					w["blows"].strike(0, {"damage": w["arsenal"].damage(w["arsenal"].weapon("WPN_001"))})
					hits += 1
					for tick in 27: # İki vuruş arası: yanık ve zehir işler.
						if w["s"].count() > 0 and not w["s"].fx[0].is_empty():
							w["s"].Harm.tick(w["s"], 0, STEP)
			rows.append("%s %.1f" % [pack, hits / 20.0])
		w["p"].free()
		print("asa vuruşu, seviye %d (%s): %s" % [level, STAGES[level][0], ", ".join(rows)])
	quit()

## Zor denemede 2.-4. perde: `-- perde3 kabus [ağaç] [tekrar]`. Seviye GDD 19'daki aralıktan, eşya bölgenin kendi eşya seviyesinden.
func _later_hard() -> Dictionary:
	var from: int = {"kabus": 32, "cehennem": 51}[Difficulty.now] + {"BOS_002": 0, "BOS_003": 5, "BOS_004": 9 if Difficulty.now == "kabus" else 8}[BOSS[0]]
	var out := {}
	for level: int in STAGES:
		out[from + out.size()] = [STAGES[level][0], preload("res://game/scripts/items/loot.gd").level_of(db.get_data(STAGES[level][0]))]
	return out

func _late(act: int) -> void:
	var worn: Dictionary = STAGES[13][1]
	STAGES = {}
	var plan: Dictionary = {2: LATE, 3: LATE3, 4: LATE4}[act]
	for level: int in plan:
		var id: String = plan[level][0]
		if not db.has_id(id):
			db._items[id] = JSON.parse_string(FileAccess.get_file_as_string("res://data_taslak/maps/%s.json" % id))
		var gear := {}
		for key: String in worn:
			gear[key] = worn[key] * plan[level][1]
		STAGES[level] = [id, gear]
	PACKS = {2: LATE_PACKS, 3: LATE_PACKS3, 4: LATE_PACKS4}[act]
	BOSS = {2: ["BOS_002", 15, "MAP_014"], 3: ["BOS_003", 19, "MAP_018"], 4: ["BOS_004", 23, "MAP_021"]}[act]

func _cell(build: String, level: int, pack: Array, tries: int, rank: int) -> String:
	var time := 0.0
	var loss := 0.0
	for seed_ in tries:
		var out := _fight(build, level, pack, seed_, rank)
		time += out[0] / tries
		loss += out[1] / tries
	return "%5.1fsn %%%-3d  " % [time, roundi(loss * 100.0)]

func _hero(level: int, build: String) -> Dictionary:
	var s: RefCounted = load("res://game/scripts/enemies/swarm.gd").new()
	s.defs = db.all("ENM_")
	s.defs.merge(Difficulty.quicken(db.all("BOS_")))
	s.ground = kit.Yard.new()
	var rules: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/denge.json"))
	var map: Dictionary = db.get_data(STAGES[level][0])
	s.power = STAGES[level][2] if STAGES[level].size() > 2 else Difficulty.power(map)
	s.damage_power = Difficulty.damage_power(map) if STAGES[level].size() < 3 else pow(s.power, 0.66)
	s.tough = map["dayanim"]
	var who := "CHR_002" if build in HEN else ("CHR_003" if build in KNIGHT else ("CHR_004" if build in GRANNY else ("CHR_005" if build in CLOCK else "CHR_001")))
	var p: Node3D = load("res://game/scripts/player/player.gd").new()
	p.setup(db.get_data(who), 400.0)
	var h: RefCounted = load("res://game/scripts/core/hero.gd").new()
	var arsenal: RefCounted = load("res://game/scripts/weapons/arsenal.gd").new()
	h.setup(db.get_data(who), rules, arsenal.stats, p.health)
	p.stats = arsenal.stats
	arsenal.defs = db.all("WPN_")
	arsenal.swarm = s
	arsenal.give({"CHR_001": "WPN_001", "CHR_002": "WPN_010", "CHR_003": "WPN_012", "CHR_004": "WPN_014", "CHR_005": "WPN_016" if build in CLOCK_NEAR else "WPN_017"}[who])
	arsenal.stats.gear = Outfit.sums(db, who, STAGES[level][1]) if hard else STAGES[level][1]
	var blows: RefCounted = load("res://game/scripts/combat/blows.gd").new()
	blows.cfg = rules["savas"]
	blows.stats = arsenal.stats
	blows.vitals = p.health
	blows.swarm = s
	arsenal.strike = blows.strike
	h.level = level
	h.points = (level - 1) * 5
	for k in h.points:
		h.spend(["ceviklik", "canlilik", "enerji"][k % 3])
	var b: RefCounted = load("res://game/scripts/skills/skill_book.gd").new()
	for id: String in db.registry:
		if id.begins_with("SKL_") and db.registry[id]["status"] == "active" and db.get_data(id).get("sinif", "CHR_001") == who:
			b.skills[id] = db.get_data(id)
	b.hero = h
	b.gear_rules = rules["savas"]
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
			for id: String in ["SKL_022", "SKL_031", "SKL_030", "SKL_042", "SKL_051"] if who == "CHR_001" else []: # Eksik ön koşullar.
				any = (not BUILDS[build].is_empty() and b.skills[id]["agac"] == build and b.learn(id)) or any
		if not any:
			break
	if level >= 20:
		var ready: Array = SLOTS.get(build, []).filter(func(id: String) -> bool: return b.ranks.get(id, 0) > 0)
		for k in ready.size():
			b.assign(ready[k], k)
	h.refresh()
	p.health.hp = p.health.max_hp
	p.health.mana = p.health.max_mana
	return {"s": s, "p": p, "b": b, "arsenal": arsenal, "blows": blows}

func _fight(build: String, level: int, pack: Array, seed_: int, rank: int) -> Array:
	seed(seed_)
	var w := _hero(level, build)
	var s: RefCounted = w["s"]
	var p: Node3D = w["p"]
	var b: RefCounted = w["b"]
	s.rng.seed = seed_ * 31 + 5
	var boss: bool = pack[0] == BOSS[0]
	if boss:
		s.power = Difficulty.power(db.get_data(BOSS[2]))
		s.tough = db.get_data(BOSS[2])["dayanim"]
		s.damage_power = Difficulty.damage_power(db.get_data(BOSS[2]))
	for k in int(pack[1]):
		s.spawn(pack[0], Vector3(8, 0, 0) + Vector3(s.rng.randf_range(-1.5, 1.5), 0, s.rng.randf_range(-1.5, 1.5)), 0.0, 0, rank)
		s.Act2.settle(s, s.count() - 1)
		if pack[0] == "ENM_004":
			load("res://game/scripts/enemies/act1.gd").bury(s, s.count() - 1)
	if pack[0] == "ENM_005":
		for k in 4:
			s.spawn("ENM_001", Vector3(9, 0, k - 2.0), 0.0, 0)
	s.wake(0)
	var knight: bool = build in KNIGHT or build in GRANNY or build in CLOCK_NEAR
	var cold: RefCounted = null
	if knight or build in CLOCK:
		cold = load("res://game/scripts/player/resource.gd").new()
		cold.setup(p, db.get_data("CHR_004" if build in GRANNY else ("CHR_005" if build in CLOCK else "CHR_003")), s)
		b.engine.set_meta("kaynak", cold)
	var full: float = p.health.max_hp * (0.7 if knight else 1.0) # Şövalye iyileşir: ölçülsün diye tam canla durmaz.
	p.health.hp = full
	p.health.block = minf(p.stats.total("blok"), 0.5) if knight else 0.0
	var lost := 0.0
	var time := 0.0
	while time < (300.0 if boss else 60.0) and s.count() > 0 and not (boss and s.boss_index() >= 0 and s.mind[s.boss_index()].has("diz")): # 4. boss ölmez, diz çöker.
		time += STEP
		var near: Array[Vector3] = s.nearest(p.position, 7.0, 1)
		var way := Vector2.ZERO
		if not near.is_empty():
			var out: Vector3 = p.position - near[0]
			if knight:
				way = -Vector2(out.x, out.z).normalized() if out.length() > 1.9 else Vector2.ZERO
			elif out.length() < 2.0:
				way = Vector2(out.x, out.z).normalized().rotated(0.6)
			for o: Dictionary in s.omens:
				var off: Vector3 = p.position - o["pos"]
				if off.length() < float(o["yari"]) + 0.4:
					way = Vector2(off.x, off.z).normalized() if off.length() > 0.1 else Vector2(0, 1)
			for sign: Dictionary in s.signs: # Okunan satırda altın boşluğa koşar.
				if sign["tur"] == 6.0 and sign["ton"] != Color.WHITE:
					var over: Vector3 = sign["pos"] - p.position
					var side := Vector3.RIGHT.rotated(Vector3.UP, sign["yon"])
					way = Vector2(side.x, side.z) * signf(over.dot(side)) if absf(over.dot(side)) > 0.3 else Vector2.ZERO
					break
			for sign: Dictionary in s.signs: # Koniden ve vagon yolundan yana çıkar.
				var off: Vector3 = p.position - sign["pos"]
				var side := Vector3.RIGHT.rotated(Vector3.UP, sign["yon"])
				if (sign["tur"] == 8.0 and off.length() < sign["alan"].x * 0.55) or (sign["tur"] == 5.0 and absf(off.dot(side)) < sign["alan"].x * 0.5 + 0.5 and absf(off.dot(side.cross(Vector3.UP))) < sign["alan"].y * 0.5):
					way = Vector2(side.x, side.z) * (1.0 if off.dot(side) >= 0.0 else -1.0)
			for slam: Dictionary in s.slams: # Gölgeden çıkar.
				var gap: Vector3 = p.position - slam["pos"]
				if gap.length() < float(slam["radius"]) + 0.4:
					way = Vector2(gap.x, gap.z).normalized() if gap.length() > 0.1 else Vector2(0, 1)
			if fmod(time, 0.6) < STEP: # İnsan gibi: arka arkaya, tek tek.
				for slot in 4:
					if b.use(slot, p.position, -out.normalized()):
						break
		elif s.count() > 0:
			way = Vector2(s.pos[0].x - p.position.x, s.pos[0].z - p.position.z).normalized() * 0.8
		p.step(STEP, way, false)
		w["arsenal"].tick(STEP, p.position, not near.is_empty() and way == Vector2.ZERO or fmod(time, 1.0) < 0.5)
		b.tick(STEP, p.position)
		if cold:
			cold.tick(STEP)
		if knight:
			lost = maxf(lost - (p.health.hp - full), 0.0) # Yetenekle gelen can.
		var before: float = p.health.hp
		s.Harm.strike_hero(p, s, s.tick(STEP, p.position, 0.0), 0.5)
		lost += maxf(before - p.health.hp, 0.0)
		p.health.hp = full
	var ratio: float = lost / p.health.max_hp
	b.clear()
	p.free()
	return [time, ratio]
