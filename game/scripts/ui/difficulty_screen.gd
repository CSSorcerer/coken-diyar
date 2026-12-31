extends Control
## Zorluk seçimi (GDD 19): koliyi teslim etmenin üç denemesi, üç taşıma fişi. Üstteki mühür sayısı kaçıncı deneme olduğudur;
## her denemede ip değişmiş, köşe biraz daha ezilmiştir. Fare, dokunma, ok tuşları + Enter ya da 1-3, oyun kolu (pad.gd).
## Kahraman seçme ekranından ve konaktaki geçit haritasından açılır.

const Kit := preload("res://game/scripts/ui/ui_kit.gd")
const Difficulty := preload("res://game/scripts/core/difficulty.gd")
static var SLIP: Vector2:
	get: return Vector2(384, 612) if Kit.phone else Vector2(384, 520)
const GLOW := [Color(1.0, 0.62, 0.22, 0.85), Color(0.5, 0.42, 1.0, 0.95), Color(1.0, 0.26, 0.12, 0.95)] ## Fişin arkasındaki ışık: fener, ay, tan.
const PALE := [Color(1, 1, 1), Color(0.93, 0.9, 0.97), Color(1.0, 0.9, 0.84)] ## Kâğıdın tonu.
const TAKES := ["UI_DIFF_ROW_LEVEL", "UI_DIFF_ROW_RESIST", "UI_DIFF_ROW_MONSTER", "UI_DIFF_ROW_DEATH", "UI_DIFF_ROW_LOOT"]

var on_close := Callable()
var _panel: Control
var _hero := {} ## {"zorluk", "denemeler"}
var _pick := Callable() ## (kimlik): seçilen denemeyle yola çıkar.
var _at := 0
var _t := 0.0
var _doors: Array[Button] = [] ## Fişlerin düğmeleri.
var _back: Control
var _front: Control

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func open(hero: Dictionary, picked: Callable) -> void:
	_hero = hero
	_pick = picked
	_at = Difficulty.order().find(hero.get("zorluk", "normal"))
	_t = 0.0
	get_tree().paused = true
	_build()
	Kit.enter(_panel, "SFX_007")

func close() -> void:
	Kit.leave(_panel)
	_panel = null
	get_tree().paused = false
	if on_close.is_valid():
		on_close.call()

func is_open(n: int) -> bool:
	return n == 0 or (_hero.get("denemeler", ["normal"]) as Array).has(Difficulty.order()[n])

func _slip(n: int) -> Rect2:
	return Rect2(Vector2(44 + n * 404, 96), SLIP)

func _build() -> void:
	_panel = Kit.screen(self, 0.86)
	var stage := Kit.stage(_panel)
	_doors.clear()
	_back = Kit.layer(stage, _glow)
	_front = Kit.layer(stage, _paint)
	Kit.label(stage, tr("UI_DIFF"), Vector2(96, 18), 38, "Baslik")
	Kit.closer(stage, close)
	for n in Difficulty.order().size():
		var id: String = Difficulty.order()[n]
		var box := _slip(n)
		var here: bool = id == _hero.get("zorluk", "normal")
		var b := Kit.button(stage, tr("UI_DIFF_HERE" if here else ("UI_DIFF_GO" if is_open(n) else "UI_DIFF_CLOSED")), Rect2(box.position + Vector2(36, SLIP.y - 92.0 - (14.0 if Kit.phone else 0.0)), Vector2(312, Kit.tall(74))), _go.bind(n), "", 24)
		b.disabled = here or not is_open(n)
		b.mouse_entered.connect(func() -> void: _look(n))
		_doors.append(b)
	var note := Kit.label(stage, tr("UI_DIFF_NOTE"), Vector2(470, 14) if Kit.phone else Vector2(140, 634), 20, "", Color(Kit.CREAM, 0.85), 700.0 if Kit.phone else 1000.0)
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT if Kit.phone else HORIZONTAL_ALIGNMENT_CENTER

func _look(n: int) -> void:
	if n != _at:
		_at = n
		_front.queue_redraw()
		get_node("/root/Audio").play("SFX_012", 1.25)

func _go(n: int) -> void:
	if not is_open(n) or Difficulty.order()[n] == _hero.get("zorluk", "normal"):
		return
	get_node("/root/Audio").event("damga_iner")
	_pick.call(Difficulty.order()[n])

func _unhandled_key_input(event: InputEvent) -> void:
	if _panel == null or not event.is_pressed() or event.is_echo():
		return
	var key: int = event.keycode
	match key: # Oklar ve Enter: menünün çerçevesi (menu_keys.gd).
		KEY_A: _look(posmod(_at - 1, 3))
		KEY_D: _look(posmod(_at + 1, 3))
		KEY_1, KEY_2, KEY_3: _look(key - KEY_1)
		_: return
	get_tree().call_group("odak", "show_on", _doors[_at]) # Enter bakılan fişe basar.
	get_viewport().set_input_as_handled()

func _process(delta: float) -> void:
	if _panel:
		_t += delta
		_back.queue_redraw()

## Seçilen fişin arkasında titreyen ışık.
func _glow(ci: Control) -> void:
	var box := _slip(_at)
	var tint: Color = GLOW[_at]
	tint.a *= (0.86 + 0.08 * sin(_t * 7.3) + 0.06 * sin(_t * 17.0)) * (1.0 if is_open(_at) else 0.45)
	Kit.draw(ci, "isik", box.grow(170), tint)
	Kit.draw(ci, "isik", box.grow(60), tint)

