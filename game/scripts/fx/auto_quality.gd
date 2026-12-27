extends Node
## Kare hızı düşükse görüntüyü adım adım hafifletir (GDD 11): önce çözünürlük, sonra kalite.

const Settings := preload("res://game/scripts/core/settings.gd")
const WINDOW := 2.0 ## Ölçüm süresi (sn).
const SLOW := 1.0 / 45.0
const SCALES := [1.0, 0.85, 0.7]

static var level := -1 ## Seçilen kalite; -1: aygıtın varsayılanı.
static var scale := 1.0

var _time := 0.0
var _frames := 0
var _bad := 0
var _rest := 4.0 ## Açılış ve bölge kurulumundaki takılma sayılmaz.

func _process(delta: float) -> void:
	if get_tree().paused or not DisplayServer.window_is_focused():
		_rest = maxf(_rest, 1.0)
		return
	if _rest > 0.0:
		_rest -= delta
		return
	# Tek seferlik takılma ortalamayı bozmasın.
	_time += minf(delta, 0.1)
	_frames += 1
	if _time < WINDOW:
		return
	_bad = _bad + 1 if _time / _frames > SLOW else 0
	_time = 0.0
	_frames = 0
	if _bad >= 2:
		_bad = 0
		_rest = 1.5
		if step_down():
			get_tree().call_group("goruntu", "apply_quality")

## Bir adım hafifletir; daha hafifi yoksa ya da oyuncu elle seçtiyse false.
static func step_down() -> bool:
	var at := SCALES.find(scale)
	if at < SCALES.size() - 1:
		scale = SCALES[at + 1]
		return true
	if Settings.values["kalite"] < 0.0 and Settings.quality() > 0:
		level = Settings.quality() - 1
		scale = 1.0
		return true
	return false
