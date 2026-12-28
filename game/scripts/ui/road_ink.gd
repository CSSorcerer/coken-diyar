extends RefCounted
## Yolun mürekkep resimleri (assets/arayuz/yol.webp, tools/arayuz/yol.py): perde gravürleri, rota haritasının yerleri, zarflar, mühürler.
## Arayüz atlasından ayrıdır: yalnız perde, geçit ve mektup ekranı kullanır, ilk açılışta yüklenir.

const PATH := "res://assets/arayuz/yol.webp"
const TONES := [Color("5a86c8"), Color("9a6ae0"), Color("7ad0f0"), Color("e08a3a")] ## Perdenin gecesi.

static var _sheet: Texture2D
static var _spots := {}

static func has(name: String) -> bool:
	if _spots.is_empty():
		_spots = JSON.parse_string(FileAccess.get_file_as_string("res://data/yol_resim.json"))
	return _spots.has(name)

static func draw(ci: CanvasItem, name: String, rect: Rect2, tint := Color.WHITE) -> void:
	if not has(name):
		return
	if _sheet == null:
		_sheet = load(PATH)
	var r: Array = _spots[name]
	ci.draw_texture_rect_region(_sheet, rect, Rect2(r[0], r[1], r[2], r[3]), tint)

## Oranını bozmadan kutuya ortalar.
static func fit(ci: CanvasItem, name: String, box: Rect2, tint := Color.WHITE) -> void:
	if not has(name):
		return
	var from := Vector2(_spots[name][2], _spots[name][3])
	var size := from * minf(box.size.x / from.x, box.size.y / from.y)
	draw(ci, name, Rect2(box.position + (box.size - size) * 0.5, size), tint)
