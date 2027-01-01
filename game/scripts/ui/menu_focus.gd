extends Control
## Menü çerçevesi: açık ekranda seçili duran parça. Kol (pad.gd) ve klavye (menu_keys.gd) aynı çerçeveyi gezdirir, uzun yazıyı kaydırır.

const Kit := preload("res://game/scripts/ui/ui_kit.gd")
const ItemTip := preload("res://game/scripts/ui/item_tip.gd")
const Map := preload("res://game/scripts/ui/focus_map.gd")
const Scroll := preload("res://game/scripts/ui/menu_scroll.gd")
const Keys := preload("res://game/scripts/ui/menu_keys.gd")

const EDGE := 5.0 ## Yardım şeridinin pencere kenarına uzaklığı; yazısı ondan da içeridedir.
const BAND := 60.0 ## Şeridin durabileceği kenar payı.
const LEAST := 15 ## Yardım yazısı farede bundan küçük olmaz.

static var active := false ## En son kol mu kullanıldı?

var main: Node
var focus: Control ## Düğme; klavyede ad kutusu da olur.
var keys := Keys.new(self)
var scroll := Scroll.new()
var _screen: Node
var _rect := Rect2() ## Ekran yeniden kurulunca aynı yere dönmek için.
var _rect_of: Node ## `_rect` hangi ekrandaydı?
var _strip := Rect2() ## Yardım şeridinin yeri.
var _help_px := 16
var _busy: Array[Rect2] = [] ## Yer seçilirken dolu olan kutular.
var _strip_for := "" ## Hangi yazı için?
var _seek := 0 ## Odağı kutunun görünen yerine getirecek kareler (ekran yeni kurulduysa ölçüler bir kare geç oturur).

## Çerçeve kullanılıyor mu (fare ve parmakta değil)?
func shows() -> bool:
	return active or keys.on

func valid() -> bool: # Kapanırken solan ekranın düğmesi sayılmaz.
	var root := Map.root_of(main, get_parent())
	return root != null and Map.usable(focus) and root.is_ancestor_of(focus)

## Açık ekranın odaklanacak parçaları; ekranı da `_screen`e yazar.
func controls() -> Array[Control]:
	var root := Map.root_of(main, get_parent())
	_screen = root.get_parent() if root else null
	return Map.controls(root, not active)

## Tuş atama ekranı yeni tuşu mu bekliyor?
func asks_key() -> bool:
	return _screen != null and _screen.get("_waiting") is String and _screen.get("_waiting") != ""

## Tek düğmesi kendi katmanında duran ekran (yol bekleme): çerçeve orada görünmez, tuş doğrudan basar.
func apart() -> bool:
	return valid() and focus.get_canvas_layer_node() != get_canvas_layer_node()

## Yazı kayarken içindeki odak görünen en yakın satıra geçer.
func _scroll(delta: float) -> void:
	if not scroll.busy():
		return
	var s := Map.scroller(Map.root_of(main, get_parent()), focus if valid() else null)
	if scroll.tick(delta, s):
		_seek = 0
		if valid() and Map.scroll_of(focus) == s and not Map.clear(focus):
			var next := Map.closest(focus.get_global_rect(), controls(), s)
			if next:
				enter(next, false)

## Sayfa sayfa (kutunun boyu kadar) ya da sonuna dek (INF) kaydırır.
func turn(pages: float) -> void:
	var s := Map.scroller(Map.root_of(main, get_parent()), focus if valid() else null)
	if s:
		scroll.by(clampf(pages * s.size.y, -Map.room(s) - 9.0, Map.room(s) + 9.0)) # Pay: kesir yüzünden ucundan bir birim önce durmasın.

## Odak yoksa: aynı ekranda en yakın düğme, yeni ekranda ilk işe yarar düğme.
func pick() -> void:
	var list := controls()
	if list.is_empty():
		focus = null
		return
	var best := list[0]
	if _screen == _rect_of and _rect.has_area():
		best = Map.closest(_rect, list)
	elif list.size() > 1 and best.has_meta("kapat"):
		best = list[1]
	enter(best)

func move(way: Vector2) -> void:
	if not valid():
		pick()
		return
	var next := Map.neighbor(focus, way, controls())
	if next:
		enter(next)
	else: # O yanda düğme yoksa yazı kayar.
		turn(way.y * 0.25)

## Tab: sıradaki düğme; sondan başa döner.
func step(way: int) -> void:
	var list := controls()
	if not list.is_empty():
		enter(list[posmod(list.find(focus) + way, list.size())])

