extends SceneTree
## Bütün oyunu gezer, resim çeker (görüntü taraması): `KALITE=0 bash tools/gezinti.sh <harita,harita> <klasör> [yer,yer]`.
## Haritalar aynı oturumda art arda açılır: bölgeden bölgeye kalan ışık ve doku da görünür. Yer: 0-1 giriş-çıkış yolu | k0..k3 en uç karolar | parca (her süs türü) | <x>:<z>.
## Çıktı: klasördeki liste.txt (resim, yer, ortalama ışık, pembe piksel sayısı) ve küçük resimler.

const STOPS := ["0", "0.3", "0.55", "0.8", "1", "k0", "k1", "k2", "k3"]
const EVERY := 14 ## Bir durak bu kadar karede çekilir; son ikisi çizilir.

var main: Node
var n := 0
var maps: PackedStringArray
var todo: Array = [] ## [ad, yer]
var folder := ""
var lines: PackedStringArray = []
var seen := {} ## Bu gezide çekilen süsler; aynı takımın sonraki haritasında yinelenmez.

func _spots(names: Array) -> Array:
	var out: Array = []
	var room: Node3D = main.town.current_floor()
	var open: Array[Vector3] = []
	for i: int in room.grid.state.size():
		var at: Vector3 = room.tile_center(i)
		if room.is_walkable(at):
			open.append(at)
	var walk: Array[Vector3] = []
	if not main.town.inside and main.exit_at != Vector3.INF:
		var f: RefCounted = (load("res://game/scripts/map/furnisher.gd") as GDScript).new()
		f.grid = room.grid
		f._find_path(room.tile_at(main.start_at), room.tile_at(main.exit_at))
		for tile: Vector2i in f.walk:
			walk.append(f.center(tile))
	for name: String in names:
		if name == "parca":
			for list: Array in room.painted.props.values():
				for prop: Dictionary in list:
					var at: Vector3 = room.nearest_safe(prop["at"] + Vector3(0, 0, 2))
					if not (prop["tur"] as String).begins_with("zemin") and not seen.has(room.painted.theme["takim"] + prop["tur"]) and at.distance_to(prop["at"]) < 4.0:
						seen[room.painted.theme["takim"] + prop["tur"]] = true
						out.append([prop["tur"], at])
		elif name.begins_with("k"):
			var way := Vector3.RIGHT.rotated(Vector3.UP, int(name.trim_prefix("k")) * PI / 2 + PI / 4)
			var best := open[0]
			for at in open:
				if at.dot(way) > best.dot(way):
					best = at
			out.append([name, best])
		elif name.contains(":"):
			out.append([name, Vector3(float(name.get_slice(":", 0)), 0, float(name.get_slice(":", 1)))])
		elif not walk.is_empty():
			out.append([name, walk[int((walk.size() - 1) * float(name))]])
		elif float(name) == 0.0:
			out.append([name, main.player.position])
	return out

func _enter(id: String) -> void:
	seed(5)
	if id == "kasaba":
		main.town.enter()
	elif root.get_node("Db").get_data(id).has("guvenli"):
		main.town.enter(Vector3.INF, id)
	else:
		main.load_map(id)
		main.town.return_at = Vector3.INF
		main.town._set_zone(false)
		main.town._place(main.start_at)
	if not OS.has_environment("CANAVAR"):
		main.swarm_view.clear()

func _process(_delta: float) -> bool:
	var args := OS.get_cmdline_user_args()
	if main == null:
		seed(5)
		(load("res://game/scripts/core/settings.gd") as GDScript).values["kalite"] = float(OS.get_environment("KALITE")) if OS.has_environment("KALITE") else 2.0
		(load("res://game/scripts/ui/menu.gd") as GDScript).skip = true
		(load("res://tools/kahraman.gd") as GDScript).pick()
		main = (load("res://game/scenes/main.tscn") as PackedScene).instantiate()
		root.add_child(main)
		maps = args[0].split(",")
		folder = args[1]
		return false
	n += 1
	var step := n % EVERY
	RenderingServer.render_loop_enabled = step >= EVERY - 2
	if step == 1:
		if todo.is_empty():
			if maps.is_empty():
				FileAccess.open(folder + "/liste.txt", FileAccess.WRITE).store_string("\n".join(lines))
				quit()
				return true
			_enter(maps[0])
			var names := Array(args[2].split(",")) if args.size() > 2 else STOPS
			for spot: Array in _spots(names):
				todo.append(["%s_%s" % [maps[0], spot[0]], spot[1]])
			maps.remove_at(0)
			main.player.health.setup(100000.0)
		if todo.is_empty():
			return false
		main.town._place(todo[0][1])
		if OS.has_environment("KALITE2"): # Oyun içinde kalite değişimi: ikinci duraktan sonra bu kaliteye geçilir.
			(load("res://game/scripts/core/settings.gd") as GDScript).values["kalite"] = float(OS.get_environment("KALITE2" if lines.size() % 2 else "KALITE"))
			call_group("goruntu", "apply_quality")
		main.camera.follow(main.player)
		main.camera.set_process(not OS.has_environment("YAKIN"))
		if OS.has_environment("YAKIN"): # Oyun kamerasının bu kadarı uzaklıkta; süsün kendisi ortada.
			main.camera.global_position = main.player.position + Vector3(0, 0.6, -1.4) + main.camera.OFFSET * float(OS.get_environment("YAKIN"))
	if todo.is_empty():
		return false
	paused = false # Perde ve hikâye sayfaları oyunu durdurur; burada gezi sürer.
	for layer in main.find_children("*", "CanvasLayer", true, false):
		(layer as CanvasLayer).visible = false
	main.player.health.invulnerable = 1.0
	if step == EVERY - 1:
		var image := root.get_texture().get_image()
		var small := image.duplicate() as Image
		small.resize(160, 72, Image.INTERPOLATE_BILINEAR)
		var light := 0.0
		var pink := 0
		for y in 72:
			for x in 160:
				var c := small.get_pixel(x, y)
				light += c.get_luminance()
				if c.r > 0.8 and c.b > 0.8 and c.g < 0.3:
					pink += 1
		lines.append("%s %s ışık %.3f pembe %d çizim %d" % [todo[0][0], todo[0][1], light / 11520.0, pink, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)])
		image.save_png("%s/%03d_%s.png" % [folder, lines.size(), String(todo[0][0]).replace(":", "_")])
		todo.pop_front()
	return false
