extends Control
## Menü çerçevesi: açık ekranda seçili duran parça. Kol (pad.gd) ve klavye (menu_keys.gd) aynı çerçeveyi gezdirir, uzun yazıyı kaydırır.

const Kit := preload("res://game/scripts/ui/ui_kit.gd")
const ItemTip := preload("res://game/scripts/ui/item_tip.gd")
const Map := preload("res://game/scripts/ui/focus_map.gd")
const Scroll := preload("res://game/scripts/ui/menu_scroll.gd")
const Keys := preload("res://game/scripts/ui/menu_keys.gd")

static var active := false ## En son kol mu kullanıldı?

var main: Node
var focus: Control ## Düğme; klavyede ad kutusu da olur.
var keys := Keys.new(self)
var scroll := Scroll.new()
var _screen: Node
var _rect := Rect2() ## Ekran yeniden kurulunca aynı yere dönmek için.
var _rect_of: Node ## `_rect` hangi ekrandaydı?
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
		Kit.write(self, Vector2(24, size.y - 6), help, -1, 16, Kit.FADED, HORIZONTAL_ALIGNMENT_LEFT)
