extends SceneTree
## Web açılış ekranının resmini oyunun kendi sahnesinden çeker (kare; dik ve yatay ekrana kırpılır).
## `xvfb-run -a -s "-screen 0 1200x1200x24" godot --audio-driver Dummy --rendering-driver opengl3 --resolution 1200x1200 --fixed-fps 60 --script tools/kapak.gd -- MAP_001 0.3 -20 5 /tmp/k.png`
## Sırası: harita, yolun neresi (0-1), kameranın yönü (derece), uzaklığı, resim. Sonra `python3 tools/web/kapak.py`.

var main: Node
var n := 0

func _process(_delta: float) -> bool:
	var args := OS.get_cmdline_user_args()
	if main == null:
		seed(5)
		(load("res://game/scripts/core/settings.gd") as GDScript).values["kalite"] = 2.0
		(load("res://game/scripts/ui/menu.gd") as GDScript).skip = true
		main = (load("res://game/scenes/main.tscn") as PackedScene).instantiate()
		root.add_child(main)
		return false
	n += 1
	var hero: Node3D = main.player
	if n == 3:
		main.load_map(args[0])
		main.town.return_at = Vector3.INF
		main.town._set_zone(false)
		main.swarm_view.swarm.clear()
		hero.health.setup(100000.0)
		for layer in main.find_children("*", "CanvasLayer", true, false):
			(layer as CanvasLayer).visible = false
		var f: RefCounted = (load("res://game/scripts/map/furnisher.gd") as GDScript).new()
		f.grid = main.room.grid
		f._find_path(main.room.tile_at(main.start_at), main.room.tile_at(main.exit_at))
		main.town._place(f.center(f.walk[int((f.walk.size() - 1) * float(args[1]))]))
	if n < 4:
		return false
	var turn := deg_to_rad(float(args[2]))
	hero.rotation.y = turn + 0.35
	var cam: Camera3D = main.camera
	cam.set_process(false)
	cam.fov = 42.0
	cam.global_position = hero.position + Vector3(sin(turn), 0.42, cos(turn)) * float(args[3])
	cam.look_at(hero.position + Vector3(0, 1.25, 0))
	if n < 50:
		return false
	root.get_texture().get_image().save_png(args[4])
	quit()
	return true
