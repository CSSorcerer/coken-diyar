extends Control
## Yetenek ağacı: köyden çıkan üç yol (Fener, Teslimat, Yol). Öğrenilen durağa ayak izi kırmızı mürekkeple gider. Açıkken oyun durur.

const Kit := preload("res://game/scripts/ui/ui_kit.gd")
const Routes := preload("res://game/scripts/ui/skill_routes.gd")
const SkillText := preload("res://game/scripts/skills/skill_text.gd")
const List := preload("res://game/scripts/ui/ui_list.gd")
const HudBelt := preload("res://game/scripts/ui/hud_belt.gd")
const Save := preload("res://game/scripts/core/save.gd")
const CARD := Vector2(922, 0) ## Sağdaki bilgi kâğıdının sol kenarı.

var book: RefCounted
var open_button: Button
var trees: Array = Db.get_data(Save.active_class())["agaclar"] ## Sınıfın üç yolu.
var _panel: Control
var _selected := ""
var in_town := func() -> bool: return true ## Sıfırlama yalnız kasabada.
var purse: RefCounted ## Sıfırlama buradan ödenir (inventory.gd).
var _sure := false
var _lifting := {} ## Sıfırlanınca kâğıttan kalkan izler: kimlik -> true.
var _lift := 0.0 ## 1'den 0'a: eski mürekkep.
var _ground: Control
var _note := "" ## Sıfırlamadan sonra kâğıtta kalan tek cümle.
var _routes: Routes
var _nodes := {} ## Kimlik -> düğme.

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	open_button = Kit.button(self, "", Rect2(0, 0, 72, 72), toggle, "Duz")

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("skills"):
		toggle()

func toggle() -> void:
	if _panel:
		Kit.leave(_panel)
		_panel = null
		get_tree().paused = false
		get_tree().call_group("kayit", "save_game")
	elif not get_tree().paused:
		get_tree().paused = true
		_selected = ""
		_sure = false
		_note = ""
		_lift = 0.0
		_build()
		Kit.enter(_panel)

func select(id: String) -> void:
	_selected = id
	if id != "":
		_sure = false
		_note = ""
	_panel.queue_free()
	_build()

func _build() -> void:
	_panel = Kit.screen(self)
	var stage := Kit.stage(_panel)
	_routes = Routes.new(book.skills, trees)
	_nodes = {}
	_ground = Kit.layer(stage, _paint_ground)
	var map := Kit.layer(stage, _paint_nodes)
	for id: String in _routes.spots:
		var edge := Vector2.ONE * maxf(_routes.node_size, Kit.tall(72.0))
		var b := Kit.button(stage, "", Rect2(_routes.spots[id] - edge * 0.5, edge), select.bind(id), "Duz")
		b.mouse_entered.connect(map.queue_redraw)
		b.mouse_exited.connect(map.queue_redraw)
		_nodes[id] = b
	Kit.closer(stage, toggle)
	for k in trees.size():
		var name_label := Kit.label(stage, tr("UI_TREE_" + String(trees[k]).to_upper()), Vector2(Routes.LEFT + k * Routes.LANE - 90, 50), 30, "MurekkepBaslik", Color.TRANSPARENT, 180.0)
		name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var points: int = book.hero.skill_points
	Kit.label(stage, "%s: %d" % [tr("UI_SKILL_POINTS"), points], CARD + Vector2(6, 32), 28, "Baslik", Kit.GOLD if points > 0 else Kit.FADED)
	if _selected != "":
		_build_detail(stage)
	else:
		Kit.label(stage, tr("UI_SKILL_HINT") if _note == "" else _note, CARD + Vector2(26, 250), 20, "Murekkep", Color(Kit.INK, 0.85), 280.0)
	if book.spent_any() and (not Kit.phone or _selected == ""):
		var reset := Kit.button(stage, _reset_text(), Rect2(CARD.x - 8, 622 if Kit.phone else 634, 340, Kit.tall(68)), _reset, "", 19)
		reset.disabled = not in_town.call() or not _affords()
		if reset.disabled:
			Kit.letter(reset, 18)

func _affords() -> bool:
	return book.reset_price() <= (int(purse.gold) if purse else 0)

## İlki ücretsizdir; sonrakinin bedeli basmadan önce yazar.
func _reset_text() -> String:
	var price: int = book.reset_price()
	if not in_town.call():
		return tr("UI_RESET_TOWN")
	if not _affords():
		return tr("UI_RESET_POOR").format({"altin": price, "var": int(purse.gold) if purse else 0})
	if _sure:
		return tr("UI_RESET_SURE") if price == 0 else tr("UI_RESET_SURE_PAID").format({"altin": price})
	return tr("UI_RESET") if price == 0 else tr("UI_RESET_PAID").format({"altin": price})

