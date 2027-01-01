extends Node3D
## Güvenli yerler (Fenerli Köy ve perde konakları) ve bölge geçişi. İçerideyken saha durdurulup gizlenir;
## dönünce canavarlar ve ganimet bıraktığın gibidir. Yerin kendisi: settlement.gd.

signal entered
const Trade := preload("res://game/scripts/items/trade.gd")
const QuestScreen := preload("res://game/scripts/ui/quest_screen.gd")
const Kit := preload("res://game/scripts/ui/ui_kit.gd")
const TownScreen := preload("res://game/scripts/ui/town_screen.gd")
const TravelScreen := preload("res://game/scripts/ui/travel_screen.gd")
const Props := preload("res://game/scripts/town/town_props.gd")
const Settlement := preload("res://game/scripts/town/settlement.gd")
const Reach := preload("res://game/scripts/town/reach.gd")
const Acts := preload("res://game/scripts/core/acts.gd")
const Passage := preload("res://game/scripts/core/passage.gd")
const Theme_ := preload("res://game/scripts/map/theme.gd")
const FIRST_MAP := "MAP_009"
const EDGE := 0.15 ## Haritanın kenarına kalan pay; 0,2'den az olmalı: süslerin arasından geçit karonun kenar noktasından sayılır (solids.gd SUB).
const HOME := "?" ## Sahadaki bölgenin perdesine ait güvenli yer.

var main: Node3D
var inside := false
var fallen := "" ## Kahramanın düştüğü bölge: geçidi olmasa da oraya dönülebilir.
var return_at := Vector3.INF ## Kapıyla gelindiyse dönülecek yer.
var settlement := Settlement.new()
var people: Array[Dictionary]:
	get: return settlement.people
var waypoint_at: Vector3: ## İçerideki geçit taşı.
	get: return settlement.waypoint_at
var reach := Reach.new()
var passage := Passage.new() ## Yeni bölge bu perdenin arkasında kurulur.
var _seen := -1 ## Sahada en son görülen haritanın tohumu: ilk görünüşü de perdeyledir.
var screen := TownScreen.new()
var journal := QuestScreen.new()
var travel_screen := TravelScreen.new()
var log_button: Button
var quest_button: Button
var near := "" ## Yakındaki: NPC kimliği, "gecit", "cikis" ya da "nesne" (görev nesnesi).
var _by_gate := false ## Konağın kapısından yürüyerek çıkıldı.
var _field_marker: Node3D
var talk_button: Button
var portal_button: Button
var _message := ""
var _message_left := 0.0

func setup(main_node: Node3D, denge: Dictionary) -> void:
	main = main_node
	reach.town = self
	reach.main = main
	passage.main = main
	add_child(passage)
	add_child(settlement)
	settlement.chest_open = func() -> bool: return screen._panel != null and screen.mode == "sandik"
	settlement.setup(main.player, denge["karo"])
	settlement.build("", _field_look())
	_field_marker = Props.waypoint(Vector3.ZERO)
	main.add_child(_field_marker)
	screen.inventory = main.inventory
	screen.stash = main.stash
	screen.prices = denge["fiyat"]
	var ui: Node = main.get_node("Ui")
	# Köşe düğmelerinin simgesi ve yeri: ui/desktop_layout.gd.
	portal_button = Kit.button(ui, "", Rect2(24, 24, 72, 72), use_portal, "Duz")
	talk_button = Kit.button(ui, "", Rect2(490, 84, 300, 78), interact, "", 24)
	quest_button = Kit.button(ui, "", Rect2(490, 172, 300, 78), func() -> void: journal.open(main.quests.offer_of(near)), "Satir", 24)
	journal.main = main
	ui.add_child(screen)
	log_button = Kit.button(ui, "", Rect2(24, 108, 72, 72), func() -> void: journal.open(""), "Duz")
	ui.add_child(journal)
	travel_screen.main = main
	ui.add_child(travel_screen)

func _field_look() -> Dictionary:
	return Theme_.of(Db.get_data(main.map_id)["gorunum"])

## Sahadaki bölgenin güvenli yeri: perdenin konağı; oraya varılmadıysa köy.
func home() -> String:
	var hub: String = Acts.act(Acts.of_map(Db, main.map_id))["konak"]
	return hub if main.hero.waypoints.has(hub) else ""

## Bulunulan yerin adı.
func place_name() -> String:
	if not inside:
		return tr(main.map_id + "_NAME") + main.road.office.suffix()
	return tr("UI_TOWN") if settlement.place == "" else tr(settlement.place + "_NAME")

func _field_nodes() -> Array:
	return [main.room, main.swarm_view, main.arsenal_view, main.ground_loot, main.skill_view, main.numbers, _field_marker, main.exit_marker, main.traps]

