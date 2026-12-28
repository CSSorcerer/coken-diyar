extends RefCounted
## Boştayken dünya (GDD 15): kemik başında bekleyen karga, köşedeki fare, karanlıktan kopan yarasa, savrulan yaprak, uzaktaki kafile.
## Az ve anlamlı: karga ölüyü, fare yiyeceği, yarasa karanlığı gösterir. Hepsi kaçar; hiçbiri oyunu etkilemez.

const Sprites := preload("res://game/scripts/fx/sprites.gd")
const FEAR := 3.6
const HOMES := {"karga": ["kemikler", "mezar_kirik", "kafatasi_yigini"], "yarasa": ["sutun", "zincir", "orumcek"], "fare": ["vazo_0", "vazo_1", "moloz_1", "cuval", "fici", "kasalar"]}
const MOST := 14 ## Bölgede en çok bu kadar yuva.

var s: Node3D
var _beasts: Array[Dictionary] = []
var _walkers: Array[Dictionary] = []
var _leaf := 0.0
var _look := ""

func start() -> void:
	pass

func enter() -> void:
	_look = s.ground().painted.look
	_beasts.clear()
	var plan: Dictionary = s.cfg["hayvan"].get(_look, {})
	if plan.is_empty():
		return
	_settle(plan["tur"], int(plan["adet"]))
	_settle("fare", int(plan.get("fare", 0)))
	_walkers.clear()
	for n in 5:
		_walkers.append({"x": (n - 2.0) * 1.7, "cell": [Sprites.WALKER, Sprites.WALKER_B, Sprites.WALKER_C, Sprites.WALKER, Sprites.WALKER_C][n], "z": -s.rng.randf()})

## Yuvaları süslerden seçer: her hayvanın orada bulunma nedeni var.
func _settle(kind: String, density: int) -> void:
	if density == 0:
		return
	var homes: Array[Vector3] = []
	var props: Dictionary = s.ground().painted.props
	for cell: Vector2i in props:
		for prop: Dictionary in props[cell]:
			if prop["tur"] in HOMES[kind] and s.standing(prop["at"] + Vector3(0.5, 0, 0.5)) and s.standing(prop["at"]) or (kind == "yarasa" and prop["tur"] in HOMES[kind]):
				homes.append(prop["at"])
	var step := maxi(homes.size() / MOST, 1)
	for k in range(0, mini(homes.size(), MOST * step), step):
		if s.rng.randi_range(0, 5) >= density:
			continue
		for n in (3 if kind == "yarasa" else 1):
			var at := homes[k] + Vector3(s.rng.randf_range(0.35, 0.7) * (1.0 if n % 2 else -1.0), 2.6 if kind == "yarasa" else 0.0, s.rng.randf_range(0.3, 0.6))
			_beasts.append({"tur": kind, "at": at, "ev": at, "t": s.rng.randf() * 9.0, "yon": 1.0 if s.rng.randf() < 0.5 else -1.0, "kac": 0.0, "hiz": Vector3.ZERO})

## Gürültü ve hava dalgası yakındakileri kaldırır.
func scare(at: Vector3, wide: float) -> void:
	for b in _beasts:
		if b["kac"] == 0.0 and Vector2(b["at"].x - at.x, b["at"].z - at.z).length() < wide + 1.0:
			_flee(b, at)

func _flee(b: Dictionary, from: Vector3) -> void:
	var away := Vector3(b["at"].x - from.x, 0, b["at"].z - from.z).normalized().rotated(Vector3.UP, s.rng.randf_range(-0.5, 0.5))
	b["kac"] = 0.001
	b["yon"] = signf(away.x) if absf(away.x) > 0.05 else 1.0
	match b["tur"]:
		"karga":
			b["hiz"] = away * 3.6 + Vector3(0, 2.6, 0)
			for n in 2:
				s.sprites.fly(Sprites.FEATHER, Sprites.TUMBLE, b["at"] + Vector3(0, 0.4, 0), away * 0.5 + Vector3(s.rng.randf_range(-0.5, 0.5), 1.6, 0), 5.0, 0.24, 0.24, Color.WHITE, 0.0, 1.4, 1.2, 3.0)
			s.puff(b["at"], 1, 0.4, 0.2)
			s.say("kanat")
		"yarasa":
			b["hiz"] = away * 4.4 + Vector3(0, 0.3, 0)
			s.say("kanat")
		"fare":
			b["hiz"] = away * 4.6
			s.say("fare")

func tick(delta: float) -> void:
	_animals(delta)
	_leaves(delta)
	_procession(delta)

