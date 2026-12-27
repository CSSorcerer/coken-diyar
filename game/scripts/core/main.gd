extends Node3D
## İskelet sahne. T-D04'te oyuncu sahnesiyle değiştirilir.

func _ready() -> void:
	var v := FileAccess.get_file_as_string("res://version.txt").strip_edges()
	$Ui/Label.text = "%s\nv%s · %d kimlik" % [tr("MAP_001_NAME"), v, Db.count()]
	print("HAZIR v%s icerik=%d" % [v, Db.count()])

func _process(delta: float) -> void:
	$Karo.rotate_y(delta)
