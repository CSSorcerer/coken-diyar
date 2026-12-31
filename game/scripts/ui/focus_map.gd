extends RefCounted
## Açık ekranın odaklanacak parçaları: hangileri var, hangisi hangisinin yanında, kaydırma kutusunun neresinde (pad.gd ve menu_keys.gd sorar).

## En üstteki açık ekranın kökü: bekleme ekranı, sonra son açılan, sonra ölüm ekranı.
static func root_of(main: Node, ui: Node) -> Control:
	var road := main.get_node_or_null("/root/Packs/Yol")
	if road:
		return road.get("_panel")
	var root: Control = null
	for screen in ui.get_children():
		if screen.get("_panel") != null:
			root = screen.get("_panel")
	if root == null and main.get_node("Ui/Son").visible:
		root = main.get_node("Ui/Son")
	return root

## Basılabilir düğmeler; `words`: yazı kutuları da (klavyede).
static func controls(root: Node, words := false) -> Array[Control]:
	var out: Array[Control] = []
	if root == null:
		return out
	for c: Control in root.find_children("*", "Control", true, false):
		if usable(c) and (c is Button or (words and c is LineEdit)):
			out.append(c)
	return out

static func usable(c: Variant) -> bool:
	return is_instance_valid(c) and c.is_visible_in_tree() and not c.is_queued_for_deletion() and not (c is Button and c.disabled)

static func scroll_of(c: Node) -> ScrollContainer:
	var up := c.get_parent()
	while up is Control:
		if up is ScrollContainer:
			return up
		up = up.get_parent()
	return null

## Görünen kısmı; kaydırma kutusunun dışında kaldıysa boş.
static func seen(c: Control) -> Rect2:
	var r := c.get_global_rect()
	var s := scroll_of(c)
	if s:
		r = r.intersection(s.get_global_rect())
	return r if r.has_area() else Rect2()

## Rahatça görünüyor mu: en az yarısı kutunun içinde.
static func clear(c: Control) -> bool:
	return seen(c).get_area() >= c.get_global_rect().get_area() * 0.5

## Kaydırılacak ne kadar yer var?
static func room(s: ScrollContainer) -> float:
	var bar := s.get_v_scroll_bar()
	return maxf(bar.max_value - bar.page, 0.0)

## Kaydırılacak kutu: odağın içinde durduğu, yoksa ona en yakın olan.
static func scroller(root: Node, focus: Control) -> ScrollContainer:
	if root == null:
		return null
	var own := scroll_of(focus) if focus else null
	if own and room(own) > 1.0:
		return own
	var from := focus.get_global_rect().get_center() if focus else Vector2.ZERO
	var best: ScrollContainer = null
	var gap := INF
	for s: ScrollContainer in root.find_children("*", "ScrollContainer", true, false):
		if s.is_queued_for_deletion() or not s.is_visible_in_tree() or room(s) <= 1.0:
			continue
		var r := s.get_global_rect()
		var far := from.distance_to(from.clamp(r.position, r.end))
		if far < gap:
			gap = far
			best = s
	return best

## Verilen yöndeki komşu. Kayan listenin içinde önce liste biter (görünmeyen satırlar da), sonra dışına çıkılır;
## dışarıdan listeye yalnız görünen satırından girilir.
static func neighbor(from: Control, way: Vector2, list: Array[Control]) -> Control:
	var home := scroll_of(from)
	var inside: Array[Control] = []
	var outside: Array[Control] = []
	for c in list:
		if c == from:
			continue
		if home and scroll_of(c) == home:
			inside.append(c)
		elif seen(c).has_area():
			outside.append(c)
	var next := _nearest(from.get_global_rect(), way, inside)
	return next if next else _nearest(from.get_global_rect() if clear(from) or home == null else home.get_global_rect(), way, outside)

static func _nearest(a: Rect2, way: Vector2, list: Array[Control]) -> Control:
	var best: Control = null
	var best_score := INF
	for b in list:
		var r := b.get_global_rect()
		var gap := r.get_center() - a.get_center()
		if gap.dot(way) <= 4.0:
			continue
		# Aynı sıradakiler öne geçer: yandaki boşluk, uzaklıktan çok sayılır.
		var side := absf(gap.dot(way.orthogonal()))
		var overlap := (a.size + r.size).dot(way.orthogonal().abs()) * 0.5
		# Alakasız sütuna atlamasın.
		if way.y != 0.0 and side - overlap > gap.dot(way) * 2.0:
			continue
		var score := gap.dot(way) + maxf(side - overlap, 0.0) * 4.0 + side * 0.4
		if score < best_score:
			best_score = score
			best = b
	return best

## `at` kutusuna en yakın olan; `only`: yalnız bu kaydırma kutusunun görünenleri.
static func closest(at: Rect2, list: Array[Control], only: ScrollContainer = null) -> Control:
	var best: Control = null
	var gap := INF
	for c in list:
		if only and (scroll_of(c) != only or not clear(c)):
			continue
		var far := c.get_global_rect().get_center().distance_to(at.get_center())
		if far < gap:
			gap = far
			best = c
	return best
