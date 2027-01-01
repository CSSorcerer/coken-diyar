extends Control
## "Yerde ganimet kaldı": bölge silinmeden (ya da dönülmez olmadan), oyun kapanmadan önce bir kez sorar. Kendiliğinden olan geçişler sormaz.
## Ne zaman kaybolur: town/reach.gd `abandons`. Hangi nadirlik sayılır, kaç ad yazılır: denge.json `geride`.

const Kit := preload("res://game/scripts/ui/ui_kit.gd")
const ItemText := preload("res://game/scripts/items/item_text.gd")
const SHEET := Rect2(290, 70, 700, 580)

static var on := DisplayServer.get_name() != "headless" ## Ekransız yürüyüş sınamaları sorusuz geçer.

var main: Node
var rules := {}
var _panel: Control
var _go := Callable()
var _page := false ## Sayfaya en son söylenen: yerde değerli eşya var mı (web).
var _look := 0.0
var _passed := false ## Cevap "bırak" oldu, iş sürüyor: aynı karar yeniden sorulmaz.

func _ready() -> void:
	name = "Geride"
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	rules = Db.read_json("res://data/denge.json")["geride"]

## `go`: gidiş. Kaybolacak değerli bir şey yoksa hemen çalışır.
func ask(go: Callable, lost := true) -> void:
	if not lost or not stop(go):
		go.call()

## Soru açıldıysa true; "bırak" denince `go` baştan çağrılır.
func stop(go: Callable) -> bool:
	if _passed or not on:
		return false
	if _panel:
		return true
	var left := valuables()
	if left.is_empty():
		return false
	for screen in get_parent().get_children(): # Karar başka ekrandan geldiyse (kahraman, zorluk) o kapanır.
		if screen.get("_panel") != null:
			Kit.leave(screen.get("_panel"))
			screen.set("_panel", null)
	_go = go
	get_tree().paused = true
	_build(left)
	Kit.enter(_panel, "SFX_007")
	return true

## Oyun kapanırken sorar: yerdeki eşya kayda girmez. Soru açıkken ikinci kapatış geçer, oyuncu hapsolmaz.
func hold_quit(go: Callable) -> bool:
	return is_inside_tree() and _panel == null and not main.town.passage.busy and stop(go)

## Web: sekme kapanırken oyun soramaz, soruyu tarayıcı sorar (tools/web/kabuk.html, diyarYerde). Telefon tarayıcıları sormayabilir.
func _process(delta: float) -> void:
	_look -= delta
	if _look > 0.0 or not OS.has_feature("web"):
		return
	_look = 0.5
	_tell_page(not valuables().is_empty())

func _exit_tree() -> void:
	_tell_page(false)

func _tell_page(left: bool) -> void:
	if left != _page:
		_page = left
		JavaScriptBridge.eval("window.diyarYerde = %s" % str(left), true)

## Yerde kalan değerliler, en değerlisi başta. Kurye'nin kendi attığı sayılmaz.
func valuables() -> Array:
	if not main.town.reach.reachable():
		return []
	var ranks: Array = rules["nadirlik"]
	var out: Array = []
	for drop: Dictionary in main.ground_loot.drops:
		var entry: Dictionary = drop["veri"]
		if entry["tur"] == "esya" and not entry.has("atildi") and ranks.has(entry["esya"]["nadirlik"]):
			out.append(entry["esya"])
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return ranks.find(a["nadirlik"]) < ranks.find(b["nadirlik"]))
	return out

func _build(left: Array) -> void:
	_panel = Kit.screen(self)
	var stage := Kit.stage(_panel)
	var shown := left.slice(0, int(rules["ad_sayisi"]))
	Kit.layer(stage, _paint.bind(shown))
	Kit.label(stage, tr("UI_LEFT_TITLE"), SHEET.position + Vector2(44, 30), 38, "MurekkepBaslik")
	Kit.label(stage, tr("UI_LEFT_TEXT") % tr(main.map_id + "_NAME"), SHEET.position + Vector2(44, 88), 21, "Murekkep", Color.TRANSPARENT, 610.0)
	if left.size() > shown.size():
		Kit.label(stage, tr("UI_OFFICE_MORE") % (left.size() - shown.size()), SHEET.position + Vector2(112, 172 + shown.size() * 54), 21, "Murekkep", Color(Kit.INK, 0.75))
	Kit.closer(stage, close, Vector2(SHEET.end.x - 84, SHEET.position.y - 10))
	Kit.button(stage, tr("UI_GO_BACK"), Rect2(SHEET.position + Vector2(40, 460), Vector2(360, 88)), close, "", 26)
	Kit.button(stage, tr("UI_LEAVE_IT"), Rect2(SHEET.position + Vector2(416, 460), Vector2(244, 88)), leave_it, "Satir", 24)

func _paint(ci: Control, shown: Array) -> void:
	Kit.nine(ci, "panel", SHEET.grow(16))
	Kit.nine(ci, "kagit", SHEET)
	for n in shown.size():
		var id: String = shown[n]["item"]
		Kit.draw_fit(ci, Kit.item_icon(id, main.inventory.items[id]["yuva"]), Rect2(SHEET.position + Vector2(44, 164 + n * 54), Vector2(54, 50)))
	for n in shown.size():
		Kit.write(ci, SHEET.position + Vector2(112, 197 + n * 54), ItemText.named(shown[n]), 540, 24, ItemText.ink(shown[n]), HORIZONTAL_ALIGNMENT_LEFT, false, false)

## Geri dön: hiçbir şey olmaz, oyun kaldığı yerden sürer.
func close() -> void:
	if _panel == null:
		return
	Kit.leave(_panel)
	_panel = null
	_go = Callable()
	get_tree().paused = false

func leave_it() -> void:
	var go := _go
	close()
	_passed = true
	go.call()
	_passed = false
