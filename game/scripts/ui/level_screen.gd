extends Control
## Seviye atlayınca oyun durur, kartlardan biri seçilir.

signal opened

const Progress := preload("res://game/scripts/core/progress.gd")
const DELAY := 0.4 ## Kazara dokunmayı önler.

var progress: RefCounted

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	visible = false

func _process(_delta: float) -> void:
	if progress and progress.pending > 0 and not visible and not get_tree().paused:
		_open()

func _open() -> void:
	get_tree().paused = true
	visible = true
	opened.emit()
	for child in get_children():
		child.queue_free()
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.6)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(dim)
	var title := Label.new()
	title.text = tr("UI_LEVEL_UP")
	title.add_theme_font_size_override("font_size", 48)
	title.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP, Control.PRESET_MODE_MINSIZE, 90)
	title.grow_horizontal = Control.GROW_DIRECTION_BOTH
	add_child(title)
	var row := HBoxContainer.new()
	row.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	row.grow_horizontal = Control.GROW_DIRECTION_BOTH
	row.grow_vertical = Control.GROW_DIRECTION_BOTH
	row.add_theme_constant_override("separation", 28)
	add_child(row)
	var buttons: Array[Button] = []
	for id: String in progress.options():
		var card := Button.new()
		card.text = _text(id)
		card.custom_minimum_size = Vector2(320, 260)
		card.add_theme_font_size_override("font_size", 28)
		card.disabled = true
		card.pressed.connect(_pick.bind(id))
		row.add_child(card)
		buttons.append(card)
	await get_tree().create_timer(DELAY, true).timeout
	for b in buttons:
		if is_instance_valid(b):
			b.disabled = false

func _text(id: String) -> String:
	if id == Progress.HEAL_CARD:
		return tr("UI_HEAL")
	var u: Dictionary = progress.upgrades[id]
	var name_text := tr(id + "_NAME")
	if u["tip"] == "silah":
		return "%s\n\n%s %d" % [name_text, tr("UI_LEVEL"), int(progress.arsenal.levels.get(u["silah"], 0)) + 1]
	return "%s\n\n%s %+d%%" % [name_text, tr("UI_STAT_" + String(u["stat"]).to_upper()), roundi(u["artis"] * 100.0)]

func _pick(id: String) -> void:
	progress.choose(id)
	visible = false
	get_tree().paused = false
