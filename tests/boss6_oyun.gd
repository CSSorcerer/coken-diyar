extends SceneTree
## Adressiz Ev'nin (BOS_006) oyun içi dövüşü, görevin alınışından konağa dönüşe:
## XDG_DATA_HOME=$(mktemp -d) godot --headless --fixed-fps 60 --script tests/boss6_oyun.gd -- CHR_002 kabus|cehennem [ağaç]
## Bütün oyun açıktır. Bot görevi Edric'ten alır, taşla gider, bir kez düşüp geri döner; koşar, atılır, altın ışığa girer. Ev oturunca konağa
## döner, görevi teslim eder ve sokağa bir daha gider. Bot ölmez: aldığı hasar, en ağır darbe ve süre yazılır.

const House := preload("res://game/scripts/enemies/stray_house.gd")
const Outfit := preload("res://tools/kusam.gd")
const TREES := {"CHR_001": "teslimat", "CHR_002": "safak", "CHR_003": "soguk", "CHR_004": "kurek", "CHR_005": "saniye"}
const LEVELS := {"kabus": 32, "cehennem": 51} ## Parşömen Ana'yı yenen kahraman (GDD 19).
const HERE := "MAP_031"
const HUB := "MAP_011"

var main: Node
var args: PackedStringArray
var n := 0
var began := 0
var fails := 0
var seen := {}
var stages: Array = []
var at_stage := {}
var over := 0
var fell := false
var taken := 0.0
var worst := 0.0
var worst_by := ""
var by := {} ## Hamle -> giden can payı.
var last := ""
var last_hp := 0.0
var bells := [0, 0] ## [korunan, üşüyen] davet.
var house_at := Vector3.INF
var kept_hp := 0.0
var last_fall := 0
var falls := 0
var step := 0

func check(ok: bool, text: String) -> void:
	if not ok:
		fails += 1
		print("  - " + text)

func _process(_delta: float) -> bool:
	if main == null:
		args = OS.get_cmdline_user_args()
		seed(5)
		OS.set_environment("KAHRAMAN", args[0] if args.size() > 0 else "CHR_001")
		OS.set_environment("DUNYA", ("2" if args.size() > 1 and args[1] == "cehennem" else "1") + ":2")
		(load("res://game/scripts/core/settings.gd") as GDScript).values["kalite"] = 0.0
		(load("res://game/scripts/ui/menu.gd") as GDScript).skip = true
		(load("res://tools/kahraman.gd") as GDScript).pick()
		main = (load("res://game/scenes/main.tscn") as PackedScene).instantiate()
		root.add_child(main)
		return false
	n += 1
	main.road._cues.clear() # Perde kâğıdı oyunu durdurmasın.
	if n == 3:
		_dress()
		_take_quest()
	if n < 12:
		return false
	if n == 12:
		_go()
	if over == 0:
		_count_harm()
		var boss: int = main.swarm_view.swarm.boss_index()
		if boss < 0:
			check(false, "ev kayboldu")
			return _end()
		_fight(main.player, main.swarm_view.swarm, boss)
		if not fell and n - began > 60 * 8:
			_fall_and_return()
		if n - began > 60 * 400:
			check(false, "%d sn'de ölmedi (can %%%.0f, evre %s)" % [(n - began) / 60, 100.0 * main.swarm_view.swarm.hp[boss] / float(main.swarm_view.swarm.mind[boss]["tam"]), str(stages)])
			return _end()
		return false
	return _after()

func _dress() -> void:
	var tier: String = main.hero.difficulty
	var hero: RefCounted = main.hero
	hero.level = LEVELS[tier]
	hero.points = (hero.level - 1) * 5
	for k in hero.points:
		hero.spend(["ceviklik", "canlilik", "enerji"][k % 3])
	hero.spent["guc"] = 200
	var tree: String = args[2] if args.size() > 2 else TREES[main.class_id]
	var plan: Dictionary = (load("res://tools/denge_dovus.gd") as GDScript).get_script_constant_map()
	var book: RefCounted = main.skill_view.book
	book.ranks.clear()
	hero.skill_points = hero.level - 1
	for turn in 60:
		for id: String in plan["BUILDS"][tree]:
			book.learn(id)
	var ready: Array = (plan["SLOTS"][tree] as Array).filter(func(id: String) -> bool: return book.ranks.get(id, 0) > 0)
	for k in ready.size():
		book.assign(ready[k], k)
	main.inventory.equipped = Outfit.bag(root.get_node("Db"), main.class_id, main.loot.get_script().level_of(root.get_node("Db").get_data(HERE))).equipped
	main.inventory.changed.emit()
	hero.refresh()
	main.player.health.mana = main.player.health.max_mana
	main.swarm_view.swarm.did.connect(_did)
	main.swarm_view.swarm.boss_stage.connect(func(k: int) -> void:
		stages.append(k)
		at_stage[k] = (n - began) / 60)
	main.swarm_view.swarm.removed.connect(func(at: Vector3, d: Dictionary, _f: bool) -> void:
		if d["id"] == House.ID and over == 0:
			over = n
			house_at = at)

