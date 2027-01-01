extends Control
## Görev günlüğü; kişinin yanında açılınca kabul / teslim düğmesi çıkar.

const Kit := preload("res://game/scripts/ui/ui_kit.gd")
const Letters := preload("res://game/scripts/ui/letters_screen.gd")
static var SLIP: Vector2:
	get: return Vector2(584, 222) if Kit.phone else Vector2(584, 186)
const STATUS := {"yok": "UI_QUEST_NEW", "aktif": "UI_QUEST_ACTIVE", "hazir": "UI_QUEST_READY", "bitti": "UI_QUEST_DONE"}

var main: Node
var offered := ""
var _thanks := "" ## Az önce teslim edilen görev.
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
	Kit.enter(_panel)

func close() -> void:
	Kit.leave(_panel)
	_panel = null
	get_tree().paused = false
	get_tree().call_group("kayit", "save_game")

func act() -> void:
	var quests: RefCounted = main.quests
	if quests.status(offered) == "yok":
		quests.accept(offered)
	elif quests.turn_in(offered, main.hero, main.inventory, main.loot):
		_thanks = offered
	else:
		return
	get_node("/root/Audio").play("SFX_006", 0.9)
	var story := offered + ("_DONE" if _thanks != "" else "_TOLD")
	var thanks := _thanks
	_thanks = ""
	close()
	# Sonunda kişi kendi ağzından konuşur; yan görevin kısa hikâyesi ekranın altında okunur.
	if thanks != "" and tr(thanks + "_BACK") != thanks + "_BACK":
		main.road.say_as(quests.receiver(thanks), thanks + "_BACK")
	elif tr(story) != story:
		main.get_node("Emanetler").tell(tr(story))

## Teslim fişleri: iple tutturulmuş kâğıtlar; durum damgayla basılır, sayım çentikle tutulur.
func _build() -> void:
	_panel = Kit.screen(self)
	var stage := Kit.stage(_panel)
	Kit.layer(stage, func(ci: Control) -> void:
		Kit.nine(ci, "panel", Rect2(8, 20, 1264, 692))
		Kit.draw_fit(ci, "gorev", Rect2(34, 30, 64, 64)))
	Kit.label(stage, tr("UI_QUESTS"), Vector2(108, 36), 40, "Baslik")
	Kit.closer(stage, close)
	if offered == "":
		Kit.button(stage, "%s  %d / %d" % [tr("UI_LETTERS"), main.hero.journey.letters.size(), Letters.total()], Rect2(860 if Kit.phone else 880, 6 if Kit.phone else 30, 316, Kit.tall(68)), _to_letters, "", 23, "tomar")
	var quests: RefCounted = main.quests
	var list: Array = quests.defs.keys().filter(func(id: String) -> bool: return id == offered or quests.status(id) != "yok")
	# Sunulan önce, sonra süren işler, en sonda bitenler.
	var order := ["hazir", "aktif", "yok", "bitti"]
	list.sort_custom(func(a: String, b: String) -> bool: return (a == offered) or (b != offered and order.find(quests.status(a)) < order.find(quests.status(b))))
	var scroll := ScrollContainer.new()
	scroll.position = Vector2(34, 102)
	scroll.size = Vector2(1212, 508 if offered != "" else 590)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	stage.add_child(scroll)
	var rows := GridContainer.new()
	rows.columns = 2
	rows.add_theme_constant_override("h_separation", 14)
	rows.add_theme_constant_override("v_separation", 8)
	scroll.add_child(rows)
	for id: String in list:
		_slip(rows, id)
	if list.is_empty():
		Kit.label(stage, tr("UI_NO_QUESTS"), Vector2(120, 330), 24)
	if offered != "":
		Kit.button(stage, tr("UI_ACCEPT" if quests.status(offered) == "yok" else "UI_TURN_IN"), Rect2(50, 616, 300, 88), act, "", 28)
		var said := offered + ("_TALK" if quests.status(offered) == "yok" else "_WAIT")
		if quests.status(offered) != "hazir" and tr(said) != said: # İş bitmişse bekleme sözü yersizdir; teşekkürü teslimden sonra gelir. # İşi verenin kendi sözü.
			var words := Kit.label(stage, "“%s”" % tr(said) if not tr(said).begins_with("“") else tr(said), Vector2(376, 616), 20, "", Kit.CREAM, 860.0)
			words.size.y = 84
			words.vertical_alignment = VERTICAL_ALIGNMENT_CENTER

