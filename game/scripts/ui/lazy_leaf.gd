extends Control
## Uzun listenin yaprağı: yalnız görünen satırlarla birkaç komşusunu kurar, gerisini kaydırınca. Binlerce eşyada ekran aynı hızda açılır.
## `ui_list.gd` `page` ile kaydırma kutusuna konur, sonra `start` çağrılır.

const SPARE := 4 ## Görünenin altında ve üstünde hazır duran satır: klavye odağı oraya geçebilsin, yukarıdan sarkan uzun eşya görünsün.

signal turned ## Kurulu satırlar değişti.

var first := 0 ## Kurulu ilk ve son satır.
var last := -1
var _pitch := 1.0
var _rows := 0
var _make := Callable() ## (satır) -> Array: o satırın parçaları.
var _made := {} ## satır -> parçaları
var _bar: VScrollBar
var _held: Control ## Basılı düğme: parmak ya da fare üstündeyken satırı silinmez, kaydırma ve sürükleme yarıda kalırdı.

func start(rows: int, pitch: float, make: Callable) -> void:
	_rows = rows
	_pitch = pitch
	_make = make
	_bar = (get_parent() as ScrollContainer).get_v_scroll_bar()
	_bar.value_changed.connect(_look)
	_look()

func _look(_value := 0.0) -> void:
	var from := maxi(floori(_bar.value / _pitch) - SPARE, 0)
	var to := mini(floori((_bar.value + _bar.page) / _pitch) + SPARE, _rows - 1)
	if from == first and to == last:
		return
	first = from
	last = to
	for row: int in _made.keys():
		if row < from or row > to:
			if is_instance_valid(_held) and _held in _made[row]:
				continue
			for part: Control in _made[row]:
				part.queue_free()
			_made.erase(row)
	for row in range(from, to + 1):
		if not _made.has(row):
			var parts: Array = _make.call(row)
			_made[row] = parts
			for part: Control in parts:
				part.mouse_filter = Control.MOUSE_FILTER_PASS
				if part is Button:
					part.button_down.connect(func() -> void: _held = part)
	turned.emit()

## Kurulu parçalar, yukarıdan aşağı.
func parts() -> Array:
	var out := []
	var rows := _made.keys()
	rows.sort()
	for row: int in rows:
		out.append_array(_made[row])
	return out
