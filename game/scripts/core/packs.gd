extends Node
## Perde paketleri (GDD 11): web sürümünde ilk bölgeden (MAP_009) sonrasının takımı, canavarı ve müziği ayrı iner (data/paketler.json,
## tools/paketler.py yazar). Oyuncu önceki perdedeyken arkada indirilir; yola yetişmezse geçişte bekleme ekranı çıkar.
## Kurye'den başka kahramanın modeli, atlası ve sesi de böyledir (paket 102, 103): kahraman ekranında seçilince iner, kayıttaki
## kahramanınki açılışta (boot.gd). Portreler ana pakettedir.
## Bilgisayar ve Android sürümünde her dosya içeridedir: `has_act` hep doğrudur.

signal arrived(act: int)

const List := preload("res://game/scripts/core/pack_list.gd")
const WaitScreen := preload("res://game/scripts/ui/road_screen.gd")
const Ahead := preload("res://game/scripts/core/ahead.gd")
const LOOK_EVERY := 2.0 ## Oyuncunun hangi perdede olduğuna bu aralıkla bakılır (sn).
const REST := [3.0, 8.0, 20.0, 60.0] ## Başarısız indirmeden sonra bekleme (sn).

const LAST := 5 ## Ana yolun son paketi; 6 ek boss'undur, yalnız taşı uyanınca iner.

enum { IDLE, COMING, BROKEN, STALE } ## STALE: yayın yenilendi, sayfa tazelenmeli.

var folder := "" ## Doluysa paketler buradan okunur (sınama; web dışında).
var state := IDLE
var lost := false ## Bağlantı koptu, yeniden deneniyor.
var _here := {} ## Paket -> yerinde mi.
var _queue: Array[int] = [] ## İnecek paketler, sırayla.
var _part := 0.0 ## Şu an inenin oranı.
var _rest := 0.0
var _tries := 0
var _look := 0.0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

func _db() -> Node: # Adıyla değil yoluyla: betik testte de tek başına kurulabilsin.
	return get_node("/root/Db")

func act_of(map: String) -> int: # 4. perdenin ikinci yarısı ayrı pakettir: haritanın `paket` alanı.
	var data: Dictionary = _db().get_data(map)
	return int(data.get("paket", data.get("perde", 1)))

## Perdenin bütün dosyaları elde mi?
func has_act(act: int) -> bool:
	return _missing(act).is_empty()

func _missing(act: int) -> Array[int]:
	var out: Array[int] = []
	for pack: float in List.plan().get(str(act), {}).get("gerek", []):
		if not _has(int(pack)):
			out.append(int(pack))
	return out

func _has(pack: int) -> bool:
	if not _here.has(pack):
		_here[pack] = (List.plan()[str(pack)]["dosya"] as Array).all(func(path: String) -> bool: return ResourceLoader.exists("res://" + path))
	return _here[pack]

## Perdeyi arkada indirir. `progress`: her karede 0-1 oranla çağrılır, bitince 1 ile son kez.
func fetch(act: int, progress := Callable()) -> void:
	for pack in _missing(act):
		if not _queue.has(pack):
			_queue.append(pack)
	if progress.is_valid():
		progress.call(ratio(act))

## Perdenin inen oranı.
func ratio(act: int) -> float:
	var need: Array = List.plan().get(str(act), {}).get("gerek", [])
	if need.is_empty():
		return 1.0
	var sum := 0.0
	for pack: float in need:
		sum += 1.0 if _has(int(pack)) else (_part if not _queue.is_empty() and _queue[0] == int(pack) else 0.0)
	return sum / need.size()

## Bölgeye geçmeden sorulur: hazırsa doğru döner. Değilse bekleme ekranını açar ve yol tamamlanınca `go` ile yeniden dener.
func open_road(map: String, go: Callable) -> bool:
	var act := act_of(map)
	if has_act(act):
		return true
	_rest = 0.0
	_tries = 0
	fetch(act)
	if get_node_or_null("Yol") == null:
		var screen := WaitScreen.new()
		screen.name = "Yol"
		add_child(screen)
		screen.setup(self, act, go)
	return false

