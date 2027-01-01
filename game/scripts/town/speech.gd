extends Control
## Konuşan kişinin sözü: düğmelerin yanında, kuyruğu konuşana dönük tek kâğıt parçası. Kâğıt, kuyruk ve ad tek katmanda çizilir; yazı harf harf belirir.
## Aynı anda tek söz vardır: yenisi eskisinin yerine geçer.

const Kit := preload("res://game/scripts/ui/ui_kit.gd")
const WIDE := 376.0
const LEAST := 280.0 ## Bundan dar yere söz sığdırılmaz.
const PER_LETTER := 0.021
const PAD := Vector2(26, 18)

var dodge: Control ## Yanındaki işin düğmesi: söz onun sağına ya da soluna yazılır, üstüne binmez.
var below: Control ## İkinci iş düğmesi.
var speaker := "" ## Konuşan kişinin kimliği.
var _at := Vector3.ZERO ## Başının üstü.
var _text := ""
var _name := ""
var _tall := 0.0
var _wide := WIDE
var _t := 0.0
var _life := 0.0
var _camera: Camera3D

func setup(camera: Camera3D) -> void:
	_camera = camera
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false

func say(id: String, title: String, text: String, head: Vector3) -> void:
	speaker = id
	_name = title
	_text = text
	_at = head
	_t = 0.0
	_life = 2.6 + text.length() * 0.06
	_measure()
	visible = true

func _measure() -> void:
	_tall = Kit.font().get_multiline_string_size(_text, HORIZONTAL_ALIGNMENT_LEFT, _wide - PAD.x * 2.0, Kit.px(20)).y

func hush() -> void:
	_life = minf(_life, _t + 0.25)

func quiet() -> bool:
	return not visible

func _process(delta: float) -> void:
	if not visible:
		return
	_t += delta
	if _t >= _life:
		visible = false
		speaker = ""
	queue_redraw()

func _draw() -> void:
	var a := clampf(minf(_t / 0.16, (_life - _t) / 0.25), 0.0, 1.0)
	var tip := _camera.unproject_position(_at)
	var free := dodge.get_global_rect()
	var room := free.position.x - 12.0 - (Kit.TAP + 20.0 + 22.0 * Kit.Legible.zoom if Kit.phone else 82.0) # Kenar düğmeleri ve adları
	_wide = WIDE if room < LEAST else minf(WIDE, room)
	_measure() # Yazı boyu söz sürerken değişebilir.
	var box := Vector2(_wide, _tall + 76.0)
	var from := Vector2(free.position.x - _wide - 12.0 if tip.x <= size.x * 0.5 else free.end.x + 12.0, free.position.y)
	if room < LEAST: # Yanda yer yok: kâğıt, iş düğmelerinin altına iner.
		from = Vector2((size.x - _wide) * 0.5, (below if below.visible else dodge).get_global_rect().end.y + 12.0)
	from.y += (1.0 - a) * 8.0
	Kit.draw_turned(self, "beyaz", Vector2(clampf(tip.x, from.x + 40, from.x + _wide - 40), from.y + box.y - 8.0), Vector2(22, 22), PI * 0.25, Color(0.72, 0.6, 0.42, a))
	Kit.nine(self, "kagit", Rect2(from, box), Color(1, 1, 1, a))
	Kit.draw(self, "ip", Rect2(from + Vector2(PAD.x, 42), Vector2(120, 8)), Color(1, 1, 1, a * 0.8))
	Kit.write(self, from + Vector2(PAD.x, 34), _name, _wide - PAD.x * 2.0, 23, Color(Kit.WAX, a), HORIZONTAL_ALIGNMENT_LEFT, true, false)
	var shown := int(_t / PER_LETTER)
	Kit.write_lines(self, from + Vector2(PAD.x, 70), _text, _wide - PAD.x * 2.0, 20, -1, Color(Kit.INK, a), _text.left(shown))
