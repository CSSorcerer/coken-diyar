extends RefCounted
## Bölgeye öbek öbek canavar yerleştirir (GDD 03).
static func populate(s: RefCounted, cfg: Dictionary, types: Array, player_pos: Vector3) -> void:
	for p in int(cfg["sayi"]):
		var center: Vector3 = s.ground.spawn_point(s.rng, player_pos, cfg["en_az_uzaklik"])
		var id: String = types[s.rng.randi_range(0, types.size() - 1)]
		var rank := 1 if s.rng.randf() < float(cfg["sampiyon_sans"]) else 0
		if p < int(cfg.get("benzersiz", 0)):
			rank = 2
		for n in s.rng.randi_range(int(cfg["boyut"][0]), int(cfg["boyut"][1])):
			var at := center + Vector3(s.rng.randf_range(-1.6, 1.6), 0, s.rng.randf_range(-1.6, 1.6))
			if not s.ground.is_walkable(at) or s.ground.is_blocked(at):
				at = center
			# Öbeğin ilki şampiyon ya da benzersiz olabilir.
			s.spawn(id, at, 0.0, p, rank if n == 0 else 0)
