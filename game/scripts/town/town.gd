extends Node3D
## Fenerli Köy ve bölge geçişi. Kasabadayken saha durdurulup gizlenir;
## dönünce canavarlar ve ganimet bıraktığın gibidir.

const Models := preload("res://game/scripts/map/models.gd")
const TileRoom := preload("res://game/scripts/map/tile_room.gd")
const Trade := preload("res://game/scripts/items/trade.gd")
const QuestScreen := preload("res://game/scripts/ui/quest_screen.gd")
const TownScreen := preload("res://game/scripts/ui/town_screen.gd")
const TravelScreen := preload("res://game/scripts/ui/travel_screen.gd")
const Props := preload("res://game/scripts/town/town_props.gd")
const NEAR := 2.6
const SIZE := 12
const FIRST_MAP := "MAP_009"
const TOWN_WAYPOINT := Vector3(0, 0, 6)

var main: Node3D
var inside := false
var return_at := Vector3.INF ## Kapıyla gelindiyse dönülecek yer.
var people: Array[Dictionary] = []
var screen := TownScreen.new()
var journal := QuestScreen.new()
var travel_screen := TravelScreen.new()
var log_button: Button
var quest_button: Button
var near := "" ## Yakındaki: NPC kimliği ya da "gecit".
var _floor := TileRoom.new()
var _field_marker: Node3D
var talk_button: Button
var portal_button: Button
var _message := ""
var _message_left := 0.0

func setup(main_node: Node3D, denge: Dictionary) -> void:
	main = main_node
	var rows: Array = []
	for y in SIZE:
		rows.append(".".repeat(SIZE))
	rows[1] = ".#........#."
	rows[10] = ".#........#."
	add_child(_floor)
	_floor.tint = Color(1.15, 0.95, 0.75)
	_floor.build(rows, denge["karo"], 0.0, 1)
	for at: Vector3 in [Vector3(-8, 0, -6), Vector3(8, 0, -6), Vector3(-8, 0, 6), Vector3(8, 0, 6), Vector3(-2, 0, -8), Vector3(2, 0, -8)]:
		var tile: int = _floor.tile_at(at)
		_floor.decor.place(tile, "MDL_008", _floor.tile_center(tile), Vector3.ZERO, 0.0)
	for at: Vector3 in [Vector3(-7, 0, -3), Vector3(-7, 0, -1), Vector3(7, 0, 1), Vector3(-1, 0, -10)]:
		var tile: int = _floor.tile_at(at)
		_floor.decor.place(tile, "MDL_011", _floor.tile_center(tile), Vector3(0.3, 0, 0.2), 0.4)
	for id: String in Db.registry:
		if id.begins_with("NPC_") and Db.has_id(id):
			_add_person(Db.get_data(id))
	add_child(Props.disc(TOWN_WAYPOINT))
	_field_marker = Props.disc(Vector3.ZERO)
	main.add_child(_field_marker)
	screen.inventory = main.inventory
	screen.stash = main.stash
	screen.prices = denge["fiyat"]
	for rarity: String in denge["fiyat"]["stok"]:
		var item: Dictionary = main.loot.make_item(rarity)
		item["tanimli"] = true
		screen.stock.append(item)
	var ui: Node = main.get_node("Ui")
	portal_button = _button(ui, Rect2(24, 24, 260, 72), use_portal)
	talk_button = _button(ui, Rect2(490, 24, 300, 84), interact)
	quest_button = _button(ui, Rect2(490, 120, 300, 72), func() -> void: journal.open(main.quests.offer_of(near)))
	journal.main = main
	ui.add_child(screen)
	log_button = _button(ui, Rect2(24, 108, 260, 72), func() -> void: journal.open(""))
	log_button.text = tr("UI_QUESTS")
	ui.add_child(journal)
	travel_screen.main = main
	ui.add_child(travel_screen)

func _add_person(data: Dictionary) -> void:
	var at := Vector3(data["konum"][0], 0, data["konum"][1])
	var node := Models.instance(data["model"])
	node.position = at
	# Merkeze baksınlar.
	node.rotation.y = 0.0 if data["gorev"] == "sandik" else atan2(-at.x, -at.z) * 0.6
	var label := Props.name_label(tr(data["id"] + "_NAME"), 1.4 if data["gorev"] == "sandik" else 2.5)
	node.add_child(label)
	add_child(node)
	people.append({"veri": data, "konum": at, "etiket": label})

func _button(parent: Node, rect: Rect2, action: Callable) -> Button:
	var b := Button.new()
	b.position = rect.position
	b.custom_minimum_size = rect.size
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size", 24)
	b.pressed.connect(action)
	parent.add_child(b)
	return b

func _field_nodes() -> Array:
	return [main.room, main.swarm_view, main.arsenal_view, main.ground_loot, main.skill_view, main.bursts, main.numbers, _field_marker, main.exit_marker, main.traps]

