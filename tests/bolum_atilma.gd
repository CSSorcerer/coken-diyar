extends RefCounted
## Atılma her kare hızında aynı kurala uyar: sütun durdurur, boşluk aşılır, açık alanda yol değişmez.

const HEROES := ["CHR_001", "CHR_002", "CHR_003", "CHR_004", "CHR_005"]
const RATES := [60, 30, 15, 10]
const SIDE := 2.0 ## Karo kenarı (m): sütun ve duvar bir karo kalınlığındadır.

var t: SceneTree ## tests/run.gd

## Boşluk: x 1..3 arası yürünmez ama kapalı değildir.
class Pit:
	func is_walkable(pos: Vector3) -> bool:
		return pos.x < 1.0 or pos.x > 1.0 + SIDE
	func is_solid(pos: Vector3) -> bool:
		return is_walkable(pos)
	func nearest_safe(pos: Vector3) -> Vector3:
		return pos

func _hero(id: String) -> Node3D:
	var db: Node = t._db()
	var p: Node3D = load("res://game/scripts/player/player.gd").new()
	p.setup(db.get_data(id), 100.0)
	db.free()
	return p

## Bir atılma, bitene kadar. Yürüme girdisi yoktur: yalnız atılmanın yolu ölçülür.
func _dash(p: Node3D, rate: int, way: Vector2) -> void:
	p.facing = way.normalized()
	p.step(1.0 / rate, Vector2.ZERO, true)
	for n in ceili(p.dash_time * rate) + 1:
		p.step(1.0 / rate, Vector2.ZERO, false)

## Başlangıç uzaklığı kaydırılır: hatalı adım bazen duvarın içine, bazen arkasına düşer.
func test_atilma_duvardan_gecmez() -> void:
	for id: String in HEROES:
		for rate: int in RATES:
			var through := 0
			for n in 20:
				for turn: float in [0.0, 0.35, -0.7]:
					var p := _hero(id)
					p.is_blocked = func(pos: Vector3) -> bool: return pos.x >= 1.0 and pos.x < 1.0 + SIDE
					p.position.x = 0.95 - n * 0.1
					_dash(p, rate, Vector2.RIGHT.rotated(turn))
					through += int(p.position.x >= 1.0)
					p.free()
			t.check(through == 0, "%s %d karede duvardan %d/60 kez geçti" % [id, rate, through])

## Tek sütun: tam karşıdan atılan önünde durur, dibine kadar gelir.
func test_atilma_sutunun_onunde_durur() -> void:
	for id: String in HEROES:
		for rate: int in RATES:
			var p := _hero(id)
			p.is_blocked = func(pos: Vector3) -> bool: return pos.x >= 1.0 and pos.x < 1.0 + SIDE and absf(pos.z) < SIDE * 0.5
			p.position.x = -0.5
			_dash(p, rate, Vector2.RIGHT)
			t.check(p.position.x < 1.0 and p.position.x > 0.4, "%s %d karede sütunun önünde durmalı: x %.2f" % [id, rate, p.position.x])
			p.free()

func test_atilma_mesafesi_kare_hizina_bagli_degil() -> void:
	for id: String in HEROES:
		for rate: int in RATES:
			var p := _hero(id)
			_dash(p, rate, Vector2.RIGHT)
			t.check(absf(p.position.x - p.dash_distance) < 0.01, "%s %d karede %.2f m atıldı" % [id, rate, p.position.x])
			p.free()

func test_atilma_boslugu_her_hizda_asar() -> void:
	for id: String in HEROES:
		for rate: int in RATES:
			var p := _hero(id)
			p.ground = Pit.new()
			p.fall_ratio = 0.2
			p.position.x = 0.5
			_dash(p, rate, Vector2.RIGHT)
			t.check(p.position.x > 1.0 + SIDE and p.health.hp == p.health.max_hp, "%s %d karede boşluğu aşamadı: x %.2f" % [id, rate, p.position.x])
			p.free()

## Çapraz atılan duvarda durmaz, boyunca kayar.
func test_atilma_duvarda_kayar() -> void:
	for id: String in HEROES:
		for rate: int in RATES:
			var p := _hero(id)
			p.is_blocked = func(pos: Vector3) -> bool: return pos.x >= 1.0 and pos.x < 1.0 + SIDE
			p.position.x = 0.9
			_dash(p, rate, Vector2.ONE)
			t.check(p.position.x < 1.0 and absf(p.position.z - p.dash_distance * sqrt(0.5)) < 0.01, "%s %d karede duvarda kaymadı: %s" % [id, rate, p.position])
			p.free()