## Sayılar `denge.json: zorluk`tan okunur: kâğıtta yazan, oyunda olandır.
func _value(row: String, id: String) -> String:
	match row:
		"UI_DIFF_ROW_LEVEL":
			var n := Difficulty.order().find(id)
			var from := 1 if n == 0 else int(Difficulty.value("hedef_seviye", 1.0, id))
			return "%d - %d" % [from, int(Difficulty.value("seviye_siniri", 30.0, id))]
		"UI_DIFF_ROW_RESIST": return _share("direnc_cezasi", id)
		"UI_DIFF_ROW_MONSTER": return _share("canavar_direnc", id)
		"UI_DIFF_ROW_DEATH": return "%d%%" % roundi(Difficulty.value("olum_altin", 0.0, id) * 100.0)
	var gifts: Dictionary = Difficulty.rules()["ganimet"].get(id, {})
	return "x%s / x%s" % [String.num(gifts.get("altin", 1.0), 1).trim_suffix(".0"), String.num(gifts.get("benzersiz", 1.0), 1).trim_suffix(".0")]

func _share(key: String, id: String) -> String:
	var v := roundi(Difficulty.value(key, 0.0, id) * 100.0)
	return "%+d%%" % v if v != 0 else tr("UI_DIFF_NONE")

func _new_traits(n: int) -> String:
	var names := PackedStringArray()
	for gift: String in Difficulty.rules()["nitelikler"]:
		if n > 0 and int(Difficulty.rules()["nitelikler"][gift]) == n + 1:
			names.append(tr("UI_TRAIT_" + gift.to_upper()))
	return ", ".join(names)

func _paint(ci: Control) -> void:
	var count: int = Difficulty.order().size()
	for n in count:
		Kit.nine(ci, "kagit", _slip(n), PALE[n] if is_open(n) else Color(0.62, 0.58, 0.64))
	Kit.nine(ci, "odak", _slip(_at).grow(6))
	Kit.draw_fit(ci, "koli", Rect2(30, 14, 54, 54))
	for n in count:
		var box := _slip(n)
		var live := 1.0 if is_open(n) else 0.4
		var mid := box.position + Vector2(76, 78)
		# Koli: her denemede biraz daha eğik ve ezik; ipi değişmiş, üstüne bir mühür daha vurulmuş.
		ci.draw_set_transform(mid, [0.0, -0.09, 0.16][n], [Vector2.ONE, Vector2(1.03, 0.97), Vector2(1.1, 0.88)][n])
		Kit.draw(ci, "koli", Rect2(-50, -50, 100, 100), Color(1, 1, 1, live) if n < 2 else Color(1.0, 0.86, 0.78, live))
		ci.draw_set_transform(Vector2.ZERO)
		Kit.draw(ci, "fiyonk", Rect2(mid + Vector2(-26, -56), Vector2(52, 34)), [Color(1, 1, 1, live), Color(0.5, 0.62, 1.0, live), Color(1.0, 0.45, 0.3, live)][n])
		for k in n + 1:
			Kit.draw_turned(ci, "damga", box.position + Vector2(338 - k * 56, 60 + (k % 2) * 20), Vector2(74, 74), -0.3 + k * 0.42, Color(Kit.WAX, (0.8 - k * 0.12) * live))
		for k in TAKES.size() + 1:
			Kit.draw(ci, "murekkep_%d" % (k % 4), Rect2(box.position + Vector2(30, 206 + k * 33), Vector2(324, 6)), Color(Kit.INK, 0.28 * live))
		if not is_open(n): # Kilitli fiş ipe bağlıdır.
			for k in 4:
				Kit.draw(ci, "ip", Rect2(box.position + Vector2(8 + k * 92, SLIP.y - (118 if Kit.phone else 101)), Vector2(94, 16)))
	for pass_ in 4: # Aynı boydaki yazılar art arda: her boy tek çizim.
		for n in count:
			_write(ci, n, pass_)

func _write(ci: Control, n: int, pass_: int) -> void:
	var id: String = Difficulty.order()[n]
	var at := _slip(n).position
	var ink := Color(Kit.INK, 1.0 if is_open(n) else 0.8)
	match pass_:
		0: Kit.write(ci, at + Vector2(30, 158), tr(rules_name(id)), 330, 38, Kit.WAX if is_open(n) else ink, HORIZONTAL_ALIGNMENT_LEFT, true, false, 1.0)
		1: Kit.write(ci, at + Vector2(30, 190 + (Kit.Legible.zoom - 1.0) * 14.0), tr(rules_name(id) + "_SUB"), 330, 20, Color(ink, 0.75), HORIZONTAL_ALIGNMENT_LEFT, false, false, 33.0)
		2:
			for k in TAKES.size():
				var y := 232.0 + k * 33
				Kit.write(ci, at + Vector2(32, y), tr(TAKES[k]), 230 if Kit.Legible.zoom == 1.0 else 196, 18, Color(ink, 0.85), HORIZONTAL_ALIGNMENT_LEFT, false, false)
				Kit.write(ci, at + Vector2(230, y), _value(TAKES[k], id), 122, 18, Kit.WAX if n > 0 and is_open(n) else ink, HORIZONTAL_ALIGNMENT_RIGHT, false, false)
		3:
			var told := _new_traits(n)
			Kit.write_lines(ci, at + Vector2(32, 406 if Kit.phone else 397), (tr("UI_DIFF_ROW_TRAITS") % told) if told != "" else tr("UI_DIFF_FIRST"), 322, 15, 4 if Kit.phone else 2, Color(ink, 0.85), "", 116.0 if Kit.phone else 46.0)

static func rules_name(id: String) -> String:
	return Difficulty.rules()[id]["ad"]
