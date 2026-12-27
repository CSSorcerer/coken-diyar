extends RefCounted
## Kasabanın görsel parçaları: geçit taşı ve kişi etiketi.

const Models := preload("res://game/scripts/map/models.gd")
const Glow := preload("res://game/scripts/fx/glow.gd")

## Oyulmuş geçit taşı; oyuklarından mavi ışık sızar.
static func waypoint(at: Vector3) -> Node3D:
	var node := Models.build("MDL_035", ["gecit_tasi"])
	node.add_child(Glow.disc(Color(0.2, 0.6, 1.0, 0.55), 4.0))
	node.position = at
	return node

static func name_label(text: String, height: float) -> Label3D:
	var label := Label3D.new()
	label.text = text
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.no_depth_test = true
	label.font_size = 56
	label.outline_size = 16
	label.pixel_size = 0.007
	label.position.y = height
	return label
