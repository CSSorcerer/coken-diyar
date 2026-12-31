extends Control
## Köşe düğmeleri (simge + tuş etiketi), konuşma düğmeleri ve imlecin altındaki canavarın adı. Farede küçük, dokunmatikte büyük düzen.
## Düğmelerin kendisi görünmez; hepsi burada tek seferde çizilir (az çizim çağrısı).

const Kit := preload("res://game/scripts/ui/ui_kit.gd")
const HudBelt := preload("res://game/scripts/ui/hud_belt.gd")
const Pad := preload("res://game/scripts/ui/pad.gd")
const Banner := preload("res://game/scripts/ui/banner.gd")
const RIGHT := [["character", "karakter", "UI_CHARACTER"], ["inventory", "canta", "UI_BAG"], ["skills", "yetenek", "UI_SKILLS"]]
const LEFT := [["portal", "kapi", "UI_PORTAL"], ["journal", "gorev", "UI_QUESTS"], ["menu", "menu", "UI_MENU"], ["map", "harita", "UI_MAP"]]

var main: Node
var _desktop := false
var _zoom := 1.0 ## Yazıların kurulduğu boy.
var _tabs: Array[Dictionary] = [] ## {dugme, eylem, simge, ad, sag}

func setup(main_node: Node, right: Array[Button], left: Array[Button]) -> void:
	main = main_node
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	main.get_node("Ui/Envanter").can_drop = func() -> bool: return not main.town.inside
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	for side in 2:
		var list := right if side == 0 else left
		for n in list.size():
			var row: Array = (RIGHT if side == 0 else LEFT)[n]
			list[n].theme_type_variation = "Duz"
			list[n].clip_text = true
			list[n].text = ""
			_tabs.append({"dugme": list[n], "eylem": row[0], "simge": row[1], "ad": row[2], "sag": side == 0, "sira": n})
	_apply(not main.touch.visible)
	# Duyurular bu katmanın üstünde, açılan ekranların altında.
	var banner := Banner.new()
	get_parent().add_child(banner)
	get_parent().move_child(banner, get_index() + 1)
	banner.setup(main)
	var page := preload("res://game/scripts/ui/web_page.gd").new()
	add_child(page)
	page.setup(main)

func _apply(desktop: bool) -> void:
	_desktop = desktop
	var edge := 50.0 if desktop else Kit.TAP
	for tab in _tabs:
		var b: Button = tab["dugme"]
		b.custom_minimum_size = Vector2(edge, edge)
		b.set_anchors_preset(Control.PRESET_TOP_RIGHT if tab["sag"] else Control.PRESET_TOP_LEFT)
		b.offset_top = 20.0 + tab["sira"] * (edge + (10.0 if desktop else 28.0))
		b.offset_bottom = b.offset_top + edge
		b.offset_left = -20.0 - edge if tab["sag"] else 20.0
		b.offset_right = b.offset_left + edge
	var sign_: Label = main.get_node("Ui/Label")
	sign_.add_theme_font_size_override("font_size", Kit.px(13))
	_zoom = Kit.Legible.zoom
	sign_.offset_top = -44.0 if desktop else -68.0

func _apply_talk() -> void:
	var rows: Array[Button] = [main.town.talk_button, main.town.quest_button]
	for n in 2:
		var b := rows[n]
		b.theme_type_variation = "" if n == 0 else "Satir"
		b.add_theme_font_size_override("font_size", Kit.px(18))
		var wide := Kit.font().get_string_size(b.text, HORIZONTAL_ALIGNMENT_LEFT, -1, Kit.px(18)).x + 72.0
		b.custom_minimum_size = Vector2(maxf(wide, 220.0), 46) if _desktop else Vector2(maxf(wide, 300.0), Kit.TAP)
		b.size = b.custom_minimum_size
		b.position = Vector2(size.x * 0.5 - b.size.x * 0.5, (84.0 if _desktop else 60.0) + n * (54.0 if _desktop else 94.0))

func _process(_delta: float) -> void:
	if main == null:
		return
	if _desktop == main.touch.visible or _zoom != Kit.Legible.zoom:
		_apply(not main.touch.visible)
	_apply_talk()
	# Bir ekran açıkken köşe düğmeleri ve kuşak onun üstüne binmesin.
	var open := get_tree().paused
	for tab in _tabs:
		tab["dugme"].visible = not open
		tab["dugme"].tooltip_text = tr(tab["ad"]) if _desktop else ""
	main.get_node("Ui/Label").visible = not open
	main.get_node("Ui/Hud").visible = not open
	main.touch.modulate.a = 0.0 if open else 1.0
	if open:
		main.town.talk_button.hide()
		main.town.quest_button.hide()
	queue_redraw()