func _set_zone(town: bool) -> void:
	inside = town
	visible = town
	_floor.process_mode = Node.PROCESS_MODE_INHERIT if town else Node.PROCESS_MODE_DISABLED
	for node: Node in _field_nodes():
		node.process_mode = Node.PROCESS_MODE_DISABLED if town else Node.PROCESS_MODE_INHERIT
		node.visible = not town
	_field_marker.visible = not town and _has_waypoint()
	_field_marker.position = main.start_at + Vector3(0, 0.04, 0)
	main.exit_marker.visible = not town and main.exit_at != Vector3.INF
	if not town and _has_waypoint() and not main.hero.waypoints.has(main.map_id):
		main.hero.waypoints.append(main.map_id)
	var ground: Node = current_floor()
	var player: Node3D = main.player
	player.ground = ground
	player.is_blocked = ground.is_blocked
	player.half_extent = ground.grid.width * ground.tile_size * 0.5 - 0.4
	player.half_depth = ground.grid.height * ground.tile_size * 0.5 - 0.4
	player.push = Vector3.ZERO
	main.skill_view.book.trail.clear()
	var v := FileAccess.get_file_as_string("res://version.txt").strip_edges()
	main.get_node("Ui/Label").text = "%s\nv%s · #%06d" % [tr("UI_TOWN" if town else main.map_id + "_NAME"), v, main.map_seed]

## Kasabaya gir. `back`: sahaya dönünce çıkılacak yer.
func enter(back := Vector3.INF) -> void:
	return_at = back
	_set_zone(true)
	_place(Vector3.ZERO)

func leave() -> void:
	# Geçidi olmayan bölgeye (arena) yalnız kapıyla dönülür.
	if return_at == Vector3.INF and not _has_waypoint():
		main.load_map(FIRST_MAP)
	_set_zone(false)
	_place(main.start_at if return_at == Vector3.INF else return_at)
	# Döner dönmez vurulma olmasın.
	main.player.health.invulnerable = 1.5

func current_floor() -> Node3D:
	return _floor if inside else main.room

## Geçitle bir bölgeye gider. Son bölge bırakıldığı gibidir; başkası yeniden kurulur.
func travel(map: String) -> void:
	return_at = Vector3.INF
	if map != main.map_id:
		main.load_map(map)
	leave()

func _has_waypoint() -> bool:
	return not Db.get_data(main.map_id).has("gecitsiz")

func descend() -> void:
	main.load_map(Db.get_data(main.map_id)["cikis"])
	return_at = Vector3.INF
	_set_zone(false)
	_place(main.start_at)
	main.player.health.invulnerable = 1.5
	main.save_game()

func _place(at: Vector3) -> void:
	main.player.position = at
	main.player.last_solid = at
	main.mouse.stop()
	main.camera.follow(main.player)

func use_portal() -> void:
	if inside and return_at == Vector3.INF:
		travel_screen.open()
	elif inside:
		leave()
	elif main.inventory.portals > 0:
		main.inventory.portals -= 1
		enter(main.player.position)
		main.save_game()

func interact() -> void:
	if near == "cikis":
		descend()
		return
	if near == "gecit":
		travel_screen.open()
		return
	for person in people:
		if person["veri"]["id"] != near:
			continue
		match person["veri"]["gorev"]:
			"sifaci":
				main.player.health.hp = main.player.health.max_hp
				main.player.health.mana = main.player.health.max_mana
				say(tr("UI_HEALED"))
			"bilge":
				say(tr("UI_IDENTIFIED") if Trade.identify_all(main.inventory) > 0 else tr("UI_NOTHING"))
			var job:
				screen.open(job)

func say(text: String, time := 2.0) -> void:
	_message = text
	_message_left = time

func _find_near() -> String:
	var at: Vector3 = main.player.position
	if not inside and at.distance_to(main.exit_at) <= 2.0:
		return "cikis"
	if at.distance_to(TOWN_WAYPOINT if inside else main.start_at) <= 1.6 and (inside or _has_waypoint()):
		return "gecit"
	if inside:
		var best := NEAR
		var found := ""
		for person in people:
			if at.distance_to(person["konum"]) <= best:
				best = at.distance_to(person["konum"])
				found = person["veri"]["id"]
		return found
	return ""

func _waypoint_text() -> String:
	var known: Array = main.hero.waypoints
	return "%s: %s" % [tr("UI_WAYPOINT"), tr(String(known[0]) + "_NAME")] if known.size() == 1 else tr("UI_WAYPOINT")

func _process(delta: float) -> void:
	if main == null:
		return
	near = _find_near()
	quest_button.visible = inside and main.quests.offer_of(near) != ""
	quest_button.text = tr("UI_QUEST")
	for person in people:
		var id: String = person["veri"]["id"]
		var mark: String = main.quests.mark_of(id)
		person["etiket"].text = (mark + " " if mark != "" else "") + tr(id + "_NAME")
	_message_left -= delta
	talk_button.visible = near != "" or _message_left > 0.0
	if _message_left > 0.0:
		talk_button.text = _message
	elif near == "gecit":
		talk_button.text = _waypoint_text() if inside else tr("UI_WAYPOINT")
	elif near == "cikis":
		talk_button.text = "%s: %s" % [tr("UI_DESCEND"), tr(String(Db.get_data(main.map_id)["cikis"]) + "_NAME")]
	elif near != "":
		talk_button.text = tr(near + "_NAME")
	# Kasabada çıkış hep görünür; kapıyla gelindiyse aynı yere döner.
	if inside:
		portal_button.text = _waypoint_text() if return_at == Vector3.INF else tr("UI_PORTAL_BACK")
	else:
		portal_button.text = "%s (%d)" % [tr("UI_PORTAL"), main.inventory.portals]
	portal_button.disabled = not inside and main.inventory.portals <= 0
	if Input.is_action_just_pressed("portal"):
		use_portal()
	if Input.is_action_just_pressed("journal"):
		journal.open("")
	if Input.is_action_just_pressed("interact") and near != "":
		interact()
