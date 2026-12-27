extends Control
## Ölünce çıkan ekran: oyunu durdurur; düğme kasabada uyandırır.

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	visible = false

func open() -> void:
	get_tree().paused = true
	visible = true
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.65)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(dim)
	var box := VBoxContainer.new()
	box.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	box.grow_horizontal = Control.GROW_DIRECTION_BOTH
	box.grow_vertical = Control.GROW_DIRECTION_BOTH
	box.add_theme_constant_override("separation", 32)
	add_child(box)
	var title := Label.new()
	title.text = tr("UI_GAME_OVER")
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 56)
	box.add_child(title)
	var retry := Button.new()
	retry.text = tr("UI_RETRY")
	retry.custom_minimum_size = Vector2(360, 96)
	retry.add_theme_font_size_override("font_size", 36)
	retry.pressed.connect(_retry)
	box.add_child(retry)

func _retry() -> void:
	get_tree().paused = false
	visible = false
	for child in get_children():
		child.queue_free()
	# Bölge silinmez: kasabada uyanılır (core/fall.gd).
	get_tree().call_group("olum", "revive")
