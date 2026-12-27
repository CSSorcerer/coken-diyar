extends Control
## Karakter ekranı: nitelik puanı dağıtma. Açıkken oyun durur.

const Hero := preload("res://game/scripts/core/hero.gd")

var hero: RefCounted
var weapon_damage := Callable()
var open_button: Button
var _panel: Control

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	open_button = Button.new()
	open_button.custom_minimum_size = Vector2(150, 72)
	open_button.add_theme_font_size_override("font_size", 22)
	open_button.focus_mode = Control.FOCUS_NONE
	open_button.pressed.connect(toggle)
	# Sağ üste sabit; yazı uzasa da sola doğru büyür.
	open_button.anchor_left = 1.0
	open_button.anchor_right = 1.0
	open_button.offset_left = -224.0
	open_button.offset_right = -24.0
	open_button.offset_top = 72.0
	open_button.offset_bottom = 144.0
	open_button.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	add_child(open_button)

func _process(_delta: float) -> void:
	if hero == null:
		return
	var text := tr("UI_CHARACTER")
	open_button.text = "%s (+%d)" % [text, hero.points] if hero.points > 0 else text

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("character"):
		toggle()

func toggle() -> void:
	if _panel:
		_panel.queue_free()
		_panel = null
		get_tree().paused = false
		get_tree().call_group("kayit", "save_game")
	elif not get_tree().paused:
		get_tree().paused = true
		_build()

func _build() -> void:
	_panel = ColorRect.new()
	_panel.color = Color(0.03, 0.03, 0.07, 0.92)
	_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_panel)
	var box := VBoxContainer.new()
	box.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	box.grow_horizontal = Control.GROW_DIRECTION_BOTH
	box.grow_vertical = Control.GROW_DIRECTION_BOTH
	box.add_theme_constant_override("separation", 12)
	_panel.add_child(box)
	_label(box, "%s · %s %d · %d / %d" % [(hero.title + ", " if hero.title != "" else "") + tr(String(hero.base["id"]) + "_NAME"), tr("UI_LEVEL"), hero.level, int(hero.xp), int(hero.required())], 30)
	_label(box, "%s: %d" % [tr("UI_POINTS"), hero.points], 26)
	for attribute: String in Hero.ATTRIBUTES:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 24)
		box.add_child(row)
		var key := attribute.to_upper()
		var text := _label(row, "%s %d\n%s" % [tr("UI_ATTR_" + key), hero.spent[attribute], tr("UI_ATTR_%s_INFO" % key)], 20)
		text.custom_minimum_size = Vector2(420, 72)
		var plus := Button.new()
		plus.text = "+"
		plus.custom_minimum_size = Vector2(96, 72)
		plus.add_theme_font_size_override("font_size", 40)
		plus.disabled = hero.points <= 0
		plus.pressed.connect(_spend.bind(attribute))
		row.add_child(plus)
	var h: RefCounted = hero.health
	_label(box, "%s %d · %s %d · %s %d · %s %d" % [
		tr("UI_DAMAGE"), roundi(weapon_damage.call()) if weapon_damage.is_valid() else 0,
		tr("UI_DEFENSE"), int(h.armor), tr("UI_HEALTH"), int(h.max_hp), tr("UI_MANA"), int(h.max_mana)], 22)
	var close := Button.new()
	close.text = tr("UI_CLOSE")
	close.custom_minimum_size = Vector2(240, 72)
	close.add_theme_font_size_override("font_size", 28)
	close.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	close.pressed.connect(toggle)
	box.add_child(close)

func _label(parent: Control, text: String, size_px: int) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", size_px)
	parent.add_child(label)
	return label

func _spend(attribute: String) -> void:
	hero.spend(attribute)
	_panel.queue_free()
	_build()
