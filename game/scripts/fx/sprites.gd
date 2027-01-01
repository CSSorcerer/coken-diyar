extends Node3D
## Olay resimlerinin havuzu: tek MultiMesh, tek atlas (olay_renk.png), sınırlı sayı. Hareketi gölgelendirici hesaplar (olay.gdshader).
## Üç bölme: yerdeki izler, anlık (her karede yeniden yazılan: mermi, kuş, parıltı), uçan (yaz ve unut).

enum { BOLT, BOLT_B, TRAIL, SPARK, FLASH, SWIRL, WISP, WISP_B, GLOW, TONGUE, TONGUE_B, GHOST, MIST, MIST_B, BEAM, RAYS,
	SOLE, HOOF, CLAW, RIPPLE, PUFFRING, SIGIL, FROST, CRACK, CHIP, BONE, CLOTH, MOSS, LEAF, LEAF_B, STRAW, FEATHER,
	ENVELOPE, LETTER, PHOTO, HORSE, SOCK, KEY, BREAD, BOARD, COIN, COIN_EDGE, STRING, GLASS, PETAL, DROP, RUNE, RUNE_B,
	CROW, CROW_B, CROW_C, CROW_SIT, BAT, BAT_B, RAT, RAT_B, WALKER, WALKER_B, WALKER_C, PORTAL, CREST, SOUL, CLOD, RING}
enum { FACE, FLAT, STREAK, TUMBLE, STAND } ## Kameraya bakar, yerde yatar, hızına uzar, döner düşer, ayakta durur.
const LOOSE := 512 ## Altı boş: düşen parça yere takılmaz.
const HIDDEN := Transform3D(Basis(Vector3.ZERO, Vector3.ZERO, Vector3.ZERO), Vector3.ZERO)

const Footprints := preload("res://game/scripts/fx/footprints.gd")
const SOLES := {SOLE: Footprints.BARE, CLAW: Footprints.CLAW, HOOF: Footprints.HOOF} ## Yürüyenin izi kabartmalı çizilir; öteki işaretler düz kalır.

var prints := Footprints.new()
var walking := false ## steps.gd adım atarken: izler ayara uyar (Off, Simple, Detailed).
var clock := 0.0
var live := 0 ## Havadaki parça sayısı (yıkımla ortak bütçe).
var budget := 150 ## Yıkımın ve olayların toplam uçan parçası (GDD 11).
var rival: Node3D ## Yıkımın parçaları (wreck/debris.gd): aynı bütçeden harcar.
var ground_cap := 40
var now_cap := 96
var fly_cap := 90
var rng := RandomNumberGenerator.new()
var _mm: MultiMesh
var _mat: ShaderMaterial
var _ends := PackedFloat32Array() ## Uçan yerlerin bitiş anı.
var _spots := PackedVector3Array() ## Yerdeki izlerin yeri.
var _next_ground := 0
var _next_fly := 0
var _now := 0
var _drawn := 0

func setup(limits: Dictionary, level: int, total: int) -> void:
	ground_cap = int(limits["iz"][level])
	now_cap = int(limits["anlik"][level])
	fly_cap = int(limits["ucan"][level])
	budget = total
	if _mm == null:
		var quad := QuadMesh.new()
		_mat = ShaderMaterial.new()
		_mat.shader = load("res://game/shaders/olay.gdshader")
		_mat.set_shader_parameter("resim", load("res://assets/textures/olay_renk.png"))
		quad.material = _mat
		_mm = MultiMesh.new()
		_mm.transform_format = MultiMesh.TRANSFORM_3D
		_mm.use_colors = true
		_mm.use_custom_data = true
		_mm.mesh = quad
		var node := MultiMeshInstance3D.new()
		node.multimesh = _mm
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		node.custom_aabb = AABB(Vector3(-400, -60, -400), Vector3(800, 120, 800))
		node.sorting_offset = 6.0
		add_child(node)
		add_child(prints)
	prints.setup()
	_mm.instance_count = ground_cap + now_cap + fly_cap
	clear()

func clear() -> void:
	prints.clear()
	_ends.resize(fly_cap)
	_ends.fill(-1.0)
	_spots.resize(ground_cap)
	_spots.fill(Vector3.INF)
	for n in _mm.instance_count:
		_mm.set_instance_transform(n, HIDDEN)
	_next_ground = 0
	_next_fly = 0
	_now = 0
	_drawn = 0
	live = 0

## Bölgenin ortam ışığı: ışık olmayan resimler bununla koyulaşır.
func ambient(color: Color) -> void:
	_mat.set_shader_parameter("ortam", Vector3(color.r, color.g, color.b))

