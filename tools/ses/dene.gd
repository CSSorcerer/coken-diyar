extends SceneTree
## Sesleri oyunun içinde dener: kısa bir oyunu kendisi oynar, çıkan sesi WAV'a kaydeder, çalan olayları yazar.
## bash tools/ses/dene.sh /tmp/kayit.wav   (gerçek zamanlı, ~100 sn)

var main: Node
var audio: Node
var recorder := AudioEffectRecord.new()
var t := 0.0
var step := 0
var slowest := 0.0
var spent := 0.0
var frames := 0

func _goto(map: String) -> void:
	main.load_map(map)
	main.town.return_at = Vector3.INF
	main.town._set_zone(false)
	main.town._place(main.start_at)

func _walk(way: Vector2) -> void:
	main.player.steer = way

func _spawn(list: Array) -> void:
	for k in list.size():
		main.swarm_view.swarm.spawn(list[k], main.room.nearest_safe(main.player.position + Vector3(4.5, 0, 0).rotated(Vector3.UP, k * 1.3)), 0.0)

func _loot() -> void:
	main.inventory.belt.clear()
	for entry: Dictionary in [{"tur": "altin", "miktar": 30}, {"tur": "iksir", "cins": "can"}, {"tur": "tomar"}, {"tur": "donus"}]:
		main.ground_loot.drop(entry, main.player.position + Vector3(3, 0, 0))
	for rarity: String in ["siradan", "buyulu", "nadir", "benzersiz"]:
		main.ground_loot.drop({"tur": "esya", "esya": main.loot.make_item(rarity)}, main.player.position + Vector3(1, 0, 1))

func _trap(id: String) -> void:
	for trap: Dictionary in main.traps.list:
		if trap["id"] == id:
			main.town._place(trap["node"].position + (Vector3.ZERO if id == "TRP_001" else Vector3(0, 0, 1.4)))
			return

func _break(kinds: Array) -> void:
	var ruin: Node3D
	for part in main.traps.get_children():
		if part.has_signal("heard"):
			ruin = part
	for list: Array in main.room.painted.props.values().duplicate():
		for prop: Dictionary in list:
			var kind: String = ruin.breakables.kind_of(prop)
			if kinds.has(kind) and not prop.has("kirik") and ruin.inside(prop["at"]):
				kinds.erase(kind)
				main.town._place(main.room.nearest_safe(prop["at"] + Vector3(2.5, 0, 2.5)))
				ruin.breakables.hit(prop, 999.0, Vector3.LEFT)
				return

