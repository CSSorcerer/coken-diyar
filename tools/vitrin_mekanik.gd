extends RefCounted
## Bölge mekaniği ve 2.-3. perde tuzaklarının sahneleri (vitrin.gd): `mekanik:<ad>`; harita o mekaniğe göre geçici değiştirilir, 30. karede olay başlar.
## Adlar: spor | sporates | sapka | ucus | mantar | buz | catlak | ray | karanlik | ruzgar | balon | ayaz | puf | kok | sarkit | vagon | merdiven | dalga | perde | perdebuz | burgac | pres

const Act4 := preload("res://tools/vitrin_perde4.gd") ## bant | kul | durus | cark | buhar | sarkac
const NEED := {"spor": "spor_bulutu", "sporates": "spor_bulutu", "sapka": "ziplatan_sapka", "ucus": "ziplatan_sapka", "mantar": "parlak_mantar", "buz": "kaygan_buz", "catlak": "buz_cokmesi",
	"ray": "ray", "vagon": "ray", "karanlik": "karanlik", "ruzgar": "ruzgar", "balon": "durgun_balon", "ayaz": "soguk",
	"dalga": "asili_dalga", "perde": "su_perdesi", "perdebuz": "su_perdesi"}
const TRAP := {"puf": "TRP_010", "kok": "TRP_011", "sarkit": "TRP_012", "vagon": "TRP_013", "burgac": "TRP_014", "pres": "TRP_015"}

static var spot := Vector3.INF

## Henüz taşınmamış harita (data_taslak): canavarı ve boss'u olmadan, yalnız görünüşü ve mekaniği için.
static func draft(id: String, db: Node) -> void:
	var map: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data_taslak/maps/%s.json" % id))
	map["dusmanlar"] = ["ENM_001"]
	map.erase("boss")
	map.erase("obek")
	db._items[id] = map

static func prepare(id: String, what: String, db: Node) -> void:
	var map: Dictionary = db.get_data(id)
	if Act4.NEED.has(what) or Act4.TRAP.has(what):
		map["mekanik"] = [{"tur": Act4.NEED[what]}] if Act4.NEED.has(what) else []
		map["tuzaklar"] = [Act4.TRAP[what]] if Act4.TRAP.has(what) else []
		return
	map["mekanik"] = [{"tur": NEED[what]}] if NEED.has(what) and what != "catlak" else []
	if what == "catlak":
		map["cokme_gorunum"] = "buz"
		map["coken"] = true
		map["cokme_aralik"] = 4
	map["tuzaklar"] = [TRAP[what]] if TRAP.has(what) else []

static func start(main: Node, what: String) -> void:
	var land: Node3D = main.traps.land
	var at: Vector3 = main.start_at
	match what:
		"spor", "sporates":
			at = land.by["spor_bulutu"].sites[2]["at"]
		"sapka", "ucus":
			at = land.by["ziplatan_sapka"].caps[0]["at"]
		"mantar":
			at = land.by["parlak_mantar"].list[3]["at"]
		"buz":
			at = main.room.tile_center(land.by["kaygan_buz"].tiles.keys()[4])
		"balon":
			at = land.by["durgun_balon"].balls[0]["at"]
		"ray", "vagon":
			at = main.traps.list[0]["node"].position if what == "vagon" else (land.by["ray"].lines[0]["a"] + land.by["ray"].lines[0]["b"]) * 0.5
		"karanlik":
			land.tick(0.01)
			for one: Dictionary in land.by["karanlik"].lamps:
				if one["sus"].has("sonuk"):
					at = one["sus"]["at"]
		"merdiven":
			at = main.exit_at
		"dalga":
			at = land.by["asili_dalga"].sites[1]["at"]
		"perde", "perdebuz":
			at = land.by["su_perdesi"].sites[0]["at"]
	at = Act4.start(land, what) if Act4.start(land, what) != Vector3.INF else at
	if what in ["puf", "kok", "sarkit", "burgac", "pres", "buhar", "sarkac"]:
		at = main.traps.list[mini(1, main.traps.list.size() - 1)]["node"].position
	spot = at
	main.town._place(main.room.nearest_safe(at + Vector3(0.0, 0, 2.7 if what in ["merdiven", "sarkit"] else 2.2)))
	if what in ["spor", "sporates"]:
		main.swarm_view.swarm.spawn("ENM_003", main.room.nearest_safe(at + Vector3(1.0, 0, -0.6)), 0.0)

static func step(main: Node, what: String, n: int) -> void:
	var land: Node3D = main.traps.land
	var hero: Node3D = main.player
	if n == 14:
		main.get_node("Olaylar").sprites.clear() # Geliş ışığı resme karışmasın.
	for i: int in main.swarm_view.swarm.count():
		main.swarm_view.swarm.hp[i] = 500.0
	Act4.step(main, what, n, spot)
	match what:
		"spor", "sporates":
			if n == 30:
				land.by["spor_bulutu"].blow(spot, 1.0)
				land.by["spor_bulutu"].sites[2]["hal"] = "sis"
				land.by["spor_bulutu"].sites[2]["kalan"] = 1.0
				land.by["spor_bulutu"].sites[2]["t"] = 0.2
			if n == 140 and what == "sporates":
				land.heat(spot, 1.0)
		"sapka":
			hero.steer = Vector2(0, -0.6) if n > 30 and n < 45 else Vector2.ZERO
			hero.facing = Vector2(0, -1)
		"ucus":
			hero.steer = Vector2(0, -1) if n > 20 and not hero.carried and n < 60 else Vector2.ZERO
		"mantar":
			if n == 60:
				land.blow(spot, 0.6)
		"buz":
			hero.steer = Vector2(1, 0) if n < 55 else (Vector2(-1, 0.3) if n < 90 else Vector2.ZERO)
		"catlak":
			if n == 40:
				main.room.crack(hero.position + Vector3(0, 0, -4), 2.6)
				main.room.crack(hero.position + Vector3(3, 0, -2), 2.6)
		"ruzgar":
			if n == 30:
				land.by["ruzgar"]._wait = 1.0
		"ayaz":
			if n == 30:
				land.by["soguk"].cold = 0.95
		"karanlik":
			if n == 30:
				land.by["karanlik"].gloom = 1.0
			if n > 60 and n < 140:
				hero.position = main.room.nearest_safe(spot + Vector3(0.6, 0, 1.0))
		"puf", "kok", "sarkit":
			if n == 30:
				hero.position = spot + Vector3(0, 0, 0.6)
			if n == 34:
				hero.position = spot + Vector3(-0.4, 0, 3.0)
		"perde", "perdebuz":
			if n % 12 == 0 and n > 30 and n < 140: # Kahramanın ışığı perdeye saplanır.
				hero.facing = Vector2(0, -1)
				main.arsenal_view.arsenal.shots.append({"pos": hero.position + Vector3(sin(n) * 0.9, 0.9, -0.4), "vel": Vector3(0, 0, -11), "damage": 5.0, "sira": n, "delme": 0, "left": 1.0, "etki": {}})
			if n == 90 and what == "perdebuz":
				land.chill(spot, 1.6)
		"vagon":
			if n == 30:
				main.traps.list[0]["time"] = 5.7
