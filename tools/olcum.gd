extends SceneTree
## Görüntü bütçesi ölçümü (GDD 11). `tools/olcum.sh <harita> <kalite> [resim]`. Gerçek hızı değil, işin miktarını ölçer.

const BUDGET := {"cizim": 150, "ucgen": 150000, "doku_mb": 256.0}

var main: Node
var n := 0
var worst := {"cizim": 0, "ucgen": 0, "doku_mb": 0.0}

func _process(_delta: float) -> bool:
	var args := OS.get_cmdline_user_args()
	if main == null:
		seed(5)
		(load("res://game/scripts/core/settings.gd") as GDScript).values["kalite"] = float(args[1])
		(load("res://game/scripts/ui/menu.gd") as GDScript).skip = true
		main = (load("res://game/scenes/main.tscn") as PackedScene).instantiate()
		root.add_child(main)
		return false
	n += 1
	# --fixed-fps gerekir: yalnız ölçülen kareler çizilir.
	RenderingServer.render_loop_enabled = n % 30 > 26
	if n == 3 and args[0] != "kasaba":
		main.load_map(args[0])
		main.town.return_at = Vector3.INF
		main.town._set_zone(false)
		main.town._place(main.start_at)
		main.player.health.setup(100000.0)
		# En kalabalık an: çevrede uyanık 50 canavar.
		for i in 50:
			var at: Vector3 = main.player.position + Vector3.RIGHT.rotated(Vector3.UP, i * 0.7) * (3.0 + i * 0.12)
			main.swarm_view.swarm.spawn("ENM_00%d" % (1 + i % 3), main.room.nearest_safe(at), 0.0)
	if n > 20 and n % 30 == 29:
		worst["cizim"] = maxi(worst["cizim"], RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
		worst["ucgen"] = maxi(worst["ucgen"], RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))
		worst["doku_mb"] = maxf(worst["doku_mb"], RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TEXTURE_MEM_USED) / 1048576.0)
	if n < 210:
		return false
	if args.size() > 2:
		root.get_texture().get_image().save_png(args[2])
	var over := ""
	for key: String in BUDGET:
		if worst[key] > BUDGET[key] and args[1] == "0":
			over += " %s AŞTI" % key
	print("OLCUM %s kalite %s: çizim %d · üçgen %d · doku %.0f MB%s" % [args[0], args[1], worst["cizim"], worst["ucgen"], worst["doku_mb"], over])
	quit(1 if over != "" else 0)
	return true
