extends Control
## Perde açılışı ve kapanışı (GDD 16): kara gecenin üstünde tek paragraf. Üstte perdenin mürekkep resmi, altta titreyen fener.
## Açılışta kurye yola girer, kapanışta fenere varır. Yazı satır satır belirir; tuş, tık ya da dokunuş önce yazıyı tamamlar, sonra geçer.

const Kit := preload("res://game/scripts/ui/ui_kit.gd")
const Ink := preload("res://game/scripts/ui/road_ink.gd")
const World := preload("res://game/scripts/core/world.gd")
const CORD := [Color.WHITE, Color(0.5, 0.62, 1.0), Color(1.0, 0.45, 0.3)] ## Kolinin ipi, denemeye göre.
const LETTER_TIME := 0.028
const GUARD := 0.7 ## İlk anda basılan tuş yutulur: savaşın son vuruşu yazıyı kapatmasın.

var _panel: Control
var _art: Control
var _text: Label
var _t := 0.0
var _key := ""
var _act := 1
var _shut := -1 ## Kapatan basışın fizik adımı: aynı tuş oyunda atılma olmasın diye o adım bitince kapanır.

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func open(key: String) -> void:
	_key = key
	_act = int(key.get_slice("_", 1))
	_t = 0.0
	_shut = -1
	get_tree().paused = true
	_panel = Kit.screen(self, 0.985)
	var stage := Kit.stage(_panel)
	_art = Kit.layer(stage, _paint)
	_text = Kit.label(stage, tr(key), Vector2(230, 384), 30, "", Color("efe3c6"), 820.0)
	_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_text.visible_characters = 0
	Kit.enter(_panel, "SFX_007")

func _done() -> bool:
	return _t > 0.9 + _text.text.length() * LETTER_TIME

func _process(delta: float) -> void:
	if _panel == null:
		return
	if _shut >= 0 and Engine.get_physics_frames() > _shut:
		close()
		return
	_t += delta
	_text.visible_characters = int(maxf(_t - 0.9, 0.0) / LETTER_TIME)
	_art.queue_redraw()

func _input(event: InputEvent) -> void:
	if _panel == null:
		return
	var press: bool = event.is_pressed() and not event.is_echo() and (event is InputEventKey or event is InputEventMouseButton or event is InputEventScreenTouch or event is InputEventJoypadButton)
	if press or event is InputEventAction:
		get_viewport().set_input_as_handled()
		if _t < GUARD or event.device == InputEvent.DEVICE_ID_EMULATION: # Parmağın yankısı fare ikinci basış sayılmaz.
			return
		if _done():
			_shut = Engine.get_physics_frames() if _shut < 0 else _shut
		else:
			_t = 1.0 + _text.text.length() * LETTER_TIME

func close() -> void:
	if _panel:
		Kit.leave(_panel)
		_panel = null
		get_tree().paused = false

func _paint(ci: Control) -> void:
	var opening := _key.contains("_OPEN")
	var a := clampf(_t / 0.8, 0.0, 1.0)
	var glow := 0.5 + 0.06 * sin(_t * 9.0) + 0.04 * sin(_t * 23.0 + 1.3)
	var paper := Color("d9c79c")
	# Perdenin resmi: gecenin içinde soluk bir gravür gibi.
	Kit.draw(ci, "isik", Rect2(290, -60, 700, 460), Color(Ink.TONES[_act - 1], 0.16 * a))
	Kit.draw(ci, "isik", Rect2(490, 520, 300, 230), Color(1.0, 0.62, 0.24, glow * 0.5 * a))
	Ink.draw(ci, "perde_%d" % _act, Rect2(400, 34, 480, 240), Color(paper, 0.9 * a))
	Kit.draw(ci, "ip", Rect2(400, 348, 190, 12), Color(1, 1, 1, a * 0.8))
	Kit.draw(ci, "ip", Rect2(690, 348, 190, 12), Color(1, 1, 1, a * 0.8))
	Kit.draw(ci, "fiyonk", Rect2(606, 330, 68, 46), Color(CORD[World.tier], a))
	Kit.write(ci, Vector2(0, 322), "%s %s · %s" % [tr("UI_ACT"), ["I", "II", "III", "IV"][_act - 1], tr("UI_ACT_%d" % _act)], 1280, 38, Color(Kit.GOLD, a), HORIZONTAL_ALIGNMENT_CENTER, true)
	if World.tier > 0 and opening:
		_slip(ci, a)
	# Yol: açılışta kurye soldan fenere yürür, kapanışta fenerin yanında durur.
	for n in 15:
		var x := 330.0 + n * 42.0
		if absf(x - 640.0) > 40.0:
			Kit.draw_turned(ci, "adim", Vector2(x, 652.0 + sin(n * 0.9) * 5.0), Vector2(20, 20), 0.1, Color(Kit.WAX.lightened(0.2), (0.85 if x < 640.0 or not opening else 0.22) * a))
	Ink.draw(ci, "fener", Rect2(604, 556, 72, 108), Color(1.0, 0.86, 0.6, a))
	Kit.draw(ci, "isik", Rect2(600, 560, 80, 80), Color(1.0, 0.7, 0.3, glow * a))
	var walk := clampf((_t - 0.4) / 2.6, 0.0, 1.0) if opening else 1.0
	Kit.draw(ci, "yuruyen_%d" % (int(_t * 6.0) % 2 if walk < 1.0 else 0), Rect2(lerpf(330.0, 530.0, walk), 566, 84, 84), Color(1, 1, 1, a))
	if _done():
		Kit.write(ci, Vector2(0, 704), tr("UI_GO_ON"), 1280, 19, Color(Kit.CREAM, 0.55 + 0.25 * sin(_t * 3.0)))

