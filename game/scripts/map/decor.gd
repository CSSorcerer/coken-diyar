extends Node3D
## Karo üstü süsler. Karosuyla birlikte sarsılır ve düşer; yolu kesmez.

const Models := preload("res://game/scripts/map/models.gd")
const SCATTER := ["MDL_009", "MDL_009", "MDL_010", "MDL_011"]

var lanterns: Array[Node3D] = []
var _placed := {} ## karo -> {"node": Node3D, "offset": Vector3}

func place(tile: int, model: String, at: Vector3, offset: Vector3, turn: float) -> void:
	if _placed.has(tile):
		return
	var node := MeshInstance3D.new()
	node.mesh = Models.mesh(model)
	node.position = at + offset
	node.rotation.y = turn
	add_child(node)
	if model == "MDL_008":
		lanterns.append(node)
	_placed[tile] = {"node": node, "offset": offset}

## Sağlam karoların `ratio` kadarına, kenara yakın süs koyar.
func scatter(tiles: Array[int], centers: Array[Vector3], ratio: float, seed_value: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	for n in tiles.size():
		if rng.randf() >= ratio:
			continue
		var corner := Vector3(0.55 if rng.randf() < 0.5 else -0.55, 0, 0.55 if rng.randf() < 0.5 else -0.55)
		var model: String = "MDL_008" if rng.randf() < 0.12 else SCATTER[rng.randi_range(0, SCATTER.size() - 1)]
		place(tiles[n], model, centers[n], corner, rng.randf_range(-0.4, 0.4))

func follow(tile: int, floor_at: Vector3, shown: bool) -> void:
	if _placed.has(tile):
		var entry: Dictionary = _placed[tile]
		entry["node"].position = floor_at + entry["offset"]
		entry["node"].visible = shown

func count() -> int:
	return _placed.size()
