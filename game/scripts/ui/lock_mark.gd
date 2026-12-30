extends RefCounted
## Kilitli eşyanın köşesindeki asma kilit. Rengiyle değil biçimiyle okunur; atlasın "beyaz" parçasından çizilir, çizim çağrısı artmaz.

const Kit := preload("res://game/scripts/ui/ui_kit.gd")
const DARK := Color(0.05, 0.03, 0.06, 0.92)
const HOLE := Color(0.12, 0.07, 0.05)

static func draw(ci: CanvasItem, box: Rect2, alpha := 1.0) -> void:
	var u := (minf(box.size.x, box.size.y) * 0.36 if Kit.phone else 19.0) / 10.0 # Kilit 10x12 birimdir.
	var at := box.end - Vector2(11.5, 13.5) * u
	for edge: float in [1.0, 0.0]: # Önce koyu gölge, sonra pirinç.
		var tint := Color(DARK, DARK.a * alpha) if edge > 0.0 else Color(Kit.GOLD, alpha)
		for part: Rect2 in [Rect2(2, 0, 6, 1.7), Rect2(2, 0, 1.7, 6), Rect2(6.3, 0, 1.7, 6), Rect2(0.5, 5, 9, 7)]:
			Kit.draw(ci, "beyaz", Rect2(at + part.position * u, part.size * u).grow(edge * 1.1 * u), tint)
	Kit.draw(ci, "beyaz", Rect2(at + Vector2(4.2, 6.8) * u, Vector2(1.6, 3.2) * u), Color(HOLE, alpha))
