extends SceneTree
## Görüntü bütçesi ölçümü (GDD 11). `tools/olcum.sh <harita> <kalite> [resim]`. Yol boyunca birkaç durağın en ağırını yazar. Gerçek hızı değil, işin miktarını ölçer.

const BUDGET := {"cizim": 150, "ucgen": 150000, "doku_mb": 256.0, "yikim_ms": 2.0}
const Wreck := preload("res://tools/vitrin_yikim.gd")

var main: Node
var safe := true ## Köy ya da konak.
var n := 0
var total_ms := 0.0
var ticks := 0
var real := 0 ## Bilgi: sayaçta görünmeyen kopyalarla birlikte (bütçe sayaca göredir).
var heavy := {} ## En ağır duraktaki dağılım: parça -> [üçgen, kopya, tam ağ]. `AYRINTI=1` ile yazılır.
var stops: Array[Vector3] = []
var worst := {"cizim": 0, "ucgen": 0, "doku_mb": 0.0, "yikim_ms": 0.0}

## Ölçülen yerler: girişten çıkışa yol boyunca altı durak; kasabada beş köşe.
func _stops(town: bool) -> Array[Vector3]:
	if town:
		return [Vector3.ZERO, Vector3(0, 0, 7), Vector3(-9, 0, -1), Vector3(9, 0, 5), Vector3(0, 0, 11)]
	var out: Array[Vector3] = [main.start_at]
	if main.exit_at == Vector3.INF:
		return [main.start_at, Vector3.ZERO, main.room.nearest_safe(Vector3(9, 0, 9))]
	var f: RefCounted = (load("res://game/scripts/map/furnisher.gd") as GDScript).new()
	f.grid = main.room.grid
	f._find_path(main.room.tile_at(main.start_at), main.room.tile_at(main.exit_at))
	for k in range(1, 6):
		out.append(f.center(f.walk[(f.walk.size() - 1) * k / 5]))
	return out

## En kalabalık an: çevrede uyanık 50 canavar.
func _stand(at: Vector3, town: bool) -> void:
	main.town._place(at)
	if town:
		return
	main.swarm_view.clear()
	var swarm: RefCounted = main.swarm_view.swarm
	if main.map_id == "MAP_014": # Boss arenası: Ana okurken yavrular ve bulutlar.
		swarm.spawn("BOS_002", main.room.nearest_safe(at + Vector3(0, 0, -5)), 0.0, 0)
		swarm.wake(0)
		swarm.Moves.begin(swarm, 0, swarm.defs["BOS_002"]["hamleler"].filter(func(m: Dictionary) -> bool: return m["tur"] == "oku")[0], at)
		for k in 14:
			swarm.spawn("ENM_016", main.room.nearest_safe(at + Vector3.RIGHT.rotated(Vector3.UP, k) * 3.0), 0.0)
		for k in 3:
			swarm.Clouds.add(swarm, at + Vector3(k * 3 - 3, 0, -2), 2.6, 9.0)
		return
	if main.map_id == "MAP_021": # Son boss: iki kol dönerken dört İmzasız ve havada mektuplar.
		if not swarm.defs.has("ENM_037"):
			swarm.defs["ENM_037"] = JSON.parse_string(FileAccess.get_file_as_string("res://data_taslak/enemies/ENM_037.json"))
		swarm.spawn("BOS_004", main.room.nearest_safe(at + Vector3(0, 0, -4)), 0.0, 0)
		swarm.wake(0)
		for k in 15: # Beşi yürür, onu sayaçtaki toplu ölümde ölür.
			swarm.spawn("ENM_037", main.room.nearest_safe(at + Vector3.RIGHT.rotated(Vector3.UP, k) * 3.0), 0.0)
		swarm.tick(0.02, at, 0.0) # Aklı kurulsun.
		var moves: Array = swarm.defs["BOS_004"]["hamleler"]
		swarm.phase[0] = 4
		swarm.hp[0] *= 0.2
		swarm.Moves.begin(swarm, 0, moves.filter(func(m: Dictionary) -> bool: return m["tur"] == "ibre_supur" and int(m["evre"]) == 4)[0], at)
		return
	var kinds: Array = ["ENM_002", "ENM_003", "ENM_004", "ENM_005", "ENM_006", "ENM_001"] # 1. perdede hepsi; sonra bölgenin kendi canavarları.
	if int(map_of(main.map_id).get("perde", 1)) > 1:
		kinds = main.road.office.kinds if main.road.office.n > 0 else main.Acts.living(root.get_node("Db"), map_of(main.map_id), "dusmanlar")
	for i in 50:
		var spot: Vector3 = at + Vector3.RIGHT.rotated(Vector3.UP, i * 0.7) * (3.0 + i * 0.12)
		main.swarm_view.swarm.spawn(kinds[i % kinds.size()], main.room.nearest_safe(spot), 0.0)

