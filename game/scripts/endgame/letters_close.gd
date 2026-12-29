extends Control
## Koleksiyonun kapanışı: yirmi dört mektubun hepsi okununca defterin son sütunu dolar. Zarflar sırayla mühürlenir, sonra söz ve ödül gelir.
## Kahramanın yolunda bir kez açılır; deftere (ui/letters_screen.gd) mühür olarak kalır. Ödül data/mektuplar.json `son`dadır.

const Kit := preload("res://game/scripts/ui/ui_kit.gd")
const Ink := preload("res://game/scripts/ui/road_ink.gd")
const MARK := "LETTERS_ALL"
const SEAL := 0.11 ## İki mühür arası (sn).
const LETTER_TIME := 0.026
const HOLD := 6.0 ## Son mektup okunsun, sonra açılsın.

var office: Node
var _panel: Control
var _art: Control
var _text: Label
var _t := 0.0
var _wait := HOLD
var _count := 24
var _button: Button

func setup(host: Node) -> void:
	office = host

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

static func done(journey: RefCounted) -> bool:
	return journey.heard.has(MARK)

func _process(delta: float) -> void:
	if _panel:
		_t += delta
		var words := maxf(_t - _count * SEAL - 0.8, 0.0)
		_text.visible_characters = int(words / LETTER_TIME)
		_button.visible = _text.visible_characters >= _text.text.length()
		_art.queue_redraw()
		return
	if office.main == null or get_tree().paused:
		return
	var journey: RefCounted = office.main.hero.journey
	if done(journey) or office.missing_letter() != "":
		_wait = HOLD
		return
	_wait -= delta
	if _wait <= 0.0:
		open()

func open() -> void:
	var main: Node = office.main
	_count = main.road.letters.total()
	if main.hero.journey.mark(main.hero.journey.heard, MARK):
		var gift: Dictionary = main.road._post["son"]
		main.inventory.gold += int(gift["altin"])
		main.hero.skill_points += int(gift["yetenek_puani"])
		main.inventory.changed.emit()
		main.save_game()
	_t = 0.0
	get_tree().paused = true
	_panel = Kit.screen(self, 0.97)
	var stage := Kit.stage(_panel)
	_art = Kit.layer(stage, _paint)
	_text = Kit.label(stage, tr("LETTERS_CLOSE"), Vector2(230, 400), 27, "", Color("efe3c6"), 820.0)
	_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_text.visible_characters = 0
	_button = Kit.button(stage, tr("LETTERS_CLOSE_DO"), Rect2(440, 616, 400, 80), close, "", 26, "tomar")
	_button.visible = false
	Kit.enter(_panel, "SFX_007")
	Audio.event("damga_basilir", main.player.position)

func close() -> void:
	Kit.leave(_panel)
	_panel = null
	get_tree().paused = false
	office.main.road.letters.open()

## Bir dokunuş mührün sırasını ve yazıyı tamamlar.
func _input(event: InputEvent) -> void:
	if _panel == null or _button.visible or _t < 0.6 or not event.is_pressed() or event.is_echo() or event is InputEventAction:
		return
	if event is InputEventKey or event is InputEventMouseButton or event is InputEventScreenTouch or event is InputEventJoypadButton:
		_t = 1.0 + _count * SEAL + _text.text.length() * LETTER_TIME
		get_viewport().set_input_as_handled()

func _paint(ci: Control) -> void:
	Kit.draw(ci, "isik", Rect2(140, -40, 1000, 520), Color(1.0, 0.7, 0.34, 0.12 + 0.12 * clampf(_t / (_count * SEAL), 0.0, 1.0)))
	Kit.write(ci, Vector2(0, 76), tr("LETTERS_CLOSE_TITLE"), 1280, 44, Kit.GOLD, HORIZONTAL_ALIGNMENT_CENTER, true)
	Kit.draw(ci, "ip", Rect2(400, 96, 190, 12))
	Kit.draw(ci, "ip", Rect2(690, 96, 190, 12))
	Kit.draw(ci, "fiyonk", Rect2(606, 78, 68, 46))
	for k in _count:
		var box := Rect2(232 + (k % 8) * 103, 134 + (k / 8) * 82, 92, 72)
		Ink.fit(ci, "zarf_kapali", box, Color(1, 1, 1, clampf(_t * 3.0 - k * 0.03, 0.0, 1.0)))
	for k in _count: # Mühür yukarıdan basılır.
		var since := _t - 0.5 - k * SEAL
		if since > 0.0:
			var press := 1.0 + pow(maxf(1.0 - since / 0.16, 0.0), 2.0) * 1.8
			var mid := Vector2(232 + (k % 8) * 103 + 46, 134 + (k / 8) * 82 + 42)
			Ink.fit(ci, "muhur", Rect2(mid - Vector2(17, 17) * press, Vector2(34, 34) * press), Color(1.0, 0.86, 0.55, minf(since * 8.0, 1.0)))
	if _button.visible: # Memurun uzattığı.
		var gift: Dictionary = office.main.road._post["son"]
		Kit.write(ci, Vector2(0, 586), "%s +%d   ·   %d %s" % [tr("UI_SKILL_POINTS"), int(gift["yetenek_puani"]), int(gift["altin"]), tr("UI_GOLD")], 1280, 24, Kit.GOLD)
