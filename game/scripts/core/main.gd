extends Node3D
## Deneme sahnesi: 3x3 odalık harita, oyuncu, takip kamerası, dokunmatik.

const InputSetup := preload("res://game/scripts/core/input_setup.gd")
const Loot := preload("res://game/scripts/items/loot.gd")
const Inventory := preload("res://game/scripts/items/inventory.gd")
const Save := preload("res://game/scripts/core/save.gd")
const Town := preload("res://game/scripts/town/town.gd")
const Quests := preload("res://game/scripts/quests/quests.gd")
const Hero := preload("res://game/scripts/core/hero.gd")
const Feedback := preload("res://game/scripts/fx/feedback.gd")
const MapBuilder := preload("res://game/scripts/map/map_builder.gd")

@onready var room: MultiMeshInstance3D = $Zemin
@onready var player: Node3D = $Oyuncu
@onready var camera: Camera3D = $Kamera
@onready var touch: Control = $Ui/Dokunmatik
@onready var swarm_view: Node3D = $Dusmanlar
@onready var arsenal_view: Node3D = $Silahlar
@onready var bursts: Node3D = $Patlamalar
@onready var numbers: Control = $Ui/Sayilar

var hero := Hero.new()
var map_seed := 0
var potion_rules := {}
var loot := Loot.new()
var inventory := Inventory.new()
var stash := Inventory.new()
var town := Town.new()
var quests := Quests.new()
@onready var skill_view: Node3D = $Yetenekler
@onready var ground_loot: Node3D = $Ganimet

func _ready() -> void:
	add_to_group("kayit")
	InputSetup.ensure()
	var denge: Dictionary = Db.read_json("res://data/denge.json")
	var karo: Dictionary = denge["karo"]
	var map: Dictionary = Db.get_data("MAP_001")
	map_seed = randi() % 1000000
	var rooms := {}
	for id: String in map["odalar"]:
		rooms[id] = Db.get_data(id)["izgara"]
	var rows: Array = MapBuilder.build(map, rooms, map_seed)
	var collapse_every: float = map["cokme_aralik"] if map["coken"] else 0.0
	var half: float = room.build(rows, karo, collapse_every, map_seed + 1)
	room.decorate(0.07, map_seed + 2)
	player.setup(Db.get_data("CHR_001"), half - 0.4)
	player.is_blocked = room.is_blocked
	room.target = player
	player.ground = room
	player.fall_ratio = denge["dusme_can_orani"]
	player.fall_invuln = denge["dusme_dokunulmazlik_sn"]
	var defs := {}
	for id: String in map["dusmanlar"]:
		defs[id] = Db.get_data(id)
	swarm_view.setup(defs, denge, room, player)
	swarm_view.swarm.populate(map["obek"], map["dusmanlar"], player.position)
	var weapons := {}
	for id: String in Db.registry:
		if id.begins_with("WPN_") and Db.has_id(id):
			weapons[id] = Db.get_data(id)
	arsenal_view.setup(weapons, swarm_view.swarm, player, Db.get_data("CHR_001")["silah"])
	_setup_hero(denge)
	_setup_loot(denge)
	_setup_skills()
	_setup_belt_and_save(denge)
	add_child(town)
	_setup_quests()
	town.setup(self, denge)
	numbers.camera = camera
	Feedback.connect_all(self)
	$Ui/Hud.player = player
	$Ui/Hud.hero = hero
	$Ui/Hud.swarm = swarm_view.swarm
	camera.follow(player)
	touch.player = player
	var v := FileAccess.get_file_as_string("res://version.txt").strip_edges()
	town.enter()
	print("HAZIR v%s icerik=%d" % [v, Db.count()])

func _setup_hero(denge: Dictionary) -> void:
	var arsenal: RefCounted = arsenal_view.arsenal
	player.stats = arsenal.stats
	hero.setup(Db.get_data("CHR_001"), denge, arsenal.stats, player.health)
	swarm_view.swarm.removed.connect(func(_at: Vector3, data: Dictionary, _fell: bool) -> void:
		hero.gain(data["tecrube"]))
	$Ui/Karakter.hero = hero
	$Ui/Karakter.weapon_damage = func() -> float:
		return arsenal.damage(arsenal.weapon(Db.get_data("CHR_001")["silah"]))