## Kare başı: anlıklar silinir, biten uçanlar sayımdan düşer.
func begin(delta: float) -> void:
	clock += delta
	prints.tick(delta)
	_mat.set_shader_parameter("an", clock)
	_now = 0
	live = 0
	for end in _ends:
		if end > clock:
			live += 1

## Kare sonu: bu karede yazılmayan anlık yerler gizlenir.
func finish() -> void:
	for n in range(_now, _drawn):
		_mm.set_instance_transform(ground_cap + n, HIDDEN)
	_drawn = _now

func _write(slot: int, cell: int, mode: int, at: Vector3, speed: Vector3, life: float, from: float, to: float, angle: float, color: Color, light: float, gravity: float, drag: float, spin: float) -> void:
	_mm.set_instance_transform(slot, Transform3D(Basis(speed, Vector3(from, to, angle), Vector3(clock, gravity, drag)), at))
	_mm.set_instance_color(slot, color)
	_mm.set_instance_custom_data(slot, Color(cell + 64 * mode, life, light, spin))

## Yere iz bırakır; dolunca en eskisinin yerini alır.
func mark(cell: int, at: Vector3, size: float, life: float, color: Color, yaw := 0.0, light := 0.0, grow := 1.0) -> void:
	if walking and SOLES.has(cell):
		if Footprints.Graphics.level("iz") == 0:
			return
		if prints.on() and light == 0.0: # Işıyan iz (buz, pirinç) kendi resmiyle kalır.
			prints.side = -prints.side
			prints.stamp(SOLES[cell], at, size * 1.25, yaw, clampf(color.a * 1.5, 0.3, 1.3))
			return
	_write(_next_ground, cell, FLAT, Vector3(at.x, 0.11, at.z), Vector3.ZERO, life, size, size * grow, yaw, color, light, 0.0, 0.0, 0.0)
	_spots[_next_ground] = at
	_next_ground = (_next_ground + 1) % ground_cap

## Karo düştü: üstündeki izler onunla gider, boşlukta asılı kalmaz.
func lose(tile: Vector3, half: float) -> void:
	prints.lose(tile, half)
	for n in _spots.size():
		if absf(_spots[n].x - tile.x) <= half and absf(_spots[n].z - tile.z) <= half:
			_mm.set_instance_transform(n, HIDDEN)
			_spots[n] = Vector3.INF

## Tek resim uçurur. Ortak bütçe doluysa false. `light` 1: ışık, 0: boyalı eşya.
func fly(cell: int, mode: int, at: Vector3, speed: Vector3, life: float, from: float, to: float, color := Color.WHITE, light := 0.0, gravity := 0.0, drag := 0.0, spin := 0.0, angle := INF) -> bool:
	if live + (rival.flying.size() if rival else 0) >= budget or live >= fly_cap:
		return false
	# Halkada sıradaki boş yer; bütçe dolmadığı için hep vardır.
	while _ends[_next_fly] > clock:
		_next_fly = (_next_fly + 1) % fly_cap
	_ends[_next_fly] = clock + life
	_write(ground_cap + now_cap + _next_fly, cell, mode, at, speed, life, from, to, rng.randf() * TAU if angle == INF else angle, color, light, gravity, drag, spin)
	live += 1
	return true

## Yalnız bu kare görünür. `way`: STREAK için yön. STAND'da `from` en, `to` boydur.
func now(cell: int, mode: int, at: Vector3, from: float, to: float, color: Color, light := 1.0, angle := 0.0, way := Vector3.ZERO) -> bool:
	if _now >= now_cap:
		return false
	_write(ground_cap + _now, cell, mode, at, way, 0.0, from, to, angle, color, light, 0.0, 0.0, 0.0)
	_now += 1
	return true

## Çevreye saçar: `way` ağırlıklı yön, `power` hız (m/sn).
func burst(cell: int, mode: int, at: Vector3, count: int, power: float, life: float, size: float, color := Color.WHITE, light := 1.0, gravity := 9.0, way := Vector3.ZERO, drag := 1.0) -> void:
	for n in count:
		var out := Vector3.RIGHT.rotated(Vector3.UP, rng.randf() * TAU)
		if way != Vector3.ZERO:
			out = (out * 0.8 + way * 1.3).normalized()
		var speed := out * power * rng.randf_range(0.3, 1.0) + Vector3(0, power * rng.randf_range(0.3, 1.0), 0)
		fly(cell, mode, at + out * 0.1, speed, life * rng.randf_range(0.6, 1.15), size * rng.randf_range(0.7, 1.3), size * (0.3 if light > 0.5 else 1.0), color, light, gravity, drag, rng.randf_range(-9.0, 9.0))
