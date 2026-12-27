extends Node3D
## Deneme sahnesi: düz zemin, oyuncu, takip kamerası, dokunmatik.

const InputSetup := preload("res://game/scripts/core/input_setup.gd")

@onready var floor_tiles: MultiMeshInstance3D = $Zemin
@onready var player: Node3D = $Oyuncu
@onready var camera: Camera3D = $Kamera
@onready var touch: Control = $Ui/Dokunmatik

func _ready() -> void:
	InputSetup.ensure()
	var half: float = floor_tiles.build(Db.read_json("res://data/denge.json")["karo"]["boyut_m"])
	player.setup(Db.get_data("CHR_001"), half - 0.4)
	camera.follow(player)
	touch.player = player
	var v := FileAccess.get_file_as_string("res://version.txt").strip_edges()
	$Ui/Label.text = "%s\nv%s · %d kimlik" % [tr("MAP_001_NAME"), v, Db.count()]
	print("HAZIR v%s icerik=%d" % [v, Db.count()])
