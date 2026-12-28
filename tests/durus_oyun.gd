extends SceneTree
## Zamanın durması gerçek sahnede (GDD 17, `durus`): godot --headless --fixed-fps 60 --script tests/durus_oyun.gd
## Saat Kulesi'nde canavar, mermi, köz, uyarı, inmemiş darbe, düşen karo ve tuzak iki saniye olduğu yerde kalır; bitince hepsi kaldığı yerden sürer. Ulak bu arada yürür.
## Sonra duruşun ortasında köye dönülür: hiçbir şey donuk kalmamalıdır.

var main: Node
var n := 0
var fails := 0
var before := {}
var hits := 0

func check(ok: bool, text: String) -> void:
	if not ok:
		fails += 1
		print("  - " + text)

## Durması gereken her şeyin o anki hâli.
func _state() -> Dictionary:
	var s: RefCounted = main.swarm_view.swarm
	var tiles: Array = []
	for t: int in main.room.grid.state.size():
		tiles.append([main.room.grid.state[t], main.room.grid.time_left[t]])
	return {"yer": s.pos.duplicate(), "can": s.hp.duplicate(), "akil": s.mind.map(func(m: Dictionary) -> String: return str(m.get("hal_sn", 0.0)) + str(m.get("nisan", 0.0)) + str(m.get("klip_sn", 0.0))),
		"mermi": s.shots.map(func(x: Dictionary) -> Array: return [x["pos"], x["left"]]), "uyari": s.signs.map(func(x: Dictionary) -> float: return x["left"]), "darbe": s.omens.map(func(x: Dictionary) -> float: return x["left"]),
		"koz": s.packs.get(-7, {"koz": []})["koz"].map(func(x: Dictionary) -> float: return x["left"]), "saat": s.packs.get(-7, {}).get("saat", 0.0), "dusen": Array(s.falling), "karo": tiles,
		"etki": s.fx.map(func(x: Dictionary) -> String: return str(x)), "tuzak": main.traps.list.map(func(x: Dictionary) -> String: return str(x.get("time", 0.0)))}

func _process(_delta: float) -> bool:
	if main == null:
		seed(4)
		(load("res://game/scripts/core/settings.gd") as GDScript).values["kalite"] = 0.0
		(load("res://game/scripts/ui/menu.gd") as GDScript).skip = true
		main = (load("res://game/scenes/main.tscn") as PackedScene).instantiate()
		root.add_child(main)
		return false
	n += 1
	if n < 4:
		return false
	var s: RefCounted = main.swarm_view.swarm
	var halt: RefCounted = main.traps.land.by.get("durus")
	main.player.health.setup(1e6)
	if n == 4:
		main.load_map("MAP_005")
		main.town.return_at = Vector3.INF
		main.town._set_zone(false)
		main.town._place(main.start_at)
		check(main.exit_at == Vector3.INF or root.get_node("Db").has_id("MAP_021"), "verisi olmayan arenaya merdiven konmamalı")
	elif n == 5:
		s.clear()
		halt._wait = 99.0
		for id: String in ["ENM_035", "ENM_035", "ENM_033", "ENM_033", "ENM_036", "ENM_034"]:
			var at: Vector3 = main.room.nearest_safe(main.start_at + Vector3.RIGHT.rotated(Vector3.UP, s.count() * 1.1) * 5.0)
			s.spawn(id, at, 0.0)
			s.Act2.settle(s, s.count() - 1)
			s.mind[-1].merge({"okur_sn": 0.4, "iz": 0.1}, true)
	elif n == 60: # Havada mektup, yerde uyarı, köz, düşen karo ve düşen canavar varken durur.
		s.Act3.Act4.Ash.ember(s, main.start_at + Vector3(0, 0, -3), 0.7, 3.0, {"yanik": [1.0, 1.0]})
		s.Brain.shoot(s, 2, Vector3.RIGHT, {}, {"cizim": "kul_mektup"})
		s.Mind.omen(s, "cene_kapar", main.start_at + Vector3(4, 0, 0), 1.0, 1.0, 5.0)
		s.Harm.afflict(s, 3, "yanik", 1.0, 5.0)
		s.falling[1] = 0.5
		var hero_tile: int = main.room.tile_at(main.player.position)
		for k in 6:
			if main.room.grid.active.is_empty():
				main.room.grid.try_collapse(hero_tile)
		check(not main.room.grid.active.is_empty(), "çatlayan karo yok")
		halt._wait = 0.0
	elif n == 62:
		check(halt.held() and not main.swarm_view.is_processing(), "zaman durmalı")
		before = _state()
		check(before["mermi"].size() > 0 and before["koz"].size() > 0 and before["darbe"].size() > 0, "denenecek şey kalmadı: %s" % str([before["mermi"].size(), before["koz"].size(), before["darbe"].size()]))
	elif n > 62 and n < 170:
		main.player.steer = Vector2(0.6, 0.0) if n < 110 else Vector2(-0.6, 0.0)
		if n == 160:
			var now := _state()
			for key: String in before:
				check(now[key] == before[key], "duruşta kıpırdadı: " + key)
			check(main.player.position.distance_to(main.start_at) > 0.05, "ulak yürüyebilmeli")
			main.player.steer = Vector2.ZERO
	elif n == 200:
		check(not halt.held() and main.swarm_view.is_processing() and main.traps.is_processing() and main.room.is_processing() and main.arsenal_view.is_processing() and main.skill_view.is_processing(), "zaman yeniden akmalı")
		var now := _state()
		check(now["saat"] > before["saat"], "kulenin tıkı sürmeli")
		check(s.count() < before["yer"].size() or s.falling[1] < before["dusen"][1], "düşen düşmeyi bitirmeli")
		check(now["karo"] != before["karo"], "karo düşmeyi sürdürmeli")
		check(now["yer"] != before["yer"] and now["koz"] != before["koz"], "canavar yürümeli, köz sönmeli")
	elif n == 210: # İkinci duruşun ortasında köy.
		halt._wait = 0.0
	elif n == 220:
		check(halt.held(), "ikinci kez durmalı")
		main.town.enter(main.player.position)
	elif n == 225:
		check(not halt.held() and main.swarm_view.is_processing(), "köye girince duruş bırakılmalı")
		main.town.leave()
	elif n == 240:
		var from: float = s.packs.get(-7, {}).get("saat", 0.0)
		check(from >= 0.0 and not main.town.inside, "dönüş")
		hits = s.count()
		main.load_map("MAP_006") # Bölge değişince de kalıntı kalmaz.
		check(main.swarm_view.is_processing() and main.room.is_processing(), "yeni bölge akmalı")
	elif n == 260:
		print("SONUC: %d hata" % fails)
		quit(mini(fails, 1))
		return true
	return false
