extends CanvasLayer
## Yeni bölgeye geçiş (GDD 11): yol kararır, kurulum bu perdenin arkasında karelere bölünür, bölge ilk kez çizilirken de perde kapalıdır.
## Oyuncu donmuş bir görüntü değil, karanlıkta fenerle yürüyen Kurye'nin izlerini görür; izler yapılan iş kadar ilerler.
## Oyun bu sırada durur. Aynı yere dönüş ve kasabaya kaçış perdesizdir: orada kurulacak bir şey yoktur.

const Kit := preload("res://game/scripts/ui/ui_kit.gd")
const Ahead := preload("res://game/scripts/core/ahead.gd")
const Models := preload("res://game/scripts/map/models.gd")
const Acts := preload("res://game/scripts/core/acts.gd")
const Settlement := preload("res://game/scripts/town/settlement.gd")
const Theme_ := preload("res://game/scripts/map/theme.gd")
const DARK := Color(0.02, 0.015, 0.045)
const CLOSE := 0.14 ## Kararma (sn).
const OPEN := 0.32 ## Açılma (sn).
const FIRST := 5 ## Perde açılmadan çizilen kare: dokular karta gider, hikâye süsleri dizilir.
const TURN := 20 ## Küçük işler bu süre (ms) dolana dek aynı karede yapılır.
const STEPS := 18

static var on := DisplayServer.get_name() != "headless" ## Ekransız sınamalarda geçiş hemen olur; perde_oyun.gd açar.

var main: Node
var busy := false
var _part := 0.0
var _keep: Array = []
var _cover: ColorRect
var _trail: Control
var _glow: GradientTexture2D

func _ready() -> void:
	layer = 60
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	_cover = ColorRect.new()
	_cover.color = DARK
	_cover.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_cover)
	_trail = Kit.layer(_cover, _paint)
	var fall := Gradient.new()
	fall.set_color(0, Color(1.0, 0.72, 0.36, 0.5))
	fall.set_color(1, Color(1.0, 0.5, 0.2, 0.0))
	_glow = GradientTexture2D.new()
	_glow.gradient = fall
	_glow.fill = GradientTexture2D.FILL_RADIAL
	_glow.fill_from = Vector2(0.5, 0.5)
	_glow.fill_to = Vector2(1.0, 0.5)

func _exit_tree() -> void:
	if busy: # Sahne geçişin ortasında kapanırsa yenisi karanlık kalmasın.
		get_viewport().disable_3d = false

## `go` bölgeyi kurar ve kahramanı içine koyar. Geçiş sürerken gelen ikinci istek sayılmaz.
func cross(map: String, go: Callable) -> void:
	if not on:
		go.call()
	elif not busy:
		_run(map, go)

func _run(map: String, go: Callable) -> void:
	var tree := get_tree()
	busy = true
	tree.paused = true
	_part = 0.0
	_cover.modulate.a = 0.0
	visible = true
	await _fade(1.0, CLOSE)
	await tree.process_frame # İş, tam karanlık ekrana çıktıktan sonra başlar.
	var view := get_viewport()
	view.disable_3d = true # Perdenin arkasında kimsenin görmediği bölge çizilmez: kareler işe kalır.
	var todo := _jobs(map)
	var began := Time.get_ticks_msec()
	for n in todo.size():
		todo[n].call()
		if Time.get_ticks_msec() - began >= TURN or n == todo.size() - 1:
			_part = float(n + 1) / (todo.size() + 1)
			_trail.queue_redraw()
			await tree.process_frame
			began = Time.get_ticks_msec()
	go.call()
	view.disable_3d = false
	_keep.clear()
	_part = 1.0
	_trail.queue_redraw()
	tree.paused = false
	main.save_game() # Çağıran, varıştan önce kaydetmiş olabilir.
	for n in FIRST:
		await tree.process_frame
	if not main.town.inside: # Karanlıkta geçen kareler korumadan sayılmaz.
		main.player.health.invulnerable = maxf(main.player.health.invulnerable, 1.5)
	await _fade(0.0, OPEN)
	visible = false
	busy = false

func _fade(to: float, time: float) -> void:
	while _cover.modulate.a != to:
		await get_tree().process_frame
		_cover.modulate.a = move_toward(_cover.modulate.a, to, minf(get_process_delta_time(), 0.1) / time)

func _jobs(map: String) -> Array[Callable]:
	var out: Array[Callable] = []
	if Acts.is_hub(map):
		var plan: Dictionary = Settlement.plan_of(map)
		var look: Dictionary = Theme_.of(plan["gorunum"])
		return Ahead.jobs(Db, {"gorunum": plan["gorunum"]}, [look["takim"], look.get("yikim", {}).get("takim", "")] + Settlement._models_in(plan, map), _keep)
	if map == main.map_id and not main.town.reach.rebuilds(map):
		return out
	var data: Dictionary = Db.get_data(map)
	var kits := Ahead.kits_of(Db, data)
	out.append(Models.let_go.bind(kits))
	out.append_array(Ahead.jobs(Db, data, kits, _keep))
	return out

## Karanlıkta basılan tuş ve dokunuş oyuna geçmez; bırakılan geçer, tuş basılı kalmış sanılmasın.
func _input(event: InputEvent) -> void:
	if busy and _cover.modulate.a > 0.5 and event.is_pressed():
		get_viewport().set_input_as_handled()

func _paint(ci: Control) -> void:
	var mid := ci.size * 0.5
	var done := _part * STEPS
	var spot := func(t: float) -> Vector2: return mid + Vector2((t - 0.5) * 560.0, sin(t * TAU) * 22.0)
	var lamp: Vector2 = spot.call(_part)
	ci.draw_texture_rect(_glow, Rect2(lamp - Vector2(170, 130), Vector2(340, 260)), false)
	for n in STEPS: # Geride kalan izler soğur.
		if n < done:
			var t := (n + 0.5) / STEPS
			var warm := clampf(1.0 - (done - n) / STEPS, 0.25, 1.0)
			Kit.draw_turned(ci, "adim", spot.call(t) + Vector2(0, 8 if n % 2 == 0 else -8), Vector2(30, 30), cos(t * TAU) * 0.25, Color(Kit.GOLD, warm))
