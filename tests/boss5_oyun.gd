extends SceneTree
## Ayıklama Makinesi'nin oyun içi dövüşü, gerçek akışla: memurun taşı, 4. kattan iniş, 5. katta salon, ölüm sahnesi, merdiven, koli, 6. kat.
## XDG_DATA_HOME=$(mktemp -d) godot --headless --fixed-fps 60 --script tests/boss5_oyun.gd -- [CHR_00x] [normal|kabus|cehennem] [ağaç] [seviye]
## Bot koşar, atılır, vurur, altın şeride yürür; insan gibi 0,3 sn geç kalkar. Ölmez, aldığı hasar sayılır.

const Engine_ := preload("res://game/scripts/enemies/sorting_engine.gd")
const TREES := {"CHR_001": "teslimat", "CHR_002": "safak", "CHR_003": "kapak", "CHR_004": "kurek", "CHR_005": "saniye"}
const NEAR := ["CHR_003", "CHR_004", "CHR_005"]
const TIERS := {"normal": "0:4", "kabus": "1:4", "cehennem": "2:4"}
const LEVELS := {"normal": 26, "kabus": 42, "cehennem": 57} ## Beklenen seviye (GDD 19).
const GEAR := 2.4 ## tools/denge_dovus.gd eğiminde Normal kuşamı.
const LIMIT := 60 * 420

var main: Node
var n := 0
var who := "CHR_001"
var tier := "normal"
var tree := ""
var level := 0
var step := 0
var since := 0
var fails := 0
var seen := {}
var stages: Array = []
var at_stage := {}
var taken := {}
var worst := 0.0
var worst_by := ""
var last_hp := 0.0
var last_did := ""
var fell := 0
var dead_at := 0
var gold_since := 0
var gold_was: Array = []
var kept := {}
var worn := {} ## Sınamanın kuşamı: yerden eşya alınınca oyun onu çantadan yeniden hesaplar, salonda geri konur.

func check(ok: bool, text: String) -> void:
	if not ok:
		fails += 1
		print("  - " + text)

func _process(_delta: float) -> bool:
	if main == null:
		var args := OS.get_cmdline_user_args()
		who = args[0] if args.size() > 0 else "CHR_001"
		tier = args[1] if args.size() > 1 else "normal"
		tree = args[2] if args.size() > 2 else TREES[who]
		level = int(args[3]) if args.size() > 3 else LEVELS[tier]
		seed(5)
		OS.set_environment("KAHRAMAN", who)
		OS.set_environment("DUNYA", TIERS[tier])
		(load("res://game/scripts/core/settings.gd") as GDScript).values["kalite"] = 0.0
		(load("res://game/scripts/ui/menu.gd") as GDScript).skip = true
		(load("res://tools/kahraman.gd") as GDScript).pick()
		main = (load("res://game/scenes/main.tscn") as PackedScene).instantiate()
		root.add_child(main)
		return false
	n += 1
	if n < 4:
		return false
	return call("_step_%d" % step)

func _press(host: Node, text: String) -> void:
	for b: Button in host.find_children("*", "Button", true, false):
		if b.text == text and not b.is_queued_for_deletion():
			b.pressed.emit()
			return
	check(false, "düğme yok: " + text)

func _slay() -> void:
	var s: RefCounted = main.swarm_view.swarm
	for i in range(s.count() - 1, -1, -1):
		if i < s.count():
			s.mind[i].erase("dokunulmaz")
			s._remove(i, false)

func _stand(at: Vector3) -> void:
	main.town._place(at)
	main.town._process(0.0)

