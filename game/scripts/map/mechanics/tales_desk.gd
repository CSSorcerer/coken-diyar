extends RefCounted
## Müdürün masasındaki siyah kenarlı zarf (GDD 16: 44). Masa sarsılır, kâğıtlar uçar, toz kalkar; zarf kıpırdamaz. Kapağı yalnız son sahnede açılır, içi okunmaz (core/last_post.gd).

const Sprites := preload("res://game/scripts/fx/sprites.gd")
const Post := preload("res://game/scripts/core/last_post.gd")
const TOP := 0.98

var t: RefCounted ## tales.gd
var _told := false
var jolt := 0.0 ## Masanın son sarsılışından kalan (sn).

func begin(host: RefCounted) -> void:
	t = host

func blow(at: Vector3, radius: float) -> void:
	if jolt > 0.0 or absf(at.x - Post.DESK.x) > 1.3 + radius or absf(at.z - Post.DESK.z) > 0.8 + radius:
		return
	jolt = 1.1
	Audio.event("raf_titrer", Post.DESK)
	if not _told: # Darbenin karşılığı hemen söylenir; bir kez.
		_told = true
		t.tell("TALE_ZARF")
	var s: Node3D = t.land.stage()
	if s == null:
		return
	for n in 3: # Yanıtlanmamış üç kâğıt havalanır, aynı düzende geri iner.
		s.sprites.fly(Sprites.LETTER, Sprites.TUMBLE, Post.DESK + Vector3(-0.42 + 0.05 * n, TOP + 0.1, 0.16), Vector3(-0.25 + 0.1 * n, 1.9 + 0.2 * n, 0.1), 0.9, 0.3, 0.3, Color(0.95, 0.92, 0.82), 0.1, 4.2, 0.0, 1.5)
	s.sprites.burst(Sprites.MIST, Sprites.FACE, Post.DESK + Vector3(0, TOP, 0.3), 3, 0.6, 0.9, 0.5, Color(0.7, 0.66, 0.6, 0.25), 0.1, 0.4)

func tick(delta: float) -> void:
	jolt = maxf(jolt - delta, 0.0)

func draw(_s: Node3D, _delta: float) -> void:
	pass
