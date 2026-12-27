extends Control
## Görev günlüğü; kişinin yanında açılınca kabul / teslim düğmesi çıkar.

const STATUS := {"yok": "UI_QUEST_NEW", "aktif": "UI_QUEST_ACTIVE", "hazir": "UI_QUEST_READY", "bitti": "UI_QUEST_DONE"}

var main: Node
var offered := ""
var _panel: Control

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func open(id: String) -> void:
	if _panel or get_tree().paused:
		return
	offered = id
	get_tree().paused = true
	_build()

func close() -> void:
	_panel.queue_free()
	_panel = null
	get_tree().paused = false
	get_tree().call_group("kayit", "save_game")

func act() -> void:
	var quests: RefCounted = main.quests
	if quests.status(offered) == "yok":
		quests.accept(offered)
	elif not quests.turn_in(offered, main.hero, main.inventory, main.loot):
		_label(tr("UI_BAG_FULL"), Vector2(330, 620), 26)
		return
	# Yan görevin kısa hikâyesi: alınca ve bitince birer söz.
	var words := offered + ("_DONE" if quests.status(offered) == "bitti" else "_TOLD")
	if tr(words) != words:
		main.get_node("Emanetler").tell(tr(words))
	close()

func _build() -> void:
	_panel = ColorRect.new()
	_panel.color = Color(0.04, 0.04, 0.06, 0.96)
	_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_panel)
	_label(tr("UI_QUESTS"), Vector2(40, 30), 32)
	_button(tr("UI_CLOSE"), Rect2(1040, 12, 200, 68), close)
	var quests: RefCounted = main.quests
	var y := 100.0
	# Önce konuşulan ve süren görevler; bitenler yer kalırsa.
	var order: Array = quests.defs.keys().filter(func(id: String) -> bool: return id == offered or quests.status(id) != "yok")
	order.sort_custom(func(a: String, b: String) -> bool: return _rank(a) + a < _rank(b) + b)
	for id: String in order.slice(0, 4):
		var status: String = quests.status(id)
		var head := "%s — %s" % [tr(id + "_NAME"), tr(STATUS[status])]
		if status == "aktif":
			head += " %d/%d" % [quests.progress(id), int(quests.defs[id]["sayi"])]
		elif status == "hazir":
			head += " (%s)" % tr(quests.receiver(id) + "_NAME")
		_label(head, Vector2(40, y), 28)
		_label("%s\n%s: %s" % [tr(id + "_DESC"), tr("UI_REWARD"), _reward(quests.defs[id]["odul"])], Vector2(40, y + 40), 22)
		y += 124.0
	if y == 100.0:
		_label(tr("UI_NO_QUESTS"), Vector2(40, y), 24)
	if offered != "":
		_button(tr("UI_ACCEPT" if quests.status(offered) == "yok" else "UI_TURN_IN"), Rect2(40, 600, 260, 84), act)

func _rank(id: String) -> String:
	return "0" if id == offered else ("2" if main.quests.status(id) == "bitti" else "1")

func _reward(reward: Dictionary) -> String:
	var out := PackedStringArray()
	if reward.has("altin"):
		out.append("%d %s" % [int(reward["altin"]), tr("UI_GOLD")])
	if reward.has("yetenek_puani"):
		out.append("%s +%d" % [tr("UI_SKILL_POINTS"), int(reward["yetenek_puani"])])
	if reward.has("nitelik_puani"):
		out.append("%s +%d" % [tr("UI_STAT_POINTS"), int(reward["nitelik_puani"])])
	if reward.has("esya"):
		out.append(tr("UI_RARE_ITEM" if reward["esya"] == "nadir" else "UI_MAGIC_ITEM"))
	if reward.has("esya_kimlik"):
		out.append(tr(reward["esya_kimlik"] + "_NAME"))
	if reward.has("tas"):
		out.append(tr("UI_SLOT_TAS"))
	return ", ".join(out)

func _button(text: String, rect: Rect2, action: Callable) -> void:
	var b := Button.new()
	b.text = text
	b.position = rect.position
	b.custom_minimum_size = rect.size
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size", 26)
	b.pressed.connect(action)
	_panel.add_child(b)

func _label(text: String, at: Vector2, size_px: int) -> void:
	var label := Label.new()
	label.text = text
	label.position = at
	label.add_theme_font_size_override("font_size", size_px)
	_panel.add_child(label)
