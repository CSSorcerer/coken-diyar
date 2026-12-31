extends RefCounted
## Adressiz Ev'nin tek seferlik görüntüleri (GDD 15): uyanışı, kazığı, nefesi, kiremidi, zili, taşınması. Çağıran: stray_house_view.gd.

const Sprites := preload("res://game/scripts/fx/sprites.gd")
const House := preload("res://game/scripts/enemies/stray_house.gd")
const DANGER := Color(1.0, 0.42, 0.12)
const GOLD := Color(1.0, 0.76, 0.34)
const EYE := Color(0.3, 1.0, 0.62)
const SOOT := Color(0.30, 0.31, 0.36)
const WOOD := Color(0.62, 0.48, 0.36)
const SLATE := Color(0.46, 0.44, 0.52)
const FROST := Color(0.72, 0.9, 1.0)
const EARTH := Color(0.5, 0.42, 0.36)
## Evin üstündeki yerler: sağa, yukarı, öne (m).
const WINDOWS := [Vector3(-0.5, 2.55, 1.05), Vector3(0.5, 2.55, 1.05), Vector3(0.0, 3.2, 1.0)]
const DOOR := Vector3(0.0, 1.5, 1.0)
const CHIMNEY := Vector3(0.86, 4.6, -0.35)
const BOX := Vector3(1.4, 2.0, 1.05) ## Posta kutusu.
const FEET := [Vector3(-0.95, 0, 0.8), Vector3(0.95, 0, 0.8), Vector3(-0.95, 0, -0.8), Vector3(0.95, 0, -0.8)]

var s: Node3D ## Olay sahnesi (stage.gd).
var swarm: RefCounted

## Evin üstündeki bir yer, dünyada.
static func on(at: Vector3, face: float, local: Vector3) -> Vector3:
	return at + Basis(Vector3.UP, face) * local

func _spot(local: Vector3) -> Vector3:
	var i: int = House.find(swarm)
	return on(swarm.pos[i], float(swarm.look[i].get("face", 0.0)), local) if i >= 0 else Vector3(0, -50, 0)

## Uyanış: pencerelerinin perdesi kıpırdar, gözleri tek tek yeşil yanar, kazıklar temelden sökülür.
func _wakes(at: Vector3, time: float) -> void:
	var out: Sprites = s.sprites
	for n in 2:
		s.later(0.3 + n * 0.45, func() -> void:
			out.fly(Sprites.FLASH, Sprites.FACE, _spot(WINDOWS[n] + Vector3(0, 0, 0.2)), Vector3.ZERO, 0.4, 0.3, 1.8, Color(EYE, 0.9), 1.0)
			s.flash(_spot(WINDOWS[n] + Vector3(0, 0, 1.0)), EYE, 2.6, 0.9, 6.0))
	for n in 4:
		s.later(time * 0.45 + n * 0.22, func() -> void:
			var foot := _spot(FEET[n])
			out.burst(Sprites.CLOD, Sprites.TUMBLE, foot, 7, 3.6, 1.6, 0.24, EARTH, 0.0, 12.0)
			out.burst(Sprites.STRING, Sprites.TUMBLE, foot, 1, 2.0, 1.8, 0.4, WOOD, 0.0, 8.0) # Kök.
			out.mark(Sprites.CRACK, foot, 1.7, 90.0, Color(0.03, 0.025, 0.03, 0.9), s.rng.randf() * TAU)
			s.puff(foot, 4, 1.1, 0.5)
			s.shaken.emit(0.16 + n * 0.05))
	s.later(time * 0.9, func() -> void:
		out.burst(Sprites.LETTER, Sprites.TUMBLE, _spot(BOX), 1, 0.9, 5.0, 0.3, Color.WHITE, 0.0, 1.4, Vector3.ZERO, 1.6) # Kutusundaki tek kâğıt: ilan.
		s.gust(at, 14.0, 1.2, 1.4)
		s.shaken.emit(0.4))

