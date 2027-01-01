extends Control
## Kurye'nin katlı haritası (Tab ya da M): önce köşede küçük, sonra ortada büyük, sonra kapalı. Gezilen yer mürekkeple çizilir.

const Kit := preload("res://game/scripts/ui/ui_kit.gd")
const TileGrid := preload("res://game/scripts/map/tile_grid.gd")
const GAP := 10.0 ## Yan yana iki adın arası.
const SEE := 7 ## Kaç karo öteden görülür.
const SIDES := [[Vector2i(0, -1), 0.0], [Vector2i(0, 1), 0.0], [Vector2i(-1, 0), PI * 0.5], [Vector2i(1, 0), PI * 0.5]]

var main: Node
var open_button: Button
var seen := {} ## Görülen karolar.
var big := false
var _place := "" ## Değişince harita sıfırlanır.
var _left := 0.0

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false
	add_to_group("harita")

func setup(main_node: Node) -> void:
	main = main_node
	open_button = Kit.button(get_parent(), "", Rect2(24, 276, 72, 72), toggle, "Duz")

## Kapalı -> küçük -> büyük -> kapalı.
func toggle() -> void:
	if not visible:
		visible = true
		big = false
	elif not big:
		big = true
	else:
		visible = false
	queue_redraw()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("map"):
		toggle()

func _process(delta: float) -> void:
	_left -= delta
	if main == null or _left > 0.0:
		return
	_left = 0.1
	explore()
	if visible:
		queue_redraw()

func explore() -> void:
	if main.town.inside:
		return
	var place := "%s%d" % [main.map_id, main.map_seed]
	if place != _place:
		_place = place
		seen.clear()
	var grid: RefCounted = main.room.grid
	var at: int = main.room.tile_at(main.player.position)
	var here := Vector2i(at % grid.width, at / grid.width)
	for y in range(maxi(here.y - SEE, 0), mini(here.y + SEE + 1, grid.height)):
		for x in range(maxi(here.x - SEE, 0), mini(here.x + SEE + 1, grid.width)):
			if Vector2i(x, y).distance_to(here) <= SEE:
				seen[y * grid.width + x] = true

## Kâğıdın ekrandaki yeri: küçükken sağda, savaşın dışında.
func _sheet() -> Rect2:
	if big:
		var edge := minf(size.y - 190.0, 620.0)
		return Rect2(Vector2(size.x - edge * 1.35, 56) * Vector2(0.5, 1.0), Vector2(edge * 1.35, edge))
	var s := 290.0
	return Rect2(size.x - s - (120.0 if main.touch.visible else 84.0), 16, s, s * 0.86)

func _open(grid: RefCounted, x: int, y: int) -> bool:
	if x < 0 or y < 0 or x >= grid.width or y >= grid.height:
		return false
	var state: int = grid.state[y * grid.width + x]
	return state != TileGrid.BOSLUK and state != TileGrid.YOK and state != TileGrid.SUTUN

func _draw() -> void:
	if main == null:
		return
	var ground: Node3D = main.town.current_floor()
	var grid: RefCounted = ground.grid
	var sheet := _sheet()
	var inside: bool = main.town.inside
	var alpha := 0.88 if big else 0.9
	Kit.nine(self, "kagit", sheet, Color(1, 1, 1, alpha))
	var area := sheet.grow(-22)
	# Büyükken bütün bölge sığar; küçükken Kurye ortada kalır.
	var cell := minf(area.size.x / grid.width, area.size.y / grid.height) if big else 11.0
	var middle := Vector2(grid.width, grid.height) * 0.5
	if not big:
		middle = Vector2(main.player.position.x, main.player.position.z) / ground.tile_size + middle
	var corner := area.get_center() - middle * cell
	var from := Vector2i(((area.position - corner) / cell).ceil()).max(Vector2i.ZERO)
	var to := Vector2i(((area.end - corner) / cell).floor()).min(Vector2i(grid.width, grid.height))
	var walls := []
	for y in range(from.y, to.y):
		for x in range(from.x, to.x):
			if not inside and not seen.has(y * grid.width + x):
				continue
			var at := corner + Vector2(x, y) * cell
			if not _open(grid, x, y):
				if grid.state[y * grid.width + x] == TileGrid.SUTUN:
					walls.append([at + Vector2(cell, cell) * 0.5, Vector2(cell, cell * 0.7), 0.6, 0.55])
				continue
			Kit.draw(self, "beyaz", Rect2(at, Vector2(cell, cell)), Color(0.36, 0.22, 0.12, 0.26 * alpha))
			for side: Array in SIDES:
				if not _open(grid, x + side[0].x, y + side[0].y):
					walls.append([at + (Vector2(0.5, 0.5) + Vector2(side[0]) * 0.5) * cell, Vector2(cell * 1.35, maxf(cell * 0.42, 4.0)), side[1], 0.95])
	for n in walls.size():
		Kit.draw_turned(self, "murekkep_%d" % (n * 7 % 4), walls[n][0], walls[n][1], walls[n][2], Color(Kit.INK, walls[n][3] * alpha))
	_draw_marks(ground, func(at: Vector3) -> Vector2:
		return corner + (Vector2(at.x, at.z) / ground.tile_size + Vector2(grid.width, grid.height) * 0.5) * cell, area)

