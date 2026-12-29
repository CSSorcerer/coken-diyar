extends Node3D
## Gelgit Konağı'nın kıpırdayan ayrıntıları (GDD 16: 33): denize bağlı kayık, askıdaki beş çan, tepeden düşen damla, kuruyan altı mektup.
## Hepsi görevlerin izini taşır: çanlar QST_020, mektuplar QST_022, saatin tıkırtısı QST_023, sıklaşan damlalar son boss'tan sonra.

const Models := preload("res://game/scripts/map/models.gd")
const Sprites := preload("res://game/scripts/fx/sprites.gd")
const BOAT := Vector3(-9.4, 0, -7.0)
const RACK := Transform3D(Basis(Vector3(0.9945, 0, -0.1045), Vector3.UP, Vector3(0.1045, 0, 0.9945)), Vector3(-4.4, 0, -7.4)) ## can_askisi'nin duruşu (6 derece).
const HOOKS := 5
const HOOK := Vector3(-1.05, 2.16, 0.02) ## İlk çengel; aralık 0,55 m.
const RING := 2.9 ## Askıya bu kadar yaklaşınca çanlar sırayla çalar (m).
const REST := 20.0 ## Yeniden çalmadan önce geçen süre (sn).
const LETTERS := Vector3(9.6, 0, -5.4)

var home: Node3D ## settlement.gd
var bells: MultiMesh
var _main: Node
var _boat: Node3D
var _letters: Node3D
var _clock := 0.0
var _slack := 6.0 ## İpin gevşemesine kalan süre.
var _drop := 2.0
var _tick := 9.0
var _since := REST
var _swing: Array[float] = [0.0, 0.0, 0.0, 0.0, 0.0]
var _queue := -1.0

func _ready() -> void:
	_main = home.get_parent().main
	_boat = Models.build("MDL_105", ["kayik"])
	_boat.position = BOAT
	_boat.rotation.y = 0.5
	add_child(_boat)
	home.floor_room.solids.add(BOAT, 0.95)
	bells = MultiMesh.new()
	bells.transform_format = MultiMesh.TRANSFORM_3D
	bells.mesh = Models.mesh("MDL_105:can")
	bells.instance_count = HOOKS
	var node := MultiMeshInstance3D.new()
	node.multimesh = bells
	node.name = "Canlar"
	node.custom_aabb = AABB(Vector3(-8, 0, -9), Vector3(8, 4, 4))
	add_child(node)
	_letters = Models.build("MDL_105", ["mektup_ipi"])
	_letters.position = LETTERS
	_letters.rotation.y = -0.3
	add_child(_letters)
	_pose_bells()
	show_marks()

func done(quest: String) -> bool:
	return _main != null and _main.quests.status(quest) == "bitti"

## Görevlerin bıraktığı izler: çanlar ve mektuplar ancak teslimden sonra görünür.
func show_marks() -> void:
	get_node("Canlar").visible = done("QST_020")
	_letters.visible = done("QST_022")

func _pose_bells() -> void:
	for n in HOOKS:
		bells.set_instance_transform(n, RACK * Transform3D(Basis(Vector3.BACK, _swing[n]), HOOK + Vector3(0.55 * n, 0, 0)))

func _process(delta: float) -> void:
	if _main == null or not _main.town.inside or not _main.has_node("Olaylar"):
		return
	_clock += delta
	show_marks()
	var hero: Vector3 = _main.player.position
	_rock(delta)
	_ring(delta, hero)
	_drop -= delta
	if _drop <= 0.0:
		var calm: bool = not _main.hero.journey.bosses.has("BOS_004")
		_drop = randf_range(5.0, 9.0) if calm else randf_range(1.2, 2.6)
		_fall(hero + Vector3(randf_range(-6, 6), 0, randf_range(-5, 4)))
	_tick -= delta
	if _tick <= 0.0: # Kule nefes aldı: tik. Tak yok daha.
		_tick = 4.0
		if done("QST_023"):
			Audio.event("uzak_tik", Vector3.INF, -4.0)

## Kayık rüzgârsız sallanır; ip arada bir gevşer, dibi kumu ıslatır.
func _rock(delta: float) -> void:
	_slack -= delta
	var loose := clampf(1.0 + _slack / 1.4, 0.0, 1.0) if _slack < 0.0 else 0.0
	_boat.rotation.z = sin(_clock * 0.8) * 0.022 - sin(loose * PI) * 0.07
	_boat.rotation.x = sin(_clock * 0.55 + 1.0) * 0.016
	_boat.position.y = 0.035 + 0.03 * sin(_clock * 0.8) - sin(loose * PI) * 0.035
	if _slack < -1.4:
		_slack = randf_range(9.0, 16.0)
		Audio.event("ip_gerilir", BOAT)
		_fall(BOAT + Vector3(0.9, 0, 0.9))

## Çanlar bir kez, sırayla: beşincisi adı silinmiş olan; en uzunu odur ("en çok onu çalacağım").
func _ring(delta: float, hero: Vector3) -> void:
	if not done("QST_020"):
		return
	_since += delta
	var before := _queue
	if _queue >= 0.0:
		_queue += delta
	elif _since > REST and hero.distance_to(RACK.origin) < RING:
		_queue = 0.0
		before = -0.01
		_since = 0.0
	for n in HOOKS:
		var at := 0.15 + 0.62 * n + (0.5 if n == HOOKS - 1 else 0.0)
		if _queue >= 0.0 and before < at and _queue >= at:
			_swing[n] = 0.34
			Audio.event("can_%d" % (n + 1), RACK * (HOOK + Vector3(0.55 * n, 0, 0)))
			var spark: Vector3 = RACK * (HOOK + Vector3(0.55 * n, -0.3, 0.2))
			_main.get_node("Olaylar").sprites.burst(Sprites.SPARK, Sprites.FACE, spark, 3, 0.5, 0.6, 0.1, Color(1.0, 0.85, 0.5), 1.0, 0.5)
		if absf(_swing[n]) > 0.002 or _queue >= 0.0:
			var age := maxf(_queue - at, 0.0) if _queue >= at else 0.0
			_swing[n] = 0.34 * cos(age * 5.2) * exp(-age * 0.55) if _queue >= at else 0.02 * sin(_clock * 1.3 + n)
	if _queue > 9.0:
		_queue = -1.0
	_pose_bells()

## Tepedeki denizden tek damla: iner, taşta halka açar, tuzu kalır.
func _fall(at: Vector3) -> void:
	var fx: Node3D = _main.get_node("Olaylar")
	fx.sprites.fly(Sprites.DROP, Sprites.STREAK, at + Vector3(0, 9.0, 0), Vector3(0, -2.0, 0), 1.17, 0.14, 0.14, Color(0.6, 1.0, 0.95), 0.6, 9.8)
	fx.later(1.17, func() -> void:
		fx.sprites.mark(Sprites.RIPPLE, at, 0.35, 1.6, Color(0.6, 1.0, 0.95, 0.6), 0.0, 0.5, 3.2)
		fx.sprites.mark(Sprites.MIST, at, 0.5, 9.0, Color(0.04, 0.10, 0.12, 0.5))
		fx.sprites.burst(Sprites.DROP, Sprites.STREAK, at + Vector3(0, 0.05, 0), 5, 1.3, 0.45, 0.07, Color(0.7, 1.0, 0.95), 0.5)
		Audio.event("deniz_damlar", at))