func _set_zone(town: bool) -> void:
	inside = town
	visible = town
	if not town:
		_seen = main.map_seed
	settlement.floor_room.process_mode = Node.PROCESS_MODE_INHERIT if town else Node.PROCESS_MODE_DISABLED
	for node: Node in _field_nodes():
		node.process_mode = Node.PROCESS_MODE_DISABLED if town else Node.PROCESS_MODE_INHERIT
		node.visible = not town
	_field_marker.visible = not town and _has_waypoint()
	_field_marker.position = main.start_at
	main.exit_marker.visible = not town and main.exit_at != Vector3.INF
	var stone: String = settlement.place if town else main.map_id
	if stone != "" and (town or _has_waypoint()) and not main.hero.waypoints.has(stone):
		main.hero.waypoints.append(stone)
	if town:
		main.hero.journey.hub = settlement.place
	var ground: Node = current_floor()
	var player: Node3D = main.player
	player.ground = ground
	player.is_blocked = ground.is_blocked
	player.solids = ground.solids
	player.half_extent = ground.grid.width * ground.tile_size * 0.5 - EDGE
	player.half_depth = ground.grid.height * ground.tile_size * 0.5 - EDGE
	player.push = Vector3.ZERO
	main.skill_view.book.clear()
	var v := FileAccess.get_file_as_string("res://version.txt").strip_edges()
	main.get_node("Ui/Label").text = "%s\nv%s · #%06d" % [place_name(), v, main.map_seed]

## Güvenli yere gir. `back`: sahaya dönünce çıkılacak yer. `where`: "" köy, MAP_011 konak.
func enter(back := Vector3.INF, where := HOME) -> void:
	return_at = back
	settlement.build(home() if where == HOME else where, _field_look())
	_set_zone(true)
	_place(Vector3.ZERO)
	entered.emit()

func leave() -> void:
	# Geçidi olmayan bölgeye (arena) yalnız kapıyla dönülür.
	if return_at == Vector3.INF and not _has_waypoint() and fallen != main.map_id and not _by_gate:
		main.load_map(FIRST_MAP)
	_by_gate = false
	settlement.build(home(), _field_look()) # Kapı açılınca hazır olsun; uzak konağın takımı bellekte kalmasın.
	_set_zone(false)
	_place(main.start_at if return_at == Vector3.INF else return_at)
	fallen = ""
	# Döner dönmez vurulma olmasın.
	main.player.health.invulnerable = 1.5

func current_floor() -> Node3D:
	return settlement.floor_room if inside else main.room

## Geçitle bir bölgeye gider. Son bölge bırakıldığı gibidir; başkası yeniden kurulur.
func travel(map: String) -> void:
	if map != "" and not Packs.open_road(map, travel.bind(map)) or main.road.office.gate(map):
		return
	if Acts.is_hub(map):
		if settlement.place == map:
			enter(Vector3.INF, map)
		else:
			passage.cross(map, enter.bind(Vector3.INF, map))
	elif reach.rebuilds(map) or _seen != main.map_seed:
		passage.cross(map, _arrive.bind(map))
	else:
		_arrive(map)

func _arrive(map: String) -> void:
	return_at = Vector3.INF
	if reach.rebuilds(map):
		main.load_map(map)
	leave()

func _has_waypoint() -> bool:
	return not Db.get_data(main.map_id).has("gecitsiz")

## Merdivenin ya da kapının götürdüğü yer; yoksa "".
func next_place() -> String:
	if inside:
		return Db.get_data(settlement.place).get("cikis", "")
	var map: Dictionary = Db.get_data(main.map_id)
	return map.get("cikis", main.road.way_on())

func descend() -> void:
	var next := next_place()
	if not inside and main.road.office.at_door():
		return
	if inside or Acts.is_hub(next):
		_by_gate = inside
		travel(next)
		main.save_game()
		return
	if Packs.open_road(next, descend):
		pass_to(next)

## Yürüyerek geçilen yeni bölge.
func pass_to(next: String) -> void:
	passage.cross(next, _walk_in.bind(next))

func _walk_in(next: String) -> void:
	main.load_map(next)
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
		travel_screen.leaving.ask(descend, not reach.at_office_door() and reach.abandons(next_place())) # Kat kapısı kendi ekranında sorar.
		return
	if near == "gecit":
		travel_screen.open()
		return
	if near == "nesne":
		main.get_node("Emanetler").use()
		return
	if near == "hikaye":
		main.traps.land.by["hikaye"].use()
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
			"gezgin":
				main.road.speak(person)
			"sozlesme": # Gece Memuru: ulaşmamış mektupların defteri ondadır.
				main.road.letters.open()
			var job:
				screen.keeper = near
				screen.open(job)

func say(text: String, time := 2.0) -> void:
	_message = text
	_message_left = time

func _process(delta: float) -> void:
	if main == null:
		return
	near = reach.find()
	quest_button.visible = inside and main.quests.offer_of(near) != ""
	quest_button.text = tr("UI_QUEST")
	for person in people:
		var id: String = person["veri"]["id"]
		if inside:
			person["dugum"].watch(main.player.position, delta)
		var mark: String = main.quests.mark_of(id)
		person["etiket"].text = (mark + " " if mark != "" else "") + tr(id + "_NAME")
	_message_left -= delta
	talk_button.visible = near != "" or _message_left > 0.0
	talk_button.text = _message if _message_left > 0.0 and near != "cikis" else reach.text()
	portal_button.disabled = not inside and main.inventory.portals <= 0
	if Input.is_action_just_pressed("portal"):
		use_portal()
	if Input.is_action_just_pressed("journal"):
		journal.open("")
	if Input.is_action_just_pressed("interact") and near != "":
		interact()
