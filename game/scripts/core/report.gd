extends Node
## Hata günlüğü ve hata bildirimi metni (ilk autoload: öteki parçalar açılırken de dinler). Hiçbir yere bir şey yollanmaz: metin yalnız ekranda durur ve oyuncu isterse kopyalanır (ui/report_screen.gd).
## Hatalar user://errors.json'da da durur ki çöken oyunun hataları sonraki açılışta okunsun. Kişisel iz `scrub` ile silinir. Metin İngilizcedir: ekranda görünür.

const LIMIT := 20 ## Tutulan ayrı hata.
const FIRST := 5 ## İlk hatalar yerini kaptırmaz: asıl neden çoğu kez onlardır.
const PER_LINE := 3 ## Aynı betik satırından gelen ayrı yazı; fazlası sonuncusuna sayılır.
const LONG := 240 ## Bir hatanın en uzun yazısı.
const HEAVY := 65536 ## Bundan büyük günlük dosyası bizim değildir, okunmaz.
const FRESH_MS := 5000 ## Yeni hata en sık bu arayla diske yazılır.
const REPEAT_MS := 30000 ## Yalnız sayı arttıysa.
const CARRY := 3 ## Eski hatalar en çok bu kadar açılış taşınır.
const KINDS := ["error", "warning", "script error", "shader error", "page error"]
const COMMON := ["user", "users", "root", "admin", "administrator", "guest", "game", "home", "public", "default", "player", "localhost", "ubuntu", "android", "windows", "desktop", "laptop", "error", "script"] ## Kimseyi ele vermeyen adlar.

static var path := "user://errors.json"
static var errors: Array[Dictionary] = [] ## {"tur", "yer", "yazi", "sayi", "an", "son"}; an ve son: açılıştan beri ms.
static var before := {} ## Önceki açılış: {"errors", "closed", "ago"}; bilinmiyorsa boş.

static var _known := {} ## Özet -> hata: tekrar eden hata yalnız sayılır.
static var _lock := Mutex.new()
static var _busy := false ## Dinlerken çıkan hata yeniden dinlenmez.
static var _dirty := 0 ## 1 sayı arttı, 2 yeni hata.
static var _wrote := -REPEAT_MS
static var _ear: Ear
static var _names := {} ## Oyuncunun yazdığı kahraman adları; silinen de oyun kapanana dek saklanır.
static var _rules: Array = []

## Motor her iş parçacığından çağırabilir. Burada yazdırma ve hata üretecek iş yok.
class Ear extends Logger:
	var to: Callable
	func _log_error(_function: String, file: String, line: int, code: String, rationale: String, _notify: bool, type: int, traces: Array[ScriptBacktrace]) -> void:
		var where := file
		var at := line
		var trace: ScriptBacktrace = traces[0] if not traces.is_empty() and traces[0] != null and traces[0].get_frame_count() > 0 else null
		if trace:
			where = trace.get_frame_file(0)
			at = trace.get_frame_line(0)
		to.call(type, where, at, rationale if rationale != "" else code)

static func hear(kind: int, where: String, line: int, message: String) -> void:
	_lock.lock() # Aynı iş parçacığı yeniden girebilir; onu `_busy` durdurur.
	if not _busy:
		_busy = true
		_note(kind, where, line, message)
		_busy = false
	_lock.unlock()

static func _note(kind: int, where: String, line: int, message: String) -> void:
	var now := Time.get_ticks_msec()
	var key := [kind, where, line, message].hash()
	var entry: Dictionary = _known.get(key, {})
	if entry.is_empty():
		var place := "%s:%d" % [where, line]
		if where.begins_with("res://"): # Motorun kendi satırı bütün push_error'larda aynıdır, orada birleştirilmez.
			var same := errors.filter(func(e: Dictionary) -> bool: return e["yer"] == place and e["tur"] == kind)
			if same.size() >= PER_LINE:
				entry = same.back()
		if entry.is_empty():
			if errors.size() >= LIMIT:
				_forget()
			errors.append({"tur": kind, "yer": place, "yazi": message.left(LONG), "sayi": 1, "an": now, "son": now, "ozet": key})
			_known[key] = errors.back()
			_dirty = 2
			return
	entry["sayi"] += 1
	entry["son"] = now
	_dirty = maxi(_dirty, 1)

