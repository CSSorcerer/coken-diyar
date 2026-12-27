extends Control
## Fareyle oynarken küçük köşe düğmeleri, tuş harfleri, alt çubuk ve hedef adı. Dokunmatikte büyük düzene döner.

const InputSetup := preload("res://game/scripts/core/input_setup.gd")
const Pad := preload("res://game/scripts/ui/pad.gd")
const SLOT := 52.0
const PAD_NAMES := {"character": "◀", "inventory": "▶", "skills": "▲", "journal": "▼", "map": "Back", "portal": "R3", "menu": "Start", "dash": "A", "interact": "A", "quest": "X", "potion_hp": "LB", "potion_mp": "RB", "skill_1": "B", "skill_2": "Y"}

var main: Node
var _desktop := false
var _right: Array[Button] = []
var _left: Array[Button] = []
var _keys := {} ## Düğme -> eylem.

func setup(main_node: Node, right: Array[Button], left: Array[Button]) -> void:
	main = main_node
	_right = right
	_left = left
	process_mode = Node.PROCESS_MODE_ALWAYS
	for n in right.size():
		_keys[right[n]] = ["character", "inventory", "skills"][n]
	for n in left.size():
		_keys[left[n]] = ["portal", "journal", "menu", "map"][n]
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_apply(not main.touch.visible)

func _apply(desktop: bool) -> void:
	_desktop = desktop
	var high := 38.0 if desktop else 72.0
	var gap := 44.0 if desktop else 84.0
	for list: Array[Button] in [_right, _left]:
		for n in list.size():
			var b := list[n]
			var top := (60.0 if desktop else 72.0) if list == _right else 24.0
			b.add_theme_font_size_override("font_size", 16 if desktop else 22)
			b.custom_minimum_size = Vector2(150.0 if desktop else (200.0 if list == _right else 260.0), high)
			b.offset_top = top + n * gap
			b.offset_bottom = b.offset_top + high
			if list == _right:
				b.offset_right = -24.0
				b.offset_left = -24.0 - b.custom_minimum_size.x
			else:
				b.offset_right = b.offset_left + b.custom_minimum_size.x

func _apply_talk() -> void:
	var rows: Array[Button] = [main.town.talk_button, main.town.quest_button]
	for n in 2:
		var b := rows[n]
		b.add_theme_font_size_override("font_size", 17 if _desktop else 24)
		b.custom_minimum_size = Vector2(240, 40) if _desktop else Vector2(300, 84 - n * 12)
		b.size = b.custom_minimum_size
		b.position = Vector2(size.x * 0.5 - b.size.x * 0.5, (52.0 + n * 46.0) if _desktop else (24.0 + n * 96.0))

func _process(_delta: float) -> void:
	if main == null:
		return
	if _desktop == main.touch.visible:
		_apply(not main.touch.visible)
	_apply_talk()
	# Bir ekran açıkken köşe düğmeleri onun üstüne binmesin.
	for b: Button in _keys:
		b.visible = not get_tree().paused
	main.get_node("Ui/Label").visible = not get_tree().paused
	if get_tree().paused:
		main.town.talk_button.hide()
		main.town.quest_button.hide()
	queue_redraw()

