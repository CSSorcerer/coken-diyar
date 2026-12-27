extends Control
## Oyunun üstüne çizilen yarı saydam harita (Tab ya da M). Gezilen yerler açılır.

const TileGrid := preload("res://game/scripts/map/tile_grid.gd")
const SEE := 7 ## Kaç karo öteden görülür.
const INK := Color(0.65, 0.72, 0.95, 0.34)
const WALL := Color(0.85, 0.85, 1.0, 0.7)

var main: Node
var open_button := Button.new()
var seen := {} ## Görülen karolar.
var _place := "" ## Değişince harita sıfırlanır.
var _left := 0.0

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false

func setup(main_node: Node) -> void:
	main = main_node
	open_button.text = tr("UI_MAP")
	open_button.position = Vector2(24, 276)
	open_button.focus_mode = Control.FOCUS_NONE
	open_button.pressed.connect(toggle)
	get_parent().add_child(open_button)

func toggle() -> void:
	visible = not visible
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

func _draw() -> void:
	if main == null:
		return
	var ground: Node3D = main.town.current_floor()
	var grid: RefCounted = ground.grid
	var cell := minf(12.0, (size.y - 170.0) / grid.height)
	var corner := Vector2(size.x - grid.width * cell, size.y - 80.0 - grid.height * cell) * 0.5
	var inside: bool = main.town.inside
	for y in grid.height:
		for x in grid.width:
			var i: int = y * grid.width + x
			if not inside and not seen.has(i):
				continue
			var state: int = grid.state[i]
			if state != TileGrid.BOSLUK and state != TileGrid.YOK:
				draw_rect(Rect2(corner + Vector2(x, y) * cell, Vector2(cell, cell)), WALL if state == TileGrid.SUTUN else INK)
	var to_map := func(at: Vector3) -> Vector2:
		return corner + (Vector2(at.x, at.z) / ground.tile_size + Vector2(grid.width, grid.height) * 0.5) * cell
	if inside:
		_mark(to_map.call(main.town.TOWN_WAYPOINT), Color(0.35, 0.8, 1.0))
		for person: Dictionary in main.town.people:
			_mark(to_map.call(person["konum"]), Color(0.5, 1.0, 0.5))
			draw_string(ThemeDB.fallback_font, to_map.call(person["konum"]) + Vector2(8, 5), tr(person["veri"]["id"] + "_NAME"), HORIZONTAL_ALIGNMENT_LEFT, -1, 14)
	else:
		for thing: Dictionary in main.get_node("Emanetler").things: # Aranan görev nesnesi.
			_mark(to_map.call(thing["at"]), Color(1.0, 0.83, 0.42))
		if main.town._has_waypoint() and seen.has(ground.tile_at(main.start_at)):
			_mark(to_map.call(main.start_at), Color(0.35, 0.8, 1.0))
		if main.exit_at != Vector3.INF and seen.has(ground.tile_at(main.exit_at)):
			_mark(to_map.call(main.exit_at), Color(1.0, 0.6, 0.2))
	_mark(to_map.call(main.player.position), Color.WHITE)

func _mark(at: Vector2, tint: Color) -> void:
	draw_circle(at, 6.0, Color(0, 0, 0, 0.8))
	draw_circle(at, 4.5, tint)