func _setup_loot(denge: Dictionary) -> void:
	for id: String in Db.registry:
		if id.begins_with("ITM_") and Db.has_id(id):
			loot.items[id] = Db.get_data(id)
		elif id.begins_with("AFX_") and Db.has_id(id):
			loot.affixes[id] = Db.get_data(id)
	loot.rules = denge["ganimet"]
	loot.rng.randomize()
	inventory.items = loot.items
	inventory.affixes = loot.affixes
	inventory.scrolls = loot.rules["baslangic_tomari"]
	inventory.portals = denge["fiyat"]["donus_baslangic"]
	loot.rules["donus_sans"] = denge["fiyat"]["donus_sans"]
	stash.items = loot.items
	stash.affixes = loot.affixes
	stash.height = 8
	ground_loot.player = player
	ground_loot.camera = camera
	ground_loot.inventory = inventory
	ground_loot.radius = Db.get_data("CHR_001")["toplama_yaricap"]
	# Kuşanılan değişince güç yeniden hesaplanır.
	inventory.changed.connect(func() -> void:
		player.stats.gear = inventory.totals()
		ground_loot.radius = player.stats.value("toplama", Db.get_data("CHR_001")["toplama_yaricap"])
		hero.refresh())
	swarm_view.swarm.removed.connect(func(at: Vector3, data: Dictionary, fell: bool) -> void:
		var where: Vector3 = room.nearest_safe(at) if fell else at
		for entry in loot.drops(data, player.stats.total("sans")):
			ground_loot.drop(entry, where))
	$Ui/Envanter.inventory = inventory
	$Ui/Envanter.on_drop = func(item: Dictionary) -> void:
		ground_loot.drop({"tur": "esya", "esya": item}, player.position)

func _setup_skills() -> void:
	var book: RefCounted = skill_view.book
	for id: String in Db.registry:
		if id.begins_with("SKL_") and Db.has_id(id) and Db.registry[id]["status"] == "active":
			book.skills[id] = Db.get_data(id)
	book.hero = hero
	book.vitals = player.health
	book.stats = player.stats
	book.swarm = swarm_view.swarm
	book.room = room
	skill_view.player = player
	touch.book = book
	$Ui/Agac.book = book

func _setup_belt_and_save(denge: Dictionary) -> void:
	var potion: Dictionary = denge["iksir"]
	inventory.belt_size = potion["kemer"]
	loot.rules["iksir_sans"] = potion["sans"]
	potion_rules = potion
	touch.inventory = inventory
	var data := Save.read()
	if data.is_empty():
		for n in int(potion["baslangic"]):
			inventory.add_potion("can")
	else:
		Save.apply(data, hero, inventory, skill_view.book, stash)
	player.health.died.connect(func() -> void:
		inventory.gold -= int(inventory.gold * float(denge["olum_altin_kaybi"]))
		save_game()
		$Ui/Son.open())
	hero.leveled.connect(save_game)
	var timer := Timer.new()
	timer.wait_time = 10.0
	timer.autostart = true
	timer.timeout.connect(save_game)
	add_child(timer)

func save_game() -> void:
	var v := FileAccess.get_file_as_string("res://version.txt").strip_edges()
	Save.write(Save.snapshot(hero, inventory, skill_view.book, v, stash, quests.state))

## Uygulama arkaya atılınca ya da kapanınca kaydet.
func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_WM_CLOSE_REQUEST:
		if is_node_ready():
			save_game()

func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("potion_hp"):
		inventory.drink("can", player.health, potion_rules["can"])
	if Input.is_action_just_pressed("potion_mp"):
		inventory.drink("mana", player.health, potion_rules["mana"])

func _setup_quests() -> void:
	for id: String in Db.registry:
		if id.begins_with("QST_") and Db.has_id(id):
			quests.defs[id] = Db.get_data(id)
	quests.restore(Save.read().get("kahraman", {}).get("gorevler", {}))
	swarm_view.swarm.removed.connect(func(_at: Vector3, data: Dictionary, _fell: bool) -> void:
		quests.on_kill(data["id"], data.get("sampiyon", false)))