func _draw() -> void:
	if not _desktop or main == null or get_tree().paused:
		return
	for b: Button in _keys:
		var right := _right.has(b)
		var at := b.position + Vector2(-44.0 if right else b.size.x + 6.0, 25.0)
		_text(at, _name(_keys[b]), 38.0, 15, Color(1, 1, 1, 0.55), HORIZONTAL_ALIGNMENT_RIGHT if right else HORIZONTAL_ALIGNMENT_LEFT)
	var y := size.y - 66.0 - SLOT * 0.5
	var x := size.x * 0.5
	var bag: RefCounted = main.inventory
	_slot(Vector2(x - 262, y), _name("potion_hp"), "x%d" % bag.potions("can"), Color(0.8, 0.2, 0.25), bag.potions("can") > 0, 0.0)
	_slot(Vector2(x + 210, y), _name("potion_mp"), "x%d" % bag.potions("mana"), Color(0.25, 0.4, 0.9), bag.potions("mana") > 0, 0.0)
	var book: RefCounted = main.skill_view.book
	for n in 2:
		var id: String = book.slots[n]
		var at := Vector2(x + 276 + n * 62, y)
		if id == "":
			_slot(at, _name("skill_%d" % (n + 1)), "", Color(0.4, 0.4, 0.45), false, 0.0)
			continue
		var wait: float = book.cooldowns.get(id, 0.0) / float(book.skills[id]["bekleme"])
		_slot(at, _name("skill_%d" % (n + 1)), tr(id + "_NAME").get_slice(" ", 0), Color(0.95, 0.5, 0.25), book.vitals.mana >= float(book.skills[id]["mana"]), wait)
	var dash: float = main.player.cooldown_left / main.player.dash_cooldown
	_slot(Vector2(x - 324, y), _name("dash"), ">>", Color(0.6, 0.7, 1.0), dash <= 0.0, dash)
	for row: Array in [[main.town.talk_button, "interact"], [main.town.quest_button, "quest"]]:
		var b: Button = row[0]
		if b.visible and (main.town.near != "") and (Pad.active or row[1] != "quest"):
			_text(b.position + Vector2(-46, 27), _name(row[1]), 40.0, 17, Color("ffd36b"), HORIZONTAL_ALIGNMENT_RIGHT)
	_draw_target()

## Kullanılan aygıta göre tuşun adı.
func _name(action: String) -> String:
	if Pad.active:
		return PAD_NAMES[action]
	if action == "skill_1":
		return tr("UI_KEY_RIGHT_CLICK")
	return "Esc" if action == "menu" else InputSetup.key_name(action)

func _slot(at: Vector2, key: String, text: String, tint: Color, ready: bool, wait: float) -> void:
	var rect := Rect2(at, Vector2(SLOT, SLOT))
	draw_rect(rect, Color(0.04, 0.04, 0.07, 0.8))
	draw_rect(rect.grow(-3), Color(tint, 0.6 if ready else 0.18))
	draw_rect(Rect2(at, Vector2(SLOT, SLOT * clampf(wait, 0.0, 1.0))), Color(0, 0, 0, 0.55))
	draw_rect(rect, Color(0.55, 0.5, 0.45), false, 2.0)
	_text(at + Vector2(0, 32), text, SLOT, 13 if text.length() > 3 else 18, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER)
	_text(at + Vector2(0, SLOT + 16), key, SLOT, 13, Color(1, 1, 1, 0.6), HORIZONTAL_ALIGNMENT_CENTER)

## İmlecin altındaki canavarın adı ve canı (boss'un kendi çubuğu var).
func _draw_target() -> void:
	var i: int = main.mouse.hovered
	var swarm: RefCounted = main.swarm_view.swarm
	if not main.mouse.active or i < 0 or i >= swarm.count() or swarm.boss_index() >= 0:
		return
	var full: float = float(swarm.defs[swarm.kind[i]]["can"]) * float(swarm.RANKS[swarm.champion[i]]["can"]) * swarm.power
	var bar := Rect2(size.x * 0.5 - 120, 14, 240, 26)
	draw_rect(bar.grow(2), Color(0, 0, 0, 0.7))
	draw_rect(Rect2(bar.position, Vector2(bar.size.x * clampf(swarm.hp[i] / full, 0.0, 1.0), bar.size.y)), Color(0.6, 0.13, 0.15))
	var title: String = swarm.title[i] if swarm.title[i] != "" else tr(swarm.kind[i] + "_NAME")
	var tint: Color = [Color.WHITE, Color(0.55, 0.7, 1.0), Color(1.0, 0.85, 0.4)][swarm.champion[i]]
	_text(bar.position + Vector2(0, 19), title, bar.size.x, 17, tint, HORIZONTAL_ALIGNMENT_CENTER)

func _text(at: Vector2, text: String, width: float, px: int, tint: Color, align: HorizontalAlignment) -> void:
	draw_string(ThemeDB.fallback_font, at, text, align, width, px, tint)
