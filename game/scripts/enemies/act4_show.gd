extends RefCounted
## 4. bölümün her karede yeniden çizilenleri (act4_view.gd çağırır): köz lekesi, uçan damgalı yaprak ve yanan mektup, sahte fenerin ışığı, kılıç duruşu.

const Sprites := preload("res://game/scripts/fx/sprites.gd")
const EMBER := Color(1.0, 0.45, 0.12)
const PAPER := Color(1.0, 0.94, 0.8)
const STEEL := Color(0.86, 0.92, 1.0)
const LAMP := Color(1.0, 0.72, 0.36)
const GOLD := Color(1.0, 0.83, 0.42)
const DANGER := Color(1.0, 0.42, 0.12)

var s: Node3D
var swarm: RefCounted

func tick(stage: Node3D) -> void:
	s = stage
	swarm = s.main.swarm_view.swarm
	if swarm.packs.has(-7):
		for k: Dictionary in swarm.packs[-7]["koz"]:
			if s.seen(k["pos"], 12.0):
				_ember(k)
	for shot: Dictionary in swarm.shots:
		if shot.get("cizim", "") in ["damgali", "kul_mektup"]:
			_shot(shot)
	for i: int in swarm.count():
		match swarm.kind[i]:
			"ENM_031":
				if swarm.mind[i].has("gizli") and s.seen(swarm.pos[i], 16.0):
					_lure(i)
			"ENM_036":
				if swarm.mind[i].get("hal", "") == "durus":
					_stance(i)

## Köz lekesi: kabuklanan kor; kenarı turuncu (basma), ortası söndükçe karanlık cam.
func _ember(k: Dictionary) -> void:
	var out: Sprites = s.sprites
	var life := clampf(float(k["left"]) / float(k["tam"]), 0.0, 1.0)
	var wide: float = float(k["yari"]) * 2.0
	var beat := 0.85 + 0.15 * sin(out.clock * 5.0 + float(k["tohum"]) * 9.0)
	var turn: float = float(k["tohum"]) * TAU
	out.now(Sprites.MIST, Sprites.FLAT, k["pos"] + Vector3(0, 0.10, 0), wide * 1.35, 0.0, Color(0.02, 0.01, 0.012, 1.3 * minf(life * 3.0, 1.0)), 0.0, turn)
	out.now(Sprites.RING, Sprites.FLAT, k["pos"] + Vector3(0, 0.115, 0), wide * 1.05, 0.0, Color(DANGER, 1.2 * sqrt(life) * beat), 1.0, turn)
	out.now(Sprites.GLOW, Sprites.FLAT, k["pos"] + Vector3(0, 0.12, 0), wide * 1.1, 0.0, Color(1.0, 0.55, 0.16, 1.1 * life * beat), 1.0)
	var flick: float = out.clock * 9.0 + turn
	out.now(Sprites.TONGUE + int(flick) % 2, Sprites.FACE, k["pos"] + Vector3(0.2 * sin(turn), 0.2 + 0.12 * life, 0.2 * cos(turn)), wide * (0.25 + 0.3 * life) * (0.9 + 0.1 * sin(flick)), 0.0, Color(EMBER, 1.1 * minf(life * 2.0, 1.0)), 1.0)
	if s.rng.randf() < 0.05 * life:
		out.fly(Sprites.TONGUE, Sprites.FACE, k["pos"] + Vector3(s.rng.randf_range(-0.3, 0.3), 0.2, s.rng.randf_range(-0.3, 0.3)), Vector3(0, 0.7, 0), 0.5, 0.35, 0.1, Color(EMBER, 0.9), 1.0)

