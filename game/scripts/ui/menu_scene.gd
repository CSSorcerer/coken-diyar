extends Node
## Ana menünün arkasındaki canlı sahne: oyunun kendi köyü, gece. Kurye fenerin dibinde bekler, köylüler işini yapar, kamera ağır ağır süzülür.
## Kahramanın vardığı en ileri yer görünür (GDD 16, 19; data/dunya.json "menu"): ormandan spor, madenden kar, denizden yukarı akan damlalar;
## deneme ilerledikçe doğu açılır, teslimden sonra güneş doğar, iadeden sonra adının yazılı olduğu kapı durur. Ayrı sahne kurulmaz; oyun durmuşken yalnız bakılan parçalar çalıştırılır.

const World := preload("res://game/scripts/core/world.gd")
const Glow := preload("res://game/scripts/fx/glow.gd")
const Acts := preload("res://game/scripts/core/acts.gd")

const TONES := {"alt": 0.42, "bulut": 0.6, "yakin": 0.1, "uzak": 0.26} ## Göğün renkleri ve havanın tonundan aldıkları.

var _eye := Vector3(-1.0, 2.3, 8.4) ## Alçak bakış: köy meydanı ve ufuk. Kurye sağda kalır, başlık solda durur.
var _look := Vector3(-3.4, 1.55, 0.0)
var _air: Array[Node] = [] ## Menü kapanınca sökülen tanecikler.
var _old := {} ## Menüden önceki hava.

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
	_weather(World.data()["menu"][scene_of(World.son, _main.hero.journey.reach(Acts.all()))])
	set_process(true)

## Hangi açılış resmi: seçilen son her şeyin önündedir, yoksa varılan perde.
static func scene_of(son: String, act: int) -> String:
	return son if son != "" else str(act)

func _weather(plan: Dictionary) -> void:
	_eye = Vector3(plan["goz"][0], plan["goz"][1], plan["goz"][2])
	_look = Vector3(plan["bak"][0], plan["bak"][1], plan["bak"][2])
	var env: Environment = (_main.get_node("Ortam") as WorldEnvironment).environment
	var sky: ShaderMaterial = _main.town.settlement.floor_room.painted._air._sky.material_override
	_old = {"env": env, "sis": env.fog_light_color, "ortam": env.ambient_light_color, "gok": sky, "dogu": sky.get_shader_parameter("dogu")}
	for key: String in TONES:
		_old[key] = sky.get_shader_parameter(key)
	if plan.has("renk"):
		var tone := Color(plan["renk"][0] as String)
		var share: float = plan["renk"][1]
		env.fog_light_color = env.fog_light_color.lerp(tone * 0.5, share)
		env.ambient_light_color = env.ambient_light_color.lerp(tone, share)
		var moon: DirectionalLight3D = _main.get_node("Isik")
		_old["ay"] = moon.light_color
		moon.light_color = moon.light_color.lerp(tone, share)
		RenderingServer.global_shader_parameter_set("bolge_kenar", Color(_theme()["kenar_renk"] as String).lerp(tone, share))
		RenderingServer.global_shader_parameter_set("bolge_derin", Color(_theme()["derin_renk"] as String).lerp(tone * 0.5, share))
		for key: String in TONES:
			sky.set_shader_parameter(key, (_old[key] as Color).lerp(tone * float(TONES[key]), share))
	if plan.has("gunes_yer"):
		sky.set_shader_parameter("dogu", Vector2(plan["gunes_yer"][0], plan["gunes_yer"][1]))
	if plan.has("toz"):
		_air.append(_motes(plan["toz"]))

func _theme() -> Dictionary:
	return _main.town.settlement.floor_room.painted.theme

func _motes(row: Array) -> CPUParticles3D:
	var dust: CPUParticles3D = _main.town.settlement.floor_room.painted._air._dust(int(row[0]), float(row[1]), Color(row[2] as String), float(row[4]))
	dust.get_parent().remove_child(dust) # Bölgenin havası onu kahramanın peşinden sürüklemesin.
	_main.add_child(dust)
	dust.process_mode = Node.PROCESS_MODE_ALWAYS
	var mat: StandardMaterial3D = dust.mesh.material
	mat.albedo_texture = Glow.disc(Color.WHITE, 1.0).material_override.albedo_texture # Yumuşak tanecik.
	dust.position = _eye.lerp(_look, 0.55) + Vector3(0, 1.0, 0)
	dust.emission_box_extents = Vector3(9, 4, 5)
	dust.gravity = Vector3(0.05, -float(row[3]) * 0.4, 0)
	dust.direction = Vector3(0.35, -signf(float(row[3])), 0.1)
	return dust

func _clear_air() -> void:
	for node in _air:
		node.queue_free()
	_air.clear()
	if _old.is_empty():
		return
	_old["env"].fog_light_color = _old["sis"]
	_old["env"].ambient_light_color = _old["ortam"]
	if _old.has("ay"):
		(_main.get_node("Isik") as DirectionalLight3D).light_color = _old["ay"]
		RenderingServer.global_shader_parameter_set("bolge_kenar", Color(_theme()["kenar_renk"] as String))
		RenderingServer.global_shader_parameter_set("bolge_derin", Color(_theme()["derin_renk"] as String))
	for key: String in TONES.keys() + ["dogu"]:
		_old["gok"].set_shader_parameter(key, _old[key])
	_old.clear()

func stop() -> void:
	if not is_processing():
		return
	set_process(false)
	_clear_air()
	for node: Node in _awake:
		node.process_mode = _awake[node]
	_awake.clear()
	for person: Dictionary in _main.town.people:
		person["etiket"].visible = true
	_main.camera.set_process(true)
	_main.camera.follow(_main.player)

func _process(delta: float) -> void:
	_time += delta
	var eye := _eye + Vector3(sin(_time * 0.11) * 1.1, sin(_time * 0.17) * 0.22, sin(_time * 0.07) * 0.7) * (0.45 if World.son == "iade" else 1.0)
	var camera: Camera3D = _main.camera
	camera.look_at_from_position(eye, _look + Vector3(sin(_time * 0.09) * 0.35, 0, 0))
	for person: Dictionary in _main.town.people:
		person["dugum"].watch(Vector3(99, 0, 99), delta)