func _did(what: String, _at: Vector3, d: Dictionary) -> void:
	if d.get("id", "") in [House.ID, "ENM_045"]:
		seen[what] = seen.get(what, 0) + 1
		if d["id"] == House.ID and what.begins_with("hamle_"):
			last = what.trim_prefix("hamle_")
		if what == "davet_calar":
			bells[int(not d["korundu"])] += 1

## Edric'in yanında: görev ancak bu denemede ve Ana yenilince verilir; alınınca taş uyanır, Act II kâğıdında durur.
func _take_quest() -> void:
	main.town.enter(Vector3.INF, HUB)
	var quests: RefCounted = main.quests
	for id in ["QST_010", "QST_011", "QST_012", "QST_013", "QST_014"]: # Konağın eski işleri bitmiştir.
		quests.state[id] = {"durum": "bitti", "sayi": 1}
	var screen: Control = main.town.travel_screen
	check(quests.offer_of("NPC_005") == "QST_031" and not screen.stops(2).has(HERE), "görev verilmeli, taş uyumalı: '%s'" % quests.offer_of("NPC_005"))
	quests.tier = 0
	check(quests.offer_of("NPC_005") != "QST_031", "ilk denemede izi olmamalı")
	quests.tier = main.Hero.World.tier
	quests.accept("QST_031")

func _go() -> void:
	check(main.hero.waypoints.has(HERE) and main.town.travel_screen.stops(2).has(HERE), "görev alınınca taş uyanmalı")
	main.town.travel_screen.go(HERE)
	check(main.map_id == HERE and not main.town.inside, "sokağa varılmadı: " + main.map_id)
	var swarm: RefCounted = main.swarm_view.swarm
	check(swarm.boss_index() >= 0 and swarm.awake[swarm.boss_index()] == 0, "ev uyuyor olmalı")
	began = n
	last_hp = main.player.health.max_hp

func _count_harm() -> void:
	last_fall = 30 if not main.room.is_walkable(main.player.position) else last_fall - 1
	var health: RefCounted = main.player.health
	var blow: float = (last_hp - health.hp) / health.max_hp
	if blow > 0.0:
		if not main.room.is_walkable(main.player.position) or last_fall > 0: # Boşluğa düşüş: darbe değildir.
			falls += 1
			last_hp = health.max_hp
			health.hp = health.max_hp
			return
		taken += blow
		by[last] = by.get(last, 0.0) + blow
		if blow > worst:
			worst = blow
			worst_by = last
	health.hp = health.max_hp # Bot ölmez; aldığı hasar sayılır.
	last_hp = health.hp

## Düştü: konakta uyanır, taşla geri döner; ev bıraktığı canla bekler.
func _fall_and_return() -> void:
	fell = true
	var swarm: RefCounted = main.swarm_view.swarm
	kept_hp = swarm.hp[swarm.boss_index()]
	call_group("olum", "revive")
	check(main.town.inside, "düşen güvenli yerde uyanmalı")
	check(main.town.travel_screen._lost() == "", "sokağın durağı iki kez yazılmamalı")
	main.town.travel_screen.go(HERE)
	check(main.map_id == HERE and swarm.boss_index() >= 0 and is_equal_approx(swarm.hp[swarm.boss_index()], kept_hp), "ev bıraktığın gibi beklemeli")