## En uzun süredir görülmeyen gider.
static func _forget() -> void:
	var out := FIRST
	for n in range(FIRST, errors.size()):
		if errors[n]["son"] < errors[out]["son"]:
			out = n
	_known.erase(errors[out]["ozet"])
	errors.remove_at(out)

# ---------- Açılış, kapanış, dosya
func _init() -> void:
	start()

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

func _process(_delta: float) -> void:
	if _dirty > 0 and Time.get_ticks_msec() - _wrote >= (FRESH_MS if _dirty == 2 else REPEAT_MS):
		save(false)

func _exit_tree() -> void:
	if _ear:
		OS.remove_logger(_ear)
		_ear = null
		save(true)

## Süreç başına bir kez.
static func start() -> void:
	if _ear:
		return
	_ear = Ear.new()
	_ear.to = hear
	OS.add_logger(_ear)
	before = _past(path)
	save(false) # Kapanışta "closed" yazılmazsa oyun yarıda kesilmiştir.

static func save(closed: bool) -> void:
	_wrote = Time.get_ticks_msec()
	_lock.lock()
	_dirty = 0
	var list: Array = errors.duplicate(true)
	_lock.unlock()
	var data := {"closed": closed, "errors": _clean(list)}
	if not before.is_empty():
		data["before"] = before
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(data))

static func _clean(list: Array) -> Array:
	return list.map(func(e: Dictionary) -> Dictionary: return {"tur": e["tur"], "yer": scrub(e["yer"]), "yazi": scrub(e["yazi"]), "sayi": e["sayi"], "an": e["an"], "son": e["son"]})

## Önceki açılışın günlüğü. Bozuk dosya yok sayılır. Son açılış sorunsuzsa ondan öncekinin hataları taşınır: oyuncu bildirmeye sonra da karar verebilir.
static func _past(from: String) -> Dictionary:
	var file := FileAccess.open(from, FileAccess.READ)
	if file == null or file.get_length() > HEAVY:
		return {}
	var json := JSON.new()
	if json.parse(file.get_as_text()) != OK or not (json.data is Dictionary):
		return {}
	var last := _checked(json.data, 1)
	if last.is_empty() or not last["closed"] or not last["errors"].is_empty():
		return last
	var older: Variant = json.data.get("before")
	if older is Dictionary and (older.get("ago") is float or older.get("ago") is int) and older["ago"] >= 1 and older["ago"] < CARRY:
		var carried := _checked(older, int(older["ago"]) + 1)
		if not carried.is_empty():
			return carried
	return last

static func _checked(data: Dictionary, ago: int) -> Dictionary:
	if not (data.get("errors") is Array) or not (data.get("closed") is bool):
		return {}
	var list := []
	for e: Variant in (data["errors"] as Array).slice(0, LIMIT):
		if e is Dictionary and e.get("yer") is String and e.get("yazi") is String and ["tur", "sayi", "an", "son"].all(func(k: String) -> bool: return e.get(k) is float):
			list.append({"tur": clampi(int(e["tur"]), 0, KINDS.size() - 1), "yer": e["yer"].left(LONG), "yazi": e["yazi"].left(LONG), "sayi": int(e["sayi"]), "an": int(e["an"]), "son": int(e["son"])})
	return {"errors": list, "closed": data["closed"], "ago": ago}