func _paint_ground(ci: Control) -> void:
	Kit.nine(ci, "panel", Rect2(10, 16, 1262, 696))
	Kit.nine(ci, "kagit", Rect2(26, 32, 856, 664))
	Kit.nine(ci, "kagit", Rect2(CARD.x - 26, 80, 366, 550))
	var faint := Color(Kit.INK, 0.16)
	for k in 3:
		Kit.draw_fit(ci, ["yer_zindan", "yer_arena", "yer_mezar"][k], Rect2(Routes.LEFT + k * Routes.LANE - 100, 100, 200, 180), faint)
	for link in _routes.links:
		var learned: bool = book.rank(link["kimlik"]) > 0
		for step: Array in _routes.steps_of(link):
			Kit.draw_turned(ci, "adim", step[0], Vector2(22, 22), step[1], Color(Kit.WAX, 0.95) if learned else Color(Kit.INK, 0.34))
			if _lift > 0.0 and _lifting.has(link["kimlik"]): # Geri alınan adım kâğıttan kalkar, solarak yukarı süzülür.
				Kit.draw_turned(ci, "adim", step[0] - Vector2(0, (1.0 - _lift) * 26.0), Vector2(22, 22) * (2.0 - _lift), step[1], Color(Kit.WAX, 0.95 * _lift))
	for k in 3:
		Kit.draw_fit(ci, "yer_koy", Rect2(Routes.LEFT + k * Routes.LANE - 34, Routes.START_Y - 26, 68, 62), Color(Kit.INK, 0.85))
		if k < 2:
			for n in 15:
				Kit.draw_turned(ci, "murekkep_%d" % (n % 4), Vector2(Routes.LEFT + (k + 0.5) * Routes.LANE, 84 + n * 40), Vector2(40, 8), PI * 0.5, Color(Kit.INK, 0.22))

func _paint_nodes(ci: Control) -> void:
	var s: float = _routes.node_size
	var tags := []
	var icons := [] # Işık, simge, çerçeve ayrı ayrı çizilir: sınıf atlası ile ortak atlas arasında gidip gelmez.
	var rims := []
	for id: String in _routes.spots:
		var active: bool = book.skills[id]["tur"] == "aktif"
		var at: Vector2 = _routes.spots[id]
		var reason: String = book.blocked(id)
		var b: Button = _nodes.get(id)
		var lit: bool = b != null and b.is_hovered()
		var tint := Color.WHITE if book.rank(id) > 0 else (Color(0.86, 0.82, 0.78) if reason in ["", "puan"] else Color(0.34, 0.33, 0.40))
		if lit:
			tint = Color(tint.r * 1.2, tint.g * 1.2, tint.b * 1.2)
		if id == _selected or (reason == "" and book.rank(id) == 0):
			Kit.draw(ci, "isik", Rect2(at - Vector2.ONE * s * 0.95, Vector2.ONE * s * 1.9), Color(1.0, 0.62, 0.18, 1.0) if id == _selected else Color(0.9, 0.35, 0.12, 0.75))
		var inner := s * (0.80 if active else 0.76)
		icons.append([Kit.skill_icon(id), Rect2(at - Vector2.ONE * inner * 0.5, Vector2.ONE * inner), tint])
		rims.append(["durak_aktif" if active else "durak_pasif", Rect2(at - Vector2.ONE * s * 0.5, Vector2.ONE * s), tint])
		tags.append([Rect2(at + Vector2(-32, s * 0.5 - 17), Vector2(64, 30)) if Kit.phone else Rect2(at + Vector2(-27, s * 0.5 - 13), Vector2(54, 22)), "%d/%d" % [book.rank(id), int(book.skills[id]["en_cok"])], Kit.INK])
		var slot: int = book.slots.find(id)
		if slot >= 0:
			tags.append([Rect2(at + Vector2(s * 0.5 - 22, -s * 0.5 - 6), Vector2(44, 30 if Kit.phone else 24)), HudBelt.key_name("skill_%d" % (slot + 1)) if not _touch() else str(slot + 1), Kit.WAX])
	for row: Array in icons + rims:
		Kit.draw(ci, row[0], row[1], row[2])
	for row: Array in tags:
		Kit.draw(ci, "tus", row[0])
	for row: Array in tags:
		Kit.write(ci, row[0].position + Vector2(0, 24 if Kit.phone else 17), row[1], row[0].size.x, 18 if row[2] == Kit.INK else 13, row[2], HORIZONTAL_ALIGNMENT_CENTER, false, false)

