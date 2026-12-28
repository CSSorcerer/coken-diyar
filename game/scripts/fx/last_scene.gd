extends RefCounted
## Son arenanın olay parçası (stage.gd PARTS): Müdür'ün yaptıkları (enemies/last_master_view.gd), koliyi alışı ve gidişi. Zamanları core/last_post.gd verir.

const Sprites := preload("res://game/scripts/fx/sprites.gd")
const View := preload("res://game/scripts/enemies/last_master_view.gd")
const GOLD := Color(1.0, 0.78, 0.38)
const EYE := Color(0.3, 1.0, 0.62)
const LEAVE := 4.4 ## Gidişin süresi (sn): ağır adım, uçan zarflar, incelen gövde.

var s: Node3D
var deeds := View.new()
var _beam := {} ## Kolinin ipinin arasından sızan ışık: {"at", "left", "tam", "ton"}.
var _going := {} ## Giden Müdür: {"at", "t"}.

func start() -> void:
	deeds.start(s)

func enter() -> void:
	deeds.enter()
	_beam.clear()
	_going.clear()

## Koli ellerinde: ipin arasından ışık sızar. `opens`: Cehennem denemesinde içinden fener çıkar, gözü yeşilden altına döner.
func receive(at: Vector3, opens: bool) -> void:
	_beam = {"at": at + Vector3(0, 1.05, 0.62), "left": 3.4 if opens else 1.6, "tam": 3.4 if opens else 1.6, "ac": opens}
	s.flash(at + Vector3(0, 1.6, 0.9), GOLD, 3.0, 3.0, 6.0)
	for n in 8:
		s.later(n * 0.12, func() -> void: s.sprites.burst(Sprites.PETAL, Sprites.FACE, at + Vector3(0, 1.1, 0.6), 2, 0.8, 1.4, 0.13, GOLD, 1.0, -1.0))
	if opens:
		s.later(1.45, func() -> void: # İp çözülür.
			s.sprites.burst(Sprites.STRING, Sprites.TUMBLE, at + Vector3(0, 1.1, 0.6), 3, 1.6, 3.0, 0.3, Color.WHITE, 0.0, 6.0)
			s.sprites.fly(Sprites.RAYS, Sprites.FACE, at + Vector3(0, 1.2, 0.7), Vector3.ZERO, 2.2, 0.6, 4.2, Color(GOLD, 0.9), 1.0)
			s.flash(at + Vector3(0, 1.6, 0.9), GOLD, 7.0, 4.0, 11.0)
			s.gust(at, 12.0, 0.7, 1.4)
			s.lamp_boost = 3.0)

## Gider. `body`: gövdesi sahnededir (kasketini çıkarır, sırtını döner); değilse hikâye boyunca gitmiştir, geriye uçuşan zarflar kalır.
func leave(at: Vector3, body: bool) -> void:
	_going = {"at": at, "t": 0.0 if body else LEAVE - 1.2, "govde": body}
	for n in 12: # Sırtındaki on iki zarf birer birer kopar.
		s.later((0.9 + n * 0.17) if body else n * 0.06, func() -> void:
			var a: float = s.rng.randf() * TAU
			s.sprites.fly(Sprites.ENVELOPE, Sprites.TUMBLE, at + Vector3(0, 1.7 - (n % 4) * 0.2, 0), Vector3(cos(a) * 1.6, 1.8, sin(a) * 1.2 - 0.6), 9.0, 0.36, 0.36, Color(1.0, 0.94, 0.8), 0.25, 0.35, 0.8, 2.4))

func tick(delta: float) -> void:
	deeds.tick(delta)
	if not s.field():
		return
	var out: Sprites = s.sprites
	if not _beam.is_empty():
		_beam["left"] -= delta
		var t: float = 1.0 - float(_beam["left"]) / float(_beam["tam"])
		if _beam["left"] <= 0.0:
			_beam.clear()
		else:
			var beat := 0.8 + 0.2 * sin(out.clock * 9.0)
			out.now(Sprites.GLOW, Sprites.FACE, _beam["at"], 1.0 + 1.4 * t, 0.0, Color(GOLD, (0.35 + 0.5 * t) * beat), 1.0)
			out.now(Sprites.RAYS, Sprites.FACE, _beam["at"], 1.0 + (2.4 if _beam["ac"] else 1.2) * t, 0.0, Color(GOLD, 0.5 * t * beat), 1.0, out.clock * 0.2)
	if _going.is_empty():
		return
	var before: float = _going["t"]
	_going["t"] += delta
	var now: float = _going["t"]
	var at: Vector3 = _going["at"]
	if _going["govde"] and s.rng.randf() < 0.4: # Işık onu inceltir: gövdesinden altın zerre kalkar.
		out.fly(Sprites.PETAL, Sprites.FACE, at + Vector3(s.rng.randf_range(-0.4, 0.4), s.rng.randf_range(0.3, 2.2), 0.2), Vector3(0, 1.1, -0.5), 1.4, 0.18, 0.05, Color(GOLD, 1.0), 1.0)
	if before < LEAVE - 0.9 and now >= LEAVE - 0.9:
		out.fly(Sprites.BEAM, Sprites.STAND, at, Vector3.ZERO, 1.6, 1.6, 6.0, Color(GOLD, 0.9), 1.0)
		out.mark(Sprites.RING, at, 0.8, 1.2, Color(GOLD, 0.9), 0.0, 1.0, 7.0)
		s.flash(at + Vector3(0, 1.6, 0), GOLD, 5.0, 2.0, 10.0)
	if now >= LEAVE:
		out.mark(Sprites.GLOW, at, 1.6, 40.0, Color(GOLD, 0.35), 0.0, 1.0)
		_going.clear()