func _stake(at: Vector3, wide: float) -> void:
	var out: Sprites = s.sprites
	out.mark(Sprites.HOOF, at, wide * 0.7, 30.0, Color(0.02, 0.015, 0.015, 0.95), s.rng.randf() * TAU) # Kazık çukuru kalır.
	out.mark(Sprites.CRACK, at, wide * 2.1, 14.0, Color(0.03, 0.025, 0.03, 0.9), s.rng.randf() * TAU)
	out.mark(Sprites.CRACK, at, wide * 1.4, 0.6, Color(DANGER, 0.9), s.rng.randf() * TAU, 1.0)
	out.burst(Sprites.CLOD, Sprites.TUMBLE, at + Vector3(0, 0.2, 0), 10, 5.0, 1.6, 0.24, EARTH, 0.0, 13.0)
	out.burst(Sprites.BOARD, Sprites.TUMBLE, at + Vector3(0, 0.2, 0), 3, 3.4, 2.2, 0.3, WOOD, 0.0, 12.0)
	s.puff(at, 5, 1.4, 0.45)
	s.gust(at, 8.0, 1.0)
	s.shaken.emit(0.3)

func _breath(at: Vector3, data: Dictionary) -> void:
	var out: Sprites = s.sprites
	var way: Vector3 = data["yon"]
	var half := deg_to_rad(float(data["aci"])) * 0.5
	var far := float(data["menzil"])
	for n in 26: # Alev eşikten dışarı, koninin ucuna kadar yelpaze açar.
		s.later(n * 0.02, func() -> void:
			var ray := way.rotated(Vector3.UP, s.rng.randf_range(-half, half))
			out.fly(Sprites.TONGUE + n % 2, Sprites.FACE, _spot(DOOR) + ray * 0.4, ray * far * s.rng.randf_range(1.5, 2.5) + Vector3(0, -1.1, 0), 0.62, 0.8, 2.6, Color(1.0, 0.6, 0.2, 0.95), 1.0, 0.0, 1.0))
	for n in 6: # Yanık izi; ucunda kor bir an kalır.
		var ray := way.rotated(Vector3.UP, lerpf(-half, half, (n + 0.5) / 6.0) * 0.85)
		var spot := at + ray * far * (0.45 + 0.4 * float(n % 2))
		out.mark(Sprites.MIST, spot, 2.4, 16.0, Color(0.03, 0.02, 0.02, 0.75), s.rng.randf() * TAU)
		out.mark(Sprites.CRACK, spot, 1.4, 1.8, Color(DANGER, 0.7), s.rng.randf() * TAU, 1.0)
	out.burst(Sprites.SPARK, Sprites.FACE, _spot(DOOR), 14, 5.0, 1.4, 0.15, Color(1.0, 0.7, 0.3), 1.0, 1.0, way)
	s.flash(at + way * 2.6 + Vector3(0, 1.6, 0), DANGER, 6.0, 0.9, 10.0)
	s.gust(at + way * 2.0, 9.0, 1.3)
	s.shaken.emit(0.32)

func _tile_breaks(at: Vector3, wide: float) -> void:
	var out: Sprites = s.sprites
	out.burst(Sprites.CHIP, Sprites.TUMBLE, at + Vector3(0, 0.15, 0), 7, 4.2, 1.6, 0.22, SLATE, 0.0, 12.0)
	out.burst(Sprites.BOARD, Sprites.TUMBLE, at + Vector3(0, 0.15, 0), 1, 2.4, 9.0, 0.34, SLATE, 0.0, 12.0) # Yarısı yerde kalır.
	out.mark(Sprites.CRACK, at, wide * 1.6, 12.0, Color(0.03, 0.03, 0.04, 0.85), s.rng.randf() * TAU)
	s.puff(at, 2, 0.8, 0.4, SOOT)
	s.shaken.emit(0.08)