## Sağdaki kâğıt: üstte pul ve ad, ortada kayan metin, altta öğren ve dört yuva.
func _build_detail(stage: Control) -> void:
	var s: Dictionary = book.skills[_selected]
	var x := CARD.x + 6.0
	var active: bool = s["tur"] == "aktif"
	var ready: bool = active and book.rank(_selected) > 0
	Kit.layer(stage, func(ci: Control) -> void:
		var box := Rect2(x - 4, 98, 88, 88)
		Kit.draw(ci, Kit.skill_icon(_selected), box.grow(-8 if active else -10))
		Kit.draw(ci, "durak_aktif" if active else "durak_pasif", box))
	var head := _column(stage, Rect2(x + 92, 98, 212, 88), -2)
	_row(head, tr(_selected + "_NAME"), 25, "MurekkepBaslik")
	_row(head, tr("UI_ACTIVE" if active else "UI_PASSIVE"), 17, "Murekkep", Color(Kit.INK, 0.75))
	var learn_at := (440.0 if ready else 534.0) if Kit.phone else (488.0 if ready else 544.0)
	# Büyük yazıda iki satıra inen ad, altındaki metne binmesin.
	var title_tall := Kit.font(true).get_multiline_string_size(tr(_selected + "_NAME"), HORIZONTAL_ALIGNMENT_LEFT, 212.0, Kit.px(25)).y
	var top := maxf(192.0, 98.0 + title_tall + Kit.font().get_height(Kit.px(17)) + 4.0)
	var scroll := List.scroll(stage, Rect2(x, top, 306, learn_at - 6.0 - top))
	var body := _column(scroll, Rect2(0, 0, 290, 0), 3)
	var reason: String = book.blocked(_selected)
	if reason == "seviye":
		_row(body, "%s: %d" % [tr("UI_REQUIRES_LEVEL"), int(s["gerekli_seviye"])], 19, "Murekkep", Kit.WAX)
	elif reason == "kosul":
		_row(body, "%s: %s" % [tr("UI_REQUIRES"), tr(book.missing(_selected) + "_NAME")], 19, "Murekkep", Kit.WAX)
	_row(body, SkillText.summary(_selected), 18, "Murekkep")
	_row(body, "\n".join(SkillText.steps(book, _selected)), 17, "Murekkep", Color("5a1410"))
	var aside := SkillText.turned_aside(s)
	if aside != "":
		_row(body, aside, 16, "Murekkep", Color(Kit.INK, 0.85))
	var mates := SkillText.synergies(book, _selected)
	if not mates.is_empty():
		_row(body, tr("UI_SK_SINERJI"), 20, "MurekkepBaslik")
		_row(body, "\n".join(mates), 16, "Murekkep", Color(Kit.INK, 0.85))
	var learn := Kit.button(stage, tr("UI_LEARN"), Rect2(x, learn_at, 306, Kit.tall(66)), _learn, "", 24)
	learn.disabled = reason != ""
	if not ready:
		return
	for slot: int in book.slots.size():
		var held: String = book.slots[slot]
		var b := Kit.button(stage, "", Rect2(x - 14 + slot * 84, 532, 82, 88) if Kit.phone else Rect2(x + slot * 77, 556, 75, 64), _assign.bind(slot), "Satir")
		b.tooltip_text = "%s %d" % [tr("UI_SLOT"), slot + 1]
		b.disabled = held == _selected
		Kit.layer(b, func(ci: Control) -> void:
			if held != "":
				Kit.draw(ci, Kit.skill_icon(held), Rect2(9 if Kit.phone else 4, b.size.y * 0.5 - 19, 38, 38))
			Kit.write(ci, Vector2(46 if Kit.phone else 43, b.size.y * 0.5 + (9 if Kit.phone else 7)), HudBelt.key_name("skill_%d" % (slot + 1)) if not _touch() else str(slot + 1), 30, 13 if slot == 0 and not _touch() else 18, Kit.WAX if held == _selected else Kit.INK, HORIZONTAL_ALIGNMENT_CENTER, false, false))

func _touch() -> bool:
	return Kit.phone

func _column(parent: Control, rect: Rect2, gap: int) -> VBoxContainer:
	var box := VBoxContainer.new()
	box.position = rect.position
	box.custom_minimum_size.x = rect.size.x
	box.add_theme_constant_override("separation", gap)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(box)
	return box

func _row(box: VBoxContainer, text: String, px: int, kind: String, tint := Color.TRANSPARENT) -> void:
	var label := Kit.label(box, text, Vector2.ZERO, px, kind, tint)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE

## İki kez basınca sıfırlar: altın sayılır, adımlar kâğıttan kalkar, dönen puan yazılır.
func _reset() -> void:
	if _sure:
		var walked: Array = book.ranks.keys().filter(func(id: String) -> bool: return book.rank(id) > 0)
		var before: int = book.hero.skill_points + book.hero.points
		var price: int = book.reset_price()
		if book.reset(purse):
			_lifting.clear()
			for id: String in walked:
				_lifting[id] = true
			_note = tr("UI_RESET_DONE").format({"puan": book.hero.skill_points + book.hero.points - before})
			if price > 0:
				get_node("/root/Audio").play("SFX_090", 0.8)
			get_node("/root/Audio").play("SFX_006", 0.7)
			_lift = 1.0
			var fade := create_tween()
			fade.tween_method(func(left: float) -> void:
				_lift = left
				if is_instance_valid(_ground):
					_ground.queue_redraw(), 1.0, 0.0, 1.1)
	_sure = not _sure
	select("")

func _learn() -> void:
	book.learn(_selected)
	get_node("/root/Audio").play("SFX_006", 1.2)
	select(_selected)

func _assign(slot: int) -> void:
	book.assign(_selected, slot)
	select(_selected)
