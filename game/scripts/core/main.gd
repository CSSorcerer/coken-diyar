extends Node3D
## Oyun sahnesi: bölge kurma, kahraman, ganimet, yetenek, kayıt bağlantıları.

const InputSetup := preload("res://game/scripts/core/input_setup.gd")
const Loot := preload("res://game/scripts/items/loot.gd")
const Inventory := preload("res://game/scripts/items/inventory.gd")
const Save := preload("res://game/scripts/core/save.gd")
const Town := preload("res://game/scripts/town/town.gd")
const Quests := preload("res://game/scripts/quests/quests.gd")
const Atmosphere := preload("res://game/scripts/fx/atmosphere.gd")
const SaveNotice := preload("res://game/scripts/ui/save_notice.gd")
const Menu := preload("res://game/scripts/ui/menu.gd")
const Pad := preload("res://game/scripts/ui/pad.gd")
const MouseControl := preload("res://game/scripts/player/mouse_control.gd")
const DesktopLayout := preload("res://game/scripts/ui/desktop_layout.gd")
const Traps := preload("res://game/scripts/map/traps.gd")
const Automap := preload("res://game/scripts/ui/automap.gd")
const Hero := preload("res://game/scripts/core/hero.gd")
const Feedback := preload("res://game/scripts/fx/feedback.gd")
const GearLinks := preload("res://game/scripts/items/gear_links.gd")
const SoundEvents := preload("res://game/scripts/fx/sound_events.gd")
const Models := preload("res://game/scripts/map/models.gd")
const Furnisher := preload("res://game/scripts/map/furnisher.gd")
const Acts := preload("res://game/scripts/core/acts.gd")
const Road := preload("res://game/scripts/core/road.gd")
const MapBuilder := preload("res://game/scripts/map/map_builder.gd")

@onready var room: Node3D = $Zemin
@onready var player: Node3D = $Oyuncu
@onready var camera: Camera3D = $Kamera
@onready var touch: Control = $Ui/Dokunmatik
@onready var swarm_view: Node3D = $Dusmanlar
@onready var arsenal_view: Node3D = $Silahlar
@onready var numbers: Control = $Ui/Sayilar

var hero := Hero.new()
var class_id := Save.active_class() ## Seçili kahramanın sınıfı.
var map_seed := 0
var mouse := MouseControl.new()
var map_id := ""
var start_at := Vector3.ZERO
var exit_at := Vector3.INF ## Sonraki bölgenin merdiveni; yoksa INF.
var exit_marker: Node3D
var karo := {}
var menu := Menu.new()
var traps := Traps.new()
var potion_rules := {}
var loot := Loot.new()
var inventory := Inventory.new()
var stash := Inventory.new()
var town := Town.new()
var quests := Quests.new()
var road := Road.new()
@onready var skill_view: Node3D = $Yetenekler
@onready var ground_loot: Node3D = $Ganimet

func _ready() -> void:
	add_to_group("kayit")
	Hero.Difficulty.now = Hero.World.wake(Save)
	SaveNotice.start(self)
	InputSetup.ensure()
	var denge: Dictionary = Db.read_json("res://data/denge.json")
	karo = denge["karo"]
	player.setup(Db.get_data(class_id), 10.0)
	player.fall_ratio = denge["dusme_can_orani"]
	player.fall_invuln = denge["dusme_dokunulmazlik_sn"]
	room.target = player
	var defs: Dictionary = Db.all("ENM_")
	defs.merge(Hero.Difficulty.quicken(Db.all("BOS_")))
	swarm_view.setup(defs, denge, room, player)
	exit_marker = Models.build("MDL_036", ["merdiven"])
	add_child(exit_marker)
	traps.defs = Db.all("TRP_")
	traps.room = room
	traps.player = player
	traps.swarm = swarm_view.swarm
	add_child(traps)
	load_map(Town.FIRST_MAP)
	arsenal_view.setup(Db.all("WPN_"), swarm_view.swarm, player, Db.get_data(class_id)["silah"])
	_setup_hero(denge)
	_setup_loot(denge)
	_setup_skills()
	_setup_belt_and_save(denge)
	add_child(town)
	add_child(road)
	road.setup(self) # Görevler, perde ekranları, sözler.
	town.setup(self, denge)
	var atmosphere := Atmosphere.new()
	add_child(atmosphere)
	atmosphere.setup(self)
	add_child(mouse)
	mouse.setup(self)
	$Ui.add_child(menu)
	var automap := Automap.new()
	$Ui.add_child(automap)
	$Ui.move_child(automap, $Ui/Hud.get_index())
	automap.setup(self)
	var layout := DesktopLayout.new()
	$Ui.add_child(layout)
	# Açılan ekranların altında kalsın.
	$Ui.move_child(layout, $Ui/Hud.get_index() + 1)
	layout.setup(self, [$Ui/Karakter.open_button, $Ui/Envanter.open_button, $Ui/Agac.open_button], [town.portal_button, town.log_button, menu.open_button, automap.open_button])
	var pad := Pad.new()
	$Ui.add_child(pad)
	pad.setup(self)
	numbers.camera = camera
	SoundEvents.hook(self, Audio) # Feedback'den önce: eski çağrıları susturur.
	Feedback.connect_all(self)
	GearLinks.connect_all(self, denge)
	$Ui/Hud.player = player
	$Ui/Hud.hero = hero
	$Ui/Hud.main = self
	$Ui/Hud.swarm = swarm_view.swarm
	touch.player = player
	var v := FileAccess.get_file_as_string("res://version.txt").strip_edges()
	town.enter()
	print("HAZIR v%s icerik=%d" % [v, Db.count()])

