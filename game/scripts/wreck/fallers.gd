extends RefCounted
## Üstten düşen büyük parçalar: gölge uyarısı, düşüş, tek seferlik hasar (GDD 15). Kural burada, görüntü ruin.gd'de.

const TileGrid := preload("res://game/scripts/map/tile_grid.gd")
const HEIGHT := 15.0 ## Ekranın üstünden gelir.

signal warned(piece: Dictionary)
signal released(piece: Dictionary) ## Düşmeye başladı.
signal landed(piece: Dictionary)
signal lost(piece: Dictionary) ## Altındaki karo gitmiş: boşluğa düştü.

var cfg: Dictionary
var invuln := 0.6
var room: Node3D
var player: Node3D
var swarm: RefCounted
var rng := RandomNumberGenerator.new()
var list: Array[Dictionary] = []
var busy := Callable() ## Konum -> bool: ganimetin üstüne düşmesin.

## Giriş, çıkış ve geçit taşının çevresi güvenlidir; yalnız sağlam karoya düşer.
func allowed(at: Vector3) -> bool:
	var half: Vector2 = Vector2(room.grid.width, room.grid.height) * room.tile_size * 0.5
	if absf(at.x) >= half.x or absf(at.z) >= half.y or room.grid.state[room.tile_at(at)] != TileGrid.SAGLAM:
		return false
	for tile: int in room.grid.protected:
		if _flat(room.tile_center(tile), at) < float(cfg["koruma"]):
			return false
	return not busy.is_valid() or not busy.call(at)

func drop(at: Vector3) -> bool:
	if list.size() >= int(cfg["en_cok"]) or not allowed(at):
		return false
	for piece in list:
		if _flat(piece["at"], at) < float(cfg["yaricap"]):
			return false
	var piece := {"at": Vector3(at.x, 0, at.z), "left": float(cfg["uyari_sn"]), "y": HEIGHT, "fall": false, "gone": false}
	list.append(piece)
	warned.emit(piece)
	return true

## Çevrede uygun bir yer bulup düşürür.
func drop_near(from: Vector3, reach: Array) -> bool:
	for n in 8:
		if drop(from + Vector3.RIGHT.rotated(Vector3.UP, rng.randf() * TAU) * rng.randf_range(reach[0], reach[1])):
			return true
	return false

func tick(delta: float) -> void:
	for n in range(list.size() - 1, -1, -1):
		var piece := list[n]
		piece["left"] -= delta
		var fall: float = cfg["dusme_sn"]
		if piece["left"] > fall:
			continue
		if not piece["fall"]:
			piece["fall"] = true
			released.emit(piece)
		var t: float = 1.0 - piece["left"] / fall
		piece["y"] = HEIGHT * (1.0 - t * t)
		if piece["gone"]:
			if piece["y"] < -9.0:
				list.remove_at(n)
				lost.emit(piece)
		elif piece["left"] <= 0.0:
			if room.is_walkable(piece["at"]):
				list.remove_at(n)
				_strike(piece["at"])
				landed.emit(piece)
			else:
				piece["gone"] = true

## Atılan kahraman kurtulur; bölge gücü hasarı büyütür.
func _strike(at: Vector3) -> void:
	var amount: float = float(cfg["hasar"]) * swarm.damage_power
	var points: Array[Vector3] = [at]
	hurt(points, float(cfg["yaricap"]), amount)

## Noktalardan birine yakın olan herkes bir kez hasar alır.
func hurt(points: Array[Vector3], radius: float, amount: float) -> void:
	if not player.is_dashing() and points.any(func(p: Vector3) -> bool: return _flat(p, player.position) <= radius):
		player.health.damage(amount, invuln)
	swarm.damage_points(points, radius, amount)

func _flat(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()
