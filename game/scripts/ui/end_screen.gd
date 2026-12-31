extends Control
## Ölünce çıkan ekran: teslim edilemeyen koli geri döner. Düğme kasabada uyandırır.

const Kit := preload("res://game/scripts/ui/ui_kit.gd")

var _root: Control

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	visible = false

func open() -> void:
	if visible:
		return
	get_tree().paused = true
	visible = true
	_root = Kit.screen(self, 0.72)
	var stage := Kit.stage(_root)
	var art := Kit.layer(stage, _paint)
	Kit.button(stage, tr("UI_RETRY"), Rect2(450, 560, 380, 96), _retry, "", 30, "kapi")
	Kit.enter(_root, "SFX_005")
	# Damga en son, sertçe basılır.
	art.set_meta("damga", 0.0)
	var press := art.create_tween() # Çabuk uyanırsa ekranla birlikte biter.
	press.tween_interval(0.55)
	press.tween_method(func(t: float) -> void:
		art.set_meta("damga", t)
		art.queue_redraw(), 0.0, 1.0, 0.16)
	press.tween_callback(func() -> void: get_node("/root/Audio").play("SFX_002", 0.7))

func _paint(ci: Control) -> void:
	Kit.draw(ci, "serit", Rect2(140, 20, 1000, 200), Color(1, 1, 1, 0.95))
	Kit.nine(ci, "kagit", Rect2(360, 206, 560, 330))
	Kit.draw_fit(ci, "koli", Rect2(410, 236, 220, 200), Color(0.72, 0.66, 0.68))
	for k in 8:
		Kit.draw(ci, "ip", Rect2(400 + k * 60, 452, 60, 14))
	var t: float = ci.get_meta("damga", 0.0)
	if t > 0.0:
		var grow := 1.0 + (1.0 - t) * 1.2
		Kit.draw_turned(ci, "damga", Vector2(752, 338), Vector2(196, 196) * grow, -0.3, Color(Kit.WAX, 0.9 * t))
	Kit.write(ci, Vector2(0, 142), tr("UI_GAME_OVER"), 1280, 72, Color("d8543c"), HORIZONTAL_ALIGNMENT_CENTER, true)
	if t > 0.0:
		ci.draw_set_transform(Vector2(752, 338), -0.3)
		Kit.write(ci, Vector2(-110, 12), tr("UI_UNDELIVERED"), 220, 34, Color(Kit.WAX, t), HORIZONTAL_ALIGNMENT_CENTER, true, false, 1.0)
		ci.draw_set_transform(Vector2.ZERO)
	Kit.write(ci, Vector2(384, 502), tr("UI_DEATH_NOTE"), 512, 20, Kit.INK, HORIZONTAL_ALIGNMENT_CENTER, false, false)

func _retry() -> void:
	if not visible:
		return
	visible = false # Ekran uyanınca kalkar; yoksa köyün üstünde durup her dokunuşu yutar.
	_root.queue_free()
	get_tree().paused = false
	# Bölge silinmez: kasabada uyanılır (core/fall.gd).
	get_tree().call_group("olum", "revive")