## Bölgeyi sıfırdan kurar: karolar, süs, canavarlar, merdiven.
func load_map(id: String) -> void:
	map_id = id
	var map: Dictionary = road.office.plan(Db.get_data(id))
	map_seed = randi() % 1000000
	var rows: Array = map.get("izgara", [])
	if rows.is_empty():
		var rooms := {}
		for room_id: String in map["odalar"]:
			rooms[room_id] = Db.get_data(room_id)["izgara"]
		rows = MapBuilder.build(map, rooms, map_seed)
	room.build(rows, karo, map["cokme_aralik"] if map["coken"] else 0.0, map_seed + 1, map["gorunum"])
	var start: Array = map.get("baslangic", [0, 0])
	start_at = room.nearest_safe(Vector3(start[0], 0, start[1])) if map.has("baslangic") else Vector3.ZERO
	room.protect(start_at)
	exit_at = room.farthest(start_at) if Acts.leads(Db, map) != "" else Vector3.INF
	exit_marker.visible = exit_at != Vector3.INF
	if exit_marker.visible:
		room.protect(exit_at)
		exit_marker.position = exit_at
	traps.build(rows, Acts.living(Db, map, "tuzaklar"), map_seed + 3)
	traps.land.build(self, map, rows, map_seed + 4) # Bölge mekaniği (map/mechanics/).
	var last: int = -1 if exit_at == Vector3.INF else room.tile_at(exit_at)
	room.painted.furnish(Furnisher.run(rows, room.grid, room.tile_size, Acts.style(room.painted.theme), map_seed + 2, room.tile_at(start_at), last))
	var swarm: RefCounted = swarm_view.swarm
	swarm_view.clear()
	Hero.Difficulty.enter(self, map)
	swarm.tough = map.get("dayanim", 1.0)
	loot.level = Loot.level_of(map)
	if map.has("obek"):
		swarm.populate(map["obek"], Acts.living(Db, map, "dusmanlar"), start_at)
	if map.has("boss") and map.has("izgara"): # Arena
		var boss := Acts.boss_of(Db, map)
		swarm.spawn(boss, Vector3(0, 0, -4), 0.0, 0)
		swarm.title[0] = tr(boss + "_NAME")
	ground_loot.clear()
	arsenal_view.arsenal.shots.clear()
	skill_view.book.clear()

func _setup_hero(denge: Dictionary) -> void:
	var arsenal: RefCounted = arsenal_view.arsenal
	player.stats = arsenal.stats
	hero.setup(Db.get_data(class_id), denge, arsenal.stats, player.health)
	swarm_view.swarm.removed.connect(func(_at: Vector3, data: Dictionary, _fell: bool) -> void:
		hero.gain(data["tecrube"]))
	$Ui/Karakter.hero = hero
	$Ui/Karakter.weapon_damage = func() -> float:
		var weapon: Dictionary = arsenal.weapon(arsenal.levels.keys()[0])
		return arsenal.damage(weapon) * float(weapon.get("pay", 1.0)) # Bir darbenin hasarı.

