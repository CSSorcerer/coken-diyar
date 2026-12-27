extends Node3D
## Yerdeki ganimet: altın ve tomar yaklaşınca alınır; eşyaya dokunulur (ya da F).

signal picked(kind: String)
signal full
signal precious ## Benzersiz ya da set eşya düştü.

const Models := preload("res://game/scripts/map/models.gd")
const ItemText := preload("res://game/scripts/items/item_text.gd")
const REACH := 4.0 ## Dokunarak alma mesafesi.
const TAP_PIXELS := 70.0

var player: Node3D
var camera: Camera3D
var inventory: RefCounted
var radius := 2.0
var drops: Array[Dictionary] = []

func drop(entry: Dictionary, at: Vector3) -> void:
	var spread := Vector3(randf_range(-0.6, 0.6), 0, randf_range(-0.6, 0.6))
	var node := Node3D.new()
	node.position = at + spread
	add_child(node)
	var tint := Color.WHITE
	var model := "MDL_016"
	match entry["tur"]:
		"iksir":
			model = "MDL_017"
			tint = Color(0.85, 0.15, 0.2) if entry["cins"] == "can" else Color(0.2, 0.35, 0.95)
		"donus":
			model = "MDL_018"
			tint = Color(0.45, 0.8, 1.0)
		"tomar":
			model = "MDL_018"
			tint = Color(0.85, 0.75, 0.55)
		"esya":
			model = "MDL_019"
			tint = ItemText.color(entry["esya"])
			var label := Label3D.new()
			label.text = ItemText.title(entry["esya"])
			label.modulate = tint
			label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
			label.no_depth_test = true
			label.font_size = 56
			label.outline_size = 16
			label.pixel_size = 0.006
			label.position.y = 0.95
			node.add_child(label)
			if entry["esya"]["nadirlik"] in ["benzersiz", "set"]:
				node.add_child(_beam(tint))
				precious.emit()
	var mesh := MeshInstance3D.new()
	mesh.mesh = Models.mesh(model)
	mesh.scale = Vector3.ONE * 1.4 # Telefonda seçilsin.
	if tint != Color.WHITE:
		var mat: StandardMaterial3D = mesh.mesh.surface_get_material(0).duplicate()
		mat.albedo_color = tint
		mesh.material_override = mat
	node.add_child(mesh)
	drops.append({"veri": entry, "node": node})

## Uzaktan görünen ışık sütunu.
func _beam(tint: Color) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.top_radius = 0.05
	mesh.bottom_radius = 0.2
	mesh.height = 6.0
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	mat.albedo_color = Color(tint, 0.55)
	mesh.material = mat
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.position.y = 3.0
	return node

func _process(_delta: float) -> void:
	if player == null:
		return
	collect_near()
	if Input.is_action_just_pressed("interact"):
		pick_nearest(2.5)

## Altın ve tomar kendiliğinden toplanır.
func collect_near() -> void:
	var i := drops.size() - 1
	while i >= 0:
		var kind: String = drops[i]["veri"]["tur"]
		var room_for: bool = kind != "iksir" or inventory.belt.size() < inventory.belt_size
		if kind != "esya" and room_for and _flat_distance(i) <= radius:
			if kind == "altin":
				inventory.gold += int(drops[i]["veri"]["miktar"])
			elif kind == "iksir":
				inventory.add_potion(drops[i]["veri"]["cins"])
			elif kind == "donus":
				inventory.portals += 1
			else:
				inventory.scrolls += 1
			_remove(i)
			picked.emit(kind)
		i -= 1

func pick(i: int) -> bool:
	if not inventory.add(drops[i]["veri"]["esya"]):
		full.emit()
		return false
	_remove(i)
	picked.emit("esya")
	return true

func nearest_item(reach: float) -> int:
	var best := -1
	for i in drops.size():
		if drops[i]["veri"]["tur"] == "esya" and _flat_distance(i) <= reach:
			if best < 0 or _flat_distance(i) < _flat_distance(best):
				best = i
	return best

func pick_nearest(reach: float) -> void:
	var best := nearest_item(reach)
	if best >= 0:
		pick(best)

## Ekranda eşyaya (ya da adına) dokunma.
func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventScreenTouch and event.pressed) or camera == null:
		return
	for i in drops.size():
		if drops[i]["veri"]["tur"] != "esya" or _flat_distance(i) > REACH:
			continue
		var at: Vector3 = drops[i]["node"].position
		for height: float in [0.2, 0.9]:
			if camera.unproject_position(at + Vector3(0, height, 0)).distance_to(event.position) <= TAP_PIXELS:
				pick(i)
				return

func _flat_distance(i: int) -> float:
	var d: Vector3 = drops[i]["node"].position - player.position
	return Vector2(d.x, d.z).length()

func _remove(i: int) -> void:
	drops[i]["node"].queue_free()
	drops.remove_at(i)

func clear() -> void:
	while not drops.is_empty():
		_remove(0)