func _dress() -> void:
	main.hero.level = level
	main.hero.points = (level - 1) * 5
	for k in main.hero.points:
		main.hero.spend(["canlilik", "ceviklik", "enerji"][k % 3])
	if tier == "normal":
		var gear := {"savunma": 24.0, "silah_hasari": 6.2, "zehir_hasar": 6.5, "isik_hasar": 6.0, "ates_hasar": 4.5, "buz_hasar": 0.5, "hasar": 0.15, "can": 0.36, "yetenek_hasar": 0.11}
		for key: String in gear:
			gear[key] *= GEAR
		main.player.stats.gear = gear
	else:
		var bag: RefCounted = (load("res://tools/kusam.gd") as GDScript).bag(root.get_node("Db"), who, {"kabus": 45, "cehennem": 61}[tier])
		main.inventory.equipped = bag.equipped # Silahı da takılır: yakın dövüşenin gücü odur.
		main.inventory.changed.emit()
		main.player.stats.gear = bag.totals() # Bot puanını eşit dağıtır; koşulu tutmayan eşya da sayılır.
	worn = main.player.stats.gear
	main.hero.refresh()
	var plan: Dictionary = (load("res://tools/denge_dovus.gd") as GDScript).get_script_constant_map()
	var book: RefCounted = main.skill_view.book
	book.ranks.clear()
	main.hero.skill_points = level - 1
	for turn in 30:
		for id: String in plan["BUILDS"][tree]:
			book.learn(id)
	var ready: Array = (plan["SLOTS"][tree] as Array).filter(func(id: String) -> bool: return book.ranks.get(id, 0) > 0)
	for k in ready.size():
		book.assign(ready[k], k)
	main.player.health.mana = main.player.health.max_mana

# --- 5. kata gerçek akışla iniş ---

func _step_0() -> bool:
	main.road._cues.clear()
	main.hero.journey.kat = 4
	main.quests.depth = 4
	main.town.enter(Vector3.INF, "MAP_019")
	main.road._cues.clear()
	for id: String in ["QST_020", "QST_021", "QST_022", "QST_023", "QST_024"]:
		main.quests.state[id] = {"durum": "bitti", "sayi": 1}
	check(main.quests.offer_of("NPC_012") == "QST_030", "memur makineyi söylemiyor: " + main.quests.offer_of("NPC_012"))
	main.quests.accept("QST_030")
	main.quests.accept("QST_026")
	main.road.office._process(0.02)
	main.town.travel("MAP_020")
	check(main.road.office.screen.is_open(), "hangi kat sorulmadı")
	_press(main.road.office.screen, "%s 4   ·   %s" % [main.tr("UI_FLOOR"), main.tr("UI_OFFICE_NOTES") % 1])
	check(main.road.office.n == 4 and not main.road.office.hall.here, "4. kattan başlanmadı")
	main.road.office.order = ["SERH_BAKIM", "SERH_KATLAMA", "SERH_TAKSA", "SERH_GECIKME", "SERH_TAAHHUT", "SERH_YAK"]
	_dress()
	since = n
	step = 1
	return false

func _step_1() -> bool:
	if n == since + 4:
		_slay()
	if n < since + 8:
		return false
	_stand(main.exit_at)
	main.town.interact()
	_press(main.road.office.screen, main.tr("UI_OFFICE_DOWN") % 5)
	var office: Node = main.road.office
	check(office.n == 5 and office.hall.here and main.map_id == "MAP_020" and main.traps.land.by.has("tasnif"), "5. kat salon değil")
	var swarm: RefCounted = main.swarm_view.swarm
	check(swarm.count() == 1 and swarm.kind[0] == "BOS_005", "salonda yalnız makine olmalı")
	swarm.did.connect(func(what: String, _a: Vector3, d: Dictionary) -> void:
		if d.get("id", "") == "BOS_005":
			seen[what] = seen.get(what, 0) + 1
			last_did = what)
	swarm.boss_stage.connect(func(k: int) -> void:
		stages.append(k)
		at_stage[k] = (n - since) / 60)
	main.ground_loot.set_process(false)
	main.mouse.set_process(false)
	main.player.stats.gear = worn
	main.hero.refresh()
	main.player.health.hp = main.player.health.max_hp
	last_hp = main.player.health.hp
	since = n
	step = 2
	return false

# --- Dövüş ---