func _fight(hero: Node3D, swarm: RefCounted, boss: int) -> void:
	var book: RefCounted = main.skill_view.book
	var close: bool = main.class_id in ["CHR_003", "CHR_004", "CHR_005"]
	var to: Vector3 = swarm.pos[boss] - hero.position
	var far := 2.4 if close else 6.0
	var way := Vector2(to.x, to.z).normalized() * (0.9 if to.length() > far else (-0.8 if to.length() < far - 1.6 else 0.0))
	var dash := false
	Input.action_release("dash")
	for sign: Dictionary in swarm.signs: # Nefesten ve hücum yolundan yana çıkar; insan gibi gecikir.
		if float(sign["tam"]) - float(sign["left"]) < 0.3:
			continue
		var off: Vector3 = hero.position - sign["pos"]
		var side := Vector3.RIGHT.rotated(Vector3.UP, sign["yon"])
		if (sign["tur"] == 8.0 and off.length() < sign["alan"].x * 0.55) or (sign["tur"] == 5.0 and absf(off.dot(side)) < sign["alan"].x * 0.5 + 0.6 and absf(off.dot(side.cross(Vector3.UP))) < sign["alan"].y * 0.5):
			way = Vector2(side.x, side.z) * (1.0 if off.dot(side) >= 0.0 else -1.0)
	for o: Dictionary in swarm.omens:
		var off: Vector3 = hero.position - o["pos"]
		if off.length() < float(o["yari"]) + 0.5 and float(o["left"]) < 0.7:
			way = Vector2(off.x, off.z).normalized() if off.length() > 0.1 else Vector2.DOWN
			dash = float(o["left"]) < 0.2
	var book_: Dictionary = swarm.packs.get(House.KEY, {})
	var called := false
	if not (book_.get("isik", []) as Array).is_empty() and float(book_["sahip"].get("gecen", 0.0)) > 0.35: # Davet: en yakın altın ışığa yürür, atılmaz.
		var best: Vector3 = book_["isik"][0]
		for spot: Vector3 in book_["isik"]:
			if spot.distance_to(hero.position) < best.distance_to(hero.position):
				best = spot
		called = true
		way = Vector2.ZERO
		if best.distance_to(hero.position) > 0.7:
			var next := _step_to(best, swarm.pos[boss])
			way = Vector2(next.x - hero.position.x, next.z - hero.position.z).normalized()
	if not called:
		var ahead := hero.position + Vector3(way.x, 0, way.y) * 1.4
		if not main.room.is_solid(ahead) or main.room.is_blocked(ahead): # Kıyıda: ortaya döner.
			way = Vector2(-hero.position.x, -hero.position.z).normalized()
		way = way.rotated(0.4 * sin(n * 0.011))
	hero.steer = way
	if dash and way != Vector2.ZERO:
		hero.face(way)
		Input.action_press("dash")
	main.arsenal_view.arsenal.aim = swarm.pos[boss]
	main.arsenal_view.mouse_attack = true
	if n % 36 == 0 and not called: # Işığa yürürken yetenek kullanmaz: kalkanın ardında duran yürüyemez.
		book.aim = swarm.pos[boss]
		for slot in 4:
			if book.use(slot, hero.position, to.normalized()):
				break

## Işığa düz yol evin içinden geçiyorsa çevresinden.
func _step_to(goal: Vector3, wall: Vector3) -> Vector3:
	var at: Vector3 = main.player.position
	var way := goal - at
	var t := clampf((wall - at).dot(way) / maxf(way.length_squared(), 0.01), 0.0, 1.0)
	var near := at + way * t
	if near.distance_to(wall) > 2.3 or t <= 0.0:
		return goal
	var out := near - wall
	return wall + (out.normalized() if out.length() > 0.05 else way.cross(Vector3.UP).normalized()) * 2.9

func _after() -> bool:
	main.player.steer = Vector2.ZERO
	main.arsenal_view.mouse_attack = false
	Input.action_release("dash")
	main.player.health.hp = main.player.health.max_hp
	if step == 0 and n > over + 60 * 11:
		step = 1
		_check_fight()
		main.town._place(main.exit_at)
	elif step == 1 and n > over + 60 * 12:
		step = 2
		check(main.town.near == "cikis", "yolun başında durulmalı: '%s'" % main.town.near)
		main.town.interact()
		check(main.town.inside and main.town.settlement.place == HUB, "yol konağa çıkmalı")
		check(main.quests.status("QST_031") == "hazir", "görev hazır olmalı")
		check(main.quests.turn_in("QST_031", main.hero, main.inventory, main.loot), "görev teslim edilmeli")
		main.town.travel_screen.go(HERE)
		var again: int = main.swarm_view.swarm.boss_index()
		check(again >= 0 and main.swarm_view.swarm.hp[again] == float(main.swarm_view.swarm.mind[again]["tam"]), "ev yeniden dövülebilmeli")
		check(main.room.grid.gone.is_empty(), "sokak yeniden kurulmalı")
	elif step == 2 and n > over + 60 * 13:
		return _end()
	return false

