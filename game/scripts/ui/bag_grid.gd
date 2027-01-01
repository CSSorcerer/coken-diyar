extends "res://game/scripts/ui/lazy_leaf.gd"
## Çantanın ya da sandığın kayan ızgarası: satırlar eşya çoğaldıkça aşağı uzar. Çanta, satıcı ve sandık ekranları kullanır.
## Süzgeç açıkken yalnız o türdekiler, yan yana dizilerek gösterilir; eşyaların gerçek yeri değişmez.

const Kit := preload("res://game/scripts/ui/ui_kit.gd")
const List := preload("res://game/scripts/ui/ui_list.gd")
const ItemBoard := preload("res://game/scripts/ui/item_board.gd")
const Inventory := preload("res://game/scripts/items/inventory.gd")
const BAR := 16.0 ## Kaydırma çubuğuna ızgaranın sağında kalan yer.
const SWIPE := 24.0 ## Parmak bu kadar kayınca kaydırma başlar; titreyen dokunuş seçer.
const ALL := "hepsi"
## Süzgeç -> {yuvalar, simge, adı}
const KINDS := {
	ALL: {"yuva": [], "simge": "canta", "ad": "UI_FILTER_ALL"},
	"silah": {"yuva": ["silah", "yan_el"], "simge": "yuva_silah", "ad": "UI_FILTER_ARMS"},
	"zirh": {"yuva": ["baslik", "zirh", "eldiven", "kemer", "ayakkabi"], "simge": "yuva_zirh", "ad": "UI_FILTER_ARMOUR"},
	"taki": {"yuva": ["yuzuk", "muska"], "simge": "yuva_yuzuk", "ad": "UI_FILTER_JEWELLERY"},
	"tas": {"yuva": ["tas", "run"], "simge": "yuva_tas", "ad": "UI_FILTER_GEMS"},
}

var board: ItemBoard
var _bag: RefCounted
var _cell := 60.0
var _at := {} ## satır -> [[eşyanın sırası, yeri]]
var _hang := Callable() ## (düğme, eşya, sıra): ekran düğmeye kendi işlerini bağlar.

## `at`: sol üst köşe, `rows`: bir bakışta görünen satır. Kaydırma yeri `host`ta `key` adıyla durur.
static func put(stage: Control, bag: RefCounted, at: Vector2, rows: int, cell: float, host: Node, key: String, kind: String, press: Callable, hang: Callable) -> Control:
	var out: Control = new()
	out._bag = bag
	out._cell = cell
	var used: int = out._lay_out(kind)
	var all := maxi(rows, used + 1 if kind == ALL else used) # Altta hep boş bir satır: oraya da taşınabilsin.
	List.page(stage, Rect2(at, Vector2(Inventory.WIDTH * cell + BAR, rows * cell)), all * cell, host, key, out)
	(out.get_parent() as ScrollContainer).scroll_deadzone = int(SWIPE)
	out.board = ItemBoard.new(bag)
	out.add_child(out.board)
	if Kit.phone:
		out.board.mouse_filter = Control.MOUSE_FILTER_PASS
	out._hang = hang
	out.turned.connect(out._tidy)
	out.start(all, cell, out._row.bind(press))
	out._bar.value_changed.connect(func(_v: float) -> void: out._look_under.call_deferred())
	return out

## Eşyaların bu görünüşteki yeri; kaplanan satır sayısını döner.
func _lay_out(kind: String) -> int:
	if kind == ALL:
		for i: int in _bag.bag.size():
			_at.get_or_add(int(_bag.bag[i]["y"]), []).append([i, int(_bag.bag[i]["x"])])
		return _bag.rows_used()
	var rows := PackedInt32Array()
	var hints := {}
	for i: int in _bag.bag.size():
		var item: Dictionary = _bag.bag[i]["esya"]
		if _bag.items[item["item"]]["yuva"] in KINDS[kind]["yuva"]:
			var at: Vector2i = Inventory.seat(rows, _bag.size_of(item), hints)
			_at.get_or_add(at.y, []).append([i, at.x])
	return rows.size()

## Tekerlekle kayınca farenin altına gelen yeni eşyanın bilgisi açılır, eskisininki kapanır. Kol ve klavyede çerçeve karar verir.
func _look_under() -> void:
	var pad := get_tree().get_first_node_in_group("odak") if is_inside_tree() else null
	if pad and not Kit.phone and not pad.shows():
		get_viewport().update_mouse_cursor_state()

func _row(y: int, press: Callable) -> Array:
	var out := []
	var here: Array = _at.get(y, [])
	here.sort_custom(func(a: Array, b: Array) -> bool: return a[1] < b[1])
	for one: Array in here:
		var i: int = one[0]
		var item: Dictionary = _bag.bag[i]["esya"]
		var b := board.add(item, Rect2(Vector2(one[1], y) * _cell, Vector2(_bag.size_of(item)) * _cell - Vector2.ONE), press.bind(i))
		_hang.call(b, item, i)
		out.append(b)
	return out

## Görünen kareler çizilir; Tab sırası yukarıdan aşağı kalır.
func _tidy() -> void:
	board.forget()
	board.clear_grid()
	board.grid(Vector2(0, first * _cell), Inventory.WIDTH, last - first + 1, _cell)
	var n := 0
	for b: Node in parts():
		board.move_child(b, n)
		n += 1

## Sahnedeki yerin hücresi (kesirli).
func cell_of(at: Vector2) -> Vector2:
	return (at - (get_parent() as Control).position + Vector2(0, _bar.value)) / _cell

func view() -> Rect2:
	var box := get_parent() as Control
	return Rect2(box.position, Vector2(Inventory.WIDTH * _cell, box.size.y))

func can_scroll() -> bool:
	return _bar.max_value > _bar.page + 1.0

## Sürüklenen eşya alt ya da üst kenara dayanınca ızgara o yana akar.
func nudge(at: Vector2, delta: float) -> void:
	var box := view()
	if box.has_point(at):
		_bar.value += (float(at.y > box.end.y - _cell * 0.5) - float(at.y < box.position.y + _cell * 0.5)) * _cell * 7.0 * delta

## Sıradaki süzgeç (düğmeyle dönen dar ekranlar için).
static func after(kind: String) -> String:
	var all := KINDS.keys()
	return all[(all.find(kind) + 1) % all.size()]
