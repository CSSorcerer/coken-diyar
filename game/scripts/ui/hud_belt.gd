extends Control
## Kürelerin arasındaki kurye kemeri: atılma, dört yetenek, dört iksir ilmeği; üstünde tecrübe yolu.
## Yolda küçük Kurye yürür: yolun sonundaki fener yeni seviyedir. Dokunmatikte yalnız yol kalır (düğmeler büyük çizilir).

const Kit := preload("res://game/scripts/ui/ui_kit.gd")
const InputSetup := preload("res://game/scripts/core/input_setup.gd")
const Pad := preload("res://game/scripts/ui/pad.gd")
const PAD_NAMES := {"character": "◀", "inventory": "▶", "skills": "▲", "journal": "▼", "map": "Back", "portal": "R3", "menu": "Start", "dash": "A", "interact": "A", "quest": "X", "potion_hp": "LB", "potion_mp": "RB", "skill_1": "B", "skill_2": "Y", "skill_3": "L3", "skill_4": "LT"}
const RankMark := preload("res://game/scripts/ui/rank_mark.gd")
const SLOT := 52.0
const PITCH := 55.0
const HALF := 330.0 ## Kemerin yarı boyu.
const LOOP := 48.0
const FRAMES := 8

var main: Node
var hero: RefCounted
var _walked := -1.0 ## Kurye'nin yoldaki yeri (0-1); hedefe yürüyerek gider.
var _step := 0.0
var _level := 0

func _touch() -> bool:
	return main == null or main.touch.visible

func _road() -> Rect2:
	return Rect2(size.x * 0.5 - 68, size.y - 34, 136, 18) if _touch() else Rect2(size.x * 0.5 - 292, size.y - 104, 584, 20)

func _process(delta: float) -> void:
	if hero == null:
		return
	var goal: float = hero.xp / maxf(hero.required(), 1.0)
	if _walked < 0.0:
		_walked = goal
		_level = hero.level
	# Seviye atlayınca önce yolun sonuna varır, sonra yeni yola başlar.
	if hero.level != _level:
		goal = 1.0
		if _walked >= 0.995:
			_walked = 0.0
			_level = hero.level
	var before := _walked
	_walked = move_toward(_walked, goal, delta * maxf(0.06, absf(goal - _walked) * 1.4))
	_step = fmod(_step + absf(_walked - before) * _road().size.x * 0.16, FRAMES) if _walked != before else 0.0

func _slots() -> Array:
	var y := size.y - 74.0
	var x := size.x * 0.5 - HALF + 14.0
	var out := [["dash", Vector2(x, y)]]
	for n in 4:
		out.append(["skill_%d" % (n + 1), Vector2(x + PITCH * (n + 1), y)])
	return out

func _loop(k: int) -> Rect2:
	return Rect2(size.x * 0.5 + 58 + k * 64.0, size.y - 71, LOOP, LOOP)

func _draw() -> void:
	if main == null or hero == null:
		return
	var touch := _touch()
	if not touch:
		Kit.nine(self, "kemer", Rect2(size.x * 0.5 - HALF, size.y - 88, HALF * 2.0, 82))
		for row: Array in _slots():
			Kit.nine(self, "yuva", Rect2(row[1], Vector2(SLOT, SLOT)))
	var road := _road()
	_strip("yol_koyu", road, 1.0)
	_strip("yol_isik", road, _walked)
	Kit.draw(self, "menu", Rect2(road.end.x - 8, road.position.y - 18, 26, 34), Color.WHITE if _walked > 0.97 else Color(0.62, 0.6, 0.7))
	if not touch:
		_draw_slots()
	var foot := Vector2(road.position.x + road.size.x * _walked, road.position.y + 7)
	var tall := 34.0 if touch else 44.0
	Kit.draw(self, "yuruyen_%d" % int(_step), Rect2(foot - Vector2(tall * 0.5, tall * 0.92), Vector2(tall, tall)))
	Kit.draw(self, "muhur_normal", _seal())

func _seal() -> Rect2:
	return Rect2(size.x * 0.5 - 24, size.y - 84, 48, 48) if _touch() else Rect2(size.x * 0.5 - 34, size.y - 78, 62, 62)

