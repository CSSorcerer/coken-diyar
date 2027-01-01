extends Node3D
## Kasabalı: işini yapar, ara verir; oyuncu yaklaşınca selam verir ve ona döner. Sandıkta yalnız kapak oynar.

const Models := preload("res://game/scripts/map/models.gd")
const Props := preload("res://game/scripts/town/town_props.gd")
const LOOK := 5.0 ## Bu kadar yakındaki oyuncuya bakar (m).
const GREET := 3.8
const TURN := 1.2 ## İşinin başından en çok bu kadar döner (radyan).
const LID := -1.75 ## Sandık kapağının açık açısı.

var data := {}
var label: Label3D
var is_open := Callable() ## Sandık ekranı açık mı?
var _anim: AnimationPlayer
var _lid: Node3D
var _rest := 0.0
var _met := false
var tall := 2.05 ## Boyu (m): sözü başının üstünde çıkar.
var _clips := "" ## Ortak iskeletli kişilerde klip öneki: idris_idle.
var _left := 0.0 ## Bu işin kalan süresi (sn).

func setup(person: Dictionary) -> void:
	data = person
	position = Vector3(data["konum"][0], 0, data["konum"][1])
	var chest: bool = data["gorev"] == "sandik"
	var model: Node3D
	if chest:
		model = Models.build(data["model"], ["sandik", "sandik_kapak"])
		_lid = model.get_child(1)
		# Ekran açılınca oyun durur; kapak yine de açılsın.
		process_mode = Node.PROCESS_MODE_ALWAYS
	else:
		model = Models.instance(data["model"])
		_rest = atan2(-position.x, -position.z) * 0.6
		if data.has("parca"):
			_keep_only(model, data["parca"])
	add_child(model)
	rotation.y = _rest
	var players := model.find_children("*", "AnimationPlayer", true, false)
	if not players.is_empty():
		_anim = players[0]
		for clip: String in ["idle", "work"]:
			if _anim.has_animation(_clips + clip):
				_anim.get_animation(_clips + clip).loop_mode = Animation.LOOP_LINEAR
	label = Props.name_label(tr(data["id"] + "_NAME"), 1.4 if chest else tall + 0.45)
	add_child(label)
	label.add_to_group("kisi_adi")

## Ortak modelde (MDL_103) herkes tek iskelettedir: yalnız bu kişinin gövdesi kalır.
func _keep_only(model: Node3D, part: String) -> void:
	for mesh: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		if mesh.name != part:
			mesh.get_parent().remove_child(mesh)
			mesh.queue_free()
	_clips = part + "_"
	model.scale = Vector3.ONE * float(data.get("boy", 1.0))
	tall *= float(data.get("boy", 1.0))

## İşinin başındayken baktığı yön.
func face(way: float) -> void:
	_rest = way
	rotation.y = way

## Söz söylerken elini oynatır.
func talk() -> void:
	_play("talk" if _anim and _anim.has_animation(_clips + "talk") else "greet", 0.0)

func _process(delta: float) -> void:
	if _lid:
		_lid.rotation.x = move_toward(_lid.rotation.x, LID if is_open.is_valid() and is_open.call() else 0.0, delta * 4.0)

func watch(at: Vector3, delta: float) -> void:
	if _lid:
		return
	var way := at - position
	var goal := _rest
	if way.length() <= LOOK:
		goal = _rest + clampf(wrapf(atan2(way.x, way.z) - _rest, -PI, PI), -TURN, TURN)
	rotation.y = lerp_angle(rotation.y, goal, 1.0 - exp(-3.0 * delta))
	label.rotation.y = -rotation.y
	_left -= delta
	if way.length() > LOOK + 1.0:
		_met = false
	elif way.length() <= GREET and not _met:
		_met = true
		talk()
	if _left <= 0.0:
		_play("idle" if _met or (_anim and _anim.current_animation == _clips + "work") else "work", randf_range(5.0, 11.0))

## `time` sıfırsa klip bir kez oynar.
func _play(clip: String, time: float) -> void:
	clip = _clips + clip
	if _anim == null or not _anim.has_animation(clip):
		_left = 1.0
		return
	_left = time if time > 0.0 else _anim.get_animation(clip).length
	_anim.play(clip, 0.3)