# ---------- Kişisel izler
## Klasör, kullanıcı ve bilgisayar adı, e-posta, IP, adres sorgusu ve kahraman adlarını siler. `words`: silinecek adlar (sınama verir; yoksa bu aygıtınkiler).
static func scrub(text: String, words: Array = private_words()) -> String:
	if _rules.is_empty():
		for rule: Array in [
			["(?i)(?<![a-z])[a-z]:[\\\\/]+(?:users|documents and settings)[\\\\/]+[^\\\\/:*?\"'<>|\\r\\n]+", "<home>"],
			["(?i)/(?:home|users)/[^\\\\/:*?\"'<>|\\r\\n]+", "<home>"],
			["(?i)/(?:run/media|media|volumes)/[^\\\\/:*?\"'<>|\\r\\n]+", "<drive>"],
			["(?i)/storage/(?:emulated/\\d+|[0-9a-f]{4}-[0-9a-f]{4})", "<storage>"],
			["(?i)/data/user(?:_de)?/\\d+", "<app>"],
			["/var/folders/[^/\\s]+/[^/\\s]+", "<temp>"],
			["(?<![\\\\\\w:/])\\\\{2}[^\\\\/:*?\"'<>|\\r\\n]+\\\\+[^\\\\/:*?\"'<>|\\r\\n]+", "<share>"], # Ağ klasörü: \\bilgisayar\klasör.
			["(?i)([a-z][a-z0-9+.-]*://)[^/\\s@\"']+@", "$1"],
			["(?i)(https?://[^\\s?#\"'<>]*)[?#][^\\s\"'<>]*", "$1?<removed>"],
			["[\\p{L}\\p{N}._%+-]+@[\\p{L}\\p{N}-]+(?:\\.[\\p{L}\\p{N}-]+)*\\.\\p{L}{2,}", "<email>"],
			["(?<![\\d.])(?:\\d{1,3}\\.){3}\\d{1,3}(?!\\d|\\.\\d)", "<ip>"],
			["(?i)(?<![\\w:])(?:(?:[0-9a-f]{1,4}:){7}[0-9a-f]{1,4}|(?:[0-9a-f]{1,4}:)+(?::[0-9a-f]{1,4})+|(?:[0-9a-f]{1,4}:)+:|::[0-9a-f]{1,4})(?![\\w:])", "<ip>"],
			["(?i)[0-9a-f]{8}-(?:[0-9a-f]{4}-){3}[0-9a-f]{12}", "<id>"],
		]:
			_rules.append([RegEx.create_from_string(rule[0]), rule[1]])
	for pair: Array in _folders():
		text = text.replacen(pair[0], pair[1]).replacen(pair[0].replace("/", "\\"), pair[1])
	for rule: Array in _rules:
		text = (rule[0] as RegEx).sub(text, rule[1], true)
	for word: String in words:
		# Yalnız bütün sözcük: "ali" adı "alive" sözcüğünü bozmaz.
		if word.length() >= 2 and text.containsn(word):
			text = RegEx.create_from_string("(?i)(?<![\\p{L}\\p{N}])%s(?![\\p{L}\\p{N}])" % _literal(word)).sub(text, "<name>", true)
	return text

static func _literal(word: String) -> String:
	var out := ""
	for letter in word:
		out += letter if letter.to_upper() != letter.to_lower() or letter.is_valid_int() else ("\\x{%x}" % letter.unicode_at(0))
	return out

static func _folders() -> Array:
	var out := []
	for pair: Array in [[OS.get_user_data_dir(), "user:/"], [OS.get_executable_path().get_base_dir(), "<game>"]]:
		if pair[0].length() > 4: # Kök klasör her yolu bozar.
			out.append(pair)
	return out

## Aygıtın ve oyuncunun adları, uzunu önce.
static func private_words() -> Array:
	var out := {}
	for key: String in ["USERNAME", "USER", "LOGNAME", "COMPUTERNAME", "HOSTNAME", "USERDOMAIN"]:
		var word := OS.get_environment(key).strip_edges()
		if word.length() >= 3 and not word.to_lower() in COMMON:
			out[word] = true
	# Kayıt okunmadıysa bu açılışın hatasında ad da olamaz: dosya buradan açılmaz.
	var roster: GDScript = load("res://game/scripts/core/roster.gd")
	for data: Variant in roster._cache.values():
		var heroes: Variant = data.get("kahramanlar") if data is Dictionary else null
		for hero: Variant in heroes if heroes is Array else []:
			if hero is Dictionary and str(hero.get("ad", "")).length() >= 2:
				_names[str(hero["ad"])] = true
	out.merge(_names)
	var list := out.keys()
	list.sort_custom(func(a: String, b: String) -> bool: return a.length() > b.length())
	return list

