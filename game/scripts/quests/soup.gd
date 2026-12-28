extends Control
## Gececilere Çorba (QST_018): dolu tas kahramanın önünde durur ve buhar çıkarır, Durgun Damar'da soğur; düşme ve ağır darbe döker.
## Boşalan tas konağın ocağında yeniden dolar. Tas eldeyken ayaz dolmaz (map/mechanics/chill.gd: soup).
## Hazırlık: buhar seyrelir, çubuk kısalır. An: dökülür ya da soğur. Çevre: kahramanın yüzüne sıcak ışık vurur. İz: yerde çorba lekesi. Ses: tas tınlar.

const Kit := preload("res://game/scripts/ui/ui_kit.gd")
const Models := preload("res://game/scripts/map/models.gd")
const Glow := preload("res://game/scripts/fx/glow.gd")
const Sprites := preload("res://game/scripts/fx/sprites.gd")
const HEARTH := 2.9 ## Ocağa bu kadar yaklaşınca tas dolar (m).
const HOLD := Vector3(0.0, 0.92, 0.46) ## Kahramanın önünde, iki elinin arasında.
const BAR := Vector2(300, 9)
const UP := 176.0
const HURRY := 30.0 ## Son saniyelerde çubuk kızarır.

var main: Node3D
var _bowl: Node3D
var _steam := 0.0
var _warned := 0

func setup(main_node: Node3D) -> void:
	main = main_node
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	reparent.call_deferred(main.get_node("Ui"))
	main.player.health.hurt.connect(_hurt)
	main.quests.spoiled.connect(_spoiled)

func _hurt(amount: float) -> void:
	var id: String = main.quests.carried()
	if id != "" and amount >= float(main.quests.defs[id]["dokulur"]) * main.player.health.max_hp:
		_warned = -1 # Soğumadı, döküldü.
		main.quests.spill(id)

func _spoiled(id: String) -> void:
	if not main.quests.defs[id].has("yeniden"):
		return
	_say(id + ("_SPILL" if _warned < 0 else "_COLD"))
	_warned = 0
	Audio.play("SFX_007", 0.6)
	var at: Vector3 = main.player.position
	var fx: Node3D = main.get_node("Olaylar").sprites
	fx.burst(Sprites.DROP, Sprites.STREAK, at + Vector3(0, 0.8, 0), 14, 2.6, 0.6, 0.12, Color(0.95, 0.6, 0.25), 0.3)
	fx.mark(Sprites.MIST, at + Vector3(0, 0.03, 0), 1.3, 9.0, Color(0.5, 0.26, 0.08, 0.75))

func _say(key: String) -> void:
	main.get_node("Emanetler").tell(tr(key))

func _process(delta: float) -> void:
	if main == null:
		return
	var id: String = main.quests.carried()
	var held := id != ""
	if held != (_bowl != null):
		_hold(id)
	var chill: Object = main.traps.land.by.get("soguk")
	if chill:
		chill.soup = held
	if main.town.inside:
		_at_hearth()
	visible = held and not main.town.inside and main.map_id == main.quests.defs[id]["harita"]
	if held:
		_breathe(id, delta)
	if visible:
		queue_redraw()

## Tas, sofraya konunca kalacak parçanın aynısıdır.
func _hold(id: String) -> void:
	if id == "":
		_bowl.queue_free()
		_bowl = null
		return
	var piece: Array = main.quests.defs[id]["nesne"]["sonra"]
	_bowl = Models.build(piece[0], [piece[1]])
	_bowl.position = HOLD
	_bowl.scale = Vector3.ONE * 0.62
	_bowl.add_child(Glow.disc(Color(1.0, 0.62, 0.28, 0.5), 1.9))
	main.player.add_child(_bowl)

## Boş tasla ocağa varınca dolar.
func _at_hearth() -> void:
	var hearth: Vector3 = main.town.settlement.hearth
	if hearth == Vector3.INF or main.player.position.distance_to(hearth) > HEARTH:
		return
	for id: String in main.quests.state:
		if main.quests.state[id].has("bos") and main.quests.status(id) == "aktif":
			main.quests.refill(id)
			_warned = 0
			_say(id + "_REFILL")
			Audio.play("SFX_007", 1.2)

func _breathe(id: String, delta: float) -> void:
	var left := float(main.quests.state[id]["kalan"])
	var warm := left / float(main.quests.defs[id]["sure"])
	_steam -= delta
	if _steam <= 0.0 and not get_tree().paused:
		_steam = lerpf(0.55, 0.16, warm)
		main.get_node("Olaylar").sprites.fly(Sprites.MIST, Sprites.FACE, _bowl.global_position + Vector3(randf_range(-0.1, 0.1), 0.25, 0), Vector3(0, 0.55, 0), 1.3, 0.14, 0.5, Color(1.0, 0.93, 0.82, 0.16 + 0.3 * warm), 0.4, 0.0, 0.6)
	if visible and _warned == 0:
		_warned = 1
		_say(id + "_START")
	elif visible and _warned == 1 and left < HURRY:
		_warned = 2
		_say(id + "_HURRY")

func _draw() -> void:
	var id: String = main.quests.carried()
	if id == "":
		return
	var left := float(main.quests.state[id]["kalan"])
	var at := Vector2((size.x - BAR.x) * 0.5, get_viewport_rect().size.y - UP) # Sözün altında, kemerin üstünde.
	var warm := clampf(left / float(main.quests.defs[id]["sure"]), 0.0, 1.0)
	var tint := Color("6aa8d8").lerp(Color("ffb04a"), warm) if left > HURRY else Color("ff6a4a").lerp(Color("ffe0c0"), 0.5 + 0.5 * sin(left * 8.0))
	draw_rect(Rect2(at - Vector2(3, 3), BAR + Vector2(6, 6)), Color(0.04, 0.03, 0.03, 0.8))
	draw_rect(Rect2(at, Vector2(BAR.x * warm, BAR.y)), tint)
	Kit.write(self, at + Vector2(0, 32), "%s  %d" % [tr("UI_SOUP"), ceili(left)], BAR.x, 19, Kit.CREAM, HORIZONTAL_ALIGNMENT_CENTER)
