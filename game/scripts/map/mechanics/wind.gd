extends "res://game/scripts/map/mechanics/kind.gd"
## Rüzgâr (GDD 17): esinti kahramanı, canavarı ve mermiyi sürükler. Sütunun ya da duvarın arkasına sığınan sürüklenmez; boşluğa itmez.
## Hazırlık: uzak uğultu, savrulan ilk kar. An: kar bandı geçer. Çevre: fenerler yana yatar, sarkıt düşer. İz: ayak izleri kapanır. Ses: üç perde uğultu.

var way := Vector3.RIGHT
var force := 0.0 ## 0-1
var _wait := 0.0
var _left := 0.0
var _warned := false
var _flake := 0.0
var _gust := 0.0

func place() -> void:
	_wait = rng.randf_range(cfg["aralik"][0], cfg["aralik"][1])

func tick(delta: float) -> void:
	if _left > 0.0:
		_left -= delta
		force = move_toward(force, 1.0 if _left > 0.4 else 0.0, delta * 2.5)
		_bend(delta)
		if _left <= 0.0:
			_wait = rng.randf_range(cfg["aralik"][0], cfg["aralik"][1])
			force = 0.0
			_warned = false
		return
	_wait -= delta
	if not _warned and _wait <= float(cfg["uyari"]):
		_warned = true
		way = Vector3.RIGHT.rotated(Vector3.UP, rng.randf_range(-0.5, 0.5) + (PI if rng.randf() < 0.5 else 0.0))
		land.say("tipi_uzak", land.player.position - way * 10.0)
	if _wait <= 0.0:
		_left = float(cfg["sure"])
		land.say("tipi", land.player.position - way * 6.0)
		land.did.emit("ruzgar", land.player.position, {"yon": way})
		var w: Node3D = land.ruin()
		if w and rng.randf() < float(cfg["sarkit_sans"]):
			w.fallers.drop_near(land.player.position, [2.0, 5.0])

func _bend(delta: float) -> void:
	_gust -= delta
	var s: Node3D = land.stage()
	if _gust <= 0.0 and s:
		_gust = 0.6
		s.gust(land.player.position - way * 7.0, 16.0, 1.2, 0.8)
		if land.room.painted:
			for lamp: Dictionary in land.room.painted.lanterns:
				if lamp["acik"] and near_hero(lamp["yer"], 12.0):
					lamp["guc"] = rng.randf_range(0.45, 0.8)
	var push: float = float(cfg["mermi"]) * force * delta
	for shot: Dictionary in land.swarm.shots:
		shot["dir"] = ((shot["dir"] as Vector3) + way * push).normalized()
	if land.main:
		for shot: Dictionary in land.main.arsenal_view.arsenal.shots:
			shot["vel"] = ((shot["vel"] as Vector3) + way * push * (shot["vel"] as Vector3).length()).limit_length((shot["vel"] as Vector3).length())
	if _left - delta <= 0.0 and land.room.painted:
		for lamp: Dictionary in land.room.painted.lanterns:
			if lamp["acik"] and not lamp.has("renk"):
				lamp["guc"] = 1.0

## Rüzgârın geldiği yanda sütun ya da duvar varsa siperdedir.
func sheltered(at: Vector3) -> bool:
	for n in range(1, 4):
		var up := at - way * (float(cfg["siper"]) * n / 3.0)
		if land.inside(up) and land.room.is_blocked(up):
			return true
	return false

func affects(at: Vector3) -> Dictionary:
	return {"ruzgar": way * force} if force > 0.0 and not sheltered(at) else {}

func stride(at: Vector3, move: Vector2, delta: float, rush: bool) -> Vector2:
	if force <= 0.0 or rush or sheltered(at) or not land.ground(at + way * 0.6):
		return move
	var push := way * float(cfg["guc"]) * force * delta
	return move + Vector2(push.x, push.z)

func pace(s: RefCounted, i: int, move: Vector3, delta: float) -> Vector3:
	if force <= 0.0 or s.girth(i) > 0.0 or sheltered(s.pos[i]) or not land.ground(s.pos[i] + way * 0.6):
		return move
	return move + way * float(cfg["guc"]) * force * delta * (1.3 if s.defs[s.kind[i]].has("ucar") else 0.7)

func draw(s: Node3D, delta: float) -> void:
	var strength: float = force if _left > 0.0 else (0.25 if _warned else 0.0)
	if strength <= 0.0:
		return
	_flake -= delta
	var hero: Vector3 = land.player.position
	while _flake <= 0.0: # Kar bandı: yere yakın uzun çizgiler ve arada iri taneler.
		_flake += 0.028 / strength
		var from := hero - way * rng.randf_range(4.0, 12.0) + way.cross(Vector3.UP) * rng.randf_range(-7.0, 7.0) + Vector3(0, rng.randf_range(0.2, 2.6), 0)
		if rng.randf() < 0.65:
			s.sprites.fly(Sprites.SPARK, Sprites.STREAK, from, way * rng.randf_range(15.0, 21.0), 0.75, 0.16, 0.12, Color(0.92, 0.97, 1.0, 0.75), 0.6, 0.0, 0.1)
		else:
			s.sprites.fly(Sprites.MIST + rng.randi_range(0, 1), Sprites.FACE, from, way * rng.randf_range(9.0, 13.0), 0.9, 1.4, 2.6, Color(0.85, 0.93, 1.0, 0.22 * strength), 0.2, 0.0, 0.3)
