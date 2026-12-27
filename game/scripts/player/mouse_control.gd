extends Node3D
## Diablo 2 usulü fare: sol tık yürür / vurur / alır / konuşur, sağ tık 1. yetenek, Shift yerinde durdurur.

const PathFinder := preload("res://game/scripts/map/path_finder.gd")
const HOVER := 1.1 ## İmlecin canavarı yakalama yarıçapı (m).
const LOOT_PIXELS := 38.0
const TOUCH_GUARD_MS := 800 ## Dokunuştan sonra tarayıcının ürettiği sahte fareyi yok say.

var main: Node3D
var active := false ## Son kullanılan aygıt fare mi?
var cursor := Vector3.ZERO ## İmlecin yerdeki karşılığı.
var hovered := -1 ## İmlecin altındaki canavar (sürü sırası).
var mode := "" ## "", yuru, vur, al, konus
var goal := Vector3.ZERO
var _held := false
var _loot: Node3D
var _asked := "" ## Görevi az önce gösterilen kişi: ikinci tık dükkânı açar.
var _fired := 0
var _next := Vector3.ZERO
var _path_wait := 0.0
var _last_touch := -100000
var _marker := MeshInstance3D.new()

func setup(main_node: Node3D) -> void:
	main = main_node
	process_priority = -10 # Oyuncudan ve silahtan önce karar verir.
	var ring := TorusMesh.new()
	ring.inner_radius = 0.28
	ring.outer_radius = 0.36
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color("ffd36b")
	ring.material = mat
	_marker.mesh = ring
	_marker.scale.y = 0.2
	add_child(_marker)

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch or event is InputEventJoypadButton or (event is InputEventJoypadMotion and absf(event.axis_value) > 0.4):
		_last_touch = Time.get_ticks_msec()
		active = false
		stop()
	elif event is InputEventMouse and _is_real(event):
		active = true

func _is_real(event: InputEvent) -> bool:
	return event.device != InputEvent.DEVICE_ID_EMULATION and Time.get_ticks_msec() - _last_touch > TOUCH_GUARD_MS

## Düğmelerin üstündeki tıklamalar buraya gelmez.
func _unhandled_input(event: InputEvent) -> void:
	if main == null or not (event is InputEventMouseButton and event.pressed) or not _is_real(event):
		return
	_look(event.position)
	if event.button_index == MOUSE_BUTTON_LEFT:
		_held = true
		_choose(event.position)
	elif event.button_index == MOUSE_BUTTON_RIGHT and not main.town.inside:
		_aim(cursor)
		main.skill_view.use(0)

func stop() -> void:
	mode = ""
	_held = false
	if main:
		main.player.steer = Vector2.ZERO
		main.arsenal_view.mouse_attack = false
		main.arsenal_view.arsenal.aim = Vector3.INF
		main.skill_view.book.aim = Vector3.INF

## İmleci yere indirir, altındaki canavarı bulur.
func _look(at: Vector2) -> void:
	var from: Vector3 = main.camera.project_ray_origin(at)
	var ray: Vector3 = main.camera.project_ray_normal(at)
	cursor = from + ray * (-from.y / ray.y)
	hovered = -1
	if main.town.inside:
		return
	# Gövde yerden yüksektir: ışın bel hizasında da denenir.
	var body: Vector3 = from + ray * ((0.6 - from.y) / ray.y)
	hovered = _monster_near(body, HOVER)

func _monster_near(at: Vector3, radius: float) -> int:
	var swarm: RefCounted = main.swarm_view.swarm
	var best := -1
	var best_gap := radius
	for i: int in swarm.count():
		var gap: float = Vector2(swarm.pos[i].x - at.x, swarm.pos[i].z - at.z).length() - swarm.girth(i)
		if swarm.falling[i] <= 0.0 and gap <= best_gap:
			best = i
			best_gap = gap
	return best

func _choose(at: Vector2) -> void:
	_path_wait = 0.0
	_fired = main.arsenal_view.arsenal.fired
	_loot = null if main.town.inside else _loot_at(at)
	var spot := _spot_at(cursor)
	if Input.is_key_pressed(KEY_SHIFT) and not main.town.inside:
		mode = "vur"
		goal = cursor
	elif _loot:
		mode = "al"
		goal = _loot.position
	elif hovered >= 0:
		mode = "vur"
		goal = main.swarm_view.swarm.pos[hovered]
	elif spot != Vector3.INF:
		mode = "konus"
		goal = spot
	else:
		mode = "yuru"
		goal = cursor

