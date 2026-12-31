extends Control
## Okunurluk sayfası: yazı boyu, renk körlüğü kipi ve ikisinin canlı örneği (nadirlikler, kazanç ve kayıp, yerdeki tehlike işareti).

const Settings := preload("res://game/scripts/core/settings.gd")
const Kit := preload("res://game/scripts/ui/ui_kit.gd")
const ItemText := preload("res://game/scripts/items/item_text.gd")
const RankMark := preload("res://game/scripts/ui/rank_mark.gd")
const Air := preload("res://game/scripts/map/air.gd")
const RANKS := [["siradan", "ITM_001"], ["buyulu", "ITM_007"], ["nadir", "ITM_004"], ["set", "ITM_020"], ["benzersiz", "ITM_014"]]
const DANGERS := [[4.0, Vector2(-2.3, 0), Vector2(2.7, 2.7), 0.0], [5.0, Vector2(1.6, 0), Vector2(1.3, 4.2), PI * 0.5]] ## [leke türü, yeri, alanı, yönü]
const LEFT := 66.0
const RIGHT := 664.0
const WARNING := 1.6 ## Örnek uyarının süresi (sn).

var on_close := Callable()
var _panel: Control
var _signs: MultiMesh
var _t := 0.0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_process(false)

func open() -> void:
	get_tree().paused = true
	_build()
	Kit.enter(_panel)

func close() -> void:
	set_process(false)
	Kit.leave(_panel)
	_panel = null
	get_tree().paused = false
	if on_close.is_valid():
		on_close.call()

func _choose(key: String, value: Variant) -> void:
	Settings.change(key, value)
	_panel.queue_free()
	_build()

func _build() -> void:
	_panel = Kit.screen(self)
	var stage := Kit.stage(_panel)
	Kit.layer(stage, func(ci: Control) -> void:
		Kit.nine(ci, "panel", Rect2(20, 14, 1240, 696))
		Kit.nine(ci, "kagit", Rect2(38, 92, 1204, 602))
		Kit.draw_fit(ci, "gorev", Rect2(44, 26, 58, 62)))
	Kit.label(stage, tr("UI_READING"), Vector2(112, 32), 38, "Baslik")
	Kit.closer(stage, close, Vector2(1182, 8))
	_build_choices(stage)
	_build_ranks(stage)
	_build_danger(stage)

## Solda seçimler ve örnek yazı.
func _build_choices(stage: Control) -> void:
	Kit.label(stage, tr("UI_TEXT_SIZE"), Vector2(LEFT, 114), 28, "MurekkepBaslik", Kit.WAX)
	for n in 3:
		var mine: bool = Kit.Legible.zoom == Kit.Legible.ZOOMS[n]
		Kit.button(stage, ("◆ " if mine else "") + tr("UI_TEXT_SIZE_%d" % n), Rect2(LEFT + n * 188, 160, 182, 88), _choose.bind("yazi", float(n)), "", 23)
	Kit.label(stage, tr("UI_READING_SAMPLE"), Vector2(LEFT, 262), 20, "Murekkep", Color.TRANSPARENT, 556.0)
	var on: bool = Settings.values["renk_yardimi"]
	Kit.button(stage, "%s:  %s" % [tr("UI_AID"), tr("UI_ON" if on else "UI_OFF")], Rect2(LEFT, 424, 558, 88), _choose.bind("renk_yardimi", not on), "Satir", 23)
	Kit.label(stage, tr("UI_AID_NOTE"), Vector2(LEFT, 526), 20, "Murekkep", Color(Kit.INK, 0.85), 556.0)

## Sağ üstte beş nadirlik: çerçeve, işaret, renkli ad; altında kazanç ve kayıp satırı.
func _build_ranks(stage: Control) -> void:
	Kit.label(stage, tr("UI_READING_ITEMS"), Vector2(RIGHT, 114), 28, "MurekkepBaslik", Kit.WAX)
	Kit.layer(stage, func(ci: Control) -> void:
		Kit.draw(ci, "beyaz", Rect2(RIGHT, 158, 552, 176), Color(0.11, 0.09, 0.14))
		for n in RANKS.size():
			var box := Rect2(RIGHT + 21 + n * 108, 170, 78, 78)
			Kit.draw(ci, "hucre", box)
			Kit.nine(ci, "nad_" + RANKS[n][0], box.grow(-1))
			Kit.draw_fit(ci, Kit.item_icon(RANKS[n][1], "silah"), box.grow(-6))
			RankMark.draw(ci, {"nadirlik": RANKS[n][0]}, box)
		for n in RANKS.size():
			Kit.write(ci, Vector2(RIGHT + 6 + n * 108, 276), tr("UI_RANK_" + String(RANKS[n][0]).to_upper()), 108, 20, ItemText.tone(RANKS[n][0]))
		for good: bool in [true, false]: # Satırın yazısı gerçek karşılaştırmanınkidir.
			Kit.write(ci, Vector2(RIGHT + (10 if good else 280), 318), ItemText.change_text("savunma" if good else "hiz", 12.0 if good else -0.08, good), 262, 20, ItemText.verdict(good)))

## Sağ altta yerdeki tehlike: oyundaki gölgelendiricinin kendisi, küçük bir dünyada.
func _build_danger(stage: Control) -> void:
	Kit.label(stage, tr("UI_READING_DANGER"), Vector2(RIGHT, 348), 28, "MurekkepBaslik", Kit.WAX)
	var frame := SubViewportContainer.new()
	frame.position = Vector2(RIGHT, 392)
	frame.size = Vector2(552, 276)
	frame.stretch = true
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage.add_child(frame)
	var world := SubViewport.new()
	world.own_world_3d = true
	world.msaa_3d = Viewport.MSAA_DISABLED
	frame.add_child(world)
	var eye := Camera3D.new()
	eye.projection = Camera3D.PROJECTION_ORTHOGONAL
	eye.size = 4.2
	eye.transform = Transform3D(Basis(Vector3.RIGHT, -1.1), Vector3(0, 6, 3.05))
	world.add_child(eye)
	var floor_ := MeshInstance3D.new()
	var slab := PlaneMesh.new()
	slab.size = Vector2(14, 12)
	var stone := StandardMaterial3D.new()
	stone.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	stone.albedo_color = Color(0.2, 0.18, 0.23)
	slab.material = stone
	floor_.mesh = slab
	world.add_child(floor_)
	var quad := PlaneMesh.new()
	quad.size = Vector2.ONE
	quad.material = Kit.Legible.ground(Air.shader("leke"))
	_signs = MultiMesh.new()
	_signs.transform_format = MultiMesh.TRANSFORM_3D
	_signs.use_colors = true
	_signs.use_custom_data = true
	_signs.mesh = quad
	_signs.instance_count = DANGERS.size()
	for n in DANGERS.size():
		var row: Array = DANGERS[n]
		_signs.set_instance_transform(n, Transform3D(Basis(Vector3.UP, row[3]) * Basis.from_scale(Vector3(row[2].x, 1, row[2].y)), Vector3(row[1].x, 0.12, row[1].y)))
		_signs.set_instance_color(n, Color.WHITE)
	var marks := MultiMeshInstance3D.new()
	marks.multimesh = _signs
	world.add_child(marks)
	set_process(true)
	_process(0.0)

func _process(delta: float) -> void:
	_t = fmod(_t + delta, WARNING)
	for n in DANGERS.size():
		_signs.set_instance_custom_data(n, Color(DANGERS[n][0], _t / WARNING, 0.31 + n * 0.4, 1.0))
