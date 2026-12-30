extends CanvasLayer
## Sıradaki perde inerken geçişte çıkan bekleme: kâğıtta yarım çizilmiş yol. Ayak izleri inen oran kadar kırmızıya boyanır.
## Kahraman inerken aynı kâğıtta onun portresi durur (`face`). Oyuncu beklemek zorunda değil: geri dönebilir, indirme arkada sürer.

const Kit := preload("res://game/scripts/ui/ui_kit.gd")
const SHEET := Rect2(300, 230, 680, 260)
const STEPS := 22

var packs: Node ## core/packs.gd
var act := 2 ## Beklenen paket.
var face := "" ## Beklenen kahraman; boşsa yol.
var line: Label
var _go: Callable
var _panel: Control
var _host := Control.new()
var _trail: Control
var _turn: Button
var _was_paused := false
var _shown := -1

func setup(owner_packs: Node, wanted: int, go: Callable) -> void:
	packs = owner_packs
	act = wanted
	_go = go
	layer = 60
	process_mode = Node.PROCESS_MODE_ALWAYS
	_host.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_host)
	_was_paused = get_tree().paused
	get_tree().paused = true
	_panel = Kit.screen(_host)
	var stage := Kit.stage(_panel)
	_trail = Kit.layer(stage, _paint)
	line = Kit.label(stage, "", Vector2(SHEET.position.x, SHEET.position.y + 34), 28, "Murekkep", Color.TRANSPARENT, SHEET.size.x)
	line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_turn = Kit.button(stage, tr("UI_ROAD_BACK"), Rect2(490, 382, 300, Kit.tall(60)), _press, "Satir", 22)
	_say()
	Kit.enter(_panel)

func set_back(on: bool) -> void:
	_turn.visible = on

func _paint(ci: Control) -> void:
	Kit.nine(ci, "panel", SHEET.grow(16))
	Kit.nine(ci, "kagit", SHEET)
	if face != "":
		Kit.draw(ci, "beyaz", Rect2(SHEET.position + Vector2(24, -36), Vector2(108, 128)), Color(0.13, 0.10, 0.16))
		Kit.draw_fit(ci, Kit.figure("portre", face), Rect2(SHEET.position + Vector2(28, -32), Vector2(100, 120)))
		Kit.nine(ci, "nad_benzersiz", Rect2(SHEET.position + Vector2(18, -42), Vector2(120, 140)))
	var done: float = packs.ratio(act) * STEPS
	for n in STEPS:
		var t := (n + 0.5) / STEPS
		var at := Vector2(SHEET.position.x + 60 + t * (SHEET.size.x - 120), SHEET.position.y + 112 + sin(t * TAU * 1.5) * 12.0)
		Kit.draw_turned(ci, "adim", at + Vector2(0, 5 if n % 2 == 0 else -5), Vector2(24, 24), cos(t * TAU * 1.5) * 0.4, Color(Kit.WAX, 0.95) if n < done else Color(Kit.INK, 0.2))

func _say() -> void:
	var percent := int(packs.ratio(act) * 100.0)
	if packs.state == packs.STALE:
		line.text = tr("UI_ROAD_STALE")
	else:
		line.text = tr(("UI_HERO_" if face != "" else "UI_ROAD_") + ("LOST" if packs.lost else "WAIT")) % percent
	if _shown != percent:
		_shown = percent
		_trail.queue_redraw()

func _process(_delta: float) -> void:
	if packs.has_act(act):
		var go := _go
		close()
		go.call()
		return
	_say()
	_turn.text = tr("UI_ROAD_RELOAD" if packs.state == packs.STALE else "UI_ROAD_BACK")

func _press() -> void:
	if packs.state == packs.STALE:
		packs.reload()
	else:
		close()

func close() -> void:
	get_tree().paused = _was_paused
	name = "Kapanan"
	queue_free()
