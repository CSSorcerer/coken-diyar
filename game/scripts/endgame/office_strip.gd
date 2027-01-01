extends Control
## Dairede üstte duran şerit: kaçıncı kat, kaç teslim kaldı, hangi şerhler geçerli. Yeni katta şerhlerin ne yaptığı bir fişte okunur.
## Oyunu durdurmaz, dokunuşu engellemez; hepsi tek atlastan çizilir.

const Kit := preload("res://game/scripts/ui/ui_kit.gd")
const Banner := preload("res://game/scripts/ui/banner.gd")
const WIDE := 172.0 ## Bir damganın eni.
const SLIP_TIME := 7.0
const SLIP_WAIT := 3.1 ## Bölge adı okunsun, sonra fiş gelsin.

var office: Node
var _slip := 0.0
var _fresh := ""

func setup(host: Node) -> void:
	office = host
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func show_slip(fresh: String) -> void:
	_fresh = fresh
	_slip = SLIP_TIME + SLIP_WAIT if not office.active.is_empty() else 0.0

func _process(delta: float) -> void:
	visible = office.main != null and office.n > 0 and not office.main.town.inside
	if visible:
		_slip -= delta
		queue_redraw()

## Üstüne ekran açılınca yarım ve soluk görünmesin.
func _notification(what: int) -> void:
	if what == NOTIFICATION_PAUSED:
		visible = false

func _draw() -> void:
	if office.main == null or office.n == 0:
		return
	var mid := size.x * 0.5
	Kit.draw(self, "serit", Rect2(mid - 230, _top() - 12, 460, 52))
	for k in office.active.size():
		var box := _stamp_box(k)
		Kit.draw(self, "damga_kare", box, Color(Kit.WAX.lightened(0.25 if office.active[k] == _fresh and _slip > 0.0 and fmod(_slip, 0.8) > 0.4 else 0.08), 0.95 if _works(k) else 0.45))
	var slip := _slip_box()
	var a := Banner.fade(_slip, SLIP_TIME) if _slip < SLIP_TIME else 0.0
	if a > 0.0:
		Kit.nine(self, "kagit", slip, Color(1, 1, 1, a))
		Kit.draw(self, "fiyonk", Rect2(slip.position + Vector2(slip.size.x * 0.5 - 32, -20), Vector2(64, 42)), Color(1, 1, 1, a))
	# Yazılar en son: hepsi tek çizim.
	var text := tr("UI_OFFICE_STAIRS")
	if office.hall.here and (not office.cleared or office.hall.door >= 0.0):
		text = tr("UI_OFFICE_HUSH" if office.cleared else "UI_OFFICE_ENGINE")
	elif not office.cleared:
		text = tr("UI_OFFICE_LEFT") % office.left()
	Kit.write(self, Vector2(mid - 200, _top() + 25), "%s %d   ·   %s" % [tr("UI_FLOOR"), office.n, text], 400, 22, Kit.GOLD, HORIZONTAL_ALIGNMENT_CENTER, true)
	for k in office.active.size():
		var box := _stamp_box(k)
		Kit.write(self, box.position + Vector2(4, 20), tr(office.active[k]), box.size.x - 8, 16, Color(Color("ffd9c8"), 1.0 if _works(k) else 0.55), HORIZONTAL_ALIGNMENT_CENTER, true)
	if a > 0.0:
		for k in office.active.size():
			var id: String = office.active[k]
			var at := slip.position + Vector2(26, 38 + k * 54)
			var title := tr(id) + ("   ·   " + tr("UI_OFFICE_NEW") if id == _fresh else "")
			Kit.write(self, at, title, slip.size.x - 52, 24, Color(Kit.WAX, a), HORIZONTAL_ALIGNMENT_CENTER, true, false)
			Kit.write(self, at + Vector2(0, 21), tr(id + "_NE" if _works(k) else "UI_OFFICE_ASIDE"), slip.size.x - 52, 18, Color(Kit.INK, a), HORIZONTAL_ALIGNMENT_CENTER, false, false)

func _top() -> float:
	return office.hall.shift(office.main.swarm_view.swarm)

## Şerh bu katta işliyor mu? Salonda bazıları kenara konur.
func _works(k: int) -> bool:
	return office.hall.working(office.active, office.cfg).has(office.active[k])

func _stamp_box(k: int) -> Rect2:
	var all: int = office.active.size()
	return Rect2(size.x * 0.5 + (k - all * 0.5) * (WIDE + 8.0) + 4.0, _top() + 37, WIDE, 28)

func _slip_box() -> Rect2:
	return Rect2(size.x * 0.5 - 300, 148.0 if _top() == 0.0 else _top() + 82.0, 600, 34 + office.active.size() * 54)
