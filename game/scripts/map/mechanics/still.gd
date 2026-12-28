extends "res://game/scripts/map/mechanics/kind.gd"
## Durgun balon (GDD 17): ocağın donduğu andan kalma küre. İçinde her şey yarı hızda, mermi çeyrek hızdadır; mermiyi içinde bırakıp çıkmak silahtır.
## Hazırlık: havada asılı kar taneleri. An: ses boğulur, renk solar. Çevre: içindeki tanecik kıpırdamaz. İz: çıkınca biriken kar birden düşer. Ses: uzayan tek nota.

const PALE := Color(0.78, 0.84, 1.0)

var balls: Array[Dictionary] = [] ## {"at", "r", "t", "tohum", "icinde"}

func place() -> void:
	for tile in land.pick(rng, int(cfg["sayi"]), 5.0):
		balls.append({"at": land.room.tile_center(tile), "r": float(cfg["yaricap"]) * rng.randf_range(0.85, 1.1), "tohum": rng.randf() * TAU, "icinde": false, "kar": 0.0})

func clear() -> void:
	balls.clear()

func _ball(at: Vector3) -> Dictionary:
	for b in balls:
		if land.flat(b["at"], at) < b["r"]:
			return b
	return {}

func affects(at: Vector3) -> Dictionary:
	return {"yavas": float(cfg["yavas"]), "durgun_mermi": float(cfg["mermi"])} if not _ball(at).is_empty() else {}

func tick(delta: float) -> void:
	for b in balls:
		var inside: bool = land.flat(b["at"], land.player.position) < b["r"]
		if inside:
			b["kar"] = minf(b["kar"] + delta, 3.0)
		if inside != b["icinde"]:
			b["icinde"] = inside
			land.say("durgun_nota" if inside else "durgun_biter", b["at"])
			if not inside:
				_drop_snow(b)
	# Mermi: kalan yolu kısalmaz, yalnız ağırlaşır.
	var slow := 1.0 - float(cfg["mermi"])
	for shot: Dictionary in land.swarm.shots:
		if not _ball(shot["pos"]).is_empty():
			shot["pos"] -= shot["dir"] * float(shot["speed"]) * delta * slow
			shot["left"] += delta * slow
	if land.main:
		for shot: Dictionary in land.main.arsenal_view.arsenal.shots:
			if not _ball(shot["pos"]).is_empty():
				shot["pos"] -= shot["vel"] * delta * slow
				shot["left"] += delta * slow

func _drop_snow(b: Dictionary) -> void:
	var s: Node3D = land.stage()
	if s and s.seen(b["at"], 15.0):
		for n in 6 + int(b["kar"] * 4.0):
			var a := rng.randf() * TAU
			var far: float = b["r"] * sqrt(rng.randf())
			s.sprites.fly(Sprites.SPARK, Sprites.FACE, b["at"] + Vector3(cos(a) * far, rng.randf_range(0.8, 2.6), sin(a) * far), Vector3(0, -0.4, 0), 1.2, 0.13, 0.1, PALE, 0.7, 7.0)
		s.sprites.mark(Sprites.FROST, b["at"], b["r"] * 1.6, 12.0, Color(PALE, 0.4), rng.randf() * TAU)
	b["kar"] = 0.0

func stride(at: Vector3, move: Vector2, _delta: float, _rush: bool) -> Vector2:
	return move * float(cfg["yavas"]) if not _ball(at).is_empty() else move

func pace(s: RefCounted, i: int, move: Vector3, _delta: float) -> Vector3:
	return move * float(cfg["yavas"]) if not _ball(s.pos[i]).is_empty() else move

func draw(s: Node3D, _delta: float) -> void:
	for b in balls:
		if not s.seen(b["at"], 17.0):
			continue
		var at: Vector3 = b["at"]
		var r: float = b["r"]
		var strong := 1.0 if b["icinde"] else 0.65
		s.sprites.now(Sprites.RING, Sprites.FLAT, at + Vector3(0, 0.12, 0), r * 2.05, 0.0, Color(PALE, 0.85 * strong), 0.9)
		s.sprites.now(Sprites.GLOW, Sprites.FACE, at + Vector3(0, r * 0.5, 0), r * 2.3, 0.0, Color(0.5, 0.58, 0.95, 0.34 * strong), 1.0)
		for n in 9: # Asılı taneler: hiç kıpırdamaz, yalnız ışığı yakalayınca parlar.
			var a: float = b["tohum"] + n * 2.4
			var far: float = r * (0.25 + 0.08 * n)
			var blink := 0.55 + 0.45 * sin(land.player.position.x * 1.3 + land.player.position.z + n * 1.7)
			s.sprites.now(Sprites.SPARK, Sprites.FACE, at + Vector3(cos(a) * far, 0.5 + fposmod(n * 0.618, 1.0) * r * 0.85, sin(a) * far), 0.26, 0.0, Color(PALE, blink * strong), 1.0, a)
