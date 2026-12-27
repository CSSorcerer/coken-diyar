extends RefCounted
## Yere vuran yumuşak renkli ışık lekesi: ganimetin nadirliği, geçit taşı.

static var _mats := {}
static var _soft: GradientTexture2D

static func disc(color: Color, width: float) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	var mesh := PlaneMesh.new()
	mesh.size = Vector2.ONE * width
	node.mesh = mesh
	node.material_override = _material(color)
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.position.y = 0.06
	return node

static func _material(color: Color) -> StandardMaterial3D:
	if _soft == null:
		var fall := Gradient.new()
		fall.set_color(0, Color(1, 1, 1, 1))
		fall.set_color(1, Color(1, 1, 1, 0))
		_soft = GradientTexture2D.new()
		_soft.gradient = fall
		_soft.width = 64
		_soft.height = 64
		_soft.fill = GradientTexture2D.FILL_RADIAL
		_soft.fill_from = Vector2(0.5, 0.5)
		_soft.fill_to = Vector2(1.0, 0.5)
	if not _mats.has(color):
		var mat := StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		mat.disable_fog = true
		mat.albedo_texture = _soft
		mat.albedo_color = color
		_mats[color] = mat
	return _mats[color]
