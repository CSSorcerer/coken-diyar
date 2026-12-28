extends RefCounted
const Traits := preload("res://game/scripts/enemies/traits.gd")
const Difficulty := preload("res://game/scripts/core/difficulty.gd")
const Act1 := preload("res://game/scripts/enemies/act1.gd")

## Bölgeye öbek öbek canavar yerleştirir (GDD 03).
static func populate(s: RefCounted, cfg: Dictionary, types: Array, player_pos: Vector3) -> void:
	for p in int(cfg["sayi"]):
		var center: Vector3 = s.ground.spawn_point(s.rng, player_pos, cfg["en_az_uzaklik"])
		var id: String = types[s.rng.randi_range(0, types.size() - 1)]
		var rank := 1 if s.rng.randf() < float(cfg["sampiyon_sans"]) + Difficulty.value("sampiyon_art") else 0
		if p < int(cfg.get("benzersiz", 0)):
			rank = 2
		var size: int = s.rng.randi_range(int(cfg["boyut"][0]), int(cfg["boyut"][1]))
		if s.defs[id].has("obek_boyut"): # Kimi canavar az kişiyle gezer.
			size = s.rng.randi_range(int(s.defs[id]["obek_boyut"][0]), int(s.defs[id]["obek_boyut"][1]))
		var lord := ""
		for n in size + _mates(s, id):
			var at := center + Vector3(s.rng.randf_range(-1.6, 1.6), 0, s.rng.randf_range(-1.6, 1.6))
			if not s.ground.is_walkable(at) or s.ground.is_blocked(at):
				at = center
			# Öbeğin ilki şampiyon ya da benzersiz olabilir.
			var who: String = id if n < size else s.defs[id]["yoldas"]
			if not s.spawn(who, at, 0.0, p, rank if n == 0 else 0):
				return
			var i: int = s.count() - 1
			if n == 0:
				lord = s.title[i]
			elif lord != "":
				Traits.follow(s, i, lord)
			if s.defs[who].get("davranis", "") == "gomulu":
				Act1.bury(s, i)
			else:
				s.Act2.settle(s, i)

## Yalnız gezmeyen canavarın yanındakiler (Yasçı'nın cemaati).
static func _mates(s: RefCounted, id: String) -> int:
	var data: Dictionary = s.defs[id]
	return s.rng.randi_range(int(data["yoldas_adet"][0]), int(data["yoldas_adet"][1])) if data.has("yoldas") else 0
