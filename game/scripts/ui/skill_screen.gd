extends Control
## Yetenek ağacı: köyden çıkan üç yol (Fener, Teslimat, Yol). Öğrenilen durağa ayak izi kırmızı mürekkeple gider. Açıkken oyun durur.

const Kit := preload("res://game/scripts/ui/ui_kit.gd")
const Routes := preload("res://game/scripts/ui/skill_routes.gd")
const HudBelt := preload("res://game/scripts/ui/hud_belt.gd")
const TREES := ["fener", "teslimat", "yol"]
const TREE_ICONS := {"fener": "menu", "teslimat": "koli", "yol": "atilma"}
const CARD := Vector2(922, 0) ## Sağdaki bilgi kâğıdının sol kenarı.

var book: RefCounted
var open_button: Button
var _panel: Control
var _selected := ""
var in_town := func() -> bool: return true ## Sıfırlama yalnız kasabada.
var _sure := false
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
		_build()
		Kit.enter(_panel)

func select(id: String) -> void:
	_selected = id
	_panel.queue_free()
	_build()

func _build() -> void:
	_panel = Kit.screen(self)
	var stage := Kit.stage(_panel)
	_routes = Routes.new(book.skills, TREES)
	_nodes = {}
	Kit.layer(stage, _paint_ground)
	var map := Kit.layer(stage, _paint_nodes)
	for id: String in _routes.spots:
		var edge := Vector2.ONE * maxf(_routes.node_size, 72.0)
		var b := Kit.button(stage, "", Rect2(_routes.spots[id] - edge * 0.5, edge), select.bind(id), "Duz")
		b.mouse_entered.connect(map.queue_redraw)
		b.mouse_exited.connect(map.queue_redraw)
		_nodes[id] = b
	Kit.closer(stage, toggle)
	for k in TREES.size():
		var name_label := Kit.label(stage, tr("UI_TREE_" + String(TREES[k]).to_upper()), Vector2(Routes.LEFT + k * Routes.LANE - 90, 56), 32, "MurekkepBaslik", Color.TRANSPARENT, 180.0)
		name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var points: int = book.hero.skill_points
	Kit.label(stage, "%s: %d" % [tr("UI_SKILL_POINTS"), points], CARD + Vector2(6, 34), 28, "Baslik", Kit.GOLD if points > 0 else Kit.FADED)
	if _selected != "":
		_build_detail(stage)
	else:
		Kit.label(stage, tr("UI_SKILL_HINT"), CARD + Vector2(26, 250), 20, "Murekkep", Color(Kit.INK, 0.85), 280.0)
	if not book.hero.reset_used:
		var reset := Kit.button(stage, tr("UI_RESET_SURE" if _sure else "UI_RESET"), Rect2(CARD.x - 8, 632, 340, 72), _reset, "", 19)
		reset.disabled = not in_town.call()
		if reset.disabled:
			reset.text = tr("UI_RESET_TOWN")
			reset.add_theme_font_size_override("font_size", 18)

func _paint_ground(ci: Control) -> void:
	Kit.nine(ci, "panel", Rect2(10, 16, 1262, 696))
	Kit.nine(ci, "kagit", Rect2(26, 32, 856, 664))
	Kit.nine(ci, "kagit", Rect2(CARD.x - 26, 88, 366, 536))
	var faint := Color(Kit.INK, 0.16)
	for k in 3:
		Kit.draw_fit(ci, ["yer_zindan", "yer_arena", "yer_mezar"][k], Rect2(Routes.LEFT + k * Routes.LANE - 100, 100, 200, 180), faint)
	for link in _routes.links:
		var learned: bool = book.rank(link["kimlik"]) > 0
		for step: Array in _routes.steps_of(link):
			Kit.draw_turned(ci, "adim", step[0], Vector2(22, 22), step[1], Color(Kit.WAX, 0.95) if learned else Color(Kit.INK, 0.34))
	for k in 3:
		Kit.draw_fit(ci, "yer_koy", Rect2(Routes.LEFT + k * Routes.LANE - 34, Routes.START_Y - 26, 68, 62), Color(Kit.INK, 0.85))
		if k < 2:
			for n in 15:
				Kit.draw_turned(ci, "murekkep_%d" % (n % 4), Vector2(Routes.LEFT + (k + 0.5) * Routes.LANE, 84 + n * 40), Vector2(40, 8), PI * 0.5, Color(Kit.INK, 0.22))

