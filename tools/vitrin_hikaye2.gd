extends SceneTree
## 2. perdenin çevre hikâyelerinin resmi: tools/vitrin_hikaye2.sh <harita> <ad> <resim öneki> [kareler]. Ortam: TOHUM, YAKIN (kamera, m), KALITE, YAN, DUR, VUR, AT, OYUN (oyun kamerası), GIZLE (hikâye parçaları çizilmez).
## Ad: cizme (MAP_011) ya da tales_forest/hollow/ring dosyasındaki hikâye adı (LEVHA, CAN...). 30. karede dokunulur, `VUR=1` ise vurulur.

const Act2 := preload("res://tools/vitrin_perde2.gd")
var main: Node
var n := 0
var done := 0
var at := Vector3.ZERO

func _process(_delta: float) -> bool:
	var args := OS.get_cmdline_user_args()
	if main == null:
		seed(int(OS.get_environment("TOHUM")) if OS.has_environment("TOHUM") else 5)
		(load("res://game/scripts/core/settings.gd") as GDScript).values["kalite"] = float(OS.get_environment("KALITE")) if OS.has_environment("KALITE") else 2.0
		(load("res://game/scripts/ui/menu.gd") as GDScript).skip = true
		main = (load("res://game/scenes/main.tscn") as PackedScene).instantiate()
		root.add_child(main)
		return false
	n += 1
	var shots := (args[3] if args.size() > 3 else "60").split(",")
	RenderingServer.render_loop_enabled = n >= int(shots[done]) - 3 # --fixed-fps ister; beklerken çizilmez.
	if n == 3:
		_start(args[0], args[1])
	if n < 4:
		return false
	main.player.health.invulnerable = 1.0
	_step(args[1])
	if n >= int(shots[done]):
		root.get_texture().get_image().save_png("%s_%s.png" % [args[2], shots[done]])
		print("RESIM %s_%s.png çizim %d · %s" % [args[2], shots[done], RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), main.get_node("Emanetler").caption.text])
		done += 1
		if done >= shots.size():
			quit()
			return true
	return false

func _start(map: String, tag: String) -> void:
	main.player.health.setup(100000.0)
	if tag == "cizme":
		main.town.enter(Vector3.INF, map)
		at = Vector3(-2.6, 0, -6.6)
		main.town._place(Vector3(-0.6, 0, -4.6))
	else:
		if tag == "ULAK":
			main.quests.state["QST_013"] = {"durum": "bitti", "sayi": 1}
		for turn in 14: # Hikâye bu tohumda yoksa sonrakine bakılır.
			main.load_map(map)
			main.town.return_at = Vector3.INF
			main.town._set_zone(false)
			if map != "MAP_014":
				main.swarm_view.swarm.clear()
			main.get_node("Emanetler")._process(0.01)
			main.traps.land.tick(0.01)
			if main.traps.land.by["hikaye"].tale.told.has(tag):
				break
		var land: RefCounted = main.traps.land.by["hikaye"]
		print("HIKAYE ", land.tale.told, " boss" if main.swarm_view.swarm.count() else "")
		for spot: Dictionary in land.spots:
			if spot["ad"] == tag:
				at = spot["at"]
				break
		main.town._place(main.room.nearest_safe(at + Vector3(float(OS.get_environment("YAN")) if OS.has_environment("YAN") else 1.2, 0, 0.6)))
	for layer in main.find_children("*", "CanvasLayer", true, false):
		(layer as CanvasLayer).visible = false

func _step(tag: String) -> void:
	if main.road.act_screen._panel: # Perde ekranı oyunu durdurur.
		main.road.act_screen.close()
	if tag == "TABURE" and n >= 30: # Boss okur (ya da VUR ile ölür).
		var swarm: RefCounted = main.swarm_view.swarm
		at = Vector3(0, 0, -1.0)
		if swarm.boss_index() >= 0:
			if OS.has_environment("VUR"):
				swarm.hit(swarm.boss_index(), 1e9)
			else:
				swarm.mind[swarm.boss_index()]["okur"] = true
	if n == 12:
		main.get_node("Olaylar").sprites.clear() # Geliş ışığı resme karışmasın.
	if n == 30 and tag != "TABURE":
		if tag == "cizme":
			main.quests.state["QST_013"] = {"durum": "bitti", "sayi": 1}
		else:
			var land: Node3D = main.traps.land
			if OS.has_environment("VUR"):
				land.blow(at, 1.2)
			elif not OS.has_environment("DUR"):
				for spot: Dictionary in land.by["hikaye"].spots:
					if spot["ad"] == tag:
						spot["is"].call(spot)
						break
	if OS.has_environment("GIZLE") and not main.town.inside: # Ölçüm: hikâye parçaları olmasa kaç çizim olurdu?
		for node: Node in main.room.painted.layers.get_children():
			if String(node.get_meta("parca", "")).begins_with("MDL_156"):
				(node as MultiMeshInstance3D).multimesh.visible_instance_count = 0
	if OS.has_environment("OYUN"): # Oyunun kendi kamerası.
		return
	var cam: Camera3D = main.camera
	cam.set_process(false)
	if tag == "ARABA" and OS.has_environment("AT"):
		at = main.traps.land.by["hikaye"].props("at_mantar")[0]["at"]
	var far := float(OS.get_environment("YAKIN")) if OS.has_environment("YAKIN") else 7.5
	cam.global_position = at + Vector3(0, 0.6, 0) + Vector3(0.0, 0.74, 0.67) * far
	cam.look_at(at + Vector3(0, 0.6, 0))
