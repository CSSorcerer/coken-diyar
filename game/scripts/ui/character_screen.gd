extends Control
## Karakter ekranı: Kurye'nin lonca kimliği. Portre, seviye, nitelik puanı dağıtma. Açıkken oyun durur.

const Hero := preload("res://game/scripts/core/hero.gd")
const Kit := preload("res://game/scripts/ui/ui_kit.gd")
## Son değer sınıfın kendi kaynağıdır: Mana, Warmth, Cold... (CHR `kaynak.ad`).
const VALUES := [["guc", "UI_DAMAGE"], ["yuva_yan_el", "UI_DEFENSE"], ["canlilik", "UI_HEALTH"], ["enerji", "UI_MANA"]]

var hero: RefCounted
var weapon_damage := Callable()
var open_button: Button
var _panel: Control

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	open_button = Kit.button(self, "", Rect2(0, 0, 72, 72), toggle, "Duz")

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("character"):
		toggle()

func toggle() -> void:
	if _panel:
		Kit.leave(_panel)
		_panel = null
		get_tree().paused = false
		get_tree().call_group("kayit", "save_game")
	elif not get_tree().paused:
		get_tree().paused = true
		_build()
		Kit.enter(_panel)

## Deri kapağın içinde iki yaprak: solda portre ve damga, sağda nitelikler.
func _paint(ci: Control) -> void:
	Kit.nine(ci, "panel", Rect2(150, 24, 980, 684))
	Kit.nine(ci, "kagit", Rect2(176, 48, 376, 636))
	Kit.nine(ci, "kagit", Rect2(548, 48, 556, 636))
	Kit.draw(ci, "sirt", Rect2(514, 60, 70, 612))
	Kit.draw(ci, "beyaz", Rect2(246, 82, 236, 262), Color(0.13, 0.10, 0.16, 0.92))
	Kit.draw(ci, "portre", Rect2(250, 82, 218, 262))
	Kit.nine(ci, "nad_benzersiz", Rect2(238, 74, 252, 278))
	Kit.draw_turned(ci, "damga", Vector2(478, 344), Vector2(124, 124), -0.28, Color(Kit.WAX, 0.72))
	Kit.draw(ci, "yol_koyu", Rect2(212, 446, 300, 22))
	var part := clampf(hero.xp / maxf(hero.required(), 1.0), 0.0, 1.0)
	ci.draw_texture_rect_region(Kit.ATLAS, Rect2(212, 446, 300 * part, 22), Rect2(Kit.slice("yol_isik").position, Kit.slice("yol_isik").size * Vector2(part, 1)))
	Kit.draw(ci, "yuruyen_2", Rect2(212 + 300 * part - 22, 412, 44, 44))
	for k in 4:
		Kit.draw_fit(ci, VALUES[k][0], Rect2(208 + (k % 2) * 160, (500 if Kit.phone or _step() < 76 else 506) + (k / 2) * _step(), 52, 58))
	for k in 4:
		Kit.draw_fit(ci, Hero.ATTRIBUTES[k], Rect2(580, 158 + k * 118, 76, 84))
	for k in 5:
		Kit.draw(ci, "murekkep_%d" % (k % 4), Rect2(580 + k * 96, 138, 100, 10), Color(Kit.INK, 0.55))

## Altta hem kat hem zorluk satırı varsa dört değer sıkışır.
func _step() -> int:
	return 66 if Kit.phone or (hero.journey.kat > 0 and hero.difficulty != "normal") else 76

func _build() -> void:
	_panel = Kit.screen(self)
	var stage := Kit.stage(_panel)
	Kit.layer(stage, _paint)
	Kit.closer(stage, toggle, Vector2(1086, 6))
	var name_label := Kit.label(stage, (hero.title if hero.title != "" else tr(String(hero.base["id"]) + "_NAME")), Vector2(200, 354), 36, "MurekkepBaslik", Color.TRANSPARENT, 324.0)
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var level := Kit.label(stage, "%s %d   ·   %d / %d" % [tr("UI_LEVEL"), hero.level, int(hero.xp), int(hero.required())], Vector2(200, 474), 19, "Murekkep", Color.TRANSPARENT, 324.0)
	level.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var h: RefCounted = hero.health
	var values := [roundi(weapon_damage.call()) if weapon_damage.is_valid() else 0, roundi(h.armor + h.extra_armor), roundi(h.max_hp), roundi(h.max_mana)]
	for k in 4:
		var at := Vector2(266 + (k % 2) * 160, (500 if Kit.phone or _step() < 76 else 506) + (k / 2) * _step())
		Kit.label(stage, str(values[k]), at, 24, "Murekkep")
		Kit.bound(Kit.label(stage, tr(VALUES[k][1] if k < 3 else hero.base.get("kaynak", {}).get("ad", VALUES[k][1])), at + Vector2(0, 28), 18, "Murekkep", Color(Kit.INK, 0.7)), at.x + 100.0)
	if hero.difficulty != "normal": # Kaçıncı deneme olduğu ve dirence bindirdiği ceza.
		var line := "%s · %s %+d%%" % [tr(hero.Difficulty.rules()[hero.difficulty]["ad"]), tr("UI_DIFF_ROW_RESIST"), roundi(hero.Difficulty.value("direnc_cezasi", 0.0, hero.difficulty) * 100.0)]
		Kit.label(stage, line, Vector2(200, 644 if Kit.phone else 650), 17, "Murekkep", Kit.WAX, 324.0).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if hero.journey.kat > 0: # Ölü Mektuplar Dairesi'nde inilen en derin kat.
		Kit.label(stage, tr("UI_OFFICE_DEEPEST") % hero.journey.kat, Vector2(200, (618 if Kit.phone else 630) if hero.difficulty != "normal" else 640), 17, "Murekkep", Color(Kit.INK, 0.8), 324.0).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	Kit.label(stage, "%s: %d" % [tr("UI_POINTS"), hero.points], Vector2(580, 84), 30, "MurekkepBaslik", Kit.WAX if hero.points > 0 else Kit.INK)
	for k in Hero.ATTRIBUTES.size():
		var attribute: String = Hero.ATTRIBUTES[k]
		var y := 158.0 + k * 118
		Kit.label(stage, "%s  %d" % [tr("UI_ATTR_" + attribute.to_upper()), hero.spent[attribute]], Vector2(674, y + 6), 28, "MurekkepBaslik", Kit.INK)
		var info := tr("UI_ATTR_%s_INFO" % attribute.to_upper())
		if hero.base.get("kaynak", {}).has("ad"):
			info = info.replacen("mana", tr(hero.base["kaynak"]["ad"]))
		Kit.label(stage, info, Vector2(674, y + 46), 19, "Murekkep", Color(Kit.INK, 0.75))
		var plus := Kit.button(stage, "+", Rect2(978, y, 88, 88), _spend.bind(attribute), "Muhur", 40)
		plus.disabled = hero.points <= 0

func _spend(attribute: String) -> void:
	hero.spend(attribute)
	_panel.queue_free()
	_build()
