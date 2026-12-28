extends SceneTree
## Aşağıdaki Ustabaşı'nın oyun içi dövüşü, baştan ölümüne: godot --headless --fixed-fps 60 --script tests/boss3_oyun.gd -- [ağaç]
## Bütün oyun açıktır (olay sahnesi, ses, yıkım); bot koşar, atılır, asa ve yeteneklerle vurur. Harita taslaktan okunur.

const Lend := preload("res://tools/vitrin_perde3.gd")

var main: Node
var n := 0
var tree := "" ## Denenen yetenek ağacı.
var fails := 0
var seen := {}
var stages: Array = []
var ended := 0
var taken := 0.0
var last_hp := 0.0
var wet := 0
var dazed := 0
var lit := -1 ## 2. evrede yanık kalan lamba.

func check(ok: bool, text: String) -> void:
	if not ok:
		fails += 1
		print("  - " + text)

func _process(_delta: float) -> bool:
	if main == null:
		seed(5)
		(load("res://game/scripts/core/settings.gd") as GDScript).values["kalite"] = 0.0
		(load("res://game/scripts/ui/menu.gd") as GDScript).skip = true
		main = (load("res://game/scenes/main.tscn") as PackedScene).instantiate()
		root.add_child(main)
		return false
	n += 1
	var hero: Node3D = main.player
	var swarm: RefCounted = main.swarm_view.swarm
	var book: RefCounted = main.skill_view.book
	if n == 3:
		Lend.lend("MAP_018")
		Lend.stand_in(swarm.defs)
		main.load_map("MAP_018")
		main.town.return_at = Vector3.INF
		main.town._set_zone(false)
		main.town._place(Vector3(0, 0, 5))
		swarm.did.connect(func(what: String, _a: Vector3, _d: Dictionary) -> void: seen[what] = seen.get(what, 0) + 1)
		swarm.boss_stage.connect(func(k: int) -> void: stages.append(k))
		swarm.removed.connect(func(_a: Vector3, d: Dictionary, _f: bool) -> void: ended = n if d["id"] == "BOS_003" else ended)
		main.hero.level = 19
		main.hero.points = 90
		for k in 90:
			main.hero.spend(["canlilik", "ceviklik", "enerji"][k % 3])
		main.player.stats.gear = {"savunma": 43.0, "silah_hasari": 11.0, "zehir_hasar": 11.7, "isik_hasar": 10.8, "ates_hasar": 8.1, "buz_hasar": 0.9, "hasar": 0.27, "can": 0.65, "yetenek_hasar": 0.2}
		main.hero.refresh()
		# Dürüst kurulum: 19. seviyenin 18 yetenek puanı tek ağaca; mana kendi hızında dolar.
		tree = OS.get_cmdline_user_args()[0] if not OS.get_cmdline_user_args().is_empty() else "teslimat"
		var plan: Array = (load("res://tools/denge_dovus.gd") as GDScript).get_script_constant_map()["BUILDS"][tree]
		book.ranks.clear()
		main.hero.skill_points = 18
		for turn in 20:
			for id: String in plan:
				book.learn(id)
		main.player.health.mana = main.player.health.max_mana
	if n < 5:
		return false
	hero.health.hp = maxf(hero.health.hp, 1.0)
	if last_hp > hero.health.hp:
		taken += last_hp - hero.health.hp
	hero.health.hp = hero.health.max_hp # Bot ölmez; aldığı hasar sayılır.
	last_hp = hero.health.hp
	var boss: int = swarm.boss_index()
	if boss >= 0:
		var to: Vector3 = swarm.pos[boss] - hero.position
		var way := Vector2(to.x, to.z).normalized() * (0.8 if to.length() > 6.0 else (-0.8 if to.length() < 4.0 else 0.0))
		for o: Dictionary in swarm.omens:
			var off: Vector3 = hero.position - o["pos"]
			if off.length() < float(o["yari"]) + 0.5:
				way = Vector2(off.x, off.z).normalized() if off.length() > 0.1 else Vector2.DOWN
		for sign: Dictionary in swarm.signs: # Koniden ve vagon yolundan yana çıkar.
			var off: Vector3 = hero.position - sign["pos"]
			var side := Vector3.RIGHT.rotated(Vector3.UP, sign["yon"])
			if (sign["tur"] == 8.0 and off.length() < sign["alan"].x * 0.55) or (sign["tur"] == 5.0 and absf(off.dot(side)) < sign["alan"].x * 0.5 + 0.6 and absf(off.dot(side.cross(Vector3.UP))) < sign["alan"].y * 0.5):
				way = Vector2(side.x, side.z) * (1.0 if off.dot(side) >= 0.0 else -1.0)
		if not main.room.is_solid(hero.position + Vector3(way.x, 0, way.y) * 1.6): # Kırık buza yürümez: ortaya döner.
			way = Vector2(-hero.position.x, -hero.position.z).normalized()
		hero.steer = way.rotated(0.5 * sin(n * 0.01))
		main.arsenal_view.arsenal.aim = swarm.pos[boss]
		main.arsenal_view.mouse_attack = true
		if n % 36 == 0:
			book.aim = swarm.pos[boss]
			for slot in 4:
				if book.use(slot, hero.position, to.normalized()):
					break
	elif ended == 0:
		check(false, "boss kayboldu")
		ended = n
	wet += int(not main.room.is_walkable(hero.position))
	dazed += int(boss >= 0 and swarm.fx[boss].has("sersem"))
	if stages.size() == 1 and boss >= 0 and lit < 0 and swarm.mind[boss].has("gecis") == false:
		lit = main.room.painted.lanterns.filter(func(l: Dictionary) -> bool: return l["acik"]).size()
	if n > 60 * 420:
		check(false, "boss %d sn'de ölmedi (can %.0f)" % [n / 60, swarm.hp[boss] if boss >= 0 else 0.0])
	elif ended == 0 or n < ended + 60 * 9:
		return false
	check(stages == [2, 3], "evreler: %s" % str(stages))
	for kind: String in ["alan", "koni", "vagon", "cagir", "sarkit_yagmuru", "hamle"]:
		check(seen.has("hamle_" + kind), "hamle görülmedi: " + kind)
	check(not main.get_node("Olaylar").parts["deaths"].foreman.active(), "ölüm sahnesi bitmedi")
	check(main.swarm_view._corpses.any(func(d: Dictionary) -> bool: return d.has("kalsin")), "boş asansör kafesi arenada kalmalı")
	check(main.room.is_walkable(hero.position), "kahraman boşlukta")
	check(lit == 3, "2. evrede 3 lamba kalmalı: %d" % lit)
	print("     suda %d kare, boss sersem %d kare" % [wet, dazed])
	print("     usta nerede: %s" % [main.swarm_view._corpses.map(func(d: Dictionary) -> Array: return [d["id"], d["at"], main.room.is_walkable(d["at"]), d.get("yas", 0.0)])])
	print("USTA %s: %.0f sn sürdü, alınan hasar canın %.1f katı, yerde %d ganimet, olaylar %s" % [tree, ended / 60.0, taken / hero.health.max_hp, main.ground_loot.drops.size(), str(seen)])
	print("SONUC: %d hata" % fails)
	quit(1 if fails else 0)
	return true
