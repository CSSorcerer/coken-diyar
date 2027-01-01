extends Node3D
## Grafik seçeneklerini (core/graphics.gd) görüntüye uygular: kenar yumuşatma, ortam gölgesi, parlama, hacimsel ışık, yansıma, son kat.
## Kapalı olanın düğümü hiç kurulmaz: zayıf aygıtta bedeli yoktur. Hacim ve yansıma tek tam ekran dörtgendir; ekran derinliğini okur.

const Graphics := preload("res://game/scripts/core/graphics.gd")
const Settings := preload("res://game/scripts/core/settings.gd")
const AutoQuality := preload("res://game/scripts/fx/auto_quality.gd")
const Air := preload("res://game/scripts/map/air.gd")
const LAMPS := 7 ## Işık yeri: kahraman, dört fener, iki olay ışığı (gölgelendiricilerdeki sayıyla aynı).
const POST := ["kenar", "keskin", "odak", "hareket", "gren", "sapma"] ## Son katın işleri.

const SHADED := [0.55, 0.85] ## Gölgeli fener ayrı geçişte eklenir ve daha parlak çıkar: kahramanınki, bölgeninki bu payla kısılır.

static var _window := "" ## Uygulanan pencere ayarı: aynısı yeniden yazılmaz.

var main: Node3D
var _hero: OmniLight3D
var _lamps: Array[OmniLight3D] = []
var _mist: MeshInstance3D
var _wet: MeshInstance3D
var _post: CanvasLayer
var _post_mat: ShaderMaterial
var _count: CanvasLayer
var _eye := Vector3.INF
var _rush := Vector2.ZERO ## Kameranın ekrandaki hızı (hareket bulanıklığı).
var _wait := 0.0

func setup(main_node: Node3D, hero: OmniLight3D, lamps: Array[OmniLight3D]) -> void:
	main = main_node
	_hero = hero
	_lamps = lamps
	process_mode = Node.PROCESS_MODE_ALWAYS # Ayar sayfası açıkken oyun durur, görüntü sürer.

func apply(painted: Node3D) -> void:
	_device()
	var view := get_viewport()
	var smooth := Graphics.level("kenar") # 0 yok, 1 FXAA, 2-4 MSAA, 5 ikisi.
	view.msaa_3d = [Viewport.MSAA_DISABLED, Viewport.MSAA_DISABLED, Viewport.MSAA_2X, Viewport.MSAA_4X, Viewport.MSAA_8X, Viewport.MSAA_4X][smooth]
	view.scaling_3d_scale = Settings.values["cozunurluk"] * AutoQuality.scale
	view.anisotropic_filtering_level = Graphics.level("doku") as Viewport.AnisotropicFiltering
	view.mesh_lod_threshold = Graphics.value("model")
	var env: Environment = (main.get_node("Ortam") as WorldEnvironment).environment
	env.ssao_enabled = Graphics.level("ao") > 0
	env.ssao_radius = maxf(float(Graphics.value("ao")[0]), 0.1)
	env.ssao_intensity = float(Graphics.value("ao")[1])
	env.ssao_power = 1.6
	env.ssao_light_affect = 0.35 # Fenerin altındaki köşe de koyulaşsın.
	env.glow_enabled = Graphics.level("parlama") > 0
	env.glow_intensity = Graphics.value("parlama")[0]
	env.glow_bloom = Graphics.value("parlama")[1]
	env.glow_hdr_threshold = 0.9
	env.adjustment_brightness = Graphics.value("parlaklik")
	env.adjustment_contrast = Graphics.value("karsitlik")
	env.adjustment_saturation = Graphics.value("doygunluk")
	env.adjustment_enabled = not (is_equal_approx(env.adjustment_brightness, 1.0) and is_equal_approx(env.adjustment_contrast, 1.0) and is_equal_approx(env.adjustment_saturation, 1.0))
	var shade: int = Graphics.value("fener_golge")
	for n in _lamps.size() + 1:
		var lamp: OmniLight3D = _hero if n == 0 else _lamps[n - 1]
		lamp.shadow_enabled = n < shade
		lamp.omni_shadow_mode = OmniLight3D.SHADOW_CUBE
		lamp.shadow_bias = 0.08
		lamp.shadow_normal_bias = 1.5
		lamp.shadow_opacity = 0.85
	view.positional_shadow_atlas_size = 4096 if shade > 0 else 2048
	RenderingServer.global_shader_parameter_set("kenar_karart", Graphics.value("vinyet"))
	_mist = _screen(_mist, "hacim", Graphics.level("hacim") > 0, 40.0)
	if _mist:
		_feed(_mist, {"guc": Graphics.value("hacim"), "ince": Graphics.level("hacim") > 1})
	var wet: float = Graphics.of_look("su", painted.look)
	_wet = _screen(_wet, "yansima", Graphics.level("yansima") > 0 and wet > 0.0, -60.0)
	if _wet:
		_feed(_wet, {"islak": wet, "adim": int(Graphics.value("yansima")), "gok": Color(painted.theme["gok"]["ust"] as String)})
	_last_layer()
	_counter()

## Fenerin gücü bu payla yazılır (0: kahramanınki, 1..: bölgenin fenerleri).
func share(n: int) -> float:
	return SHADED[mini(n, 1)] if n < int(Graphics.value("fener_golge")) else 1.0

