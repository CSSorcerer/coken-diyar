extends RefCounted
## Olay sahneleri (vitrin.gd, T-F06): `olay:<ad>`; 30. karede olay başlar, oyun kamerasının yakınından çekilir.
## Adlar: yuru | mermi | vurus | tumsek | gozcu | toslayan | bekci | donen | yasci | guve | ates | uyari | patlama | koli | iz | atilma | dusus | topla | benzersiz | seviye | iksir | dusukcan | oldu | uyanis | kapi | gecit | merdiven | karga | bosta

const START := 30
const ZOOM := 0.62 ## Oyun kamerasının bu kadarı uzaklıkta: ayrıntı resimde seçilsin.
const KINDS := {"tumsek": "ENM_001", "gozcu": "ENM_002", "toslayan": "ENM_003", "bekci": "BOS_001", "donen": "ENM_004", "yasci": "ENM_005", "guve": "ENM_006", "vurus": "ENM_001", "ates": "ENM_002", "uyari": "ENM_003"}

static var walk := Vector2.ZERO

static func start(main: Node, scene: String) -> void:
	var at: Vector3 = main.room.nearest_safe(main.start_at + Vector3(0, 0, -6))
	if scene != "gecit" and scene != "merdiven":
		main.town._place(at)
	if scene == "merdiven":
		main.town._place(main.room.nearest_safe(main.exit_at + Vector3(0, 0, 2.0)))
	if scene == "bosta":
		main.town._place(main.room.nearest_safe(main.start_at + Vector3(9, 0, -10)))
	if scene == "karga":
		main.get_node("Olaylar").tick(0.0) # Bölgenin hayvanları yerleşsin.
		for b: Dictionary in main.get_node("Olaylar").parts["wildlife"]._beasts:
			main.town._place(main.room.nearest_safe(b["ev"] + Vector3(1.4, 0, 4.0)))
			break
	if KINDS.has(scene):
		var far := 4.6 if scene in ["ates", "uyari", "mermi", "bekci"] else 2.6
		main.swarm_view.swarm.spawn(KINDS[scene], main.room.nearest_safe(main.player.position + Vector3(far * 0.6, 0, -far * 0.8)), 0.0)
	if scene == "vurus":
		main.swarm_view.swarm.spawn("ENM_002", main.player.position + Vector3(-1.8, 0, -2.4), 0.0)
		main.swarm_view.swarm.spawn("ENM_003", main.player.position + Vector3(3.2, 0, 0.4), 0.0)
		for i in 3:
			main.swarm_view.swarm.hp[i] = 100.0
	walk = Vector2(0.8, -0.6) if scene in ["yuru", "iz", "atilma"] else Vector2.ZERO

static func step(main: Node, scene: String, n: int) -> void:
	var swarm: RefCounted = main.swarm_view.swarm
	var hero: Node3D = main.player
	var at := hero.position
	var book: RefCounted = main.skill_view.book
	if n == 12 and scene != "bosta":
		main.get_node("Olaylar").sprites.clear() # Geliş ışığı resme karışmasın.
	hero.steer = walk if n > 10 else Vector2.ZERO
	if scene in ["vurus", "tumsek", "gozcu", "toslayan", "bekci", "donen", "yasci", "guve"]:
		for i in swarm.count(): # Dursunlar: olay görünsün.
			swarm.pos[i] = swarm.home[i]
			swarm.timer[i] = 5.0
			swarm.phase[i] = 0
	if scene in ["mermi", "vurus"] and n > START - 12:
		main.arsenal_view.arsenal.aim = swarm.pos[(n / 48) % swarm.count()] if swarm.count() > 0 else at + Vector3(3, 0, -4)
		if scene == "mermi":
			main.arsenal_view.arsenal.aim = at + Vector3(5, 0, -3)
		main.arsenal_view.mouse_attack = true
	if n == 6:
		hero.health.mana = hero.health.max_mana
		for id: String in ["SKL_001", "SKL_002"] + book.skills.keys():
			if book.skills[id]["tur"] == "aktif":
				book.ranks[id] = 3
	if scene == "topla" and n > 100:
		main.ground_loot.radius = 5.0
	if scene == "karga" and n == START:
		walk = Vector2(-0.3, -1.0)
	if scene == "dusukcan":
		hero.health.hp = hero.health.max_hp * 0.06
		main.room.painted._air._dim.visible = true
	if n != START:
		return
	var fire := func(behavior: String) -> void:
		for id: String in book.skills:
			if book.skills[id].get("davranis", "") == behavior:
				book.slots[0] = id
				book.aim = at + Vector3(2.6, 0, -2.2)
				hero.health.mana = 100.0
				main.skill_view.use(0)
	match scene:
		"tumsek", "gozcu", "toslayan", "bekci", "donen", "yasci", "guve":
			swarm.hit(0, 99999.0)
		"patlama", "koli", "iz":
			for k in 4:
				swarm.spawn("ENM_001", at + Vector3(2.6 + k * 0.5, 0, -2.2 + k * 0.6), 0.0)
			fire.call(scene)
		"atilma":
			hero.cooldown_left = 0.0
			hero.step(1.0 / 60.0, walk, true)
		"dusus", "topla", "benzersiz":
			main.ground_loot.radius = 0.0
			var list: Array = [{"tur": "altin", "miktar": 30}, {"tur": "iksir", "cins": "can"}, {"tur": "tomar"}]
			for rarity: String in ["buyulu", "nadir", "benzersiz"]:
				list.append({"tur": "esya", "esya": main.loot.make_item(rarity)})
			for k in list.size():
				main.ground_loot.drop(list[k], at + Vector3((k % 3 - 1) * 1.9, 0, -1.9 if k < 3 else 1.7))
			if scene != "dusus":
				main.get_tree().create_timer(1.2).timeout.connect(func() -> void:
					if scene == "topla":
						main.ground_loot.radius = 5.0
					else:
						main.ground_loot.pick(5))
		"uyanis":
			main.get_node("Olaylar").parts["moments"]._wake()
		"seviye":
			main.hero.leveled.emit()
		"iksir":
			main.inventory.add_potion("can")
			hero.health.hp = hero.health.max_hp * 0.3
			main.get_tree().create_timer(0.1).timeout.connect(func() -> void: main.inventory.drink("can", hero.health, 0.4))
		"oldu":
			hero.health.damage(1e9, 0.0, true)
			for layer in main.find_children("*", "CanvasLayer", true, false):
				(layer as CanvasLayer).visible = false
		"kapi":
			main.inventory.portals = 3
			main.town.use_portal()
			for layer in main.find_children("*", "CanvasLayer", true, false):
				(layer as CanvasLayer).visible = false
		"gecit":
			main.town.near = "gecit"
			main.get_node("Olaylar").parts["moments"]._near = "gecit"
			main.town.enter()

## Kamera olayın yakınında.
static func look(main: Node, scene: String, zoom := ZOOM) -> void:
	if scene == "bosta":
		return
	var cam: Camera3D = main.camera
	cam.set_process(false)
	var at: Vector3 = main.player.position + (Vector3(1.0, 0.6, -1.2) if KINDS.has(scene) else Vector3(0, 0.6, 0))
	cam.global_position = at + Vector3(0, 11.6, 11.4) * zoom
	cam.look_at(at)
