extends "res://game/scripts/map/mechanics/kind.gd"
## Duruş (GDD 17): Posta Müdürü'nün makinesi kulede zamanı tutar. İki saniye canavar, mermi, tuzak ve düşen karo donar; ulak yürür ama vuramaz. Yer seçme anıdır.
## Hazırlık: dişliler ağırlaşır. An: tık, renkler solar. Çevre: havadaki toz durur. İz: devam edince her şey yarım adım kayar. Ses: tek tik, sonra sağırlık.
## `close()`: üç regülatör durunca (QST_023) makine bir daha tutamaz; kule nefes alır, tuzaklar yarı hızlanır.

const PALE := Color(0.86, 0.84, 0.92)

var shut := false
var _wait := 0.0
var _left := 0.0
var _slow := 1.0 ## Yaklaşırken 1'den 0'a iner.
var _wash: CanvasLayer
var _asleep: Array[Node] = [] ## Bizim durdurduklarımız.
var _hang: Array[Vector3] = [] ## Havada asılı kalan toz.

func place() -> void:
	_wait = rng.randf_range(cfg["aralik"][0], cfg["aralik"][1])

func held() -> bool:
	return _left > 0.0

## Çarkların o anki hızı (cogs.gd).
func pace_now() -> float:
	return 0.0 if held() else _slow

func close() -> void:
	shut = true
	land.traps.haste = 1.5
	_release()
	_slow = 1.0

func clear() -> void:
	_release()

func left() -> void:
	_release()

func affects(_at: Vector3) -> Dictionary:
	return {"durus": true} if held() else {}

func tick(delta: float) -> void:
	if shut or not land.active():
		_release()
		return
	if held():
		_left -= delta
		if _wash:
			_wash.get_child(0).modulate.a = clampf(minf(float(cfg["sure"]) - _left, _left) * 6.0, 0.0, 1.0)
		if _left <= 0.0:
			_resume()
		return
	_wait -= delta
	var warn: float = cfg["uyari"]
	if _wait <= warn and _wait + delta > warn:
		land.say("kule_agirlasir", land.player.position)
	_slow = clampf(_wait / warn, 0.0, 1.0) if _wait < warn else move_toward(_slow, 1.0, delta * 3.0)
	if _wait <= 0.0:
		_stop()

func _stop() -> void:
	_left = cfg["sure"]
	_wait = rng.randf_range(cfg["aralik"][0], cfg["aralik"][1])
	land.say("zaman_durur", land.player.position)
	land.did.emit("durus", land.player.position, {"sure": _left})
	_hang.clear()
	for n in 22:
		_hang.append(land.player.position + Vector3(rng.randf_range(-7.0, 7.0), rng.randf_range(0.4, 3.0), rng.randf_range(-6.0, 4.0)))
	if land.main == null:
		return
	for node: Node in [land.main.swarm_view, land.traps, land.room, land.main.arsenal_view, land.main.skill_view]:
		if node.is_processing():
			node.set_process(false)
			_asleep.append(node)
	var book: RefCounted = land.main.skill_view.book # Yetenek de susar: bekleme saati durduğu için bu küçük bekleme duruş bitene dek sürer.
	for id: String in book.slots:
		book.cooldowns[id] = maxf(float(book.cooldowns.get(id, 0.0)), 0.05)
	for dust in land.room.find_children("*", "CPUParticles3D", true, false):
		(dust as CPUParticles3D).speed_scale = 0.0
	if _wash == null:
		_wash = CanvasLayer.new()
		_wash.layer = 0
		var rect := ColorRect.new()
		rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var mat := ShaderMaterial.new()
		mat.shader = load("res://game/shaders/durus.gdshader")
		rect.material = mat
		_wash.add_child(rect)
		land.add_child(_wash)
	_wash.visible = true
	_wash.get_child(0).modulate.a = 0.0

func _release() -> void:
	_left = 0.0
	for node in _asleep:
		if is_instance_valid(node):
			node.set_process(true)
	if not _asleep.is_empty():
		for dust in land.room.find_children("*", "CPUParticles3D", true, false):
			(dust as CPUParticles3D).speed_scale = 1.0
	_asleep.clear()
	_hang.clear()
	if _wash:
		_wash.free()
		_wash = null

## Zaman yetişir: her şey olduğu yönde yarım adım kayar.
func _resume() -> void:
	var dust := _hang.duplicate()
	_release()
	_slow = 0.3
	land.say("zaman_akar", land.player.position)
	var s: Node3D = land.stage()
	var swarm: RefCounted = land.swarm
	for shot: Dictionary in swarm.shots:
		shot["pos"] += shot["dir"] * float(shot["speed"]) * float(cfg["kayma"])
	for i: int in swarm.count():
		if not swarm.awake[i] or swarm.girth(i) > 0.0:
			continue
		var step: Vector3 = (land.player.position - swarm.pos[i]).limit_length(float(cfg["kayma"]) * 2.0) * Vector3(1, 0, 1)
		if step.length() > 0.05 and land.ground(swarm.pos[i] + step) and not land.room.is_blocked(swarm.pos[i] + step):
			swarm.pos[i] += step
			if s and s.seen(swarm.pos[i], 13.0):
				s.puff(swarm.pos[i], 1, 0.4)
	if s:
		for at: Vector3 in dust:
			s.sprites.fly(Sprites.SPARK, Sprites.FACE, at, Vector3(rng.randf_range(-0.5, 0.5), -0.6, 0), 0.9, 0.11, 0.05, PALE, 0.6, 3.0)
		s.shaken.emit(0.12)

func draw(s: Node3D, _delta: float) -> void:
	for at in _hang:
		s.sprites.now(Sprites.SPARK, Sprites.FACE, at, 0.13, 0.0, Color(PALE, 0.8), 1.0, at.x)