# ---------- Bildirim
## Kopyalanacak metin. Her yerden çağrılır (ana menü, penceresiz, yarım sahne); bilinmeyen "unknown" yazılır.
static func text(tree: SceneTree) -> String:
	var page := _page()
	var out := PackedStringArray(["CRUMBLING REALM - BUG REPORT", ""])
	_device(out, tree, page)
	out.append("")
	_game(out, _main(tree))
	out.append("")
	_lock.lock()
	var now: Array = errors.duplicate(true)
	_lock.unlock()
	var pages: Array = page.get("hatalar") if page.get("hatalar") is Array else []
	var old_pages := []
	for e: Variant in pages.slice(-20):
		if e is Dictionary:
			var entry := {"tur": 4, "yer": str(e.get("yer", "")), "yazi": str(e.get("yazi", "")).left(LONG), "sayi": int(e.get("sayi", 1)), "an": int(e.get("an", 0)), "son": int(e.get("an", 0))}
			(old_pages if e.get("eski") == true else now).append(entry)
	_list(out, "ERRORS THIS RUN", _clean(now))
	var past: Array = before.get("errors", []) + old_pages
	if not past.is_empty() or before.get("closed") == false:
		out.append("")
		var ago := int(before.get("ago", 1))
		_list(out, "ERRORS OF THE PREVIOUS RUN" if ago == 1 else "ERRORS FROM %d RUNS AGO" % ago, _clean(past))
	return "\n".join(out)

static func _list(out: PackedStringArray, title: String, list: Array) -> void:
	out.append("%s: %s" % [title, "none" if list.is_empty() else str(list.size())])
	for e: Dictionary in list:
		var times := "" if e["sayi"] == 1 else " x%d, last at %s" % [e["sayi"], _clock(e["son"])]
		out.append("- [%s%s] %s: %s" % [_clock(e["an"]), times, KINDS[e["tur"]], e["yazi"].replace("\n", " ")])
		if e["yer"] != "":
			out.append("  at %s" % e["yer"])

static func _clock(ms: int) -> String:
	var s := ms / 1000
	return "%d:%02d:%02d" % [s / 3600, s / 60 % 60, s % 60] if s >= 3600 else "%d:%02d" % [s / 60, s % 60]

static func _device(out: PackedStringArray, tree: SceneTree, page: Dictionary) -> void:
	var web := OS.has_feature("web")
	var version := FileAccess.get_file_as_string("res://version.txt").strip_edges() if FileAccess.file_exists("res://version.txt") else ""
	out.append("Game: %s (%s build)" % [_or(version), "debug" if OS.is_debug_build() else "release"])
	out.append("Engine: Godot %s" % Engine.get_version_info().get("string", "unknown"))
	if web:
		out.append("System: Web, %s" % _or(page.get("sistem")))
		out.append("Browser: %s" % _or(page.get("tarayici")))
	else:
		var name := _or(OS.get_distribution_name())
		var number := OS.get_version_alias()
		out.append("System: %s" % (name if name.contains(number) else "%s %s" % [name, number]))
		if OS.has_feature("mobile"):
			out.append("Model: %s" % _or(OS.get_model_name()))
	var cores := OS.get_processor_count()
	out.append("CPU: %s, %d threads" % ["browser" if web else _or(OS.get_processor_name().strip_edges()), cores])
	var card := RenderingServer.get_video_adapter_name()
	if web and page.get("kart") is String and page["kart"] != "":
		card = page["kart"]
	out.append("GPU: %s" % _or(card))
	out.append("Graphics driver: %s" % _or(RenderingServer.get_video_adapter_api_version()))
	var gb := float(OS.get_memory_info().get("physical", 0)) / 1073741824.0
	if web:
		gb = float(page["bellek"]) if page.get("bellek") is float else 0.0
	out.append("RAM: %s" % ("%.1f GB" % gb if gb > 0.0 else "unknown"))
	out.append("Screen: %s, window %s" % [_size(DisplayServer.screen_get_size()), _size(DisplayServer.window_get_size())])
	var kit: GDScript = load("res://game/scripts/ui/ui_text.gd")
	out.append("Layout: %s" % ("phone (touch)" if kit.phone else "desktop"))
	var settings: GDScript = load("res://game/scripts/core/settings.gd")
	var auto: GDScript = load("res://game/scripts/fx/auto_quality.gd")
	var levels := ["low", "medium", "high"]
	out.append("Quality: %s (%s), auto level %s" % [levels[clampi(settings.quality(), 0, 2)], "chosen by player" if settings.values["kalite"] >= 0.0 else "automatic", levels[clampi(auto.level, 0, 2)] if auto.level >= 0 else "none"])
	out.append("Resolution scale: %d%% x auto %d%%" % [roundi(settings.values["cozunurluk"] * 100.0), roundi(auto.scale * 100.0)])
	var graphics: GDScript = load("res://game/scripts/core/graphics.gd")
	out.append("Graphics options: preset %d%s, %s" % [graphics.preset(), " (custom)" if graphics.custom() else "", ", ".join(PackedStringArray(graphics.data()["secenek"].keys().map(func(key: String) -> String: return "%s %d" % [key, graphics.level(key)])))])
	out.append("FPS: %d" % roundi(Engine.get_frames_per_second()))
	if tree and tree.root:
		out.append("Scene nodes: %d, memory %d MB" % [tree.get_node_count(), roundi(OS.get_static_memory_usage() / 1048576.0)])