func _to_letters() -> void:
	close()
	main.road.letters.open()

func _slip(rows: Control, id: String) -> void:
	var quests: RefCounted = main.quests
	var status: String = quests.status(id)
	var slip := Control.new()
	slip.custom_minimum_size = SLIP
	slip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rows.add_child(slip)
	var goal := int(quests.defs[id]["sayi"])
	var done: int = quests.progress(id) if status == "aktif" else (goal if status != "yok" else 0)
	var tint: Color = {"yok": Kit.INK, "aktif": Color("1f3f96"), "hazir": Kit.WAX, "bitti": Color("1c6130")}[status]
	Kit.layer(slip, func(ci: Control) -> void:
		Kit.nine(ci, "kagit", Rect2(Vector2.ZERO, SLIP), Color.WHITE if id == offered or status != "bitti" else Color(0.72, 0.72, 0.74))
		Kit.draw(ci, "fiyonk", Rect2(500, -4, 60, 40))
		# Çentikler: her beşincisi çapraz. Sayım dolunca yerini teslim edilecek kişinin adı alır.
		for k in 0 if status == "hazir" else mini(goal, 20):
			var at := Vector2(44 + k * 13 + (k / 5) * 8, SLIP.y - 36)
			Kit.draw_turned(ci, "murekkep_%d" % (k % 4), at if k % 5 < 4 else at - Vector2(34, 0), Vector2(26 if k % 5 < 4 else 58, 8), PI * 0.5 if k % 5 < 4 else -0.35, Color(Kit.INK if k < done else Color(Kit.INK, 0.22), 0.9 if k < done else 0.22))
		Kit.draw_turned(ci, "damga_kare", Vector2(484, SLIP.y - 50), Vector2(172, 54), -0.13, Color(tint, 0.85)))
	Kit.label(slip, tr(id + "_NAME"), Vector2(32, 18), 27, "MurekkepBaslik", Color.TRANSPARENT, 520.0)
	Kit.label(slip, tr(id + "_DESC"), Vector2(32, 54), 19, "Murekkep", Color.TRANSPARENT, 520.0)
	Kit.label(slip, "%s: %s" % [tr("UI_REWARD"), _reward(quests.defs[id]["odul"])], Vector2(32, 116 if Kit.phone else 100), 18, "Murekkep", Color(Kit.INK, 0.75), 370.0)
	if status == "aktif":
		Kit.label(slip, "%d / %d" % [done, goal], Vector2(322, SLIP.y - 50), 20, "Murekkep")
	elif status == "hazir": # Kime götürülecek?
		Kit.label(slip, "→ " + tr(quests.receiver(id) + "_NAME"), Vector2(32, SLIP.y - 52), 21, "Murekkep", Kit.WAX, 370.0)
	var mark := Kit.label(slip, tr(STATUS[status]), Vector2(405, SLIP.y - 58), 20, "MurekkepBaslik", tint)
	mark.size = Vector2(160, 30)
	mark.add_theme_font_size_override("font_size", Kit.fit(mark.text, 150.0, Kit.px(20), true))
	mark.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	mark.rotation = -0.13

func _reward(reward: Dictionary) -> String:
	var out := PackedStringArray()
	if reward.has("altin"):
		out.append("%d %s" % [int(reward["altin"]), tr("UI_GOLD")])
	if reward.has("yetenek_puani"):
		out.append("%s +%d" % [tr("UI_SKILL_POINTS"), int(reward["yetenek_puani"])])
	if reward.has("nitelik_puani"):
		out.append("%s +%d" % [tr("UI_STAT_POINTS"), int(reward["nitelik_puani"])])
	if reward.has("esya"):
		out.append(tr({"nadir": "UI_RARE_ITEM", "set": "UI_SET_ITEM", "benzersiz": "UI_UNIQUE_ITEM"}.get(reward["esya"], "UI_MAGIC_ITEM")))
	if reward.has("esya_kimlik"):
		out.append(tr(reward["esya_kimlik"] + "_NAME"))
	if reward.has("tas"):
		out.append(tr("UI_SLOT_TAS"))
	return ", ".join(out)
