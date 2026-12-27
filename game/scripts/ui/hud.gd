extends Control
## Sol üst can barı, sağ üst FPS ve düşman sayısı.

const BAR := Rect2(32, 28, 320, 26)

var player: Node3D
var swarm: RefCounted
var progress: RefCounted

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _process(_delta: float) -> void:
	queue_redraw()

func _draw() -> void:
	if player == null:
		return
	var h: RefCounted = player.health
	draw_rect(BAR.grow(3), Color(0, 0, 0, 0.55))
	draw_rect(Rect2(BAR.position, Vector2(BAR.size.x * h.hp / h.max_hp, BAR.size.y)), Color(0.9, 0.28, 0.3))
	var text := "%d / %d" % [ceili(h.hp), int(h.max_hp)]
	draw_string(ThemeDB.fallback_font, BAR.position + Vector2(10, 20), text, HORIZONTAL_ALIGNMENT_LEFT, -1, 20)
	if progress:
		var xp_bar := Rect2(BAR.position + Vector2(0, BAR.size.y + 10), Vector2(BAR.size.x, 12))
		draw_rect(xp_bar.grow(2), Color(0, 0, 0, 0.55))
		draw_rect(Rect2(xp_bar.position, Vector2(xp_bar.size.x * progress.xp / progress.required(), xp_bar.size.y)), Color(0.4, 0.85, 1.0))
		draw_string(ThemeDB.fallback_font, xp_bar.position + Vector2(0, 36), "%s %d" % [tr("UI_LEVEL"), progress.level], HORIZONTAL_ALIGNMENT_LEFT, -1, 20)
	if swarm:
		var info := "%d FPS · %d" % [Engine.get_frames_per_second(), swarm.count()]
		draw_string(ThemeDB.fallback_font, Vector2(size.x - 232, 46), info, HORIZONTAL_ALIGNMENT_RIGHT, 200, 20)