func _animals(delta: float) -> void:
	var hero: Vector3 = s.hero()
	var out: Sprites = s.sprites
	for b in _beasts:
		b["t"] += delta
		if b["kac"] > 0.0:
			b["kac"] += delta
			var wild: Vector3 = b["hiz"]
			if b["tur"] == "yarasa": # Yarasa düz uçmaz.
				wild += Vector3(sin(b["t"] * 9.0), cos(b["t"] * 7.0) * 1.2, cos(b["t"] * 8.3)) * 2.2
			b["at"] += wild * delta
			if b["kac"] > 3.0:
				if s.seen(b["ev"], 17.0) or b["kac"] < 45.0:
					continue
				b["at"] = b["ev"] # Kahraman uzaklaşınca yerine döner.
				b["kac"] = 0.0
			elif b["tur"] == "fare" and not s.standing(b["at"]):
				b["kac"] = 3.1 # Kenardan aşağı, deliğine.
		if not s.seen(b["at"], 16.0):
			continue
		if b["kac"] == 0.0 and Vector2(b["at"].x - hero.x, b["at"].z - hero.z).length() < FEAR:
			_flee(b, hero)
		var flap := int(b["t"] * 14.0)
		match b["tur"]:
			"karga":
				if b["kac"] == 0.0: # Kemiği gagalar, arada etrafa bakar.
					var peck := maxf(sin(b["t"] * 1.3) - 0.72, 0.0) * 1.6
					if fmod(b["t"], 7.0) < delta:
						b["yon"] = -b["yon"]
					out.now(Sprites.CROW_SIT, Sprites.FACE, b["at"] + Vector3(0, 0.36, 0), 0.72 * b["yon"], 0.72, Color(1.35, 1.35, 1.5), 0.0, -peck * b["yon"])
				else:
					out.now(Sprites.CROW + [0, 1, 2, 1][flap % 4], Sprites.FACE, b["at"] + Vector3(0, 0.4, 0), 1.0 * b["yon"], 1.0, Color(1.35, 1.35, 1.5), 0.0, 0.3 * b["yon"])
			"yarasa":
				if b["kac"] > 0.0:
					out.now(Sprites.BAT + flap % 2, Sprites.FACE, b["at"], 0.8, 0.8, Color(1.3, 1.2, 1.4), 0.0, sin(b["t"] * 6.0) * 0.4)
			"fare":
				if b["kac"] == 0.0:
					out.now(Sprites.RAT, Sprites.FACE, b["at"] + Vector3(0, 0.12, 0), 0.5 * b["yon"], 0.5, Color.WHITE, 0.0, 0.06 * sin(b["t"] * 11.0) * floorf(fmod(b["t"], 2.0)))
				else:
					out.now(Sprites.RAT + flap % 2, Sprites.FACE, b["at"] + Vector3(0, 0.12, 0), 0.52 * b["yon"], 0.52, Color.WHITE, 0.0)

func _leaves(delta: float) -> void:
	var rate: float = s.cfg["yaprak"].get(_look, 0.0)
	if rate <= 0.0:
		return
	_leaf -= delta
	if _leaf > 0.0:
		return
	_leaf = rate * s.rng.randf_range(0.6, 1.5)
	var at: Vector3 = s.hero() + Vector3(s.rng.randf_range(-12, 6), s.rng.randf_range(2.5, 5.0), s.rng.randf_range(-9, 4))
	s.sprites.fly(Sprites.LEAF + s.rng.randi_range(0, 1), Sprites.TUMBLE, at, Vector3(s.rng.randf_range(0.9, 1.9), 0.2, s.rng.randf_range(-0.2, 0.4)), 8.0, 0.24, 0.24, Color.WHITE, 0.0, s.rng.randf_range(0.35, 0.7), 0.12, s.rng.randf_range(1.5, 3.5))

## Boşluğun dibindeki yoldan geçen kafile: fener taşıyan, tabut taşıyan, kürekli. Kenardan bakan görür; hiç yaklaşmazlar.
func _procession(delta: float) -> void:
	if not _look in ["mezarlik", "mezarlik_yolu", "arena"]:
		return
	var out: Sprites = s.sprites
	var hero: Vector3 = s.hero()
	var tiles: Node3D = s.ground()
	var side := 1.0 if hero.x >= 0.0 else -1.0
	var edge: float = side * (tiles.grid.width * tiles.tile_size * 0.5 + 4.5)
	if absf(edge - hero.x) > 19.0:
		return
	for w in _walkers:
		w["x"] += delta * 0.42
		if w["x"] > 15.0:
			w["x"] -= 30.0
		var far := Vector3(edge + w["z"], -3.2 + 0.07 * absf(sin(w["x"] * 5.0)), hero.z - 2.0 - w["x"])
		var shown := smoothstep(15.0, 9.0, absf(w["x"]))
		out.now(w["cell"], Sprites.STAND, far, 1.7, 2.3, Color(0.05, 0.07, 0.1, 0.8 * shown), 0.0)
		if w["cell"] == Sprites.WALKER:
			out.now(Sprites.GLOW, Sprites.FACE, far + Vector3(0.42, 1.95, 0.1), 1.6, 1.6, Color(1.0, 0.72, 0.36, (0.7 + 0.1 * sin(out.clock * 8.0 + w["z"] * 9.0)) * shown), 1.0)
