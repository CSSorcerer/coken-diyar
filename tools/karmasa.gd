extends SceneTree
## Karmaşa denemesi (T-F16): bütün haritalarda bütün yetenekler, ani bölge değişimi, kasaba kapısı, ölüm, kayıt/okuma, zorluk; her karede tutarlılık sınanır.
## `XDG_DATA_HOME=$(mktemp -d) KAHRAMAN=CHR_002 TOHUM=3 godot --headless --fixed-fps 60 --script tools/karmasa.gd -- [normal|kabus|cehennem] [harita başına sn] [harita...]`

const Save := preload("res://game/scripts/core/save.gd")

var main: Node
var n := 0
var maps: Array = []
var at := -1
var left := 0
var span := 1500
var tier := "normal"
var ids: Array = []
var said := {}
var rng := RandomNumberGenerator.new()
var hard := {} ## Canavar -> dokunulmaz geçen kare (en uzun).
var saves := 0
var dead := 0

func _bad(what: String) -> void:
	var key := what.split(":")[0]
	said[key] = said.get(key, 0) + 1
	if said[key] < 4:
		print("SORUN %s %s kare %d %s" % [main.map_id, main.class_id, n, what])

func _process(_delta: float) -> bool:
	if main == null:
		var args := Array(OS.get_cmdline_user_args())
		tier = args.pop_front() if not args.is_empty() else "normal"
		span = int(float(args.pop_front()) * 60) if not args.is_empty() else 1500
		maps = args
		rng.seed = int(OS.get_environment("TOHUM")) if OS.has_environment("TOHUM") else 1
		seed(rng.seed)
		(load("res://game/scripts/core/settings.gd") as GDScript).values["kalite"] = 0.0
		(load("res://game/scripts/ui/menu.gd") as GDScript).skip = true
		(load("res://tools/kahraman.gd") as GDScript).pick()
		main = (load("res://game/scenes/main.tscn") as PackedScene).instantiate()
		root.add_child(main)
		return false
	n += 1
	if n < 4:
		return false
	if n == 4:
		_begin()
	paused = false
	main.road._cues.clear()
	if main.road.act_screen._panel:
		main.road.act_screen.close()
	left -= 1
	if left <= 0:
		at += 1
		if at >= maps.size():
			print("KARMAŞA %s %s tohum %d: %d kare, %d harita, %d kayıt, %d ölüm, sorun %s" % [main.class_id, tier, rng.seed, n, maps.size(), saves, dead, str(said)])
			quit()
			return true
		left = span
		main.town.travel(maps[at])
		_exits()
	_wreak()
	_look()
	return false

func _begin() -> void:
	var db: Node = root.get_node("Db")
	if maps.is_empty():
		maps = db.all("MAP_").keys()
	main.hero.attempts = ["normal", "kabus", "cehennem"]
	main.hero.difficulty = tier
	main.Hero.Difficulty.now = tier
	main.hero.level = 30
	main.hero.points = 145
	while main.hero.points > 0 and main.hero.spend(["ceviklik", "canlilik", "enerji"][main.hero.points % 3]):
		pass
	for id: String in main.skill_view.book.skills:
		main.skill_view.book.raise(id, 3)
		if main.skill_view.book.skills[id]["tur"] == "aktif":
			ids.append(id)
	main.hero.refresh()
	_mortal()

## Çıkışa ve bütün canavarlara yol var mı?
func _exits() -> void:
	if main.town.inside:
		return
	var room: Node3D = main.room
	var seen := {room.tile_at(main.start_at): true}
	var open: Array = seen.keys()
	while not open.is_empty():
		for near: int in room.grid.neighbors(open.pop_back()):
			if not seen.has(near) and room.is_walkable(room.tile_center(near)) and not room.is_blocked(room.tile_center(near)):
				seen[near] = true
				open.append(near)
	if main.exit_at != Vector3.INF and not seen.has(room.tile_at(main.exit_at)):
		_bad("çıkışa yol yok: %s" % main.exit_at)
	var s: RefCounted = main.swarm_view.swarm
	for i: int in s.count():
		if not seen.has(room.tile_at(s.pos[i])):
			_bad("canavara yol yok: %s %s" % [s.kind[i], s.pos[i]])

func _wreak() -> void:
	var p: Node3D = main.player
	var s: RefCounted = main.swarm_view.swarm
	var book: RefCounted = main.skill_view.book
	p.health.mana = p.health.max_mana
	p.steer = Vector2.RIGHT.rotated(sin(n * 0.013) * 4.0) * (0.0 if n % 300 < 60 else 1.0)
	Input.action_release("dash")
	if rng.randf() < 0.01:
		Input.action_press("dash")
	main.arsenal_view.mouse_attack = n % 100 < 70
	if n % 12 == 0:
		book.slots[0] = ids[rng.randi() % ids.size()]
		if rng.randf() < 0.5:
			book.cooldowns.clear()
		main.skill_view.use(0)
	if n % 240 == 0 and s.count() > 0 and not main.town.inside:
		main.town._place(main.room.nearest_safe(s.pos[rng.randi() % s.count()] + Vector3(2.5, 0, 1.5)))
	if rng.randf() < 0.002:
		p.health.hp = p.health.max_hp
	if rng.randf() < 0.015:
		_odd(rng.randi() % 12, p, s)