func map_of(id: String) -> Dictionary: return root.get_node("Db").get_data(id)

## Yıkımın en kalabalık anı: parça sınırı dolu, üç taş inmiş, biri iniyor, sütun devriliyor.
func _wreck(at: Vector3) -> void:
	var w := Wreck.ruin(main)
	w.set_process(false)
	for k in 3:
		var piece := {"at": main.room.nearest_safe(at + Vector3(k * 2 - 2, 0, -3)), "tur": "", "y": 0.0}
		w._warn(piece)
		w._release(piece)
		w._land(piece)
	w.breakables.strike(at, 7.0, 200.0)
	w.fallers.drop_near(at, [1.0, 4.0])
	w.puffs.embers(at, 10, 3.0)
	w.debris.scatter(at + Vector3(0, 1, 0), 150, 7.0)

## Olayların en kalabalık anı (T-F06): her türden ölüm, üç yetenek, seviye, atılma ve yerde ganimet.
func _events(at: Vector3) -> void:
	var swarm: RefCounted = main.swarm_view.swarm
	for k in 12:
		swarm.hit(swarm.count() - 1, 1e9)
	main.numbers.numbers.clear() # Hasar yazısı sayı başına iki çizimdir; arayüzün işi, burada sayılmaz.
	var stage: Node3D = main.get_node("Olaylar")
	stage.parts["skill_fx"]._landed(at, 4.0, "patlama")
	stage.parts["skill_fx"]._landed(at + Vector3(2, 0, -2), 2.5, "koli")
	main.hero.leveled.emit()
	main.player.dashed.emit()
	main.ground_loot.clear()
	for entry: Dictionary in [{"tur": "altin", "miktar": 20}, {"tur": "iksir", "cins": "can"}, {"tur": "tomar"}, {"tur": "esya", "esya": main.loot.make_item("benzersiz")}]:
		main.ground_loot.drop(entry, at + Vector3(3, 0, -3))
	for k in 5: # Atılma hayali.
		stage.parts["dash_fx"]._stamp()

## Gerçek üçgen: motorun sayacı, sade hâli (LOD) olan çoklu ağı kaç kopya olursa olsun bir kez sayar. Burada görünen kopya x seçilen sade hâl toplanır.
func _real() -> int:
	var parts := {}
	var camera := root.get_camera_3d()
	var front := -camera.global_basis.z
	var wide := camera.get_camera_projection().get_lod_multiplier() # Motorun kendi ölçüsü.
	var total := 0
	for node: Node in root.find_children("*", "GeometryInstance3D", true, false):
		var many := node is MultiMeshInstance3D
		if not (many or node is MeshInstance3D) or not node.is_visible_in_tree():
			continue
		var mesh: Mesh = (node.multimesh.mesh if node.multimesh else null) if many else node.mesh
		if mesh == null:
			continue
		var copies: int = 1 if not many else (node.multimesh.visible_instance_count if node.multimesh.visible_instance_count >= 0 else node.multimesh.instance_count)
		var box: AABB = node.global_transform * (node.custom_aabb if node.custom_aabb.has_volume() else node.get_aabb())
		if not many and not camera.is_position_in_frustum(box.get_center()):
			continue
		var near := (box.get_support(-front) - camera.global_position).dot(front)
		for s in mesh.get_surface_count():
			var info := RenderingServer.mesh_get_surface(mesh.get_rid(), s)
			var count: int = info["index_count"] if int(info.get("index_count", 0)) > 0 else info["vertex_count"]
			for lod: Dictionary in info.get("lods", []):
				if near > 0.0 and float(lod["edge_length"]) * node.lod_bias / (near * wide) <= 1.0 / 1280.0:
					count = lod["index_data"].size() / (4 if int(info["vertex_count"]) > 65536 else 2)
			total += count / 3 * copies
			var who := "%s/%s" % [node.get_parent().name if not many else mesh.resource_name, node.name] if not node.has_meta("parca") else String(node.get_meta("parca"))
			var row: Array = parts.get_or_add(who, [0, 0, 0])
			row[0] += count / 3 * copies
			row[1] += copies
			row[2] = int(info.get("index_count", info["vertex_count"])) / 3
	if total > real:
		heavy = parts
	return total

