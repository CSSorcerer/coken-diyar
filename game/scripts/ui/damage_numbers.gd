extends Control
## Vurulan düşmanın üstünde yükselen hasar yazısı.

const Kit := preload("res://game/scripts/ui/ui_kit.gd")
const LIFE := 0.6
const MAX_NUMBERS := 40

var camera: Camera3D
var numbers: Array[Dictionary] = []
var next := {} ## Sıradaki sayının rengi ve boyu (kritik, öğe); bir kez kullanılır.

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func add(at: Vector3, amount: float) -> void:
	if numbers.size() >= MAX_NUMBERS:
		numbers.pop_front()
	numbers.append({"pos": at + Vector3(0, 1.1, 0), "text": str(roundi(amount)), "left": LIFE, "renk": next.get("renk", Color(1.0, 0.88, 0.58)), "boy": roundi(next.get("boy", 26) * Kit.Legible.zoom)})
	next = {}

func _process(delta: float) -> void:
	for n in numbers:
		n["left"] -= delta
		n["pos"].y += delta * 1.5
	numbers = numbers.filter(func(n: Dictionary) -> bool: return n["left"] > 0.0)
	queue_redraw()

## Önce bütün konturlar, sonra bütün yazılar: kaç vuruş olursa olsun iki çizim (kritik boyu görünürken dört).
func _draw() -> void:
	if camera == null:
		return
	var font := Kit.font(true)
	for outline: bool in [true, false]:
		for n in numbers:
			if camera.is_position_behind(n["pos"]):
				continue
			var at := camera.unproject_position(n["pos"]) - Vector2(font.get_string_size(n["text"], HORIZONTAL_ALIGNMENT_LEFT, -1, n["boy"]).x * 0.5, 0)
			var alpha := minf(float(n["left"]) / LIFE * 2.0, 1.0)
			if outline:
				draw_string_outline(font, at, n["text"], HORIZONTAL_ALIGNMENT_LEFT, -1, n["boy"], 6, Color(0.05, 0.02, 0.04, alpha))
			else:
				draw_string(font, at, n["text"], HORIZONTAL_ALIGNMENT_LEFT, -1, n["boy"], Color(n["renk"], alpha))
