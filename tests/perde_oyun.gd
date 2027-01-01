extends SceneTree
## Bölgeye ilk girişin perdesi (core/passage.gd): XDG_DATA_HOME=$(mktemp -d) godot --headless --fixed-fps 60 --script tests/perde_oyun.gd
## Ağır yükleme kurulumdan önce, kapalı perdenin arkasında karelere bölünür; kurulum anında yüklenecek takım kalmaz.

const Models := preload("res://game/scripts/map/models.gd")
const Ahead := preload("res://game/scripts/core/ahead.gd")
const PoseBank := preload("res://game/scripts/enemies/pose_bank.gd")

var main: Node
var gate: Node
var fails := 0
var seen := 0

func check(ok: bool, text: String) -> void:
	seen += 1
	if not ok:
		fails += 1
		print("  - " + text)

func _init() -> void:
	_run.call_deferred()

func _run() -> void:
	seed(3)
	(load("res://game/scripts/core/settings.gd") as GDScript).values["kalite"] = 0.0
	(load("res://game/scripts/ui/menu.gd") as GDScript).skip = true
	main = (load("res://game/scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(main)
	current_scene = main
	for k in 6:
		await process_frame
	gate = main.town.passage
	check(not gate.on, "ekransız sınamada geçiş perdesiz başlamalı")
	gate.on = true
	main.player.health.setup(1e6)
	await _go(func() -> void: main.town.travel("MAP_009"), "MAP_009")
	# Yürüyerek yeni takımlı bölgeye, sonra geri: bırakılan atlas yeniden gelmeli.
	for id: String in ["MAP_007", "MAP_001", "MAP_016", "MAP_012", "MAP_007"]:
		await _go(func() -> void: main.town.pass_to(id), id)
	# Aynı bölgeye dönüş perdesizdir.
	main.town.enter(main.player.position)
	main.town.travel("MAP_007")
	check(not gate.busy and not main.town.inside and not paused, "bırakılan bölgeye dönüş perde açtı")
	# Konağa ilk varış.
	main.town.travel("MAP_011")
	check(gate.busy and not main.town.inside, "konağa ilk varış perdesiz")
	await _end()
	check(main.town.inside and main.town.settlement.place == "MAP_011" and not paused, "konağa varılmadı")
	print("SONUC: %d hata, %d bakış" % [fails, seen])
	quit(1 if fails > 0 else 0)

func _end() -> void:
	for k in 600:
		if not gate.busy:
			return
		await process_frame
	check(false, "perde hiç açılmadı")

func _go(start: Callable, id: String) -> void:
	var before: String = main.map_id
	var built := [0]
	var late: Array = []
	var kits: Array = Ahead.kits_of(root.get_node("Db"), root.get_node("Db").get_data(id))
	var look := func() -> void: # Kurulumdan önceki son karede her dosya ve her canavar hazır olmalı.
		if main.map_id != before or not gate.busy:
			return
		late.clear()
		for kit: String in kits:
			late.append_array(Ahead.files_of(kit).filter(func(path: String) -> bool: return not ResourceLoader.has_cached(path)))
		for beast: String in root.get_node("Db").get_data(id)["dusmanlar"]:
			if not PoseBank._sets.has(root.get_node("Db").get_data(beast)["model"]):
				late.append(beast)
	var count := func(_seed: int) -> void: built[0] += 1
	process_frame.connect(look)
	main.room.rebuilt.connect(count)
	start.call()
	check(gate.busy and paused and gate.visible, id + ": perde inmedi")
	gate.cross("MAP_008", func() -> void: main.load_map("MAP_008")) # İkinci istek sayılmaz.
	while gate._cover.modulate.a < 1.0:
		check(main.map_id == before, id + ": perde kapanmadan kuruldu")
		await process_frame
	var esc := InputEventKey.new()
	esc.keycode = KEY_ESCAPE
	esc.pressed = true
	Input.parse_input_event(esc)
	await _end()
	main.room.rebuilt.disconnect(count)
	process_frame.disconnect(look)
	check(late.is_empty() or before == id, "%s: kurulum karesinde yüklenecek kaldı: %s" % [id, late])
	check(main.map_id == id and (built[0] == 1 or before == id), "%s yerine %s, %d kurulum" % [id, main.map_id, built[0]])
	check(not paused and not gate.visible and not root.disable_3d and main.menu._panel == null, id + ": oyun sürmüyor")
	check(main.player.health.invulnerable > 0.9, id + ": varışta koruma yok")
	check(gate._keep.is_empty(), id + ": yüklenenler bellekte tutuluyor")
	for entry: Dictionary in main.room.painted.layers._sets.values(): # Boyasız (beyaz) parça kalmasın.
		var mesh: Mesh = entry["mm"].mesh
		for s in mesh.get_surface_count():
			var mat := mesh.surface_get_material(s) as ShaderMaterial
			if mat and mat.shader == Models.KitPaint:
				check(mat.get_shader_parameter("renk") != null, "%s: atlassız parça %s" % [id, entry.get("model", "")])
	main.road._cues.clear()