func _paint_nodes(ci: Control) -> void:
	var s: float = _routes.node_size
	var tags := []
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
		Kit.draw(ci, Kit.skill_icon(id), Rect2(at - Vector2.ONE * inner * 0.5, Vector2.ONE * inner), tint)
		Kit.draw(ci, "durak_aktif" if active else "durak_pasif", Rect2(at - Vector2.ONE * s * 0.5, Vector2.ONE * s), tint)
		tags.append([Rect2(at + Vector2(-27, s * 0.5 - 13), Vector2(54, 22)), "%d/%d" % [book.rank(id), int(book.skills[id]["en_cok"])], Kit.INK])
		var slot: int = book.slots.find(id)
		if slot >= 0:
			tags.append([Rect2(at + Vector2(s * 0.5 - 22, -s * 0.5 - 6), Vector2(44, 24)), HudBelt.key_name("skill_%d" % (slot + 1)), Kit.WAX])
	for row: Array in tags:
		Kit.draw(ci, "tus", row[0])
	for row: Array in tags:
		Kit.write(ci, row[0].position + Vector2(0, 17), row[1], row[0].size.x, 18 if row[2] == Kit.INK else 13, row[2], HORIZONTAL_ALIGNMENT_CENTER, false, false)

func _build_detail(stage: Control) -> void:
	var s: Dictionary = book.skills[_selected]
	var x := CARD.x + 12.0
	var active: bool = s["tur"] == "aktif"
	Kit.layer(stage, func(ci: Control) -> void:
		var box := Rect2(x + 92, 104, 112, 112)
		Kit.draw(ci, Kit.skill_icon(_selected), box.grow(-10 if active else -13))
		Kit.draw(ci, "durak_aktif" if active else "durak_pasif", box))
	var title := Kit.label(stage, tr(_selected + "_NAME"), Vector2(x, 214), 32, "MurekkepBaslik", Color.TRANSPARENT, 296.0)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var lines := PackedStringArray()
	if active:
		lines.append("%s · %s %d" % [tr("UI_ACTIVE"), tr("UI_MANA"), int(s["mana"])])
		lines.append(tr("UI_DESC_" + String(s["davranis"]).to_upper()))
		if book.rank(_selected) > 0:
			lines.append("%s %d" % [tr("UI_DAMAGE"), roundi(book.damage_of(_selected))])
	else:
		var value: float = s["artis"]
		var amount := "%+d" % int(value) if absf(value) >= 1.0 or s["stat"] == "savunma" else "%+d%%" % roundi(value * 100.0)
		lines.append(tr("UI_PASSIVE"))
		lines.append("%s %s" % [tr("UI_STAT_" + String(s["stat"]).to_upper()), amount])
	Kit.label(stage, "\n".join(lines), Vector2(x, 262), 20, "Murekkep", Color.TRANSPARENT, 296.0)
	var reason: String = book.blocked(_selected)
	var need := ""
	if reason == "seviye":
		need = "%s: %d" % [tr("UI_REQUIRES_LEVEL"), int(s["gerekli_seviye"])]
	elif reason == "kosul":
		need = "%s: %s" % [tr("UI_REQUIRES"), tr(String(s["on_kosul"]) + "_NAME")]
	if need != "":
		Kit.label(stage, need, Vector2(x, 414), 20, "Murekkep", Kit.WAX, 296.0)
	var ready: bool = active and book.rank(_selected) > 0
	var learn := Kit.button(stage, tr("UI_LEARN"), Rect2(x, 446 if ready else 520, 296, 76), _learn, "", 24)
	learn.disabled = reason != ""
	if ready:
		for slot in 2:
			Kit.button(stage, "%s\n%s" % [tr("UI_SLOT"), HudBelt.key_name("skill_%d" % (slot + 1))], Rect2(x + slot * 152, 526, 144, 76), _assign.bind(slot), "Satir", 18)

## İki kez basınca sıfırlar.
func _reset() -> void:
	if _sure:
		book.reset()
	_sure = not _sure
	select("")

func _learn() -> void:
	book.learn(_selected)
	get_node("/root/Audio").play("SFX_006", 1.2)
	select(_selected)

func _assign(slot: int) -> void:
	book.assign(_selected, slot)
	select(_selected)
