extends RefCounted
## Renge bakmadan okunan işaretler (renk körlüğü kipi): eşyanın sol alt köşesinde nadirlik kadar baklava, taşta çerçeve, rünü çubuk; iksirde artı ve damla.
## Hepsi atlasın beyaz parçasıyla çizilir: eşyalarla aynı çizime girer.

const Kit := preload("res://game/scripts/ui/ui_kit.gd")
const Legible := preload("res://game/scripts/ui/legible.gd")
const PIPS := {"buyulu": 1, "nadir": 2, "set": 3, "benzersiz": 4}
const BACK := Color(0.03, 0.02, 0.05, 0.92)
const STEP := 11.0
const LOCK := 34.0 ## Kilidin ve payının eni (lock_mark.gd).

## `box`: eşyanın kutusu. Sıradan eşyada işaret yoktur.
static func draw(ci: CanvasItem, item: Dictionary, box: Rect2, alpha := 1.0) -> void:
	if not Legible.marks:
		return
	var rank: String = "benzersiz" if item.get("soz", "") != "" else item["nadirlik"]
	var pips: int = PIPS.get(rank, 1 if rank in ["tas", "run"] else 0)
	if pips == 0:
		return
	# Dar eşyada asma kilit (sağ alt köşe) varsa baklavalar sol kenar boyunca yukarı dizilir.
	var up := item.has("kilit") and box.size.x < pips * STEP + LOCK
	var step := minf(STEP, ((box.size.y if up else box.size.x) - 6.0) / pips)
	var long := pips * step + 4.0
	var at := Vector2(box.position.x + 2.0, box.end.y - 2.0 - (long if up else 14.0))
	Kit.draw(ci, "beyaz", Rect2(at, Vector2(14, long) if up else Vector2(long, 14)), Color(BACK, BACK.a * alpha))
	var tint := Color(Legible.COLORS[rank], alpha)
	for k in pips:
		var far := 2.0 + step * (k + 0.5)
		var mid := at + (Vector2(7, far) if up else Vector2(far, 7))
		if rank == "run":
			Kit.draw(ci, "beyaz", Rect2(mid - Vector2(2, 5), Vector2(4, 10)), tint)
		elif rank == "tas":
			Kit.draw(ci, "beyaz", Rect2(mid - Vector2(5, 5), Vector2(10, 10)), tint)
			Kit.draw(ci, "beyaz", Rect2(mid - Vector2(2.5, 2.5), Vector2(5, 5)), Color(BACK, alpha))
		else:
			Kit.draw_turned(ci, "beyaz", mid, Vector2.ONE * step * 0.68, PI * 0.25, tint)

## İksir ve küre: can artı, mana baklava.
static func vital(ci: CanvasItem, kind: String, mid: Vector2, size: float) -> void:
	if not Legible.marks:
		return
	for edge: float in [3.0, 0.0]:
		var tint := BACK if edge > 0.0 else Color.WHITE
		if kind == "can":
			Kit.draw(ci, "beyaz", Rect2(mid - Vector2(size * 0.5, size * 0.17), Vector2(size, size * 0.34)).grow(edge * 0.5), tint)
			Kit.draw(ci, "beyaz", Rect2(mid - Vector2(size * 0.17, size * 0.5), Vector2(size * 0.34, size)).grow(edge * 0.5), tint)
		else:
			Kit.draw_turned(ci, "beyaz", mid, Vector2.ONE * (size * 0.72 + edge), PI * 0.25, tint)
