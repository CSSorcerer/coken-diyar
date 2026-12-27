extends Control
## Vurulan düşmanın üstünde yükselen hasar yazısı.

const LIFE := 0.6
const MAX_NUMBERS := 40

var camera: Camera3D
var numbers: Array[Dictionary] = []

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func add(at: Vector3, amount: float) -> void:
	if numbers.size() >= MAX_NUMBERS:
		numbers.pop_front()
	numbers.append({"pos": at + Vector3(0, 1.1, 0), "text": str(roundi(amount)), "left": LIFE})

func _process(delta: float) -> void:
	for n in numbers:
		n["left"] -= delta
		n["pos"].y += delta * 1.5
	numbers = numbers.filter(func(n: Dictionary) -> bool: return n["left"] > 0.0)
	queue_redraw()

func _draw() -> void:
	if camera == null:
		return
	var font := ThemeDB.fallback_font
	for n in numbers:
		if camera.is_position_behind(n["pos"]):
			continue
		var at := camera.unproject_position(n["pos"])
		var alpha := minf(float(n["left"]) / LIFE * 2.0, 1.0)
		draw_string_outline(font, at, n["text"], HORIZONTAL_ALIGNMENT_LEFT, -1, 24, 6, Color(0, 0, 0, alpha))
		draw_string(font, at, n["text"], HORIZONTAL_ALIGNMENT_LEFT, -1, 24, Color(1.0, 0.9, 0.6, alpha))
