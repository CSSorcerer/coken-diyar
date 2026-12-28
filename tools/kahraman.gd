extends RefCounted
## Resim ve ölçüm araçlarında kahraman seçimi: `KAHRAMAN=CHR_002 bash tools/vitrin.sh ...`. Boşsa Kurye.
static func pick() -> void:
	var id := OS.get_environment("KAHRAMAN")
	if id != "":
		load("res://game/scripts/core/roster.gd").create("Thea", id, "user://save.json")