## İkinci ve son denemede loncanın kâğıdı: soldan kayıp gelir, damgalar tek tek iner. İlk perdede koli de yanındadır (GDD 19).
func _slip(ci: Control, a: float) -> void:
	var tier := World.tier
	var slide := 1.0 - pow(1.0 - clampf((_t - 0.25) / 0.7, 0.0, 1.0), 3.0)
	var pin := Vector2(lerpf(-220.0, 206.0, slide), 172.0)
	ci.draw_set_transform(pin, -0.07 + 0.012 * sin(_t * 1.1), Vector2.ONE)
	Kit.nine(ci, "kagit", Rect2(-158, -122, 316, 244), Color(Color(0.93, 0.9, 0.97) if tier == 1 else Color(1.0, 0.88, 0.8), a))
	Kit.write(ci, Vector2(-140, -62), tr("SLIP_TITLE_%d" % (tier + 1)), 280, 30, Color(Kit.WAX, a), HORIZONTAL_ALIGNMENT_CENTER, true, false)
	Kit.draw(ci, "murekkep_1", Rect2(-124, -48, 248, 6), Color(Kit.INK, 0.45 * a))
	Kit.write(ci, Vector2(-126, -20), tr("SLIP_LINE"), 252, 18, Color(Kit.INK, a), HORIZONTAL_ALIGNMENT_LEFT, false, false)
	Kit.write_lines(ci, Vector2(-126, 8), tr("SLIP_BODY_%d" % (tier + 1)), 252, 17, 2, Color(Kit.INK, 0.85 * a))
	ci.draw_set_transform(Vector2.ZERO)
	for n in tier + 1: # Her deneme bir damga: sonuncusu gözünün önünde iner.
		var land := clampf((_t - 1.0 - n * 0.32) / 0.16, 0.0, 1.0)
		if land > 0.0:
			Kit.draw_turned(ci, "damga", pin + Vector2(-80 + n * 78, 80 - (n % 2) * 8 - n * 5), Vector2.ONE * lerpf(140.0, 76.0, land), -0.3 + n * 0.42, Color(Kit.WAX, land * 0.85 * a))
	if _act != 1:
		return
	var box := Vector2(lerpf(1500.0, 1074.0, slide), 172.0)
	Kit.draw(ci, "isik", Rect2(box - Vector2(170, 170), Vector2(340, 340)), Color(1.0, 0.6, 0.22, [0.0, 0.3, 0.62][tier] * (0.9 + 0.1 * sin(_t * 6.0)) * a))
	ci.draw_set_transform(box, [0.0, -0.09, 0.16][tier], [Vector2.ONE, Vector2(1.03, 0.97), Vector2(1.1, 0.88)][tier])
	Kit.draw(ci, "koli", Rect2(-94, -94, 188, 188), Color(1, 1, 1, a))
	Kit.draw(ci, "fiyonk", Rect2(-48, -106, 96, 64), Color(CORD[tier], a))
	ci.draw_set_transform(Vector2.ZERO)
	for n in tier + 1:
		Kit.draw_turned(ci, "damga", box + Vector2(-44 + n * 34, 40 - (n % 2) * 22), Vector2(56, 56), 0.4 - n * 0.5, Color(Kit.WAX.darkened(0.15), 0.95 * a))
