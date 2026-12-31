extends SceneTree
var main: Node
var n := 0
func _process(_d: float) -> bool:
	if main == null:
		seed(5)
		(load("res://game/scripts/core/settings.gd") as GDScript).values["kalite"] = 0.0
		(load("res://game/scripts/ui/menu.gd") as GDScript).skip = true
		main = (load("res://game/scenes/main.tscn") as PackedScene).instantiate()
		root.add_child(main)
		return false
	n += 1
	if n < 3:
		return false
	var id: String = "MAP_012" if n % 2 else "MAP_002"
	main.load_map(id)
	main.town.return_at = Vector3.INF
	main.town._set_zone(false)
	main.town._place(main.start_at)
	main.swarm_view.swarm.clear()
	main.get_node("Emanetler")._process(0.01)
	main.traps.land.tick(0.01)
	var tale: RefCounted = main.traps.land.by["hikaye"].tale
	print(id, " ", main.map_seed, " ", tale.told, " kutu ", tale.boxes.size(), " ev ", tale.windows.size(), " araba ", tale.carts.size(), " at ", tale.carts.size() and main.traps.land.by["hikaye"].props("at_mantar").size())
	return n > 14
