extends Node
## Ana menünün arkasındaki canlı sahne: oyunun kendi köyü, gece. Kurye fenerin dibinde bekler, köylüler işini yapar, kamera ağır ağır süzülür.
## Ayrı sahne kurulmaz; oyun durmuşken yalnız bakılan parçalar çalıştırılır.

const EYE := Vector3(-1.0, 2.3, 8.4) ## Alçak bakış: köy meydanı ve ufuk.
const LOOK := Vector3(-3.4, 1.55, 0.0) ## Kurye sağda kalsın, başlık solda dursun.

var _main: Node
var _awake := {} ## Düğüm -> eski çalışma biçimi.
var _time := 0.0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_process(false)

func start(root: Node) -> void:
	# Menü kurulurken oyun sahnesi hâlâ hazırlanıyor olabilir.
	await get_tree().process_frame
	var ui := get_parent().get_parent()
	_main = ui.get_parent()
	if get_parent().get("_panel") == null or _main.get("town") == null or root == null:
		return
	var list: Array = [_main.player.get_node("Model"), _main.town.settlement.floor_room]
	for person: Dictionary in _main.town.people:
		list.append(person["dugum"])
		person["etiket"].visible = false
	for child in _main.get_children():
		if child.has_method("apply_quality"):
			list.append(child)
	for node: Node in list:
		_awake[node] = node.process_mode
		node.process_mode = Node.PROCESS_MODE_ALWAYS
	_main.camera.set_process(false)
	_main.player.rotation.y = 0.35
	set_process(true)

func stop() -> void:
	if not is_processing():
		return
	set_process(false)
	for node: Node in _awake:
		node.process_mode = _awake[node]
	_awake.clear()
	for person: Dictionary in _main.town.people:
		person["etiket"].visible = true
	_main.camera.set_process(true)
	_main.camera.follow(_main.player)

func _process(delta: float) -> void:
	_time += delta
	var eye := EYE + Vector3(sin(_time * 0.11) * 1.1, sin(_time * 0.17) * 0.22, sin(_time * 0.07) * 0.7)
	var camera: Camera3D = _main.camera
	camera.look_at_from_position(eye, LOOK + Vector3(sin(_time * 0.09) * 0.35, 0, 0))
	for person: Dictionary in _main.town.people:
		person["dugum"].watch(Vector3(99, 0, 99), delta)