func _step_2() -> bool:
	var hero: Node3D = main.player
	var swarm: RefCounted = main.swarm_view.swarm
	var office: Node = main.road.office
	if n == since + 5:
		check(main.exit_at == Vector3.INF and office.left() == 1 and not office.cleared, "makine durmadan kat bitmiş")
	if main.player.stats.gear != worn: # Eşya olayı kuşamı çantadan yeniden hesapladı: zırhsız ölçülmesin, düşen azami can da darbe sayılmasın.
		main.player.stats.gear = worn
		main.hero.refresh()
		last_hp = 0.0
	if last_hp > hero.health.hp:
		var share: float = (last_hp - hero.health.hp) / hero.health.max_hp
		taken[stages.size() + 1] = taken.get(stages.size() + 1, 0.0) + share
		if share > worst:
			worst = share
			worst_by = last_did
	hero.health.hp = hero.health.max_hp
	last_hp = hero.health.hp
	Input.action_release("dash")
	var boss: int = swarm.boss_index()
	if boss < 0:
		dead_at = n
		main.arsenal_view.mouse_attack = false
		hero.steer = Vector2.ZERO
		step = 3
		return false
	_fight(hero, swarm, boss)
	if n - since > LIMIT:
		check(false, "%d sn'de bitmedi (can %.4f, evre %d, boss %s, kahraman %s, akıl %s, etki %s)" % [LIMIT / 60, swarm.hp[boss] / swarm.mind[boss]["tam"], swarm.phase[boss], swarm.pos[boss], hero.position, swarm.mind[boss], swarm.fx[boss]])
		return _end()
	return false

func _fight(hero: Node3D, swarm: RefCounted, boss: int) -> void:
	var book: RefCounted = main.skill_view.book
	var close: bool = who in NEAR
	var to: Vector3 = swarm.pos[boss] - hero.position
	var far := 2.2 if close else 6.0
	var way := Vector2(to.x, to.z).normalized() * (0.9 if to.length() > far else (-0.8 if to.length() < far - 2.0 and not close else 0.0))
	var dash := false
	for sign: Dictionary in swarm.signs: # Yelpazenin çizgisinden yana.
		var off: Vector3 = hero.position - sign["pos"]
		var side := Vector3.RIGHT.rotated(Vector3.UP, sign["yon"])
		if sign["tur"] == 5.0 and sign["alan"].x < 2.0 and float(sign["left"]) < float(sign["tam"]) - 0.3 and absf(off.dot(side)) < sign["alan"].x * 0.5 + 0.5 and absf(off.dot(side.cross(Vector3.UP))) < sign["alan"].y * 0.5:
			way = Vector2(side.x, side.z) * (1.0 if off.dot(side) >= 0.0 else -1.0)
	for o: Dictionary in swarm.omens:
		var off: Vector3 = hero.position - o["pos"]
		if off.length() < float(o["yari"]) + 0.4 and float(o["left"]) < 0.7:
			way = Vector2(off.x, off.z).normalized() if off.length() > 0.1 else Vector2.DOWN
			dash = float(o["left"]) < 0.2
	var gold: Array = Engine_.book(swarm)["altin"]
	if gold != gold_was:
		gold_was = gold.duplicate()
		gold_since = n
	if not gold.is_empty() and n > gold_since + 18: # Altın şeride yürür, hiç atılmaz.
		dash = false
		var best := 99.0
		for lane: int in gold:
			var gap := Engine_.middle(lane) - hero.position.x
			best = gap if absf(gap) < absf(best) else best
		if absf(best) > 1.2:
			way = Vector2(signf(best), 0)
		else:
			way.x = clampf(best, -0.4, 0.4)
	var next := hero.position + Vector3(way.x, 0, way.y) * 1.3
	if not main.room.is_solid(next) or main.room.is_blocked(next):
		way = Vector2(-hero.position.x, 1.0 - hero.position.z).normalized()
	hero.steer = way if not gold.is_empty() else way.rotated(0.4 * sin(n * 0.011))
	if dash and hero.steer != Vector2.ZERO:
		hero.face(hero.steer)
		Input.action_press("dash")
	fell += int(not main.room.is_walkable(hero.position) and not hero.is_dashing())
	main.arsenal_view.arsenal.aim = swarm.pos[boss]
	main.arsenal_view.mouse_attack = true
	if n % 36 == 0:
		book.aim = swarm.pos[boss]
		for slot in 4:
			if book.use(slot, hero.position, to.normalized()):
				break