func _shot(shot: Dictionary) -> void:
	var out: Sprites = s.sprites
	var at: Vector3 = shot["pos"]
	var way: Vector3 = shot["dir"]
	var spin: float = out.clock * 10.0 + float(shot.get_or_add("tohum", s.rng.randf() * TAU))
	out.now(Sprites.GLOW, Sprites.FLAT, Vector3(at.x, 0.12, at.z), 1.0, 1.0, Color(DANGER, 0.45), 1.0)
	out.now(Sprites.TRAIL, Sprites.STREAK, at - way * 0.45, 1.3, 1.3, Color(DANGER, 0.85), 1.0, 0.0, way)
	if shot["cizim"] == "damgali": # Islak yaprak, üstünde kızıl damga.
		out.now(Sprites.LETTER, Sprites.FACE, at, 0.56, 0.56, PAPER, 0.5, spin * 0.5)
		out.now(Sprites.SIGIL, Sprites.FACE, at + Vector3(0, 0, 0.03), 0.34, 0.34, Color(0.95, 0.2, 0.12, 1.0), 0.8, spin * 0.5)
	else: # Yanan mektup: ön kenarı alev.
		out.now(Sprites.ENVELOPE, Sprites.FACE, at, 0.48, 0.48, Color(0.95, 0.7, 0.45), 0.6, spin)
		out.now(Sprites.TONGUE + int(out.clock * 12.0) % 2, Sprites.FACE, at + Vector3(0, 0.18, 0), 0.62, 0.62, Color(EMBER, 1.0), 1.0, 0.15 * sin(spin))

## Kılıktaki fener sahiden aydınlatır: gerçeğiyle aynı sıcak daire. Ele veren üç şey: alevin yönü, çevresinde böcek olmaması, altındaki yaş taş.
func _lure(i: int) -> void:
	var out: Sprites = s.sprites
	var at: Vector3 = swarm.pos[i]
	var beat := 0.92 + 0.08 * sin(out.clock * 6.0 + at.x)
	out.now(Sprites.GLOW, Sprites.FLAT, at + Vector3(0, 0.12, 0), 5.0, 0.0, Color(LAMP, 0.34 * beat), 1.0)
	var face := float(swarm.look[i].get("face", 0.0)) # Oltası öne eğiktir.
	out.now(Sprites.GLOW, Sprites.FACE, at + Vector3(sin(face) * 0.42, 1.5, cos(face) * 0.42), 1.3, 0.0, Color(LAMP, 0.55 * beat), 1.0)
	out.now(Sprites.MIST, Sprites.FLAT, at + Vector3(0, 0.1, 0), 1.7, 0.0, Color(0.03, 0.12, 0.13, 0.6), 0.1, at.z)
	if swarm.mind[i].has("sahte"): # Yem: gerçek altının parıltısı, ama titremez.
		var gold: Vector3 = swarm.mind[i]["sahte"]
		for n in 3:
			out.now(Sprites.COIN, Sprites.FLAT, gold + Vector3((n - 1) * 0.16, 0.14 + n * 0.01, 0.1 * (n % 2)), 0.32, 0.0, GOLD, 0.4, n * 1.3)
		out.now(Sprites.GLOW, Sprites.FLAT, gold + Vector3(0, 0.12, 0), 1.2, 0.0, Color(GOLD, 0.5), 1.0)
		out.now(Sprites.FLASH, Sprites.FACE, gold + Vector3(0.1, 0.25, 0), 0.4 + 0.25 * maxf(sin(out.clock * 2.2 + at.x), 0.0), 0.0, Color(1.0, 0.95, 0.75, 0.9), 1.0)

## Kılıç duruşu: çelik beyazı halka. Turuncu değildir, çünkü tehlike yaklaşmak değil vurmaktır.
func _stance(i: int) -> void:
	var out: Sprites = s.sprites
	var at: Vector3 = swarm.pos[i]
	var way: Vector3 = swarm.mind[i]["yon"]
	out.now(Sprites.RING, Sprites.FLAT, at + Vector3(0, 0.13, 0), 1.9, 0.0, Color(STEEL, 0.85), 1.0, out.clock)
	out.now(Sprites.TRAIL, Sprites.STAND, at + way * 0.5 + Vector3(0, 0.4, 0), 0.5, 1.5, Color(STEEL, 0.75 + 0.25 * sin(out.clock * 24.0)), 1.0)
