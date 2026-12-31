extends RefCounted
## Uzun yazıyı ve listeyi kolun sağ çubuğuyla ya da tuşla yumuşakça kaydırır (pad.gd her karede `tick` çağırır).

const SPEED := 1150.0 ## Çubuk sonuna dek itilince (birim/sn).
const DEAD := 0.22 ## Çubuğun titremesi sayılmaz.
const GLIDE := 14.0 ## Tuşla kaydırmanın oturma hızı.

var stick := 0.0
var _left := 0.0 ## Tuşla istenen yolun kalanı.
var _part := 0.0 ## Kutu tam sayıyla kayar: artan kesir.
var _last: ScrollContainer

func by(way: float) -> void:
	_left += way

func stop() -> void:
	_left = 0.0

func busy() -> bool:
	return absf(stick) > DEAD or absf(_left) >= 1.0

## Bir karelik yol; kutu kıpırdadıysa doğru.
func tick(delta: float, s: ScrollContainer) -> bool:
	if s != _last:
		_last = s
		_part = 0.0
		_left = 0.0 if s == null else _left
	if s == null or not busy():
		return false
	var way := 0.0
	if absf(stick) > DEAD:
		_left = 0.0
		var push := (absf(stick) - DEAD) / (1.0 - DEAD)
		way = signf(stick) * push * push * SPEED * delta
	else:
		way = _left * minf(GLIDE * delta, 1.0)
		if absf(way) < 1.0:
			way = signf(_left)
		_left -= way
	_part += way
	var whole := int(_part)
	_part -= whole
	var before := s.scroll_vertical
	s.scroll_vertical += whole
	if whole != 0 and s.scroll_vertical == before: # Sonuna gelindi.
		_left = 0.0
	return s.scroll_vertical != before
