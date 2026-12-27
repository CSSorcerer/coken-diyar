extends Node3D
## Deneme sahnesi: tek çöken oda, oyuncu, takip kamerası, dokunmatik.

const InputSetup := preload("res://game/scripts/core/input_setup.gd")
const TEST_ROOM := "ROM_001" ## T-D10'da 3x3 harita gelecek.

@onready var room: MultiMeshInstance3D = $Zemin
@onready var player: Node3D = $Oyuncu
@onready var camera: Camera3D = $Kamera
@onready var touch: Control = $Ui/Dokunmatik

func _ready() -> void:
	InputSetup.ensure()
	var karo: Dictionary = Db.read_json("res://data/denge.json")["karo"]
	var waves: Array = Db.get_data(Db.get_data("MAP_001")["dalga"])["evreler"]
	var half: float = room.build(Db.get_data(TEST_ROOM)["izgara"], karo, waves, randi())
	player.setup(Db.get_data("CHR_001"), half - 0.4)
	player.is_blocked = room.is_blocked
	room.target = player
	camera.follow(player)
	touch.player = player
	var v := FileAccess.get_file_as_string("res://version.txt").strip_edges()
	$Ui/Label.text = "%s\nv%s · %d kimlik" % [tr("MAP_001_NAME"), v, Db.count()]
	print("HAZIR v%s icerik=%d" % [v, Db.count()])