func _loot_at(at: Vector2) -> Node3D:
	for drop: Dictionary in main.ground_loot.drops:
		if drop["veri"]["tur"] != "esya":
			continue
		for height: float in [0.2, 0.95]:
			if main.camera.unproject_position(drop["node"].position + Vector3(0, height, 0)).distance_to(at) <= LOOT_PIXELS:
				return drop["node"]
	return null

## İmlecin altındaki kişi, geçit ya da merdiven; yoksa INF.
func _spot_at(at: Vector3) -> Vector3:
	var town: Node3D = main.town
	var spots: Array[Vector3] = []
	if town.inside:
		spots.append(town.TOWN_WAYPOINT)
		for person: Dictionary in town.people:
			spots.append(person["konum"])
	else:
		spots.append(main.exit_at)
		if town._has_waypoint():
			spots.append(main.start_at)
	for spot in spots:
		# Kamera eğik: gövdeye tıklayınca imleç arkaya düşer.
		if spot != Vector3.INF and (at.distance_to(spot) <= 1.1 or at.distance_to(spot + Vector3(0, 0, -1.2)) <= 1.0):
			return spot
	return Vector3.INF

func _process(delta: float) -> void:
	_marker.visible = mode == "yuru" and not _held
	if main == null or not active:
		return
	var mouse := get_viewport().get_mouse_position()
	_look(mouse)
	_held = _held and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)
	main.skill_view.book.aim = cursor
	var player: Node3D = main.player
	if Input.get_vector("move_left", "move_right", "move_up", "move_down") != Vector2.ZERO:
		if mode != "vur":
			mode = ""
	elif Input.is_action_just_pressed("dash"):
		player.face(_flat(cursor - player.position))
	player.steer = Vector2.ZERO
	main.arsenal_view.mouse_attack = false
	main.arsenal_view.arsenal.aim = Vector3.INF # J tuşu en yakına nişan alır.
	match mode:
		"yuru":
			if _held:
				goal = cursor
			if _walk(delta, 0.25) and not _held:
				mode = ""
		"vur":
			_attack(delta)
		"al":
			if not is_instance_valid(_loot):
				mode = ""
			elif _walk(delta, 1.6):
				_pick()
				mode = ""
		"konus":
			if _walk(delta, 1.4):
				mode = ""
				_talk()
	_marker.position = goal + Vector3(0, 0.06, 0)

func _attack(delta: float) -> void:
	var arsenal: RefCounted = main.arsenal_view.arsenal
	if not _held and arsenal.fired != _fired:
		mode = ""
		return
	if Input.is_key_pressed(KEY_SHIFT):
		goal = cursor
		main.arsenal_view.mouse_attack = true
	else:
		# Hedef ölünce, tuş basılıysa imlecin altındakine geçilir.
		var i := _monster_near(goal, 1.3)
		if i < 0 and _held:
			i = hovered
		if i < 0:
			if not _held:
				mode = ""
			return
		goal = main.swarm_view.swarm.pos[i]
		if _flat(goal - main.player.position).length() <= arsenal.reach():
			main.arsenal_view.mouse_attack = true
		else:
			_walk(delta, 0.5)
	arsenal.aim = goal

func _pick() -> void:
	for i: int in main.ground_loot.drops.size():
		if main.ground_loot.drops[i]["node"] == _loot:
			main.ground_loot.pick(i)
			return

func _talk() -> void:
	var town: Node3D = main.town
	town.near = town._find_near()
	if town.near == "":
		return
	var quest: String = main.quests.offer_of(town.near)
	if quest != "" and _asked != town.near:
		_asked = town.near
		town.journal.open(quest)
	else:
		_asked = ""
		town.interact()

## Hedefe bir adım; vardıysa true.
func _walk(delta: float, stop_at: float) -> bool:
	var player: Node3D = main.player
	if _flat(goal - player.position).length() <= stop_at:
		return true
	_path_wait -= delta
	if _path_wait <= 0.0 or _flat(_next - player.position).length() < 0.2:
		_path_wait = 0.15
		_next = PathFinder.next_point(player.ground, player.position, goal)
	var way := _flat(_next - player.position)
	if way.length() < 0.15:
		return not _held # Yol burada bitiyor.
	player.steer = way.normalized()
	return false

func _aim(at: Vector3) -> void:
	main.player.face(_flat(at - main.player.position))
	main.skill_view.book.aim = at

func _flat(v: Vector3) -> Vector2:
	return Vector2(v.x, v.z)
