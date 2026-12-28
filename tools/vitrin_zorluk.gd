extends RefCounted
## Zorlukla gelen özelliklerin resmi: `tools/vitrin.sh MAP_009 ozellik:<ad>[+ad] /tmp/a.png 60,90`. `ad`: enemies/traits.gd LATE. Sonda `:olur` varsa canavar 40. karede ölür.

static func start(main: Node, scene: String) -> void:
	var swarm: RefCounted = main.swarm_view.swarm
	var gifts := Array(scene.get_slice(":", 1).split("+"))
	var hero: Vector3 = main.player.position
	for layer in main.find_children("*", "CanvasLayer", true, false): # Ad ve can çubuğu da görünsün.
		(layer as CanvasLayer).visible = true
	main.town._place(main.room.nearest_safe(hero + Vector3(0, 0, -7)))
	hero = main.player.position
	main.mouse.process_mode = Node.PROCESS_MODE_DISABLED
	var id: String = OS.get_environment("TUR") if OS.has_environment("TUR") else "ENM_001"
	swarm.spawn(id, main.room.nearest_safe(hero + Vector3(2.6, 0, -1.2)), 0.0, 3, 1 if OS.has_environment("SAMPIYON") else 2)
	swarm.traits[0] = gifts
	for n in 3:
		swarm.spawn(id, main.room.nearest_safe(hero + Vector3(-3.4 + n * 2.3, 0, -3.4 + (n % 2) * 0.5)), 0.0, 3)
	for i: int in swarm.count():
		swarm.awake[i] = 1

static func step(main: Node, scene: String, n: int) -> void:
	var swarm: RefCounted = main.swarm_view.swarm
	main.player.health.hp = main.player.health.max_hp
	main.mouse.active = true
	main.mouse.hovered = 0
	for node in main.find_children("*", "Control", true, false):
		if node.get_script() and (node.get_script() as Script).resource_path.ends_with("banner.gd"):
			node.visible = false
	for i: int in swarm.count():
		if scene.contains("zehirli") and i == 0:
			swarm.pos[0] = swarm.home[0] + Vector3(cos(n * 0.035) * 2.2 - 2.6, 0, sin(n * 0.035) * 1.4 + 1.4)
		else:
			swarm.pos[i] = swarm.pos[i].move_toward(swarm.home[i], 0.2)
	main.camera.set_process(false)
	main.camera.global_position = main.player.position + Vector3(0, 0.66, 0.75).normalized() * 11.0
	main.camera.look_at(main.player.position + Vector3(0, 0.8, -1.0))
	if scene.contains("yansitan"):
		if swarm.count() > 0 and n == 10:
			swarm.mind[0]["ayna_sn"] = 0.55
		if n % 20 == 15 and swarm.count() > 0 and swarm.mind[0].has("ayna"):
			var way: Vector3 = (swarm.pos[0] - main.player.position).normalized()
			main.arsenal_view.arsenal.shots.append({"pos": main.player.position + Vector3(0, 0.8, 0) + way, "vel": way * 12.0, "damage": 5.0, "left": 1.0, "sira": 1, "etki": {}})
	if scene.contains("zamansiz") and n == 45:
		swarm.Harm.afflict(swarm, 0, "sersem", 1.0, 1.0)
	if scene.ends_with(":olur") and n == 40:
		swarm.hit(0, 1e7)
