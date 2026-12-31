extends RefCounted
## Büyük yazı ayarında elle yerleştirilmiş etiketleri büyütür: her biri komşu yazıya, düğmeye ve ekranın kenarına değmeden büyüyebildiği kadar büyür.
## Yer yoksa normal boyunda kalır; hiçbir yazı normalden küçülmez. Etiketi ui_kit.gd: label kaydeder, iş karenin sonunda bir kez yapılır.

const Text := preload("res://game/scripts/ui/ui_text.gd")

static var _waiting: Array[WeakRef] = []

## Etiketin şimdiki boyu normal boyudur; hedef ayarın kadarıdır.
static func ask(label: Label) -> void:
	if Text.Legible.zoom <= 1.0:
		return
	if _waiting.is_empty():
		_settle.call_deferred()
	_waiting.append(weakref(label))

static func _settle() -> void:
	var rows := []
	var laid := {}
	for ref in _waiting: # Kutular henüz dizilmediyse içindeki kâğıtların hepsi aynı yerde görünür: önce dizilsinler.
		if ref.get_ref() and (ref.get_ref() as Label).is_inside_tree():
			laid[_top(ref.get_ref())] = true
	for top: Node in laid:
		for box in top.find_children("*", "Container", true, false):
			box.notification(Container.NOTIFICATION_SORT_CHILDREN)
	for ref in _waiting:
		var l: Label = ref.get_ref()
		if l and l.is_inside_tree() and not l.is_queued_for_deletion() and l.text.strip_edges() != "" and l.rotation == 0.0: # Eğik damganın yazısı kendi kutusuna sığdırılmıştır.
			var size := l.get_theme_font_size("font_size")
			rows.append({"yazi": l, "boy": size, "ilk": size, "son": Text.Legible.big(size), "yer": l.position, "kutu": measure(l, size), "asil": measure(l, size), "ust": _top(l)})
	_waiting.clear()
	var walls := {}
	for row: Dictionary in rows:
		if not walls.has(row["ust"]):
			walls[row["ust"]] = _walls(row["ust"], rows)
	var moving := rows.duplicate()
	while not moving.is_empty(): # Sırayla birer birer: ilk gelen yeri kapmasın.
		moving = moving.filter(func(row: Dictionary) -> bool: return row["boy"] < row["son"] and _step(row, rows, walls[row["ust"]]))
	for row: Dictionary in rows:
		var l: Label = row["yazi"]
		if row["boy"] > row["ilk"]:
			l.add_theme_font_size_override("font_size", row["boy"])
			if l.autowrap_mode == TextServer.AUTOWRAP_OFF and l.horizontal_alignment == HORIZONTAL_ALIGNMENT_LEFT:
				l.reset_size()
			l.position = row["yer"]

## Etiketin kapladığı yer, `Sahne` ölçüsünde.
static func measure(l: Label, size: int, at := l.position) -> Rect2:
	var wraps := l.autowrap_mode != TextServer.AUTOWRAP_OFF
	var need := l.get_theme_font("font").get_multiline_string_size(l.text, l.horizontal_alignment, l.size.x if wraps else -1.0, size)
	var room := maxf(l.size.x, need.x)
	var x := 0.0 if l.horizontal_alignment == HORIZONTAL_ALIGNMENT_LEFT else (room - need.x) * (0.5 if l.horizontal_alignment == HORIZONTAL_ALIGNMENT_CENTER else 1.0)
	return Rect2(_offset(l.get_parent()) + at + Vector2(x, 0), need)

static func _offset(c: Node) -> Vector2:
	var out := Vector2.ZERO
	while c is Control and c.name != "Sahne":
		out += (c as Control).position
		c = c.get_parent()
	return out

static func _top(c: Node) -> Node:
	var up := c.get_parent()
	while up.name != "Sahne" and up.get_parent() is Control:
		up = up.get_parent()
	return up

## Büyüyenlerin dışında kalan yazılar, düğmeler ve kayan kutular: [kutu, sahibi].
static func _walls(top: Node, rows: Array) -> Array:
	var growing := rows.map(func(row: Dictionary) -> Label: return row["yazi"])
	var out := []
	for c: Control in top.find_children("*", "Control", true, false):
		if c.is_queued_for_deletion() or not c.is_visible_in_tree() or growing.has(c):
			continue
		if c is Label and c.text != "":
			out.append([measure(c, c.get_theme_font_size("font_size")), c])
		elif c is BaseButton or c is ScrollContainer or c is LineEdit:
			out.append([Rect2(_offset(c), c.size), c])
	return out

static func _step(row: Dictionary, rows: Array, walls: Array) -> bool:
	var l: Label = row["yazi"]
	var size: int = row["boy"] + 1
	var now: Rect2 = row["asil"] # Hep ilk yerine göre: adım adım komşunun içine kaymasın.
	var up := Vector2(0, minf(measure(l, size, row["yer"]).size.y - (row["kutu"] as Rect2).size.y, 3.0) * 0.5)
	for at: Vector2 in [row["yer"] - up, row["yer"]]: # Önce ortasından, olmazsa aşağı doğru.
		var box := measure(l, size, at)
		if _free(row, box, now, rows, walls):
			row.merge({"boy": size, "kutu": box, "yer": at}, true)
			return true
	return false

static func _free(row: Dictionary, box: Rect2, now: Rect2, rows: Array, walls: Array) -> bool:
	var l: Label = row["yazi"]
	if box.end.x > maxf(1276.0, now.end.x) or box.end.y > maxf(716.0, now.end.y):
		return false
	if l.has_meta("oda") and box.end.x > maxf((l.get_meta("oda") as Vector2).x, now.end.x) or l.has_meta("oda") and box.end.y > maxf((l.get_meta("oda") as Vector2).y, now.end.y):
		return false
	for wall: Array in walls:
		if _hits(box, now, wall[0]) and not (wall[1] as Node).is_ancestor_of(l):
			return false
	for other: Dictionary in rows:
		if other != row and other["ust"] == row["ust"] and _hits(box, now, other["kutu"]):
			return false
	return true

## Yeni bir çakışma mı? Yazı bir düğmenin ya da kutunun içindeyse içinde kalmalı; baştan kıl payı değen satırlar engel sayılmaz ama birbirine giremez.
static func _hits(box: Rect2, now: Rect2, wall: Rect2) -> bool:
	if wall.encloses(now):
		return not wall.encloses(box)
	var both := box.grow_individual(-1.0, -2.0, -1.0, -2.0).intersection(wall)
	if not both.has_area():
		return false
	var before := now.grow_individual(-1.0, -2.0, -1.0, -2.0).intersection(wall)
	return not before.has_area() or both.size.y > before.size.y + 0.5 or both.size.y > 5.0 and both.size.x > before.size.x + 0.5