func _plan() -> Array:
	var swarm: RefCounted = main.swarm_view.swarm
	var bag: RefCounted = main.inventory
	return [
		[1.0, _walk.bind(Vector2(0, 1))], [3.0, _walk.bind(Vector2.ZERO)], [3.3, func() -> void: main.town.screen.open("sandik")], [4.5, func() -> void: main.town.screen.close()],
		[5.5, func() -> void: main.town.screen.open("satici")], [6.2, func() -> void: bag.gold += 500; main.town.screen._buy("tomar")], [7.0, func() -> void: main.town.screen.close()],
		[7.2, func() -> void: main.menu.open_button.pressed.emit()], [7.4, func() -> void: main.menu.close()], [8.0, func() -> void: main.get_node("Ui/Envanter").toggle()], [8.6, func() -> void: main.get_node("Ui/Envanter").toggle()], 
		[9.0, func() -> void: main.quests.accept(main.quests.offer_of("NPC_002"))],
		[10.0, _goto.bind("MAP_009")], [10.5, func() -> void: swarm.clear()], [11.0, _walk.bind(Vector2(0, -1))], [13.0, func() -> void: main.player.step(0.016, Vector2(0, -1), true)],
		[14.5, _walk.bind(Vector2.ZERO)], [15.0, _spawn.bind(["ENM_001", "ENM_003", "ENM_002", "ENM_003", "ENM_001", "ENM_003"])], [16.0, func() -> void: Input.action_press("attack")], [24.0, func() -> void: Input.action_release("attack")],
		[24.5, func() -> void: main.skill_view.book.ranks["SKL_019"] = 1; main.skill_view.book.ranks["SKL_001"] = 1; main.skill_view.book.ranks["SKL_002"] = 1; main.skill_view.book.slots = ["SKL_019", "SKL_001"]; main.player.health.setup_mana(500.0, 1.0); main.skill_view.use(0)],
		[26.0, func() -> void: main.skill_view.use(1)], [27.5, func() -> void: main.skill_view.book.slots = ["SKL_002", ""]; main.skill_view.use(0); _walk(Vector2(1, 0))], [29.5, func() -> void: _walk(Vector2.ZERO); swarm.damage_area(main.player.position, 40.0, 9999.0)],
		[31.0, _loot], [33.0, func() -> void: main.ground_loot.radius = 6.0], [33.5, func() -> void: main.ground_loot.pick_nearest(5.0)], [34.0, func() -> void: main.ground_loot.pick_nearest(5.0)],
		[34.6, func() -> void: main.player.health.hp = 25.0; bag.add_potion("can"); bag.drink("can", main.player.health, 0.01)], [35.2, func() -> void: if not bag.bag.is_empty(): bag.bag[0]["esya"]["tanimli"] = true; bag.equip(0)],
		[38.0, func() -> void: main.player.health.heal(1000.0); main.hero.gain(5000.0)], [41.0, _trap.bind("TRP_001")], [43.0, _break.bind(["melek"])], [46.0, _break.bind(["agac"])], [48.0, _break.bind(["mezar"])], [49.5, _break.bind(["fener"])],
		[53.0, func() -> void: main.town.descend(); main.swarm_view.clear()], [54.0, _trap.bind("TRP_002")], [58.0, _trap.bind("TRP_003")], [62.0, func() -> void: main.room.crack(main.player.position + Vector3(4, 0, 0), 3.0)],
		[66.0, _goto.bind("MAP_007")], [66.5, func() -> void: swarm.clear()], [67.0, _break.bind(["vazo"])], [68.5, _break.bind(["sutun"])], [72.0, _walk.bind(Vector2(0, -1))], [73.5, _walk.bind(Vector2.ZERO)],
		[76.0, _goto.bind("MAP_008")], [77.0, func() -> void: main.town._place(Vector3(0, 0, 2))], [84.0, func() -> void: swarm.hp[swarm.boss_index()] = 1100.0], [90.0, func() -> void: swarm.hp[swarm.boss_index()] = 500.0],
		[98.0, func() -> void: swarm.hit(swarm.boss_index(), 9999.0)], [106.0, func() -> void: main.player.health.invulnerable = 0.0; main.player.health.damage(1e6, 0.0)], [110.0, _done]]

func _done() -> void:
	recorder.set_recording_active(false)
	recorder.get_recording().save_to_wav(OS.get_cmdline_user_args()[0])
	var silent: Array = audio.rules.keys().filter(func(what: String) -> bool: return not audio.heard.has(what))
	print("SES çalan %d olay: %s" % [audio.heard.size(), audio.heard])
	print("SES çalmayan: %s" % [silent])
	print("SES gözcü ortalama %.3f ms, en uzun %.2f ms" % [spent / maxi(frames, 1), slowest])
	quit()

func _process(delta: float) -> bool:
	if main == null:
		seed(5)
		(load("res://game/scripts/ui/menu.gd") as GDScript).skip = true
		audio = root.get_node("Audio")
		AudioServer.add_bus_effect(0, recorder)
		recorder.set_recording_active(true)
		main = (load("res://game/scenes/main.tscn") as PackedScene).instantiate()
		root.add_child(main)
		return false
	t += delta
	if t < 97.0 and t > 1.0:
		main.player.health.max_hp = maxf(main.player.health.max_hp, 400.0)
		if t < 34.0 or t > 38.5:
			main.player.health.hp = 400.0
	var plan := _plan()
	while step < plan.size() and t >= float(plan[step][0]):
		step += 1
		(plan[step - 1][1] as Callable).call()
	if not paused and main.town != null:
		var from := Time.get_ticks_usec()
		main.find_children("*", "Node", false, false).filter(func(x: Node) -> bool: return "creatures" in x).map(func(x: Node) -> void: x.creatures.tick(0.05))
		var ms := (Time.get_ticks_usec() - from) / 1000.0
		spent += ms
		frames += 1
		slowest = maxf(slowest, ms)
	return false
