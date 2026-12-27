extends Control
## Altta can ve mana küreleri, tecrübe çubuğu; sağ üstte FPS.

const GLOBE := 52.0

var player: Node3D
var swarm: RefCounted
var hero: RefCounted
var main: Node ## Çıkış oku için.

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _process(_delta: float) -> void:
	queue_redraw()

func _draw() -> void:
	if player == null:
		return
	var h: RefCounted = player.health
	var y := size.y - 66.0
	_globe(Vector2(size.x * 0.5 - 130, y), h.hp / h.max_hp, Color(0.78, 0.16, 0.2), ceili(h.hp))
	_globe(Vector2(size.x * 0.5 + 130, y), h.mana / maxf(h.max_mana, 1.0), Color(0.22, 0.35, 0.85), floori(h.mana))
	if hero:
		var bar := Rect2(size.x * 0.5 - 62, size.y - 30, 124, 10)
		draw_rect(bar.grow(2), Color(0, 0, 0, 0.6))
		draw_rect(Rect2(bar.position, Vector2(bar.size.x * hero.xp / hero.required(), bar.size.y)), Color(0.4, 0.85, 1.0))
		draw_string(ThemeDB.fallback_font, bar.position + Vector2(0, -12), "%s %d" % [tr("UI_LEVEL"), hero.level], HORIZONTAL_ALIGNMENT_CENTER, bar.size.x, 18)
	_draw_exit_arrow()
	if swarm:
		var boss: int = swarm.boss_index()
		if boss >= 0 and swarm.awake[boss]:
			var full: float = float(swarm.defs[swarm.kind[boss]]["can"]) * swarm.power
			var bar := Rect2(size.x * 0.5 - 170, 6, 340, 12)
			draw_rect(bar.grow(2), Color(0, 0, 0, 0.7))
			draw_rect(Rect2(bar.position, Vector2(bar.size.x * clampf(swarm.hp[boss] / full, 0, 1), bar.size.y)), Color(0.8, 0.2, 0.2))
		var info := "%d FPS · %d" % [Engine.get_frames_per_second(), swarm.count()]
		draw_string(ThemeDB.fallback_font, Vector2(size.x - 232, 46), info, HORIZONTAL_ALIGNMENT_RIGHT, 200, 20)

## Merdivenin yönünü gösteren ok.
func _draw_exit_arrow() -> void:
	if main == null or main.town.inside or main.exit_at == Vector3.INF:
		return
	var to: Vector3 = main.exit_at - player.position
	if to.length() < 7.0:
		return
	var dir := Vector2(to.x, to.z).normalized()
	var tip := size * 0.5 + dir * 130.0
	var side := dir.orthogonal() * 11.0
	draw_colored_polygon([tip, tip - dir * 24.0 + side, tip - dir * 24.0 - side], Color(0.56, 0.82, 1.0, 0.75))

## Alttan dolan küre.
func _globe(center: Vector2, ratio: float, color: Color, value: int) -> void:
	draw_circle(center, GLOBE + 4, Color(0, 0, 0, 0.7))
	var level := GLOBE - 2.0 * GLOBE * clampf(ratio, 0.0, 1.0)
	var row := level
	while row < GLOBE:
		var half := sqrt(maxf(GLOBE * GLOBE - row * row, 0.0))
		draw_line(center + Vector2(-half, row + 1), center + Vector2(half, row + 1), color, 2.0)
		row += 2.0
	draw_arc(center, GLOBE + 2, 0, TAU, 48, Color(0.55, 0.5, 0.45), 3.0)
	draw_string(ThemeDB.fallback_font, center + Vector2(-GLOBE, 7), str(value), HORIZONTAL_ALIGNMENT_CENTER, GLOBE * 2, 20)
