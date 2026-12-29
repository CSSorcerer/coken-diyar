extends RefCounted
## Gelgit Konağı ve 4. perdenin küçük hikâyelerinin sahneleri (vitrin.gd): `konak4:<ad>`.
## MAP_019: canlar | kayik | mektuplar. MAP_004: kedi | heykel | camasir | can. MAP_006: agiz | kapali | emir | resim. MAP_005: regulator | nefes | numara | zil | iz

const QUEST := {"can": "QST_020", "agiz": "QST_022", "kapali": "QST_022", "regulator": "QST_023", "nefes": "QST_023"}
const TAG := {"kedi": "KEDI", "heykel": "HEYKEL", "resim": "RESIM", "numara": "NUMARA", "zil": "ZIL"}

static var _at := Vector3.ZERO

static func start(main: Node, what: String) -> void:
	var things: Node3D = main.get_node("Emanetler")
	var place: Node3D = main.town
	if main.town.inside:
		for id: String in ["QST_020", "QST_022", "QST_023"]:
			main.quests.state[id] = {"durum": "bitti", "sayi": 9}
		_at = {"canlar": Vector3(-4.4, 0, -7.0), "kayik": Vector3(-9.0, 0, -6.6), "mektuplar": Vector3(8.6, 0, -4.0)}[what]
		place._place({"canlar": Vector3(-4.0, 0, -5.6), "kayik": Vector3(-8.2, 0, -4.4), "mektuplar": Vector3(8.0, 0, -1.6)}[what])
		return
	if QUEST.has(what):
		main.quests.accept(QUEST[what])
	things._process(0.01)
	main.traps.land.tick(0.01)
	var land: RefCounted = main.traps.land.by["hikaye"]
	if QUEST.has(what):
		_at = things.things[1]["at"]
		if what in ["kapali", "nefes"]:
			for thing: Dictionary in things.things.duplicate():
				things.things.erase(thing)
				things._find(thing)
				if what == "kapali":
					_at = thing["at"]
					break
				_at = thing["at"]
		place._place(main.room.nearest_safe(_at + Vector3(1.3, 0, 0.7)))
	elif TAG.has(what):
		for spot: Dictionary in land.spots:
			if spot["ad"] == TAG[what]:
				_at = spot["at"]
				place._place(main.room.nearest_safe(_at + Vector3(1.5, 0, 0.5)))
				break
	elif what == "camasir":
		_at = land.tale.lines[0]["at"]
		place._place(main.room.nearest_safe(_at + Vector3(2.2, 0, 1.0)))
	elif what == "emir":
		_at = land.tale.orders[0]["sus"]["at"]
		place._place(main.room.nearest_safe(_at + Vector3(1.7, 0, 0.9)))
	elif what == "iz":
		_at = land.tale.prints[land.tale.prints.size() / 2]["at"]
		place._place(main.room.nearest_safe(_at))

static func step(main: Node, what: String, n: int) -> void:
	if n == 14:
		main.get_node("Olaylar").sprites.clear() # Geliş ışığı resme karışmasın.
	if main.town.inside or not main.traps.land.by.has("hikaye"):
		return
	var land: RefCounted = main.traps.land.by["hikaye"]
	if n == 30:
		if what == "camasir":
			land.strike()
		elif TAG.has(what):
			land.tick(0.001)
			land.use()
	if n in [70, 110, 150] and what == "numara":
		land.use()

## Kamera konuya bakar, kahraman yanındadır.
static func look(main: Node) -> void:
	var cam: Camera3D = main.camera
	cam.set_process(false)
	cam.global_position = _at + Vector3(0.3, 0.62, 0.78).normalized() * (float(OS.get_environment("YAKIN")) if OS.has_environment("YAKIN") else 6.4) + Vector3(0, 0.8, 0)
	cam.look_at(_at + Vector3(0.3, 0.9, 0))
