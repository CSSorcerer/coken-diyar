extends RefCounted
## Spor bulutları (GDD 17): içinde kalan zehirlenir, ateş değince fitil yanar ve patlar, komşusunu da patlatır.
## Canavar, boss ve bölge mekaniği aynı listeyi kullanır: `s.clouds`. Sayılar `denge.json: bulut`.

const BEAT := 0.5 ## Soluma aralığı.

static var _rules := {}

static func rules() -> Dictionary:
	if _rules.is_empty():
		_rules = JSON.parse_string(FileAccess.get_file_as_string("res://data/denge.json"))["bulut"]
	return _rules

## `how`: {"etki": {...}, "sifa": oran}. `sifa` varsa içindeki canavar iyileşir (Küf Hanım).
static func add(s: RefCounted, at: Vector3, radius: float, time: float, how := {}) -> void:
	if s.clouds.size() >= int(rules()["en_cok"]):
		s.clouds.pop_front()
	s.clouds.append({"pos": Vector3(at.x, 0, at.z), "yari": radius, "left": time, "tam": time, "etki": how.get("etki", {}), "sifa": float(how.get("sifa", 0.0)), "vur": 0.35, "tohum": s.rng.randf()})
	s.did.emit("spor", at, {"yari": radius})

## Yarıçaba değen bulutların fitili yanar.
static func ignite(s: RefCounted, at: Vector3, radius: float) -> void:
	for c: Dictionary in s.clouds:
		if not c.has("fitil") and Vector2(c["pos"].x - at.x, c["pos"].z - at.z).length() <= float(c["yari"]) + radius:
			c["fitil"] = float(rules()["fitil_sn"])
			s.did.emit("spor_fitil", c["pos"], {"yari": float(c["yari"]) * float(rules()["patlama_kat"]), "sure": c["fitil"]})

static func tick(s: RefCounted, delta: float, hero: Vector3) -> void:
	s.Act3.Act4.world(s, delta, hero)
	for n in range(s.clouds.size() - 1, -1, -1):
		var c: Dictionary = s.clouds[n]
		c["left"] -= delta
		if c.has("fitil"):
			c["fitil"] -= delta
			if c["fitil"] <= 0.0:
				s.clouds.remove_at(n)
				_blast(s, c)
				continue
		if c["left"] <= 0.0:
			s.clouds.remove_at(n)
			continue
		c["vur"] -= delta
		if c["vur"] > 0.0:
			continue
		c["vur"] = BEAT
		if not (c["etki"] as Dictionary).is_empty() and Vector2(c["pos"].x - hero.x, c["pos"].z - hero.z).length() <= c["yari"]:
			s.breath.append(c["etki"])
		for i: int in s.count():
			if s.pos[i].distance_to(c["pos"]) > float(c["yari"]):
				continue
			if s.fx[i].has("yanik"): # Yanan canavar bulutu tutuşturur.
				ignite(s, s.pos[i], 0.0)
			elif c["sifa"] > 0.0:
				s.hp[i] = minf(s.hp[i] + s.mind[i]["tam"] * c["sifa"] * BEAT, s.mind[i]["tam"])

static func _blast(s: RefCounted, c: Dictionary) -> void:
	var wide: float = float(c["yari"]) * float(rules()["patlama_kat"])
	s.omens.append({"ad": "spor_patla", "pos": c["pos"], "yari": wide, "left": 0.0, "hasar": float(rules()["kahraman_hasar"]) * s.damage_power, "nasil": {"tur": "ates", "etki": {"yanik": [2.0, 2.0]}}})
	ignite(s, c["pos"], wide)
	for i in range(s.count() - 1, -1, -1):
		if s.falling[i] <= 0.0 and Vector2(s.pos[i].x - c["pos"].x, s.pos[i].z - c["pos"].z).length() <= wide + s.girth(i):
			s.hit(i, s.mind[i]["tam"] * float(rules()["boss_oran" if s.Harm.boss(s, i) == "boss" else "can_oran"]), "ates")