## Pencere, dikey eşitleme, kare sınırı. Yalnız değişince yazılır.
func _device() -> void:
	Engine.max_fps = int(Graphics.value("kare"))
	if not OS.has_feature("pc") or DisplayServer.get_name() == "headless":
		return
	var chosen: Dictionary = Settings.values["grafik"]
	var now := "%d %d %s" % [Graphics.level("dikey"), Graphics.level("pencere") if chosen.has("pencere") else -1, Settings.values["tam_ekran"]]
	if now == _window:
		return
	_window = now
	if chosen.has("dikey"):
		DisplayServer.window_set_vsync_mode([DisplayServer.VSYNC_DISABLED, DisplayServer.VSYNC_ENABLED, DisplayServer.VSYNC_ADAPTIVE][Graphics.level("dikey")])
	if chosen.has("pencere") and not Settings.values["tam_ekran"]:
		var size: Array = Graphics.value("pencere")
		var space := DisplayServer.screen_get_usable_rect(DisplayServer.window_get_current_screen())
		var fit := Vector2i(int(size[0]), int(size[1])).min(space.size)
		DisplayServer.window_set_size(fit)
		DisplayServer.window_set_position(space.position + (space.size - fit) / 2)

## Tam ekran dörtgeni gerekince kurar, kapanınca siler.
func _screen(node: MeshInstance3D, shader: String, on: bool, order: float) -> MeshInstance3D:
	if on == (node != null):
		return node
	if not on:
		node.queue_free()
		return null
	node = MeshInstance3D.new()
	var quad := QuadMesh.new()
	quad.size = Vector2(2, 2)
	node.mesh = quad
	node.material_override = Air.shader(shader)
	node.custom_aabb = AABB(Vector3(-4000, -4000, -4000), Vector3(8000, 8000, 8000))
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.sorting_offset = order
	add_child(node)
	return node

static func _feed(node: MeshInstance3D, values: Dictionary) -> void:
	for key: String in values:
		(node.material_override as ShaderMaterial).set_shader_parameter(key, values[key])

func _last_layer() -> void:
	var on := POST.any(func(key: String) -> bool: return Graphics.level(key) > 0 and (key != "kenar" or Graphics.level(key) in [1, 5]))
	if not on:
		if _post:
			_post.queue_free()
			_post = null
		return
	if _post == null:
		_post = CanvasLayer.new()
		_post.layer = -10 # Arayüzün altında: yazı bulanmaz.
		var sheet := ColorRect.new()
		sheet.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		sheet.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_post_mat = ShaderMaterial.new()
		_post_mat.shader = load("res://game/shaders/son_kat.gdshader")
		sheet.material = _post_mat
		_post.add_child(sheet)
		add_child(_post)
	_post_mat.set_shader_parameter("yumusat", Graphics.level("kenar") in [1, 5])
	for key: String in POST.slice(1):
		_post_mat.set_shader_parameter(key, float(Graphics.value(key)))

func _counter() -> void:
	if Graphics.level("sayac") == 0:
		if _count:
			_count.queue_free()
			_count = null
		return
	if _count:
		return
	_count = CanvasLayer.new()
	_count.layer = 90
	var text := Label.new()
	text.name = "Yazi"
	text.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	text.position = Vector2(8, 2)
	text.add_theme_font_size_override("font_size", 16)
	text.add_theme_constant_override("outline_size", 5)
	text.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.8))
	_count.add_child(text)
	add_child(_count)
	_wait = 0.0

func _process(delta: float) -> void:
	if _count:
		_wait -= delta
		if _wait <= 0.0:
			_wait = 0.5
			(_count.get_node("Yazi") as Label).text = "%d FPS" % roundi(Engine.get_frames_per_second())
	if _mist or _wet:
		_shine()
	if _post and Graphics.level("hareket") > 0:
		_drift(delta)

## Yanan fenerler gölgelendiriciye: yer ve menzil, renk ve güç.
func _shine() -> void:
	var at := PackedVector4Array()
	var tone := PackedVector4Array()
	var list: Array = [_hero]
	list.append_array(_lamps)
	var stage := get_tree().get_first_node_in_group("olay_sahnesi")
	if stage:
		list.append_array(stage._lights)
	for n in mini(list.size(), LAMPS):
		var lamp: OmniLight3D = list[n]
		var on := lamp.is_visible_in_tree()
		at.append(Vector4(lamp.global_position.x, lamp.global_position.y, lamp.global_position.z, lamp.omni_range))
		tone.append(Vector4(lamp.light_color.r, lamp.light_color.g, lamp.light_color.b, lamp.light_energy / (share(n) if n <= _lamps.size() else 1.0) if on else 0.0))
	while at.size() < LAMPS:
		at.append(Vector4(0, 0, 0, 1))
		tone.append(Vector4.ZERO)
	for node: MeshInstance3D in [_mist, _wet]:
		if node:
			_feed(node, {"yer": at, "isik": tone})

func _drift(delta: float) -> void:
	var camera := get_viewport().get_camera_3d()
	if camera == null or get_tree().paused:
		_eye = Vector3.INF
		_rush = Vector2.ZERO
	else:
		var eye := camera.global_position
		var moved := eye - _eye if _eye != Vector3.INF else Vector3.ZERO
		_eye = eye
		if moved.length() > 3.0: # Işınlanma, bölge değişimi.
			moved = Vector3.ZERO
		# Bir karenin yarısı kadar açık perde (60'ta); ekran oranı, 16 m uzaklıkta.
		var wide := 16.0 * tan(deg_to_rad(camera.fov) * 0.5) * 2.0
		var now := Vector2(moved.dot(camera.global_basis.x), -moved.dot(camera.global_basis.y)) / wide * (1.0 / 60.0) / maxf(delta, 0.001)
		_rush = _rush.lerp(now, 0.5)
	_post_mat.set_shader_parameter("yon", _rush)