static func _game(out: PackedStringArray, main: Node) -> void:
	var map := str(_dig(main, "map_id", ""))
	out.append("Region: %s%s" % [("%s %s" % [map, _said(map + "_NAME")]).strip_edges() if map != "" else "unknown", " (in town)" if _dig(main, "town/inside", false) == true else ""])
	var who := str(_dig(main, "class_id", ""))
	out.append("Hero: %s, level %s" % [("%s %s" % [who, _said(who + "_NAME")]).strip_edges() if who != "" else "unknown", str(_dig(main, "hero/level", "unknown"))])
	var tier := str((load("res://game/scripts/core/difficulty.gd") as GDScript).now)
	out.append("Difficulty: %s" % ({"normal": "Normal", "kabus": "Nightmare", "cehennem": "Hell"}.get(tier, "unknown") if main else "unknown"))
	out.append("Play time this run: %s" % _clock(Time.get_ticks_msec()))
	var roster: GDScript = load("res://game/scripts/core/roster.gd")
	var save_path: String = (load("res://game/scripts/core/save.gd") as GDScript).PATH
	var saved: String = {"yazma": "FAILED, could not write the file", "kenar": "FAILED, an unreadable old save could not be set aside", "": "ok" if roster._last.has(save_path) else "none yet"}.get(roster.fault, "FAILED (%s)" % roster.fault)
	var late: String = (load("res://game/scripts/ui/save_notice.gd") as GDScript).late
	if roster.fault == "" and late != "":
		saved = "FAILED, the browser did not store it (%s)" % late
	out.append("Last save: %s. Kept old files: %d" % [saved, roster.kept(save_path).size()])
	# Tarayıcı ve telefon oyunu haber vermeden kapatır: orada iz güvenilir değil.
	var closed := "unknown"
	if OS.has_feature("pc") and before.has("closed"):
		closed = "yes" if before["closed"] else "NO, it stopped unexpectedly"
	if int(before.get("ago", 1)) == 1 or closed == "unknown":
		out.append("Last run closed properly: %s" % closed)
	else:
		out.append("Last run closed properly: yes")

static func _main(tree: SceneTree) -> Node:
	if tree == null:
		return null
	for node: Node in [tree.current_scene] + tree.get_nodes_in_group("kayit"):
		if is_instance_valid(node) and node.get("map_id") is String and node.get("hero") != null:
			return node
	return null

## "town/inside": yolun bir yeri yoksa `otherwise`.
static func _dig(from: Object, way: String, otherwise: Variant) -> Variant:
	var at: Variant = from
	for part in way.split("/"):
		if not (at is Object) or not is_instance_valid(at):
			return otherwise
		at = at.get(part)
	return otherwise if at == null else at

static func _said(key: String) -> String:
	var said := str(TranslationServer.translate(key))
	return "" if said == key else said

static func _or(value: Variant) -> String:
	return value if value is String and value != "" else "unknown"

static func _size(size: Vector2i) -> String:
	return "%dx%d" % [size.x, size.y] if size.x > 0 and size.y > 0 else "unknown"

## Sayfanın bildikleri (tools/web/kabuk.html, "bildirim"): tarayıcı, ekran kartı, sayfa hataları.
static func _page() -> Dictionary:
	if not OS.has_feature("web"):
		return {}
	var json := JSON.new()
	if json.parse(str(JavaScriptBridge.eval("window.diyarBildirim ? window.diyarBildirim() : '{}'", true))) == OK and json.data is Dictionary:
		return json.data
	return {}