# --- Ölüm sahnesi, merdiven, koli ---

func _step_3() -> bool:
	var office: Node = main.road.office
	var t := n - dead_at
	if t == 5:
		check(office.cleared and not (office.parcel.get("esyalar", []) as Array).is_empty(), "makine durunca kat bitmeli, koli hazır olmalı")
		check(main.exit_at == Vector3.INF and not office.at_door(), "merdiven son sahneyi beklemeli")
		check(main.hero.journey.kat == 5 and main.hero.journey.bosses.has("BOS_005"), "kayda geçmedi")
		check(main.quests.status("QST_030") == "hazir" and main.quests.status("QST_026") == "hazir", "görevler hazır değil")
		check(main.ground_loot.drops.any(func(d: Dictionary) -> bool: return str(d).contains("ITM_23")), "kendi eşyası düşmedi")
		check(main.swarm_view.swarm.omens.is_empty() and main.swarm_view.swarm.shots.is_empty(), "ölünce uyarı ve mermi kalmamalı")
	if t < 60 * 10:
		return false
	check(main.exit_at != Vector3.INF and main.exit_marker.visible and main.room.is_walkable(main.exit_at), "merdiven açılmadı")
	check(seen.get("goz_kapanir", 0) == 40 and seen.has("mektup_konur") and seen.has("makine_susar"), "ölüm sahnesi eksik: %s" % str(seen))
	check(main.swarm_view._corpses.any(func(d: Dictionary) -> bool: return d["id"] == "BOS_005" and d.has("kalsin")), "sönmüş dolap kalmadı")
	check(stages == [2, 3], "evreler: %s" % str(stages))
	for kind: String in ["yelpaze", "alan", "tasnif", "bant_akit", "cagir", "cekme", "halka"]:
		check(seen.has("hamle_" + kind), "hamle görülmedi: " + kind)
	check(seen.has("sikisti") and seen.has("serit_coker"), "sıkışma ya da çöküş yok")
	check(fell == 0, "kahraman %d kare boşlukta" % fell)
	print("MAKİNE %s %s %s sv %d: %.0f sn (evreler %s), hasar %s, en ağır darbe %%%.0f (%s)" % [who, tier, tree, level, (dead_at - since) / 60.0, str(at_stage), str(taken), worst * 100.0, worst_by])
	print("     olaylar %s" % str(seen))
	check(worst < 0.5, "tek darbe canın yarısını geçti")
	kept = office.parcel.duplicate(true)
	_stand(main.exit_at)
	main.town.interact()
	check(office.screen.is_open(), "karar ekranı açılmadı")
	_press(office.screen, main.tr("UI_OFFICE_DOWN") % 6)
	check(office.n == 6 and not office.hall.here and not main.traps.land.by.has("tasnif"), "6. kat olağan değil")
	check(main.hero.journey.emanet.size() >= kept["esyalar"].size(), "salonun kolisi postalanmadı")
	since = n
	step = 4
	return false

## 6. kattan sonra düşüş: yalnız o katın kolisi gider.
func _step_4() -> bool:
	if n < since + 5:
		return false
	main.player.health.cheat = Callable()
	main.player.health.invulnerable = 0.0
	main.player.health.damage(1e9, 0.0)
	main.player.health.damage(1e9, 0.0)
	main.get_node("Ui/Son")._retry()
	check(main.town.inside and main.road.office.waiting, "ölünce iniş bitmeli")
	check(main.hero.journey.kat == 5, "en derin kat 5 kalmalı")
	return _end()

func _end() -> bool:
	print("SONUC: %d hata" % fails)
	quit(1 if fails else 0)
	return true
