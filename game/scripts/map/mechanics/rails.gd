extends "res://game/scripts/map/mechanics/kind.gd"
## Ray hattı (GDD 17): bölgeyi boydan boya geçen düz hat. Haritanın ray tuzağı (TRP_013) üstünde gidip gelir; Başıboş Vagon rayda hızlanır.
## Hat haç kuralına dayanır (06): sırası ya da sütunu baştan sona boş olan yer seçilir. Karosu çökmez, süs konmaz.

var lines: Array[Dictionary] = [] ## {"a", "b", "yon": birim yön, "karo": [..]}

func place() -> void:
	for turn: Array in [[Vector2i.RIGHT, int(cfg["yatay"])], [Vector2i.DOWN, int(cfg["dikey"])]]:
		for n in int(turn[1]):
			var run := _longest(turn[0])
			if run.size() >= 6:
				_lay(run, turn[0])
	var types: Array = land.traps.types.filter(func(id: String) -> bool: return land.traps.defs[id].get("davranis", "") == "ray")
	for line in lines:
		if not types.is_empty():
			land.traps.add_line(types[rng.randi_range(0, types.size() - 1)], line, rng.randf_range(0.0, 4.0))

func clear() -> void:
	lines.clear()

## O yönde en uzun boş koşular arasından biri; öbür hatlardan en az dört karo uzak.
func _longest(way: Vector2i) -> Array[int]:
	var grid: RefCounted = land.room.grid
	var runs: Array = []
	var best := 0
	for k in (grid.height if way.x else grid.width):
		var run: Array[int] = []
		if lines.any(func(l: Dictionary) -> bool: return l["way"] == way and absi(l["sira"] - k) < 4):
			continue
		for n in (grid.width if way.x else grid.height) + 1:
			var tile: int = -1 if n >= (grid.width if way.x else grid.height) else (k * grid.width + n if way.x else n * grid.width + k)
			if tile >= 0 and grid.state[tile] == land.TileGrid.SAGLAM and not land._taken.has(tile):
				run.append(tile)
				continue
			if run.size() >= 6:
				runs.append(run)
				best = maxi(best, run.size())
			run = []
	runs = runs.filter(func(r: Array) -> bool: return r.size() >= best * 0.8)
	return [] as Array[int] if runs.is_empty() else runs[rng.randi_range(0, runs.size() - 1)]

func _lay(run: Array[int], way: Vector2i) -> void:
	var grid: RefCounted = land.room.grid
	var yaw := 0.0 if way.x else -PI / 2.0
	for n in run.size():
		land.keep(run[n], true)
		var at: Vector3 = land.room.tile_center(run[n])
		var last := n == run.size() - 1
		if n == 0 or last:
			land.prop("ray_bitis", at, yaw + (0.0 if last else PI))
		else:
			land.prop("ray_duz", at, yaw + PI * (n % 2))
	lines.append({"a": land.room.tile_center(run[0]), "b": land.room.tile_center(run[-1]), "yon": Vector3(way.x, 0, way.y), "karo": run, "way": way, "sira": run[0] / grid.width if way.x else run[0] % grid.width})

func affects(at: Vector3) -> Dictionary:
	for line in lines:
		var off: Vector3 = at - line["a"]
		var along := off.dot(line["yon"])
		if along > -0.8 and along < (line["a"] as Vector3).distance_to(line["b"]) + 0.8 and absf((off - (line["yon"] as Vector3) * along).length()) < 0.7:
			return {"ray": line["yon"], "hiz": float(cfg["vagon_hiz_kat"])}
	return {}