## Yol dokusu parça parça döşenir; `part` kadarı.
func _strip(name: String, rect: Rect2, part: float) -> void:
	var from := Kit.slice(name)
	var scale_y := rect.size.y / from.size.y
	var end := rect.size.x * part
	var x := 0.0
	while x < end:
		var w := minf(from.size.x * scale_y, end - x)
		draw_texture_rect_region(Kit.ATLAS, Rect2(rect.position + Vector2(x, 0), Vector2(w, rect.size.y)), Rect2(from.position, Vector2(w / scale_y, from.size.y)))
		x += w

func _draw_slots() -> void:
	var book: RefCounted = main.skill_view.book
	var waits := []
	for row: Array in _slots():
		var at: Vector2 = row[1]
		var box := Rect2(at, Vector2(SLOT, SLOT)).grow(-6)
		var wait := 0.0
		if row[0] == "dash":
			wait = clampf(main.player.cooldown_left / main.player.dash_cooldown, 0.0, 1.0)
			Kit.draw_fit(self, "atilma", box, Color.WHITE if wait <= 0.0 else Color(0.5, 0.5, 0.6))
		else:
			var id: String = book.slots[int(String(row[0]).right(1)) - 1]
			if id == "":
				continue
			wait = clampf(book.cooldowns.get(id, 0.0) / book.wait_of(id), 0.0, 1.0)
			Kit.draw(self, Kit.skill_icon(id), box, Color.WHITE if book.vitals.mana + book.vitals.debt >= book.mana_of(id) else Color(0.35, 0.4, 0.75))
		waits.append(Rect2(box.position, Vector2(box.size.x, box.size.y * wait)))
	var belt: Array = main.inventory.belt
	for k in int(main.inventory.belt_size):
		var box := _loop(k)
		Kit.draw(self, "hucre", box, Color(1, 1, 1, 0.75))
		if k < belt.size():
			Kit.draw_fit(self, "iksir_can" if belt[k] == "can" else "iksir_mana", box.grow(-1))
			RankMark.vital(self, belt[k], box.position + Vector2(LOOP * 0.5, LOOP * 0.62), 16.0)
	for r: Rect2 in waits:
		Kit.draw(self, "beyaz", r, Color(0.02, 0.01, 0.04, 0.72))
	for row: Array in _tags():
		Kit.draw(self, "tus", row[0])

## Tuş etiketleri: [kutu, yazı]. İksir tuşu, o cinsten ilk şişenin altındadır.
func _tags() -> Array:
	var out := []
	for row: Array in _slots():
		out.append([row[1] + Vector2(SLOT * 0.5, SLOT + 3), key_name(row[0])])
	var belt: Array = main.inventory.belt
	for pair: Array in [["can", "potion_hp"], ["mana", "potion_mp"]]:
		var k: int = belt.find(pair[0])
		if k >= 0:
			out.append([_loop(k).position + Vector2(LOOP * 0.5, LOOP + 7), key_name(pair[1])])
	for row: Array in out:
		var w := maxf(22.0, 12.0 + Kit.font().get_string_size(row[1], HORIZONTAL_ALIGNMENT_LEFT, -1, Kit.px(13)).x)
		row[0] = Rect2(row[0] - Vector2(w * 0.5, 9), Vector2(w, 20))
	return out

## Yazılar hud'ın son katmanında: hepsi tek çizim.
func write_on(ci: CanvasItem) -> void:
	if main == null or hero == null:
		return
	var seal := _seal()
	Kit.write(ci, seal.position + Vector2(0, seal.size.y * 0.63), str(hero.level), seal.size.x, 18 if _touch() else 20, Color(1, 0.86, 0.66))
	if _touch():
		return
	for row: Array in _tags():
		Kit.write(ci, row[0].position + Vector2(0, 14), row[1], row[0].size.x, 13, Kit.INK, HORIZONTAL_ALIGNMENT_CENTER, false, false)

## Kullanılan aygıta göre tuşun adı.
static func key_name(action: String) -> String:
	if Pad.active:
		return PAD_NAMES[action]
	if action == "skill_1":
		return TranslationServer.translate("UI_KEY_RIGHT_CLICK")
	return "Esc" if action == "menu" else InputSetup.key_name(action)
