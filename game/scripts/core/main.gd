extends Node3D
## Deneme sahnesi: tek çöken oda, oyuncu, takip kamerası, dokunmatik.

const InputSetup := preload("res://game/scripts/core/input_setup.gd")
const TEST_ROOM := "ROM_001" ## T-D10'da 3x3 harita gelecek.

@onready var room: MultiMeshInstance3D = $Zemin
@onready var player: Node3D = $Oyuncu
@onready var camera: Camera3D = $Kamera
@onready var touch: Control = $Ui/Dokunmatik
@onready var swarm_view: Node3D = $Dusmanlar
@onready var arsenal_view: Node3D = $Silahlar

func _ready() -> void:
	InputSetup.ensure()
	var denge: Dictionary = Db.read_json("res://data/denge.json")
	var karo: Dictionary = denge["karo"]
	var waves: Array = Db.get_data(Db.get_data("MAP_001")["dalga"])["evreler"]
	var half: float = room.build(Db.get_data(TEST_ROOM)["izgara"], karo, waves, randi())
	player.setup(Db.get_data("CHR_001"), half - 0.4)
	player.is_blocked = room.is_blocked
	room.target = player
	player.ground = room
	player.fall_ratio = denge["dusme_can_orani"]
	player.fall_invuln = denge["dusme_dokunulmazlik_sn"]
	player.health.died.connect($Ui/Son.open)
	var defs := {}
	for id: String in Db.get_data("MAP_001")["dusmanlar"]:
		defs[id] = Db.get_data(id)
	swarm_view.setup(defs, denge, waves, room, player)
	var weapons := {}
	for id: String in Db.registry:
		if id.begins_with("WPN_") and Db.has_id(id):
			weapons[id] = Db.get_data(id)
	arsenal_view.setup(weapons, swarm_view.swarm, player, Db.get_data("CHR_001")["silah"])
	$Ui/Hud.player = player
	$Ui/Hud.swarm = swarm_view.swarm
	camera.follow(player)
	touch.player = player
	var v := FileAccess.get_file_as_string("res://version.txt").strip_edges()
	$Ui/Label.text = "%s\nv%s · %d kimlik" % [tr("MAP_001_NAME"), v, Db.count()]
	print("HAZIR v%s icerik=%d" % [v, Db.count()])
