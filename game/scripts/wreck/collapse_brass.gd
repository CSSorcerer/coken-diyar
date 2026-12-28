extends RefCounted
## Kül Ocağı ve Saat Kulesi'nin kırılanları (GDD 17, takım MDL_092): boru patlar, kadran dökülür, çark dilimlenir, mektup dağı yayılır. `w`: ruin.gd.

const Collapse := preload("res://game/scripts/wreck/collapse.gd")
const STEAM := Color(0.86, 0.83, 0.84)

static func run(w: Node3D, prop: Dictionary, kind: String, way: Vector3) -> void:
	var at: Vector3 = prop["at"]
	match kind:
		"boru": # Hat patlar: kopan ağız bir süre buhar kusar, vanası yuvarlanır.
			Collapse._swap(w, prop, w.kit.name_of("boru_kirik"), Basis.IDENTITY)
			Collapse._burst(w, at + Vector3(0, 0.9, 0), way, 6, 3.6, 0.7)
			for n in 14:
				w.puffs._add(at + Vector3(0, 0.7, 0), Vector3(w.rng.randf_range(-0.5, 0.5), w.rng.randf_range(1.6, 3.6), w.rng.randf_range(-0.5, 0.5)) + way * 0.5, w.rng.randf_range(0.7, 1.9), 0.3, 1.3, 0.5, STEAM)
		"numara": # Rulosu boşalır: yüzlerce 0024.
			Collapse._swap(w, prop, w.kit.name_of("disli_parca_1"), Basis.IDENTITY)
			Collapse._burst(w, at + Vector3(0, 0.9, 0), way, 5, 2.8, 0.55)
		"mektup": # Dağ yayılır, altından kül çıkar; ağır değildir, ses çıkarmaz.
			var wide: float = (prop["durus"] as Basis).get_scale().x
			Collapse._swap(w, prop, "", Basis.from_scale(Vector3(1.25, 0.28, 1.25)))
			w.puffs.dust(at + Vector3(0, 0.3, 0), 4, 0.8 * wide, way * 0.3, 0.4)
		"disli": # Dilimlenir; bir parçası döne döne gider, dibi yolu kesmeyi sürdürür.
			Collapse._brace(w, at, 0.8, way, 0.2)
			Collapse._swap(w, prop, w.kit.name_of("disli_parca_0"), Basis.from_scale(Vector3.ONE * 1.25))
			Collapse._burst(w, at + Vector3(0, 0.8, 0), way, 12, 4.0)
			w.trace("iri_1_kirik", Collapse.beside(w, at, way, 1.6), w.rng.randf() * TAU, 0.9)
		"kadran": # Camı dökülür, kolu düşer, kasnağı çöker; saat son kez bir dakika ilerler.
			Collapse._brace(w, at, 1.4, way, 0.4)
			Collapse._swap(w, prop, "", Basis.from_scale(Vector3(1.0, 0.42, 1.0)))
			Collapse._burst(w, at + Vector3(0, 1.4, 0), way, 18, 4.2)
			w.trace("ibre_kirik", Collapse.beside(w, at, way, 1.7), w.rng.randf() * TAU, 1.0)
	if kind in ["numara", "mektup"]:
		_papers(w, at, 12 if kind == "mektup" else 8)

## Havalanan zarflar: kırılan her şeyin içinden mektup çıkar.
static func _papers(w: Node3D, at: Vector3, count: int) -> void:
	for land in w.get_tree().get_nodes_in_group("olay_sahnesi") if w.is_inside_tree() else []:
		land.sprites.burst(land.sprites.LETTER, land.sprites.TUMBLE, at + Vector3(0, 0.5, 0), count, 2.6, 2.4, 0.3, Color(0.88, 0.82, 0.68), 0.08, 2.4, Vector3(0, 2.2, 0), 1.3)
