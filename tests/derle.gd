extends SceneTree
## Her betik derlenir mi? Yalnız oyunda yüklenen bir dosyanın hatasını öteki sınamalar görmez (0.20.0'da yandaşların çizimi böyle kaybolmuştu).
## `godot --headless --script tests/derle.gd`; ilk karede koşar, çünkü Db ve Audio ancak o zaman tanınır.

func _process(_delta: float) -> bool:
	var bad := 0
	var count := 0
	var open := ["res://game", "res://tools", "res://tests"]
	while not open.is_empty():
		var folder: String = open.pop_back()
		for sub in DirAccess.get_directories_at(folder):
			open.append(folder + "/" + sub)
		for file in DirAccess.get_files_at(folder):
			if not file.ends_with(".gd"):
				continue
			count += 1
			var script := load(folder + "/" + file) as GDScript
			if script == null or not script.can_instantiate():
				bad += 1
				print("  - derlenmiyor: %s/%s" % [folder, file])
	print("DERLE: %d betik, %d bozuk" % [count, bad])
	quit(1 if bad > 0 or count == 0 else 0)
	return true
