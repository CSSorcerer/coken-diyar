extends RefCounted
## Sıradaki bölgenin ön hazırlığı (packs.gd iki saniyede bir çağırır): takımı ve canavarları, oyuncu o bölgeye yürürken
## tek tek hazırlanır; merdivendeki takılma kısalır. Yakında uyanık canavar varken iş yapılmaz: dövüşte takılma olmasın.

const Models := preload("res://game/scripts/map/models.gd")
const Acts := preload("res://game/scripts/core/acts.gd")
const Theme_ := preload("res://game/scripts/map/theme.gd")
const PoseBank := preload("res://game/scripts/enemies/pose_bank.gd")
const Land := preload("res://game/scripts/map/mechanics/mechanics.gd")
const Tales := preload("res://game/scripts/map/mechanics/tales.gd")
const Settings := preload("res://game/scripts/core/settings.gd")
const MORE := {"tales_road": ["tales_yard"], "tales_forest": ["tales_grove", "tales_chapel"]} ## Hikâye betiğinin sonradan açtıkları.
const CALM := 14.0 ## Bu kadar yakında canavar yoksa (m) sakin sayılır.

static var _map := ""
static var _files: Array = [] ## Önceden yüklenecek dosyalar (yalnız bilgisayar).
static var _beasts: Array = []
static var _kept: Array = []
static var _learned := {} ## Derlenmiş bölge betikleri: yol -> betik. Hep durur, küçüktür.

static func step(main: Node, packs: Node) -> void:
	var db: Node = main.get_node("/root/Db")
	var next: String = Acts.leads(db, db.get_data(main.map_id))
	if _calm(main) and _learn([main.map_id, next].filter(func(id: String) -> bool: return id != "").map(func(id: String) -> Dictionary: return db.get_data(id))):
		return
	if next == "" or not packs.has_act(packs.act_of(next)):
		return
	if next != _map:
		_plan(db, next)
	elif _calm(main):
		_work()

## Bölgenin mekanik ve hikâye betikleri ilk girişte derlenirdi (15-30 ms): her çağrıda biri önceden açılır. Hepsi hazırsa false.
static func _learn(maps: Array) -> bool:
	for map: Dictionary in maps:
		for path in scripts_of(map):
			if not _learned.has(path):
				_learned[path] = load(path)
				return true
	return false

static func scripts_of(map: Dictionary) -> Array:
	var names := (map.get("mekanik", []) as Array).map(func(row: Dictionary) -> String: return Land.KINDS.get(row["tur"], ""))
	if map.get("cokme_gorunum", "") == "buz":
		names.append(Land.KINDS["buz_cokmesi"])
	var tale: String = Tales.SETS.get(Theme_.of(map["gorunum"]).get("duzen", ""), "")
	names.append_array(["tales", tale] + MORE.get(tale, []))
	return names.filter(func(one: String) -> bool: return one != "").map(func(one: String) -> String: return "res://game/scripts/map/mechanics/%s.gd" % one)

static func _plan(db: Node, next: String) -> void:
	_map = next
	_kept.clear()
	_files.clear()
	var map: Dictionary = db.get_data(next)
	if OS.has_feature("pc"): # Webde iş parçacığı yoktur ve iki bölgenin atlası telefonun belleğine ağırdır.
		var look: Dictionary = Theme_.of(map["gorunum"])
		for kit: String in [look["takim"], look.get("yikim", {}).get("takim", "")]:
			if kit == "" or not Models.SETS.has(kit):
				continue
			for path: String in ["models/%s.glb" % kit, "models/%s_sade.glb" % kit, "textures/%s_renk.jpg" % Models.SETS[kit], "textures/%s_kabartma.png" % Models.SETS[kit]]:
				if ResourceLoader.exists("res://assets/" + path):
					_files.append("res://assets/" + path)
					if _behind():
						ResourceLoader.load_threaded_request(_files[-1])
	_beasts = []
	for id: String in map.get("dusmanlar", []) + [map.get("boss", "")]:
		if db.has_id(id) and not _beasts.has(db.get_data(id)["model"]) and ResourceLoader.exists("res://assets/models/%s.glb" % db.get_data(id)["model"]):
			_beasts.append(db.get_data(id)["model"])

## Arka iş parçacığında yüklenebilir mi? Ekransız çizicinin (sınamalar) ağ kimlikleri iş parçacığına güvenli değildir: iki iplik aynı anda
## ağ kurunca bellek bozulur, motor signal 11 ile çöker. Gerçek çizicide (opengl3) böyle bir bozulma yok.
static func _behind() -> bool:
	return DisplayServer.get_name() != "headless"

## Her çağrıda en çok bir ağır iş.
static func _work() -> void:
	if not _behind() and not _files.is_empty():
		_kept.append(load(_files.pop_front()))
		return
	for path: String in _files.duplicate():
		if ResourceLoader.load_threaded_get_status(path) != ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			_kept.append(ResourceLoader.load_threaded_get(path))
			_files.erase(path)
	while not _beasts.is_empty():
		var model: String = _beasts.pop_back()
		var known: bool = PoseBank._sets.has(model)
		PoseBank.body(model, Settings.quality())
		if not known:
			return

static func _calm(main: Node) -> bool:
	if main.town.inside:
		return true
	var swarm: RefCounted = main.swarm_view.swarm
	for i in swarm.count():
		if swarm.pos[i].distance_squared_to(main.player.position) < CALM * CALM:
			return false
	return true
