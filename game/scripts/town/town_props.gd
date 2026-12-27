extends RefCounted
## Kasabanın görsel parçaları: geçit dairesi ve kişi etiketi.

static func disc(at: Vector3) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.top_radius = 1.0
	mesh.bottom_radius = 1.0
	mesh.height = 0.05
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = Color(0.35, 0.8, 1.0, 0.5)
	mesh.material = mat
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.position = at + Vector3(0, 0.04, 0)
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
