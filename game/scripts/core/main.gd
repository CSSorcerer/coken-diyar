extends Node3D
## Deneme sahnesi: tek çöken oda, oyuncu, takip kamerası, dokunmatik.

const InputSetup := preload("res://game/scripts/core/input_setup.gd")
const Hero := preload("res://game/scripts/core/hero.gd")
const Feedback := preload("res://game/scripts/fx/feedback.gd")
const TEST_ROOM := "ROM_001" ## T-R05'te büyük harita gelecek.

@onready var room: MultiMeshInstance3D = $Zemin
@onready var player: Node3D = $Oyuncu
@onready var camera: Camera3D = $Kamera
@onready var touch: Control = $Ui/Dokunmatik
@onready var swarm_view: Node3D = $Dusmanlar
@onready var arsenal_view: Node3D = $Silahlar
@onready var bursts: Node3D = $Patlamalar
@onready var numbers: Control = $Ui/Sayilar

var hero := Hero.new()

func _ready() -> void:
	InputSetup.ensure()
	var denge: Dictionary = Db.read_json("res://data/denge.json")
	var karo: Dictionary = denge["karo"]
	var map: Dictionary = Db.get_data("MAP_001")
	var half: float = room.build(Db.get_data(TEST_ROOM)["izgara"], karo, map["cokme_aralik"], randi())
	player.setup(Db.get_data("CHR_001"), half - 0.4)
	player.is_blocked = room.is_blocked
	room.target = player
	player.ground = room
	player.fall_ratio = denge["dusme_can_orani"]
	player.fall_invuln = denge["dusme_dokunulmazlik_sn"]
	player.health.died.connect($Ui/Son.open)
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
	numbers.camera = camera
	Feedback.connect_all(self)
	$Ui/Hud.player = player
	$Ui/Hud.hero = hero
	$Ui/Hud.swarm = swarm_view.swarm
	camera.follow(player)
	touch.player = player
	var v := FileAccess.get_file_as_string("res://version.txt").strip_edges()
	$Ui/Label.text = "%s\nv%s · %d kimlik" % [tr("MAP_001_NAME"), v, Db.count()]
	print("HAZIR v%s icerik=%d" % [v, Db.count()])

func _setup_hero(denge: Dictionary) -> void:
	var arsenal: RefCounted = arsenal_view.arsenal
	player.stats = arsenal.stats
	hero.setup(Db.get_data("CHR_001"), denge, arsenal.stats, player.health)
	swarm_view.swarm.removed.connect(func(_at: Vector3, data: Dictionary, _fell: bool) -> void:
		hero.gain(data["tecrube"]))
	$Ui/Karakter.hero = hero
	$Ui/Karakter.weapon_damage = func() -> float:
		return arsenal.stats.value("hasar", arsenal.weapon(Db.get_data("CHR_001")["silah"])["hasar"])
