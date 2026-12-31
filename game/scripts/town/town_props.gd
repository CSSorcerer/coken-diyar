extends RefCounted
## Kasabanın görsel parçaları: geçit taşı ve kişi etiketi.

const Models := preload("res://game/scripts/map/models.gd")
const Legible := preload("res://game/scripts/ui/legible.gd")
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
	Legible.plate(label)
	label.position.y = height
	return label

## Sönük fener: aynı parça, camı kararmış, boyası ışımaz.
static func unlit(lamp: MeshInstance3D, part: String) -> void:
	lamp.mesh = Models.mesh(part)
	for s in lamp.mesh.get_surface_count():
		var mat: Material = lamp.mesh.surface_get_material(s).duplicate()
		if mat is ShaderMaterial:
			mat.set_shader_parameter("nur", 0.0)
		else:
			mat.albedo_color = Color(0.05, 0.05, 0.08)
		lamp.set_surface_override_material(s, mat)
