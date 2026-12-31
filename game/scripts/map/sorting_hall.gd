extends RefCounted
## Ayıklama salonunun kodla kurulan üç ağı (MAP_030): kırk gözlü dolap, gözlerindeki mektuplar, şeride inen baskı. Boyası MDL_091 takımının
## atlasındandır, ayrı dosya inmez; her biri tek yüzeydir. Yer ve hareket map/mechanics/sorting_floor.gd'dedir.

const Office := preload("res://game/scripts/map/last_office.gd")
const COLS := 8
const ROWS := 5
const CELL := Vector2(0.45, 0.44)
const BASE := 0.62 ## İlk gözün alt kenarı.
const DEEP := 0.62

static func _tool() -> SurfaceTool:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	return st

static func _cell(col: int, row: int) -> Vector3:
	return Vector3((col - COLS * 0.5 + 0.5) * CELL.x, BASE + (row + 0.5) * CELL.y, 0)

## Bir şeridin başındaki dolap: sekiz sütun, beş sıra. Yüzü salona (+Z) dönüktür; altında mektubun banda düştüğü ağız, üstünde şeridin numarası.
static func cabinet() -> Mesh:
	var st := _tool()
	var wide := COLS * CELL.x
	var high := ROWS * CELL.y
	Office.box(st, Vector3(0, BASE + high * 0.5, -DEEP * 0.5), Vector3(wide, high, 0.05), Office.DARK)
	for n in COLS + 1:
		var edge := n in [0, COLS]
		Office.box(st, Vector3((n - COLS * 0.5) * CELL.x, BASE + high * 0.5, 0), Vector3(0.12 if edge else 0.035, high, DEEP + (0.08 if edge else 0.0)), Office.PLANK)
	for n in ROWS + 1:
		Office.box(st, Vector3(0, BASE + n * CELL.y, 0), Vector3(wide, 0.035, DEEP), Office.WOOD)
		if n < ROWS: # Pirinç etiket şeridi: her sıranın köyleri.
			Office.box(st, Vector3(0, BASE + n * CELL.y, DEEP * 0.5 + 0.012), Vector3(wide - 0.1, 0.05, 0.02), Office.BAR)
	Office.box(st, Vector3(0, BASE * 0.5, 0), Vector3(wide + 0.12, BASE, DEEP + 0.1), Office.WOOD)
	Office.box(st, Vector3(0, 0.30, DEEP * 0.5 + 0.07), Vector3(wide * 0.62, 0.34, 0.05), Office.IRON) # Banda açılan ağız
	Office.box(st, Vector3(0, 0.28, DEEP * 0.5 + 0.10), Vector3(wide * 0.54, 0.20, 0.03), Office.DARK)
	var top := BASE + high
	Office.box(st, Vector3(0, top + 0.09, 0.03), Vector3(wide + 0.30, 0.18, DEEP + 0.20), Office.WOOD)
	Office.box(st, Vector3(0, top + 0.20, 0.03), Vector3(wide + 0.36, 0.05, DEEP + 0.26), Office.BRASS)
	Office.box(st, Vector3(0, top + 0.42, 0.10), Vector3(0.82, 0.42, 0.10), Office.BRASS) # Şeridin levhası
	Office.box(st, Vector3(0, top + 0.42, 0.16), Vector3(0.62, 0.26, 0.02), Office.IVORY)
	return _commit(st)

## Gözlerdeki mektuplar. Ortadaki göz ("Not found") tıkış tıkıştır; bazıları hiç dolmamıştır.
static func letters() -> Mesh:
	var st := _tool()
	for row in ROWS:
		for col in COLS:
			var turn := (row * 5 + col * 3) % 7
			var count: int = 3 if row == 2 and col in [3, 4] else [0, 1, 2, 1, 2, 1, 2][turn]
			for n in count:
				var at := _cell(col, row) + Vector3((n - (count - 1) * 0.5) * 0.10, -0.05 - 0.02 * n, DEEP * 0.5 - 0.16 + 0.03 * n)
				Office.box(st, at, Vector3(0.045, 0.30, 0.24), Office.IVORY, Basis(Vector3.BACK, (turn - 3) * 0.07 + n * 0.05))
	return _commit(st)

## Baskı: şerit boyunca demir tabla, altında damga kaburgaları, üstünde üç vida. Ortası sıfırdadır.
static func press(long: float, wide: float) -> Mesh:
	var st := _tool()
	Office.box(st, Vector3(0, 0.34, 0), Vector3(wide, 0.22, long), Office.IRON)
	for side: float in [-1.0, 1.0]:
		Office.box(st, Vector3(side * (wide * 0.5 - 0.10), 0.48, 0), Vector3(0.14, 0.12, long), Office.BAR)
	var count := int(long / 2.0)
	for n in count:
		var z := (n - (count - 1) * 0.5) * long / count
		Office.box(st, Vector3(0, 0.12, z), Vector3(wide * 0.92, 0.24, long / count * 0.72), Office.DARK)
		Office.box(st, Vector3(0, 0.50, z), Vector3(wide * 0.86, 0.10, 0.16), Office.BRASS)
		if n % 4 == 1:
			Office.box(st, Vector3(0, 1.9, z), Vector3(0.34, 3.0, 0.34), Office.BAR, Basis(Vector3.UP, 0.78))
			Office.box(st, Vector3(0, 0.62, z), Vector3(0.9, 0.16, 0.9), Office.IRON)
	return _commit(st)

static func _commit(st: SurfaceTool) -> Mesh:
	st.generate_tangents()
	return st.commit()