func enter(c: Control, reveal := true) -> void:
	_leave()
	focus = c
	if reveal:
		scroll.stop()
		_seek = 2
		_reveal()
	_rect = c.get_global_rect()
	controls()
	_rect_of = _screen
	ItemTip.enabled = active or not Kit.phone
	ItemTip.point = _rect.end - Vector2(12, 12)
	c.mouse_entered.emit()

## Ekranın kendi tuşu bir düğmeyi seçti (difficulty_screen.gd): çerçeve oraya gider; basılamıyorsa söner.
func show_on(c: Control) -> void:
	keys.on = Map.usable(c)
	if keys.on:
		enter(c)

func _reveal() -> void:
	var s := Map.scroll_of(focus)
	if s:
		s.ensure_control_visible(focus)

func _leave() -> void:
	if is_instance_valid(focus) and not focus.is_queued_for_deletion():
		focus.mouse_exited.emit()
	focus = null

## Çerçeve kayan kutunun dışına taşmaz: yarısı görünen satırın yalnız görünen yanı çerçevelenir.
func frame() -> Rect2:
	var shown := get_tree().paused and shows() and valid() and not apart()
	return Map.seen(focus) if shown else Rect2()

func _draw() -> void:
	var box := frame()
	if box.has_area():
		Kit.nine(self, "odak", box.grow(4.0 + sin(Time.get_ticks_msec() * 0.006) * 2.0))
	if valid() and get_tree().paused and shows():
		var help := tr("UI_PAD_HELP" if active else "UI_KEYS_HELP")
		if Map.scroller(Map.root_of(main, get_parent()), focus):
			help += " · " + tr("UI_PAD_SCROLL" if active else "UI_KEYS_SCROLL")
		if _strip_for != help or Engine.get_process_frames() % 12 == 0: # Ekran kayınca, yeniden kurulunca yer değişebilir.
			var busy := taken()
			if _strip_for != help or busy != _busy:
				_strip_for = help
				_busy = busy
				_strip = help_box(help, busy)
		var strip := _strip
		Kit.draw(self, "beyaz", strip, Color(0.05, 0.03, 0.06, 0.86))
		Kit.write(self, strip.position + Vector2(12, 3 + Kit.font().get_ascent(_help_px)), help, strip.size.x - 24.0, 16, Kit.CREAM, HORIZONTAL_ALIGNMENT_LEFT, false, true)

## Açık ekranın alt ve üst kenarında görünen düğmeler ve yazılar: yardım şeridi üstlerine binmesin.
func taken() -> Array[Rect2]:
	var out: Array[Rect2] = []
	var root := Map.root_of(main, get_parent())
	for c: Control in root.find_children("*", "Control", true, false) if root else []:
		if (c is Button or (c is Label and c.text != "")) and c.is_visible_in_tree() and not c.is_queued_for_deletion():
			var r := Map.seen(c)
			if r.has_area() and (r.position.y < BAND or r.end.y > size.y - BAND):
				out.append(r)
	return out

## Yardım satırının koyu şeridi: pencerenin kenarından `EDGE` kadar içeride, alt ve üst kenarın boş yerinde (önce sol alt).
## Boş yer yoksa yazı `LEAST`e kadar küçülür; yine yoksa en az şeyin üstüne binen yer. Yazının boyu `_help_px`te kalır.
func help_box(help: String, busy: Array[Rect2] = []) -> Rect2:
	var best := Rect2()
	var least := INF
	var size_ := Kit.fit(help, size.x - EDGE * 2.0 - 24.0, Kit.px(16))
	while true:
		var words := Kit.font().get_string_size(help, HORIZONTAL_ALIGNMENT_LEFT, -1, size_)
		var box := Vector2(ceilf(words.x) + 25.0, ceilf(words.y) + 6.0)
		var far := size - Vector2(EDGE, EDGE) - box
		for y: float in [far.y, EDGE]:
			for n in 25:
				var strip := Rect2(Vector2(lerpf(EDGE, far.x, n / 24.0), y), box)
				var bad := 0.0
				for other in busy:
					bad += strip.intersection(other).get_area()
				if bad < least:
					least = bad
					best = strip
					_help_px = size_
				if least <= 0.0:
					return best
		if size_ <= (20 if Kit.phone else LEAST):
			return best
		size_ = maxi(size_ - 2, 20 if Kit.phone else LEAST)
	return best