func _odd(what: int, p: Node3D, s: RefCounted) -> void:
	match what:
		0: main.town.use_portal() # Kapıyla gider, dönerken yine buradan.
		1: main.town.enter(p.position) if not main.town.inside else main.town.leave()
		2:
			if s.count() > 0:
				s.hit(rng.randi() % s.count(), 1e7)
		3: _reload()
		4: main.load_map(main.map_id) if not main.town.inside else main.town.leave()
		5: p.health.damage(p.health.max_hp * 2.0, 0.0, true)
		6: main.inventory.drink("can", p.health, 0.4)
		7:
			for k in mini(s.count(), 12): # Toplu ölüm.
				if s.count() > 0:
					s.hit(rng.randi() % s.count(), 1e7)

		8: main.town.travel(maps[rng.randi() % maps.size()]) # Etki sürerken başka bölge.
		9: _restart()
		10:
			var kinds: Array = main.loot.base_items()
			var item: Dictionary = main.loot.make_item(["siradan", "buyulu", "nadir", "set", "benzersiz"][rng.randi() % 5], rng.randi_range(1, 60))
			item["tanimli"] = true
			if not kinds.is_empty() and rng.randf() < 0.9:
				main.inventory.add(item)
				main.inventory.equip(main.inventory.bag.size() - 1)
			elif not main.inventory.bag.is_empty():
				main.inventory.take(0)
		11:
			var worn: Array = main.inventory.equipped.keys()
			if not worn.is_empty():
				main.inventory.unequip(worn[rng.randi() % worn.size()])

## Oyun kapanıp açılır: sahne kayıttan yeniden kurulur; seviye, altın ve kuşam aynı kalmalı.
func _restart() -> void:
	main.save_game()
	var before := [main.hero.level, main.inventory.gold, main.inventory.equipped.size(), main.inventory.bag.size(), main.hero.difficulty, main.skill_view.book.ranks.size()]
	main.free()
	main = (load("res://game/scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(main)
	saves += 1
	var after := [main.hero.level, main.inventory.gold, main.inventory.equipped.size(), main.inventory.bag.size(), main.hero.difficulty, main.skill_view.book.ranks.size()]
	if before != after:
		_bad("açılışta fark: %s -> %s" % [before, after])
	_mortal()

func _mortal() -> void:
	main.player.health.died.connect(func() -> void:
		dead += 1
		(func() -> void:
			get_first_node_in_group("olum").revive()
			main.get_node("Ui/Son").visible = false
			main.town.leave()).call_deferred())

## Kaydeder, okur; seviye, altın, eşya, yetenek aynı kalmalı.
func _reload() -> void:
	saves += 1
	main.save_game()
	var back: Dictionary = Save.read()["kahraman"]
	for pair: Array in [["seviye", main.hero.level], ["altin", main.inventory.gold], ["yetenek_puani", main.hero.skill_points]]:
		if int(back[pair[0]]) != int(pair[1]):
			_bad("kayıt farkı: %s %s / %s" % [pair[0], back[pair[0]], pair[1]])
	if (back["canta"] as Array).size() != main.inventory.bag.size() or (back["yetenekler"] as Dictionary).size() != main.skill_view.book.ranks.size():
		_bad("kayıt eksik: çanta ya da yetenek")

func _look() -> void:
	var p: Node3D = main.player
	var h: RefCounted = p.health
	var s: RefCounted = main.swarm_view.swarm
	if not p.position.is_finite():
		_bad("kahraman yeri bozuk: %s" % p.position)
	if is_nan(h.hp) or is_nan(h.mana) or h.hp > h.max_hp + 0.5 or h.mana < -0.01 or h.max_hp <= 0.0:
		_bad("can ya da mana bozuk: %s/%s mana %s" % [h.hp, h.max_hp, h.mana])
	if main.inventory.gold < 0 or main.hero.xp < 0.0 or main.hero.skill_points < 0 or main.hero.points < 0:
		_bad("eksi sayı: altın %s tecrübe %s puan %s %s" % [main.inventory.gold, main.hero.xp, main.hero.skill_points, main.hero.points])
	if main.town.inside:
		return
	for i: int in s.count():
		if not s.pos[i].is_finite() or is_nan(s.hp[i]):
			_bad("canavar bozuk: %s %s can %s" % [s.kind[i], s.pos[i], s.hp[i]])
		elif main.room.outside(s.pos[i]) and s.falling[i] <= 0.0:
			_bad("harita dışında canavar: %s %s" % [s.kind[i], s.pos[i]])
		if s.hp[i] <= 0.0 and s.falling[i] <= 0.0 and not s.mind[i].has("diz"):
			s.mind[i]["_olu"] = int(s.mind[i].get("_olu", 0)) + 1
			if s.mind[i]["_olu"] == 600:
				_bad("ölmeyen ölü: %s akıl %s" % [s.kind[i], str(s.mind[i]).left(200)])
		if s.mind[i].has("dokunulmaz") and s.awake[i] == 1:
			s.mind[i]["_sert"] = int(s.mind[i].get("_sert", 0)) + 1
			if s.mind[i]["_sert"] == 900:
				_bad("sürekli dokunulmaz: %s akıl %s" % [s.kind[i], str(s.mind[i]).left(200)])
		elif s.mind[i].has("_sert"):
			s.mind[i].erase("_sert")
		if main.room.is_blocked(s.pos[i]) and s.falling[i] <= 0.0 and not s.defs[s.kind[i]].has("ucar"):
			s.mind[i]["_duvar"] = int(s.mind[i].get("_duvar", 0)) + 1
			if s.mind[i]["_duvar"] == 600:
				_bad("duvarın içinde canavar: %s %s" % [s.kind[i], s.pos[i]])
	for size: Array in [["mermi", s.shots.size(), 400], ["işaret", s.signs.size(), 200], ["ganimet", main.ground_loot.drops.size(), 600], ["düğüm", Performance.get_monitor(Performance.OBJECT_NODE_COUNT), 30000]]:
		if size[1] > size[2]:
			_bad("%s birikti: %d" % [size[0], size[1]])
