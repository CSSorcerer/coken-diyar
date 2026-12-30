extends SceneTree
## Oyunun her betiği derleniyor mu? `godot --headless --script tests/derlenir.gd`. run.gd ses düğümünü isteyenleri açamaz; burada düğümler ayaktadır.
## (0.20.0'da üç kahramanın yetenek görüntüsü bir işlev imzası değişince derlenmiyordu ve hiçbir sınama görmüyordu.)

func _process(_delta: float) -> bool:
	var bad: PackedStringArray = []
	var total := _walk("res://game", bad)
	for path in bad:
		print("HATA derlenmiyor: " + path)
	print("DERLENIR: %d betik, %d hata" % [total, bad.size()])
	quit(1 if not bad.is_empty() else 0)
	return true

func _walk(folder: String, bad: PackedStringArray) -> int:
	var total := 0
	for file in DirAccess.get_files_at(folder):
		var path := folder + "/" + file
		if file.ends_with(".gd"):
			total += 1
			var script := load(path) as GDScript
			if script == null or not script.can_instantiate():
				bad.append(path)
		elif file.ends_with(".gdshader"):
			total += 1
			if load(path) == null:
				bad.append(path)
	for part in DirAccess.get_directories_at(folder):
		total += _walk(folder + "/" + part, bad)
	return total