## Düğmenin köşesindeki sayı: dağıtılacak puan, kalan dönüş tomarı.
func _count(action: String) -> int:
	match action:
		"character":
			return main.hero.points
		"skills":
			return main.hero.skill_points
		"portal":
			return -1 if main.town.inside else main.inventory.portals
	return 0

func _draw() -> void:
	if main == null or get_tree().paused:
		return
	var target := _target()
	var bar := Rect2(size.x * 0.5 - 150, 14, 300, 34)
	if not target.is_empty():
		Kit.nine(self, "cubuk", bar)
	var notes := []
	for tab in _tabs:
		var b: Button = tab["dugme"]
		var state := "soluk" if b.disabled else ("bas" if b.is_pressed() else ("ust" if b.is_hovered() else "normal"))
		Kit.draw(self, "kose_" + state, b.get_rect())
	for tab in _tabs:
		var b: Button = tab["dugme"]
		Kit.draw_fit(self, tab["simge"], b.get_rect().grow(b.size.x * -0.15), Color(0.5, 0.5, 0.55) if b.disabled else Color.WHITE)
		var n := _count(tab["eylem"])
		if n > 0:
			var dot := Rect2(b.position + Vector2(b.size.x - 20, -8), Vector2(28, 28))
			Kit.draw(self, "muhur_normal" if tab["eylem"] != "portal" else "tus", dot)
			notes.append([dot.position + Vector2(0, 19), str(n), dot.size.x, 13, Color(1, 0.9, 0.7) if tab["eylem"] != "portal" else Kit.INK])
		if _desktop:
			var key := HudBelt.key_name(tab["eylem"])
			var w := maxf(22.0, 12.0 + Kit.font().get_string_size(key, HORIZONTAL_ALIGNMENT_LEFT, -1, Kit.px(13)).x)
			var tag := Rect2(b.position + Vector2((b.size.x - w) * 0.5, b.size.y - 9), Vector2(w, 19))
			Kit.draw(self, "tus", tag)
			notes.append([tag.position + Vector2(0, 14), key, w, 13, Kit.INK])
		else:
			notes.append([b.position + Vector2(-20, b.size.y + 20), _label(tab), b.size.x + 40, 24, Kit.CREAM])
	if not target.is_empty():
		Kit.draw(self, "cubuk_dolgu", Rect2(bar.position + Vector2(11, 8), Vector2((bar.size.x - 22) * target["oran"], 18)))
		if target["kapali"]: # Karartılmış: adı ve canı siyah şerit altında.
			for k in 3:
				Kit.draw(self, "beyaz", Rect2(bar.position + Vector2(16 + k * 92, 9 + (k % 2) * 2), Vector2(84, 14)), Color(0.02, 0.02, 0.03))
		else:
			notes.append([bar.position + Vector2(0, 23), target["ad"], bar.size.x, 18, target["renk"]])
		if target["ozellik"] != "":
			notes.append([bar.position + Vector2(-60, 50), target["ozellik"], bar.size.x + 120, 15, Color(0.86, 0.78, 0.62)])
	for row: Array in [[main.town.talk_button, "interact"], [main.town.quest_button, "quest"]]:
		var b: Button = row[0]
		if _desktop and b.visible and main.town.near != "" and (Pad.active or row[1] != "quest"):
			var tag := Rect2(b.position + Vector2(-34, 10), Vector2(28, 26))
			Kit.draw(self, "tus", tag)
			notes.append([tag.position + Vector2(0, 18), HudBelt.key_name(row[1]), tag.size.x, 13, Kit.INK])
	for row: Array in notes:
		Kit.write(self, row[0], row[1], row[2], row[3], row[4], HORIZONTAL_ALIGNMENT_CENTER, false, row[4] != Kit.INK)

func _label(tab: Dictionary) -> String:
	if tab["eylem"] == "portal":
		return tr("UI_GATE")
	return tr(tab["ad"])

## İmlecin altındaki canavarın adı ve canı (boss'un kendi çubuğu var).
func _target() -> Dictionary:
	var i: int = main.mouse.hovered
	var swarm: RefCounted = main.swarm_view.swarm
	if not _desktop or main.town.inside or not main.mouse.active or i < 0 or i >= swarm.count() or swarm.boss_index() >= 0:
		return {}
	var full: float = swarm.mind[i]["tam"]
	return {"oran": 1.0 if swarm.Late.hidden(swarm, i) else clampf(swarm.hp[i] / full, 0.0, 1.0), "kapali": swarm.Late.hidden(swarm, i),
		"ozellik": swarm.Traits.gifts(swarm, i) if swarm.title[i] != "" else "", "ad": swarm.Traits.full_name(swarm, i),
		"renk": [Kit.CREAM, Color(0.62, 0.76, 1.0), Color(1.0, 0.85, 0.4)][swarm.champion[i]]}