## Kahramanın dosyaları elde mi?
func has_hero(class_id: String) -> bool:
	return List.pack_of(class_id) == 0 or has_act(List.pack_of(class_id))

## Kahramanla sahne kurulmadan sorulur: hazırsa `go` hemen çağrılır, değilse zırhı gelince.
## `must`: geri dönülecek kahraman yok (silindi), ekranda dönüş düğmesi olmaz.
func open_hero(class_id: String, go: Callable, must := false) -> void:
	if has_hero(class_id):
		go.call()
		return
	var pack := List.pack_of(class_id)
	_rest = 0.0
	_tries = 0
	if state != COMING: # Perde sırada beklesin, önce kahraman gelir.
		_queue.erase(pack)
		_queue.push_front(pack)
	else:
		fetch(pack)
	if get_node_or_null("Yol") == null:
		var screen := WaitScreen.new()
		screen.name = "Yol"
		screen.face = class_id
		add_child(screen)
		screen.setup(self, pack, go)
		screen.set_back(not must)

func _process(delta: float) -> void:
	_look -= delta
	if _look <= 0.0:
		_look = LOOK_EVERY
		_foresee()
	if _queue.is_empty():
		return
	if _rest > 0.0:
		_rest -= delta
		return
	if state != COMING:
		if state == STALE:
			return
		state = COMING
		lost = false
		_part = 0.0
		_start(_queue[0])
		return
	var at := _status(_queue[0])
	if at == -2.0:
		state = STALE
	elif at < 0.0:
		_failed()
	elif at < 2.0 or at >= 3.0:
		lost = at >= 3.0
		_part = at - 3.0 if lost else at
	elif _open(_queue[0]):
		state = IDLE
		_tries = 0
		get_node("/root/Audio").forget_missing()
		arrived.emit(_queue.pop_front())
	else:
		_failed()

func _failed() -> void:
	state = BROKEN
	lost = true
	_rest = REST[mini(_tries, REST.size() - 1)]
	_tries += 1

## Oyuncunun bulunduğu, taşını bulduğu ve sıradaki perde indirilir; bölgesi henüz kapalı perde indirilmez.
func _foresee() -> void:
	var main: Node = get_tree().current_scene
	if main == null or not main.get("map_id"):
		return
	var here := act_of(main.map_id)
	var acts: Array[int] = []
	for map: String in main.hero.waypoints:
		acts.append(act_of(map))
	acts.append_array([here, here + 1] if here < LAST else [here])
	acts.sort()
	for act in acts:
		if is_open(act):
			fetch(act)
	Ahead.step(main, self)

## Perdenin oynanabilen bölgesi var mı?
func is_open(act: int) -> bool:
	var db := _db()
	for id: String in db.registry:
		if id.begins_with("MAP_") and db.registry[id]["status"] == "active" and act_of(id) == act and not db.get_data(id).has("deneme"):
			return true
	return false

# --- Kaynak: webde sayfa indirir ve dosya sistemine koyar (tools/web/kabuk.html: diyarPaket, diyarPaketDurum).

func _file(pack: int) -> String:
	return "%s/paket_%d.pck" % [folder, pack]

func _start(pack: int) -> void:
	if OS.has_feature("web"):
		JavaScriptBridge.eval("window.diyarPaket && window.diyarPaket(%d)" % pack, true)

## 0-1 iniyor, 3-4 aynısı ama bağlantı kopuk, 2 dosya yerinde, -1 olmadı, -2 yayın yenilendi.
func _status(pack: int) -> float:
	if OS.has_feature("web"):
		var v: Variant = JavaScriptBridge.eval("window.diyarPaketDurum ? window.diyarPaketDurum(%d) : -1" % pack, true)
		return float(v) if v is float or v is int else -1.0
	return 2.0 if FileAccess.file_exists(_file(pack)) else -1.0

func _open(pack: int) -> bool:
	var done := ProjectSettings.load_resource_pack(_file(pack), false)
	_here.erase(pack)
	return done and _has(pack)

## Sayfayı kayıttan sonra tazeler (yalnız web).
func reload() -> void:
	get_tree().call_group("kayit", "save_game")
	if OS.has_feature("web"):
		JavaScriptBridge.eval("window.diyarYerde = false; window.location.reload()", true)
