extends Node3D
## Boyanmış bölge (GDD 08): çeşitli kırık karolar, uzak katmanlar, sis, huzme, ot, toz.

const Models := preload("res://game/scripts/map/models.gd")
const KIT := "MDL_024:"
const KINDS := 16
const Grass := preload("res://game/scripts/map/grass.gd")

var room: Node3D
var rng := RandomNumberGenerator.new()
var noise := NoiseTexture2D.new()
var _tiles: Array[MultiMesh] = []
var _where := {} ## Karo -> [takım, sıra].
var _props := {} ## Karo -> süsler.
var _dim := CanvasLayer.new()
var _sky: MeshInstance3D
var _grass: ShaderMaterial
var _air: Array[Node3D] = [] ## Kamerayı izleyen hava katmanları.

func setup(owner_room: Node3D) -> void:
	room = owner_room
	rng.seed = 11
	var source := FastNoiseLite.new()
	source.frequency = 0.012
	source.fractal_octaves = 4
	noise.width = 256
	noise.height = 256
	noise.seamless = true
	noise.generate_mipmaps = true
	noise.noise = source
	_build_tiles()
	_build_far()
	_build_air()
	_build_vignette()

## Bakış ortada toplansın diye kenarlar koyulaşır; arayüzün altında kalır.
func _build_vignette() -> void:
	var fall := Gradient.new()
	fall.set_color(0, Color(0.0, 0.01, 0.03, 0.0))
	fall.set_color(1, Color(0.0, 0.01, 0.03, 0.8))
	fall.set_offset(0, 0.45)
	var tex := GradientTexture2D.new()
	tex.gradient = fall
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(1.08, 0.5)
	var rect := TextureRect.new()
	rect.texture = tex
	rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_dim.layer = 0
	_dim.add_child(rect)
	add_child(_dim)
	visibility_changed.connect(func() -> void: _dim.visible = is_visible_in_tree())

func _layer(part: String, count: int) -> MultiMesh:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = Models.mesh(KIT + part)
	mm.instance_count = count
	var node := MultiMeshInstance3D.new()
	node.multimesh = mm
	add_child(node)
	return mm

func _kind(x: int, y: int) -> int:
	return posmod(y, 4) * 4 + posmod(x, 4)

func _build_tiles() -> void:
	var grid: RefCounted = room.grid
	var counts := PackedInt32Array()
	counts.resize(KINDS)
	for i: int in grid.state.size():
		var kind := _kind(i % grid.width, i / grid.width)
		_where[i] = [kind, counts[kind]]
		counts[kind] += 1
	for kind in KINDS:
		_tiles.append(_layer("zemin_%d" % kind, counts[kind]))

func draw(i: int, pos: Vector3, shown: bool, heat: float) -> void:
	var at: Array = _where[i]
	_tiles[at[0]].set_instance_transform(at[1], Transform3D(Basis.from_scale(Vector3.ONE if shown else Vector3.ZERO), pos))
	_tiles[at[0]].set_instance_color(at[1], Color(1, 1, 1, 1.0 - heat))
	_place(i, pos, shown)

## Oyun alanının çevresinde, aşağıda ve arkada kopuk adalar ve kuleler.
func _build_far() -> void:
	var spots: Array[Vector3] = []
	for n in 46:
		var a := rng.randf() * TAU
		var far := rng.randf_range(1.05, 1.9)
		var at := Vector3(cos(a) * far * room.grid.width, 0, sin(a) * far * room.grid.height)
		at.y = -1.2 - (far - 1.0) * 7.0 - rng.randf() * 2.0
		spots.append(at)
	var used := {}
	for n in spots.size():
		var kind := n % 5
		used[kind] = used.get(kind, []) + [Transform3D(Basis(Vector3.UP, rng.randf() * TAU) * Basis.from_euler(Vector3(rng.randf_range(-0.1, 0.1), 0, rng.randf_range(-0.1, 0.1))), spots[n])]
	for kind: int in used:
		_fill("zemin_%d" % (kind * 3), used[kind])
	var broken: Array = []
	for n in range(0, spots.size(), 4):
		broken.append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU), spots[n]))
	_fill("sutun_kirik", broken)
	for n in 3:
		var towers: Array = []
		for k in 5:
			var x := -34.0 + k * 17.0 + n * 6.0 + rng.randf_range(-3, 3)
			towers.append(Transform3D(Basis(Vector3.UP, rng.randf()) * Basis.from_euler(Vector3(0, 0, rng.randf_range(-0.06, 0.06))), Vector3(x, -19.0 - n * 2.0, -22.0 - n * 7.0 - rng.randf() * 4.0)))
		_fill("kule_%d" % n, towers)

func _fill(part: String, places: Array) -> void:
	var mm := _layer(part, places.size())
	for n in places.size():
		mm.set_instance_transform(n, places[n])
		mm.set_instance_color(n, Color.WHITE)

func _shader(path: String, values := {}) -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = load("res://game/shaders/%s.gdshader" % path)
	mat.set_shader_parameter("gurultu", noise)
	for key: String in values:
		mat.set_shader_parameter(key, values[key])
	return mat