func _check_fight() -> void:
	check(stages == [2, 3], "evreler: %s" % str(stages))
	for kind: String in ["alan", "koni", "sarkit_yagmuru", "davet", "cagir", "hamle"]:
		check(seen.has("hamle_" + kind), "hamle görülmedi: " + kind)
	for what: String in ["kazik", "kiremit_duser", "kapi_acilir", "kapi_kapanir", "pencere_yanar", "davet_calar", "fener_soner", "sokak_coker", "ev_oturur", "baca_tuter"]:
		check(seen.has(what), "olay görülmedi: " + what)
	check(seen.get("pencere_altin", 0) == 3, "üç pencere de altına dönmeli")
	check(main.get_node("Olaylar").parts["deaths"].house._home != Vector3.INF and main.swarm_view._corpses.any(func(d: Dictionary) -> bool: return d["id"] == House.ID and d.has("kalsin")), "ev sokakta kalmalı")
	check(main.room.is_walkable(main.player.position), "kahraman boşlukta")
	check(main.hero.journey.bosses.has(House.ID), "yenildiği yazılmalı")
	check(main.exit_at != Vector3.INF and main.exit_at.distance_to(house_at) > 3.5 and main.room.is_walkable(main.exit_at), "yol açılmalı: %s, ev %s" % [main.exit_at, house_at])
	var own: Array = main.ground_loot.drops.filter(func(d: Dictionary) -> bool: return d["veri"]["tur"] == "esya" and root.get_node("Db").get_data(d["veri"]["esya"]["item"]).get("yalniz_boss", "") == House.ID)
	check(own.size() == 1, "evin kendi eşyası düşmeli: %d" % own.size())
	var parts: Array = by.keys().map(func(k: String) -> String: return "%s %%%d" % [k if k != "" else "-", roundi(by[k] * 100)])
	var time := (over - began) / 60.0
	check(worst <= 0.5, "tek darbe canın yarısını geçti: %.2f (%s)" % [worst, worst_by])
	print("EV %s %s %s sv%d: %.0f sn (evreler %s), alınan hasar canın %.1f katı, en ağır darbe %%%d (%s), davet %d korundu %d üşüdü, sersem %d, düşme %d" % [main.class_id, main.hero.difficulty, args[2] if args.size() > 2 else TREES[main.class_id], main.hero.level, time, str(at_stage), taken, roundi(worst * 100), worst_by, bells[0], bells[1], seen.get("sersemledi", 0), falls])
	print("     hasar: %s" % ", ".join(parts))
	var health: RefCounted = main.player.health
	var swarm: RefCounted = main.swarm_view.swarm
	var full: Array = [] # Tam değen darbe canın kaçta kaçı: bot kaçtığı için ölçemediği hamle de görünsün.
	for id: String in [House.ID, "BOS_002"]:
		var row: Array = []
		for move: Dictionary in swarm.defs[id]["hamleler"]:
			var kind: String = move.get("vurus", {}).get("tur", "fiziksel")
			var raw: float = float(swarm.defs[id]["hasar"]) * swarm.damage_power * float(move.get("hasar", 0.0))
			var hit: float = raw * (1.0 - clampf(float(health.resist.get(kind, 0.0)), -1.0, 0.75))
			hit = maxf(hit - health.armor * (1.0 if kind == "fiziksel" else 0.5), hit * 0.25)
			row.append("%s %%%d" % [move["tur"], roundi(100.0 * hit / health.max_hp)])
		full.append("%s: %s" % [id, ", ".join(row)])
	print("     can %d zırh %d; değerse %s" % [health.max_hp, health.armor, " | ".join(full)])

func _end() -> bool:
	print("SONUC: %d hata" % fails)
	quit(1 if fails else 0)
	return true
