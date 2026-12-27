extends Node3D
## Kurye modeli (MDL_001) ve parça animasyonları: idle, run, attack, cast, hit, die.

const Models := preload("res://game/scripts/map/models.gd")

var anim := AnimationPlayer.new()
var health: RefCounted
var _model: Node3D
var _worn := ""
var _paths := {}
var _rest := {}
var _last := Vector3.ZERO
var _hold := 0.0 ## Tek seferlik animasyon sürerken başkasına geçilmez.

func _ready() -> void:
	add_child(anim)
	wear("MDL_001")

## Modeli değiştirir; parça adları aynı olmalı.
func wear(id: String) -> void:
	if _model:
		if _worn == id:
			return
		remove_child(_model)
		_model.free()
		anim.remove_animation_library("")
	_worn = id
	_paths.clear()
	_rest.clear()
	_model = Models.instance(id)
	add_child(_model)
	for node: Node in _model.find_children("*", "Node3D", true, false):
		_paths[String(node.name)] = String(get_path_to(node))
		_rest[String(node.name)] = (node as Node3D).position
	var library := AnimationLibrary.new()
	_build(library)
	anim.add_animation_library("", library)
	anim.play("idle")

## Parça adı -> [kanal, [[zaman, değer], ...]]. Konum değerleri duruşa eklenir.
func _make(library: AnimationLibrary, id: String, length: float, loop: bool, tracks: Array) -> void:
	var a := Animation.new()
	a.length = length
	a.loop_mode = Animation.LOOP_LINEAR if loop else Animation.LOOP_NONE
	var used := {}
	for track: Array in tracks:
		used[track[0] + ":" + track[1]] = track[2]
	# Her animasyon bütün parçaları yazar: öncekinden poz kalmasın.
	for part: String in _paths:
		for channel: String in ["rotation", "position"]:
			var t := a.add_track(Animation.TYPE_VALUE)
			a.track_set_path(t, _paths[part] + ":" + channel)
			var base: Vector3 = _rest[part] if channel == "position" else Vector3.ZERO
			for key: Array in used.get(part + ":" + channel, [[0.0, Vector3.ZERO]]):
				a.track_insert_key(t, key[0], base + key[1])
	library.add_animation(id, a)

func _swing(part: String, amount: float, length: float) -> Array:
	return [part, "rotation", [[0.0, Vector3(amount, 0, 0)], [length * 0.5, Vector3(-amount, 0, 0)], [length, Vector3(amount, 0, 0)]]]

func _bob(part: String, height: float, length: float) -> Array:
	var up := Vector3(0, height, 0)
	return [part, "position", [[0.0, Vector3.ZERO], [length * 0.25, up], [length * 0.5, Vector3.ZERO], [length * 0.75, up], [length, Vector3.ZERO]]]

func _build(library: AnimationLibrary) -> void:
	var breathe := Vector3(0, 0.025, 0)
	var idle: Array = []
	for part: String in ["kafa", "kol_sol", "kol_sag", "koli"]:
		idle.append([part, "position", [[0.0, Vector3.ZERO], [0.8, breathe], [1.6, Vector3.ZERO]]])
	_make(library, "idle", 1.6, true, idle)
	_make(library, "run", 0.5, true, [
		_swing("ayak_sol", 0.8, 0.5), _swing("ayak_sag", -0.8, 0.5),
		_swing("kol_sol", -0.7, 0.5), _swing("kol_sag", 0.3, 0.5),
		_bob("govde", 0.07, 0.5), _bob("kafa", 0.07, 0.5), _bob("koli", 0.11, 0.5),
	])
	_make(library, "attack", 0.35, true, [
		["kol_sag", "rotation", [[0.0, Vector3.ZERO], [0.12, Vector3(-1.1, 0, 0)], [0.35, Vector3.ZERO]]],
		["kol_sol", "rotation", [[0.0, Vector3.ZERO], [0.12, Vector3(0.4, 0, 0)], [0.35, Vector3.ZERO]]],
		["govde", "rotation", [[0.0, Vector3.ZERO], [0.12, Vector3(0.15, 0, 0)], [0.35, Vector3.ZERO]]],
	])
	_make(library, "cast", 0.45, false, [
		["kol_sol", "rotation", [[0.0, Vector3.ZERO], [0.15, Vector3(-2.6, 0, 0)], [0.45, Vector3.ZERO]]],
		["kol_sag", "rotation", [[0.0, Vector3.ZERO], [0.15, Vector3(-2.0, 0, 0)], [0.45, Vector3.ZERO]]],
		["kafa", "rotation", [[0.0, Vector3.ZERO], [0.15, Vector3(-0.35, 0, 0)], [0.45, Vector3.ZERO]]],
		["koli", "position", [[0.0, Vector3.ZERO], [0.15, Vector3(0, 0.25, 0)], [0.45, Vector3.ZERO]]],
	])
	var back := Vector3(-0.35, 0, 0)
	_make(library, "hit", 0.25, false, [
		["govde", "rotation", [[0.0, back], [0.25, Vector3.ZERO]]],
		["kafa", "rotation", [[0.0, back * 1.6], [0.25, Vector3.ZERO]]],
		["koli", "rotation", [[0.0, back], [0.25, Vector3.ZERO]]],
	])
	var fallen: Array = []
	for part: String in _paths:
		var side := 1.0 if part.ends_with("sol") else -1.0
		var drop: float = -(_rest[part] as Vector3).y + 0.2
		fallen.append([part, "position", [[0.0, Vector3.ZERO], [0.6, Vector3(side * 0.15, drop, -0.3)]]])
		fallen.append([part, "rotation", [[0.0, Vector3.ZERO], [0.6, Vector3(-1.4, 0, side * 0.5)]]])
	_make(library, "die", 0.6, false, fallen)

func _once(id: String) -> void:
	_hold = anim.get_animation(id).length
	anim.stop()
	anim.play(id)

func cast(_behavior := "") -> void:
	_once("cast")

func hit(_amount := 0.0) -> void:
	if _hold <= 0.0:
		_once("hit")

func die() -> void:
	# Oyun duraklasa da yere yıkılsın.
	process_mode = Node.PROCESS_MODE_ALWAYS
	_once("die")
	_hold = INF

func _process(delta: float) -> void:
	_hold -= delta
	var moved := Vector2(global_position.x - _last.x, global_position.z - _last.z).length()
	_last = global_position
	if _hold > 0.0:
		return
	var wanted := "idle"
	if Input.is_action_pressed("attack"):
		wanted = "attack"
	elif moved > 0.5 * delta:
		wanted = "run"
	if anim.current_animation != wanted:
		anim.play(wanted, 0.1)