## Zil çalar: ses halkaları sokağı dolaşır, ışığın değmediği her yer kırağı tutar.
func _bell(at: Vector3, data: Dictionary) -> void:
	var out: Sprites = s.sprites
	for n in 4:
		s.later(n * 0.13, func() -> void: out.mark(Sprites.RING, at, 1.4, 1.1, Color(FROST, 0.8 - n * 0.15), 0.0, 1.0, 16.0))
	for n in 18:
		var a := n * 2.4
		var spot := at + Vector3(cos(a), 0, sin(a)) * (2.6 + n * 0.55)
		if not s.standing(spot) or (data["isik"] as Array).any(func(l: Vector3) -> bool: return l.distance_to(spot) < float(data["yari"]) + 0.9):
			continue
		s.later(n * 0.025, func() -> void:
			out.mark(Sprites.FROST, spot, 2.8, 9.0, Color(FROST, 0.75), a, 0.3, 1.1)
			out.fly(Sprites.MIST, Sprites.FACE, spot + Vector3(0, 0.3, 0), Vector3(0, 0.5, 0), 1.6, 0.8, 2.0, Color(FROST, 0.35), 0.3))
	for spot: Vector3 in data["isik"]: # Işıkta kalan ısınır: içeriden ekmek kokusu gibi bir soluk.
		out.burst(Sprites.PETAL, Sprites.FACE, spot + Vector3(0, 0.3, 0), 7, 1.2, 1.6, 0.13, GOLD, 1.0, -1.2)
		out.mark(Sprites.RING, spot, float(data["yari"]) * 2.0, 0.8, Color(GOLD, 0.9), 0.0, 1.0, 1.5)
	if not data["korundu"]:
		out.burst(Sprites.GLASS, Sprites.TUMBLE, s.hero() + Vector3(0, 1.0, 0), 9, 3.4, 1.4, 0.2, FROST, 0.4, 11.0)
	s.gust(at, 18.0, 1.4, 1.5)
	s.shaken.emit(0.3)

func _chair_lands(at: Vector3) -> void:
	s.puff(at, 3, 0.8, 0.4)
	s.sprites.burst(Sprites.CHIP, Sprites.TUMBLE, at + Vector3(0, 0.3, 0), 4, 2.2, 1.2, 0.16, WOOD, 0.0, 12.0)
	s.sprites.burst(Sprites.STRAW, Sprites.TUMBLE, at + Vector3(0, 0.6, 0), 2, 1.6, 2.0, 0.22, Color.WHITE, 0.0, 6.0)

## Taşınıyor: arkasında kiremit, ev eşyası ve sürünen kazıkların dört izi.
func _moves_out(at: Vector3, way: Vector3) -> void:
	var out: Sprites = s.sprites
	s.gust(at, 7.0, 1.3)
	for n in 8:
		s.later(n * 0.09, func() -> void:
			var here := _spot(Vector3.ZERO)
			for side: float in [-0.95, 0.95]:
				out.mark(Sprites.CLAW, here + way.cross(Vector3.UP) * side, 1.3, 14.0, Color(0.03, 0.025, 0.02, 0.8), atan2(way.x, -way.z))
			s.puff(here - way * 1.2, 2, 1.0, 0.45, Color.TRANSPARENT, -way)
			out.burst([Sprites.CHIP, Sprites.SOCK, Sprites.BREAD, Sprites.KEY][n % 4], Sprites.TUMBLE, here + Vector3(0, 2.4, 0), 1, 2.4, 3.0, 0.26, SLATE if n % 4 == 0 else Color.WHITE, 0.0, 10.0, -way)
			s.shaken.emit(0.1))

func _rams(at: Vector3) -> void:
	var out: Sprites = s.sprites
	var front := _spot(Vector3(0, 0.8, 1.6))
	out.burst(Sprites.BOARD, Sprites.TUMBLE, front, 8, 5.0, 2.6, 0.32, WOOD, 0.0, 12.0)
	out.burst(Sprites.CHIP, Sprites.TUMBLE, _spot(CHIMNEY), 6, 3.0, 1.8, 0.24, Color(0.55, 0.36, 0.32), 0.0, 12.0) # Bacadan tuğla.
	out.burst(Sprites.ENVELOPE, Sprites.TUMBLE, _spot(BOX), 1, 1.8, 5.0, 0.3, Color.WHITE, 0.0, 5.0)
	out.mark(Sprites.CRACK, at, 3.4, 14.0, Color(0.03, 0.025, 0.03, 0.9), s.rng.randf() * TAU)
	s.puff(front, 6, 1.6, 0.5)
	s.gust(at, 9.0, 1.2)
	s.shaken.emit(0.55)

func _plot_falls(at: Vector3) -> void:
	s.puff(at, 5, 1.6, 0.5)
	s.sprites.burst(Sprites.CLOD, Sprites.TUMBLE, at, 6, 3.0, 1.8, 0.24, EARTH, 0.0, 12.0)
	s.sprites.burst(Sprites.BOARD, Sprites.TUMBLE, at, 2, 2.6, 2.6, 0.32, WOOD, 0.0, 11.0)
	s.shaken.emit(0.16)