func _setup_loot(denge: Dictionary) -> void:
	loot.items = Db.all("ITM_")
	loot.class_id = class_id
	loot.affixes = Db.all("AFX_")
	inventory.sets = Db.all("SET_")
	loot.rules = denge["ganimet"]
	loot.rng.randomize()
	inventory.items = loot.items
	inventory.affixes = loot.affixes
	inventory.scrolls = loot.rules["baslangic_tomari"]
	inventory.portals = denge["fiyat"]["donus_baslangic"]
	loot.rules["donus_sans"] = denge["fiyat"]["donus_sans"]
	stash.items = loot.items
	stash.affixes = loot.affixes
	stash.sets = inventory.sets
	ground_loot.player = player
	ground_loot.camera = camera
	ground_loot.inventory = inventory
	ground_loot.radius = Db.get_data(class_id)["toplama_yaricap"]
	# Kuşanılan değişince güç yeniden hesaplanır; sınıf silahı saldırı türünü de değiştirir.
	inventory.class_id = class_id
	inventory.changed.connect(func() -> void:
		arsenal_view.arsenal.wield(Inventory.ClassGear.weapon_id(inventory, Db.get_data(class_id)["silah"]))
		player.stats.gear = inventory.totals()
		ground_loot.radius = player.stats.value("toplama", Db.get_data(class_id)["toplama_yaricap"])
		hero.refresh())
	swarm_view.swarm.removed.connect(func(at: Vector3, data: Dictionary, fell: bool) -> void:
		at += Vector3(0, 0, float(data.get("ganimet_m", 0.0))) # Oturan evin altında kalmasın.
		var where: Vector3 = room.nearest_safe(at) if fell or not room.is_walkable(at) else at
		if data.has("evre_esikleri"): # Arenada geçit yok: boss her zaman dönüş tomarı bırakır.
			ground_loot.drop({"tur": "donus"}, where)
		for entry in loot.drops(data, player.stats.total("sans")):
			ground_loot.drop(entry, where))
	$Ui/Envanter.inventory = inventory
	$Ui/Envanter.on_drop = func(item: Dictionary) -> void:
		ground_loot.drop({"tur": "esya", "esya": item, "atildi": true}, player.position)

func _setup_skills() -> void:
	var book: RefCounted = skill_view.book
	for id: String in Db.registry:
		if id.begins_with("SKL_") and Db.has_id(id) and Db.registry[id]["status"] == "active" and Db.get_data(id).get("sinif", "CHR_001") == class_id:
			book.skills[id] = Db.get_data(id)
	book.hero = hero
	book.vitals = player.health
	book.stats = player.stats
	book.swarm = swarm_view.swarm
	book.room = room
	skill_view.player = player
	touch.book = book
	$Ui/Agac.book = book
	$Ui/Agac.purse = inventory
	$Ui/Agac.in_town = func() -> bool: return town.inside

func _setup_belt_and_save(denge: Dictionary) -> void:
	var potion: Dictionary = denge["iksir"]
	inventory.belt_size = potion["kemer"]
	loot.rules["iksir_sans"] = potion["sans"]
	potion_rules = potion
	touch.inventory = inventory
	var data := Save.read()
	if data.is_empty():
		Inventory.ClassGear.start(inventory, Db.get_data(class_id).get("baslangic", {"iksir": {"can": potion["baslangic"]}}))
	else:
		var whole: Variant = Save.apply(data, hero, inventory, skill_view.book, stash)
		if whole != true: # Yarım kurulan kahraman dosyanın üstüne yazılmadan dosya saklanır, ortak sandık yine açılır.
			Save.hold = Save.hold or not Save.Roster.keep_partial(Save.PATH)
			Save.fill_stash(stash, Save.Roster.open(Save.PATH))
	hero.leveled.connect(save_game)
	var timer := Timer.new()
	timer.wait_time = 10.0
	timer.autostart = true
	timer.timeout.connect(save_game)
	add_child(timer)

func save_game() -> void:
	Save.write(Save.snapshot(hero, inventory, skill_view.book, FileAccess.get_file_as_string("res://version.txt").strip_edges(), stash, quests.state))

## Uygulama arkaya atılınca ya da kapanınca kaydet.
func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_WM_CLOSE_REQUEST:
		if is_node_ready():
			save_game()

func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("potion_hp"):
		inventory.drink("can", player.health, potion_rules["can"])
	if Input.is_action_just_pressed("potion_mp"):
		inventory.drink("mana", player.health, potion_rules["mana"])