func _quad(size: Vector2, mat: Material) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	var mesh := QuadMesh.new()
	mesh.size = size
	node.mesh = mesh
	node.material_override = mat
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(node)
	return node

func _build_air() -> void:
	_sky = _quad(Vector2(200, 112), _shader("gok"))
	for layer: Array in [[-5.5, 0.55, 0.022], [-2.2, 0.34, 0.035], [0.35, 0.13, 0.06]]:
		var fog := _quad(Vector2(110, 90), _shader("sis", {"guc": layer[1], "olcek": layer[2]}))
		fog.rotation.x = -PI / 2
		fog.position.y = layer[0]
	for n in 5:
		var ray := _quad(Vector2(rng.randf_range(2.0, 4.5), 20), _shader("huzme", {"guc": rng.randf_range(0.10, 0.2)}))
		ray.position = Vector3(-11.0 + n * 5.4, 6.5, -7.0 + rng.randf_range(-3, 5))
		ray.rotation_degrees = Vector3(-30, 0, -32)
	_air.append(_motes(46, 0.035, Color(0.7, 0.85, 1.0, 0.5), 0.12))
	_air.append(_motes(16, 0.05, Color(1.0, 0.62, 0.25, 0.9), 0.45))

## Süzülen toz ve kül: kahramanın çevresinde kalır.
func _motes(amount: int, size: float, color: Color, speed: float) -> CPUParticles3D:
	var dust := CPUParticles3D.new()
	var mesh := QuadMesh.new()
	mesh.size = Vector2(size, size)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	mat.vertex_color_use_as_albedo = true
	mat.albedo_color = color
	mesh.material = mat
	dust.mesh = mesh
	dust.amount = amount
	dust.lifetime = 7.0
	dust.preprocess = 7.0
	dust.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	dust.emission_box_extents = Vector3(12, 3, 9)
	dust.direction = Vector3(1, 0.5, 0.2)
	dust.spread = 60.0
	dust.gravity = Vector3.ZERO
	dust.initial_velocity_min = speed * 0.5
	dust.initial_velocity_max = speed
	var fade := Gradient.new()
	fade.set_color(0, Color(1, 1, 1, 0))
	fade.set_color(1, Color(1, 1, 1, 0))
	fade.add_point(0.4, Color.WHITE)
	dust.color_ramp = fade
	add_child(dust)
	return dust

## Süsleri yerleştirir: [parça, x, z, dönüş derecesi, ölçek?]. Aynı parçalar tek çizimdir; karosuyla birlikte düşer.
func furnish(list: Array) -> void:
	var counts := {}
	for entry: Array in list:
		counts[entry[0]] = counts.get(entry[0], 0) + 1
	var layers := {}
	for part: String in counts:
		layers[part] = _layer(part, counts[part])
		counts[part] = 0
	for entry: Array in list:
		var at := Vector3(entry[1], 0, entry[2])
		var tile: int = room.tile_at(at)
		var basis := Basis(Vector3.UP, deg_to_rad(entry[3])).scaled(Vector3.ONE * (entry[4] if entry.size() > 4 else 1.0))
		var part: String = entry[0]
		var prop := {"mm": layers[part], "sira": counts[part], "durus": basis, "kayma": at - room.tile_center(tile)}
		counts[part] += 1
		if part == "fener":
			prop["isik"] = Node3D.new()
			prop["isik"].set_meta("boyali", true)
			prop["isik"].basis = basis
			add_child(prop["isik"])
			_halo(prop["isik"])
			room.decor.lanterns.append(prop["isik"])
		_props[tile] = _props.get(tile, []) + [prop]
		(layers[part] as MultiMesh).set_instance_color(prop["sira"], Color.WHITE)
		_place(tile, room.tile_center(tile), true)
	_grass = _shader("ot")
	add_child(Grass.build(room, _grass, rng))

## Fenerin çevresindeki sıcak hale.
func _halo(lamp: Node3D) -> void:
	var quad := _quad(Vector2(3.4, 3.4), _shader("hale"))
	remove_child(quad)
	lamp.add_child(quad)
	quad.position = Vector3(0.62, 2.14, 0)

func _place(tile: int, floor_at: Vector3, shown: bool) -> void:
	for prop: Dictionary in _props.get(tile, []):
		var basis: Basis = prop["durus"] if shown else Basis.from_scale(Vector3.ZERO)
		(prop["mm"] as MultiMesh).set_instance_transform(prop["sira"], Transform3D(basis, floor_at + prop["kayma"]))
		if prop.has("isik"):
			prop["isik"].position = floor_at + prop["kayma"]
			prop["isik"].visible = shown

func _process(_delta: float) -> void:
	var camera := get_viewport().get_camera_3d()
	if camera == null or room.target == null:
		return
	_sky.global_transform = camera.global_transform.translated_local(Vector3(0, 0, -95))
	(_sky.material_override as ShaderMaterial).set_shader_parameter("kayma", Vector2(camera.position.x, camera.position.z))
	if _grass:
		_grass.set_shader_parameter("kahraman", room.target.position)
	for node in _air:
		node.position = room.target.position + Vector3(0, 2.2, -1)
