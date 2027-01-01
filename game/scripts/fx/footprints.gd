extends Node3D
## Kabartmalı ayak izleri (GDD 15): tek MultiMesh. Her taban ayrıdır, zemine göre batar, kenarında toprak kabarır, fenerin ışığında gölgelenir (iz.gdshader).
## İz kahramanın ve canavarın ayağından sprites.gd üstünden gelir; ayar (`iz`) Simple ise eski düz leke kalır, Off ise hiç iz olmaz.

const Graphics := preload("res://game/scripts/core/graphics.gd")
enum { BOOT, CLAW, PLATE, CLOG, SHOE, HOOF, BARE }
const SOLES := {"CHR_001": BOOT, "CHR_002": CLAW, "CHR_003": PLATE, "CHR_004": CLOG, "CHR_005": SHOE}
const HIGH := 0.105 ## Zeminin üstünde; olay izleriyle (sprites.gd) aynı düzlem.
const HIDDEN := Transform3D(Basis(Vector3.ZERO, Vector3.ZERO, Vector3.ZERO), Vector3.ZERO)

var look := "" ## Bölgenin görünümü.
var hero_sole := BOOT
var side := 1.0 ## Sol ya da sağ ayak: taban aynalanır.
var wet := 0.0 ## Islak basan ayak (0-1).
var _plan := {} ## Bölgenin izi: renkler, derinlik, ıslaklık.
var _mm := MultiMesh.new()
var _mat := ShaderMaterial.new()
var _node := MultiMeshInstance3D.new()
var _spots := PackedVector3Array()
var _next := 0
var _life := 0.0
var clock := 0.0

func _init() -> void:
	var quad := PlaneMesh.new()
	quad.size = Vector2.ONE
	_mat.shader = load("res://game/shaders/iz.gdshader")
	quad.material = _mat
	_mm.transform_format = MultiMesh.TRANSFORM_3D
	_mm.use_colors = true
	_mm.use_custom_data = true
	_mm.mesh = quad
	_node.multimesh = _mm
	_node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_node.custom_aabb = AABB(Vector3(-400, -60, -400), Vector3(800, 120, 800))
	_node.sorting_offset = 4.0 # Yansımanın üstünde, olay resimlerinin altında.
	_node.visible = false
	add_child(_node)

## Ayar değişti: yer sayısı ve ömür yenilenir, izler silinir.
func setup() -> void:
	var plan: Array = Graphics.value("iz")
	_life = float(plan[1])
	if _mm.instance_count != int(plan[0]):
		_mm.instance_count = int(plan[0])
		clear()

func on() -> bool:
	return Graphics.level("iz") > 1

func enter(look_id: String) -> void:
	look = look_id
	_plan = Graphics.of_look("iz", look)
	_mat.set_shader_parameter("kenar_renk", Color(_plan["kenar"] as String))
	clear()

func clear() -> void:
	_spots.resize(_mm.instance_count)
	_spots.fill(Vector3.INF)
	for n in _mm.instance_count:
		_mm.set_instance_transform(n, HIDDEN)
	_next = 0
	_node.visible = false

func tick(delta: float) -> void:
	clock += delta
	_mat.set_shader_parameter("an", clock)

## `yaw`: sprites.mark ile aynı yön. `deep`: ağırlık (1 insan).
func stamp(sole: int, at: Vector3, size: float, yaw: float, deep := 1.0, life := 0.0) -> void:
	if _mm.instance_count == 0:
		return
	if _plan.is_empty():
		enter(look)
	var way := Vector3(sin(yaw), 0, -cos(yaw))
	_mm.set_instance_transform(_next, Transform3D(Basis(way.cross(Vector3.UP) * size * signf(side), Vector3.UP, -way * size), Vector3(at.x, HIGH + 0.0004 * (_next % 12), at.z)))
	_mm.set_instance_color(_next, Color(Color(_plan["ic"] as String), clampf(float(_plan["islak"]) + wet, 0.0, 1.0)))
	_mm.set_instance_custom_data(_next, Color(sole, clock, life if life > 0.0 else _life, float(_plan["derin"]) * deep))
	_spots[_next] = at
	_next = (_next + 1) % _mm.instance_count
	_node.visible = true

## Düşen karonun izleri onunla gider.
func lose(tile: Vector3, half: float) -> void:
	for n in _spots.size():
		if absf(_spots[n].x - tile.x) <= half and absf(_spots[n].z - tile.z) <= half:
			_mm.set_instance_transform(n, HIDDEN)
			_spots[n] = Vector3.INF

func count() -> int:
	var out := 0
	for spot in _spots:
		out += int(spot != Vector3.INF)
	return out

## Ayar sayfasında örnek: kahramanın yanından geçen altı adım.
func sample(at: Vector3) -> void:
	for n in 6:
		side = 1.0 if n % 2 == 0 else -1.0
		stamp(hero_sole, at + Vector3(-1.2 + n * 0.55, 0, 1.25 + 0.14 * side), 0.56, PI * 0.5)
