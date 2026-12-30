extends SceneTree
## Üst üste binen yüzey (titreyen piksel) ve ekran kenarında belirme taraması: `KALITE=0 bash tools/titreme.sh MAP_009,MAP_001 /tmp/klasor`.
## Titreme: zaman durur, kamera 3 mm oynar; çok değişen piksel üst üste binmiş yüzeydir. Belirme: kamera yürür, çizim listesi zorla yenilenince değişen piksel geç gelen parçadır.
## Yalnız bulduğu yerin resmini kaydeder (değişen yer kırmızı).

const LIMIT := 14 ## Bu kadar pikselden azı yazılmaz.

var main: Node
var n := 0
var maps: PackedStringArray
var stops: Array[Vector3] = []
var id := ""
var first: Image
var folder := ""

func _grab() -> Image:
	RenderingServer.force_draw(false)
	return root.get_texture().get_image()

func _compare(a: Image, b: Image, name: String, gap: float) -> void:
	var red := 0
	var out := b.duplicate() as Image
	var da := a.get_data()
	var db := b.get_data()
	var step := 3 if a.get_format() == Image.FORMAT_RGB8 else 4
	var wide := a.get_width()
	var sum := Vector2.ZERO
	for i in range(0, da.size(), step):
		if absi(da[i] - db[i]) + absi(da[i + 1] - db[i + 1]) + absi(da[i + 2] - db[i + 2]) > gap:
			red += 1
			var at := Vector2i((i / step) % wide, (i / step) / wide)
			sum += Vector2(at)
			out.set_pixelv(at, Color.RED)
	if red > LIMIT:
		print("TITREME %s %d piksel, ortası %s" % [name, red, (sum / red).round()])
		out.save_png("%s/%s.png" % [folder, name])

func _process(_delta: float) -> bool:
	var args := OS.get_cmdline_user_args()
	if main == null:
		seed(5)
		(load("res://game/scripts/core/settings.gd") as GDScript).values["kalite"] = float(OS.get_environment("KALITE"))
		(load("res://game/scripts/ui/menu.gd") as GDScript).skip = true
		main = (load("res://game/scenes/main.tscn") as PackedScene).instantiate()
		root.add_child(main)
		maps = args[0].split(",")
		folder = args[1]
		return false
	n += 1
	RenderingServer.render_loop_enabled = false
	paused = false
	for layer in main.find_children("*", "CanvasLayer", true, false):
		(layer as CanvasLayer).visible = false
	if n % 16 == 1:
		if stops.is_empty():
			if maps.is_empty():
				print("TITREME bitti")
				quit()
				return true
			id = maps[0]
			maps.remove_at(0)
			seed(5)
			main.load_map(id)
			main.town.return_at = Vector3.INF
			main.town._set_zone(false)
			main.swarm_view.clear()
			var f: RefCounted = (load("res://game/scripts/map/furnisher.gd") as GDScript).new()
			f.grid = main.room.grid
			if main.exit_at != Vector3.INF:
				f._find_path(main.room.tile_at(main.start_at), main.room.tile_at(main.exit_at))
				for k in 6:
					stops.append(f.center(f.walk[(f.walk.size() - 1) * k / 5]))
			else:
				stops = [main.start_at, Vector3(0, 0, -4)]
		main.town._place(stops[0])
	elif n % 16 == 15:
		var at := stops[0]
		stops.pop_front()
		Engine.time_scale = 0.0
		main.camera.set_process(false)
		var name := "%s_%d" % [id, stops.size()]
		_grab()
		var a := _grab()
		main.camera.global_position += Vector3(0.003, 0.003, 0.0)
		_compare(a, _grab(), name + "_titreme", 210.0)
		var layers: Node3D = main.room.painted.layers
		for way: Vector3 in [Vector3(1.19, 0, 0), Vector3(-1.19, 0, 0), Vector3(0, 0, -1.19), Vector3(0, 0, 1.19)]:
			main.camera.follow(main.player)
			layers._seen.origin = Vector3.INF
			layers.refresh(main.camera)
			main.camera.global_position += way
			layers.refresh(main.camera)
			var late := _grab()
			layers._seen.origin = Vector3.INF
			layers.refresh(main.camera)
			_compare(late, _grab(), "%s_belirme_%d%d" % [name, signi(roundi(way.x)), signi(roundi(way.z))], 60.0)
		main.camera.set_process(true)
		Engine.time_scale = 1.0
	return false