func _draw_marks(ground: Node3D, to_map: Callable, area: Rect2) -> void:
	var names := []
	var marks: Array[Rect2] = [] ## Adların üstüne binmeyeceği işaretler.
	if main.town.inside:
		_mark("gecit", to_map.call(main.town.waypoint_at), 26, area)
		marks.append(_around(to_map.call(main.town.waypoint_at), 26))
		if main.town.settlement.gate_at != Vector3.INF:
			_mark("yer_yol", to_map.call(main.town.settlement.gate_at), 40, area, Kit.WAX)
			marks.append(_around(to_map.call(main.town.settlement.gate_at), 40))
		for person: Dictionary in main.town.people:
			var at: Vector2 = to_map.call(person["konum"])
			_mark("terazi" if person["veri"]["gorev"] == "satici" else {"sandik": "sandik", "sifaci": "iksir_can", "bilge": "tomar"}.get(person["veri"]["gorev"], "karakter"), at, 26, area)
			if big:
				names.append([at, tr(person["veri"]["id"] + "_NAME")])
				marks.append(_around(at, 26))
	else:
		for thing: Dictionary in main.get_node("Emanetler").things: # Aranan görev nesnesi.
			_mark("anahtar", to_map.call(thing["at"]), 30, area)
		if main.town._has_waypoint() and seen.has(ground.tile_at(main.start_at)):
			_mark("gecit", to_map.call(main.start_at), 26, area)
		if main.exit_at != Vector3.INF and seen.has(ground.tile_at(main.exit_at)):
			_mark("yer_zindan", to_map.call(main.exit_at), 40, area, Kit.WAX)
	_mark("karakter", to_map.call(main.player.position), 30 if big else 26, area)
	for row: Array in place_names(names, marks + _thumbs() + _caption(), area.grow(8)):
		Kit.write(self, row[0].position + Vector2(0, Kit.font().get_ascent(row[2])), row[1], row[0].size.x + 1.0, 18, Kit.INK, HORIZONTAL_ALIGNMENT_LEFT, false, false, row[3])

static func _around(at: Vector2, edge: float) -> Rect2:
	return Rect2(at - Vector2(edge, edge) * 0.5, Vector2(edge, edge))

## Haritanın üstünde okunan söz (tabela, hikâye): ad onun altına yazılmaz.
func _caption() -> Array[Rect2]:
	var out: Array[Rect2] = []
	var said: Label = main.get_node("Emanetler").caption
	if said.visible and said.text != "" and said.modulate.a > 0.0:
		var box := said.get_rect()
		var wide := said.get_theme_font("font").get_multiline_string_size(said.text, HORIZONTAL_ALIGNMENT_CENTER, box.size.x, said.get_theme_font_size("font_size")).x
		out.append(Rect2(box.get_center().x - wide * 0.5, box.position.y, wide, box.size.y).grow_individual(0, 4, 0, 4))
	return out

## Telefonda parmağın altındaki düğmeler: ad onların altına yazılmaz.
func _thumbs() -> Array[Rect2]:
	var out: Array[Rect2] = []
	if main.touch.visible:
		for at: Vector2 in main.touch.SKILL_OFFSETS:
			out.append(_around(main.touch.button_center() + at, main.touch.SKILL_RADIUS * 2.0))
	return out

## Her ada boş yer: işaretin altı, üstü, yanları; hiçbiri boş değilse yazı biraz küçülür. `names`: [işaretin yeri, ad] -> [kutu, ad, boy, tavan].
## Kurye'nin işareti hesaba katılmaz: o yürürken adlar yer değiştirmesin.
static func place_names(names: Array, taken: Array[Rect2], room: Rect2) -> Array:
	var out := []
	for row: Array in names:
		var best := []
		var least := INF
		for size in range(Kit.px(18), Kit.base(18) - 1, -2):
			var box := Kit.font().get_string_size(row[1], HORIZONTAL_ALIGNMENT_LEFT, -1, size)
			for way: Vector2 in [Vector2(0, 1), Vector2(0, -1), Vector2(1, 0), Vector2(-1, 0), Vector2(0.5, 1), Vector2(-0.5, 1), Vector2(0.5, -1), Vector2(-0.5, -1)]:
				var rect := Rect2(row[0] + way * (box * Vector2(1.0 if way.y == 0.0 else 0.8, 1.0) * 0.5 + Vector2(17, 15)) - box * 0.5, box)
				var bad := (rect.get_area() - rect.intersection(room).get_area()) * 4.0
				for other in taken:
					bad += rect.grow_individual(GAP, 0, GAP, 0).intersection(other).get_area()
				if bad < least:
					least = bad
					best = [rect, row[1], size, box.y + 0.5]
				if bad <= 0.0:
					break
			if least <= 0.0:
				break
		out.append(best)
		taken.append(best[0])
	return out

func _mark(name: String, at: Vector2, edge: float, area: Rect2, tint := Color.WHITE) -> void:
	if area.has_point(at):
		Kit.draw_fit(self, name, Rect2(at - Vector2(edge, edge) * 0.5, Vector2(edge, edge)), tint)
