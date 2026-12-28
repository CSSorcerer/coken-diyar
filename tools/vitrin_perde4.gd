extends RefCounted
## Ocak ve kulenin sahneleri (vitrin.gd `mekanik:<ad>`): bant | kul | durus | cark | buhar | sarkac. Harita taslaktan okunur; olay 30. karede başlar.

const NEED := {"bant": "bant", "kul": "kul_yagmuru", "durus": "durus", "cark": "cark"}
const TRAP := {"buhar": "TRP_016", "sarkac": "TRP_017"}

static func start(land: Node3D, what: String) -> Vector3:
	match what:
		"bant":
			var line: Dictionary = land.by["bant"].lines[0]
			return line["orta"] + (line["way"] as Vector3) * 1.0
		"cark":
			return land.by["cark"].wheels[0]["at"] + Vector3(0, 0, -1.0)
	return Vector3.INF

static func step(main: Node, what: String, n: int, spot: Vector3) -> void:
	var land: Node3D = main.traps.land
	var hero: Node3D = main.player
	match what:
		"bant":
			if n == 30:
				hero.position = land.by["bant"].lines[0]["a"] + land.by["bant"].lines[0]["way"] * 1.0
		"kul":
			if n == 30:
				land.by["kul_yagmuru"]._wait = 1.4
			hero.steer = Vector2(0.7, 0.2) if n % 200 < 100 else Vector2(-0.7, 0.2)
		"durus":
			if n == 30:
				land.by["durus"]._wait = 0.9
		"cark":
			if n == 60:
				land.by["cark"].wheels[0]["atla"] = 0.0
		"buhar":
			for trap: Dictionary in main.traps.list:
				if n == 30:
					trap["time"] = 1.6
			hero.position = spot + Vector3(1.6, 0, 1.4)
		"sarkac":
			hero.position = spot + Vector3(0.0, 0, 1.9)
