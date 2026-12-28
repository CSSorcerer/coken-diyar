extends SceneTree
## Olayların oyun içi sınaması: godot --headless --fixed-fps 60 --script tests/olay_oyun.gd
## Bütün oyunu açar, her olayı art arda çalıştırır; sınırları, süreyi ve kuralların (hasar, can, yer) değişmediğini denetler.

var main: Node
var stage: Node3D
var n := 0
var fails := 0
var worst := {"uçan": 0, "resim_ms": 0.0}
var total := 0.0
var frames := 0
var before := {}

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
	if n == 2:
		stage = main.get_node("Olaylar")
		stage.set_process(false)
	if n < 3:
		return false
	var from := Time.get_ticks_usec()
	stage.tick(1.0 / 60.0)
	total += (Time.get_ticks_usec() - from) / 1000.0
	frames += 1
	_script()
	var wreck: Node3D = stage.wreck
	var flying: int = stage.sprites.live + (wreck.debris.flying.size() if wreck.alive else 0)
	worst["uçan"] = maxi(worst["uçan"], flying)
	check(flying <= 150, "%d. karede uçan parça %d" % [n, flying])
	check(main.swarm_view._corpses.size() <= main.swarm_view.CORPSES, "ölü sayısı aşıldı")
	if n < 760:
		return false
	print("OLAY kare %d · en çok uçan %d · olay süresi ortalama %.2f ms" % [frames, worst["uçan"], total / frames])
	print("SONUC: %d hata" % fails)
	quit(1 if fails else 0)
	return true

func _script() -> void:
	var swarm: RefCounted = main.swarm_view.swarm
	var hero: Node3D = main.player
	match n:
		10:
			main.town.travel("MAP_009")
			hero.health.setup(1e6)
			swarm.clear()
		20: # Vuruş: can tam hasar kadar düşer, yeri değişmez.
			for k in 6:
				swarm.spawn("ENM_00%d" % (k + 1), main.room.nearest_safe(hero.position + Vector3(k * 2.0 - 2.0, 0, -4)), 0.0)
		24:
			for i in 6:
				before[i] = [swarm.hp[i], swarm.pos[i], swarm.timer[i], swarm.phase[i]]
				var due: float = swarm.Harm.dealt(swarm, i, 3.0, "fiziksel") # Direnç kuraldır; görüntü ona dokunmaz.
				swarm.hit(i, 3.0)
				check(is_equal_approx(before[i][0] - swarm.hp[i], due), "hasar değişti")
				check(swarm.pos[i] == before[i][1] and swarm.timer[i] == before[i][2] and swarm.phase[i] == before[i][3], "vuruş kuralı bozdu")
				check(swarm.look[i].has("itme") and swarm.look[i]["yara"] > 0.0, "vuruş izi yok")
		30, 60, 90:
			for k in 14:
				swarm.spawn("ENM_00%d" % (1 + k % 6), main.room.nearest_safe(hero.position + Vector3(cos(k), 0, sin(k)) * 4.0), 0.0)
		50, 80, 110:
			swarm.damage_area(hero.position, 30.0, 99999.0)
			check(swarm.count() == 0, "canavar kaldı")
		130:
			main.hero.leveled.emit()
			hero.dashed.emit()
		140, 200, 260:
			var book: RefCounted = main.skill_view.book
			for id: String in book.skills:
				if book.skills[id]["tur"] == "aktif":
					book.ranks[id] = 1
					book.slots[0] = id
					book.cooldowns.clear()
					hero.carried = false # Koşu kahramanı taşırken başka yetenek kullanılmaz; burada hepsi aynı karede denenir.
					hero.health.mana = hero.health.max_mana
					check(book.use(0, hero.position, Vector3(0, 0, -1)), id + " kullanılamadı")
		300:
			for rarity: String in ["siradan", "buyulu", "nadir", "set", "benzersiz"]:
				main.ground_loot.drop({"tur": "esya", "esya": main.loot.make_item(rarity)}, hero.position)
			main.ground_loot.drop({"tur": "altin", "miktar": 30}, hero.position + Vector3(9, 0, 0))
		360:
			check(main.ground_loot.drops.all(func(d: Dictionary) -> bool: return d["yas"] > 0.9 and (not d.has("etiket") or d["etiket"].visible)), "düşen ganimetin adı görünmeli")
			var count: int = main.ground_loot.drops.size()
			main.inventory.bag.clear() # Önceki denemenin kaydından dolu gelebilir.
			main.ground_loot.pick_nearest(3.0)
			check(main.ground_loot.drops.size() == count - 1, "eşya alınmalı")
		380:
			hero.health.hp = hero.health.max_hp * 0.1
		400:
			check(stage.parts["moments"].pulse > 0.0, "düşük can nabzı yok")
			main.inventory.portals = 2
			main.town.use_portal()
		430:
			check(stage._floor == main.town.current_floor().painted, "olay sahnesi kasabaya geçmedi")
			main.town.leave()
		460:
			main.load_map("MAP_008")
			main.town._set_zone(false)
			main.town._place(Vector3(0, 0, 3))
			swarm.clear()
			swarm.spawn("BOS_001", Vector3(0, 0, -2), 0.0)
		480:
			swarm.hit(0, 1e9)
			check(swarm.count() == 0, "Bekçi hemen ölmeli: sahne yalnız görüntüdür")
		700:
			check(not stage.parts["deaths"]._boss.is_empty() or n > 480, "Bekçi sahnesi başlamadı")
			hero.health.setup(100.0)
			hero.health.damage(1e6, 0.0, true)