func _process(_delta: float) -> bool:
	var args := OS.get_cmdline_user_args()
	if main == null:
		seed(5)
		(load("res://game/scripts/core/settings.gd") as GDScript).values["kalite"] = float(args[1])
		(load("res://game/scripts/ui/menu.gd") as GDScript).skip = true
		(load("res://tools/kahraman.gd") as GDScript).pick()
		main = (load("res://game/scenes/main.tscn") as PackedScene).instantiate()
		root.add_child(main)
		return false
	n += 1
	# --fixed-fps gerekir: yalnız ölçülen kareler çizilir.
	RenderingServer.render_loop_enabled = n % 30 > 26
	if n == 3:
		main.player.health.setup(100000.0)
		if args[0] != "kasaba" and not root.get_node("Db").has_id(args[0]): # Taslaktaki harita da ölçülür.
			(load("res://tools/vitrin_mekanik.gd") as GDScript).draft(args[0], root.get_node("Db"))
		if args[0] != "kasaba":
			(load("res://tools/vitrin_perde2.gd") as GDScript).lend(args[0])
		safe = args[0] == "kasaba" or root.get_node("Db").get_data(args[0]).has("guvenli")
		if safe and args[0] != "kasaba": # Konak
			main.town.enter(Vector3.INF, args[0])
		elif not safe:
			if OS.has_environment("KAT"): # Oyun sonunun derin katı: KAT=18 bash tools/olcum.sh MAP_020 0
				main.road.office.next = int(OS.get_environment("KAT"))
				main.road.office.order = (root.get_node("Db").get_data("MAP_020")["kademe"]["serhler"] as Dictionary).keys()
			main.load_map(args[0])
			main.town.return_at = Vector3.INF
			main.town._set_zone(false)
		stops = _stops(safe)
	if n > 2 and n % 30 == 3 and n / 30 < stops.size():
		_stand(stops[n / 30], safe)
	if not safe and n > 5:
		if n % 30 == 10:
			_wreck(main.player.position)
			_events(main.player.position)
		if n % 30 > 10:
			var from := Time.get_ticks_usec()
			Wreck.ruin(main).tick(1.0 / 60.0)
			total_ms += (Time.get_ticks_usec() - from) / 1000.0
			ticks += 1
			worst["yikim_ms"] = total_ms / ticks
	if n % 30 == 29:
		real = maxi(real, _real())
		worst["cizim"] = maxi(worst["cizim"], RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
		worst["ucgen"] = maxi(worst["ucgen"], RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))
		worst["doku_mb"] = maxf(worst["doku_mb"], RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TEXTURE_MEM_USED) / 1048576.0)
	if n < 30 * stops.size() or n < 30:
		return false
	if args.size() > 2:
		root.get_texture().get_image().save_png(args[2])
	var over := ""
	for key: String in BUDGET:
		if worst[key] > BUDGET[key] and args[1] == "0":
			over += " %s AŞTI" % key
	if OS.has_environment("AYRINTI"):
		var names := heavy.keys()
		names.sort_custom(func(a: String, b: String) -> bool: return heavy[a][0] > heavy[b][0])
		for k in mini(int(OS.get_environment("AYRINTI")), names.size()):
			print("OLCUM  %6d · %4d kopya · tam %5d · %s" % [heavy[names[k]][0], heavy[names[k]][1], heavy[names[k]][2], names[k]])
	print("OLCUM %s kalite %s: çizim %d · üçgen %d · gerçek %dk · doku %.0f MB · yıkım %.2f ms%s" % [args[0], args[1], worst["cizim"], worst["ucgen"], real / 1000, worst["doku_mb"], worst["yikim_ms"], over])
	quit(1 if over != "" else 0)
	return true
