extends SceneTree
## Parşömen Ana'nın oyun içi dövüşü, baştan ölümüne: godot --headless --fixed-fps 60 --script tests/boss2_oyun.gd
## Bütün oyun açıktır (olay sahnesi, ses, yıkım); bot koşar, atılır, asa ve yeteneklerle vurur. Harita taslaktan okunur.

const Lend := preload("res://tools/vitrin_perde2.gd")

var main: Node
var n := 0
var fails := 0
var seen := {}
var stages: Array = []
var ended := 0
var taken := 0.0
var last_hp := 0.0
var worst := 0.0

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
		Lend.lend("MAP_014")
		main.load_map("MAP_014")
		main.town.return_at = Vector3.INF
		main.town._set_zone(false)
		main.town._place(Vector3(0, 0, 5))
		swarm.did.connect(func(what: String, _a: Vector3, _d: Dictionary) -> void: seen[what] = seen.get(what, 0) + 1)
		swarm.boss_stage.connect(func(k: int) -> void: stages.append(k))
		swarm.removed.connect(func(_a: Vector3, d: Dictionary, _f: bool) -> void: ended = n if d["id"] == "BOS_002" else ended)
		main.hero.level = 15
		main.hero.points = 70
		for k in 70:
			main.hero.spend(["canlilik", "ceviklik", "enerji"][k % 3])
		main.player.stats.gear = {"savunma": 32.0, "silah_hasari": 8.5, "zehir_hasar": 9.0, "isik_hasar": 8.0, "ates_hasar": 6.0, "hasar": 0.2, "can": 0.5}
		main.hero.refresh()
		# Dürüst kurulum: 15. seviyenin 14 yetenek puanı tek ağaca; mana kendi hızında dolar.
		var tree: String = OS.get_cmdline_user_args()[0] if not OS.get_cmdline_user_args().is_empty() else "teslimat"
		var plan: Array = (load("res://tools/denge_dovus.gd") as GDScript).get_script_constant_map()["BUILDS"][tree]
		book.ranks.clear()
		main.hero.skill_points = 14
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
	worst = maxf(worst, main.swarm_view.swarm.clouds.size())
	if n > 60 * 420:
		check(false, "boss %d sn'de ölmedi (can %.0f)" % [n / 60, swarm.hp[boss] if boss >= 0 else 0.0])
	elif ended == 0 or n < ended + 60 * 11:
		return false
	check(stages == [2, 3], "evreler: %s" % str(stages))
	for kind: String in ["yelpaze", "alan", "spor_bulutu", "cagir", "oku", "kok_vur", "cekme"]:
		check(seen.has("hamle_" + kind), "hamle görülmedi: " + kind)
	check(not main.get_node("Olaylar").parts["deaths"].vellum.active(), "ölüm sahnesi bitmedi")
	check(main.swarm_view._corpses.any(func(d: Dictionary) -> bool: return d.has("kalsin")), "kapalı kitap arenada kalmalı")
	check(main.room.is_walkable(hero.position), "kahraman boşlukta")
	print("     ana nerede: %s" % [main.swarm_view._corpses.map(func(d: Dictionary) -> Array: return [d["id"], d["at"], main.room.is_walkable(d["at"]), d.get("yas", 0.0)])])
	print("ANA: %.0f sn sürdü, alınan hasar canın %.1f katı, yerde %d ganimet, olaylar %s" % [ended / 60.0, taken / hero.health.max_hp, main.ground_loot.drops.size(), str(seen)])
	print("SONUC: %d hata" % fails)
	quit(1 if fails else 0)
	return true
