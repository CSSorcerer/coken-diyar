extends SceneTree
## İki pencere (T5): ikinci süreç açılınca ilki kaydeder ve durur, ikincisi o kaydı açar; çöken ve donan pencere kimseyi bekletmez, kaydedemeyen pencere kapatılmaz.
## `XDG_DATA_HOME=$(mktemp -d) godot --headless --fixed-fps 60 --script tests/pencere_oyun.gd`; resim için xvfb ile `-- resim <klasör>`. Öbür pencereleri kendi açar (`-- oteki <ad>`, `-- donuk`).

const PATH := "user://save.json"

var args: PackedStringArray
var fails := 0
var _began := false

func _check(ok: bool, what: String) -> void:
	if not ok:
		fails += 1
		print("  - " + what)

func _process(_delta: float) -> bool:
	if not _began:
		_began = true
		args = OS.get_cmdline_user_args()
		(load("res://game/scripts/core/settings.gd") as GDScript).values["kalite"] = 0.0
		(load("res://game/scripts/ui/menu.gd") as GDScript).skip = true
		if args.has("donuk"):
			_frozen()
		elif args.has("oteki"):
			_other(args[args.find("oteki") + 1])
		else:
			_first()
	return false

# --- Ortak ---

## Oyunu gerçek açılış sahnesinden açar; `limit` saniyede oyun gelmezse null.
func _open(limit: float) -> Node:
	change_scene_to_file("res://game/scenes/boot.tscn")
	var until := Time.get_ticks_msec() + int(limit * 1000.0)
	while Time.get_ticks_msec() < until:
		await process_frame
		if current_scene and current_scene.name == "Main" and current_scene.is_node_ready() and not root.has_node("Acilis"):
			paused = false
			return current_scene
	return null

func _gold() -> int:
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(PATH))
	return int(data["kahramanlar"][0]["altin"]) if data is Dictionary and not data["kahramanlar"].is_empty() else -1

func _start(words: Array) -> int:
	return OS.create_process(OS.get_executable_path(), PackedStringArray(["--headless", "--path", ProjectSettings.globalize_path("res://"), "--fixed-fps", "60", "--script", "res://tests/pencere_oyun.gd", "--"] + words))

func _note(name: String) -> String:
	return "user://pencere_%s.txt" % name

## Ötekinin notunu bekler: okuduğu altın; gelmezse -1.
func _heard(name: String, limit: float) -> int:
	var until := Time.get_ticks_msec() + int(limit * 1000.0)
	while Time.get_ticks_msec() < until:
		await process_frame
		if FileAccess.file_exists(_note(name)):
			var said := FileAccess.get_file_as_string(_note(name))
			if said.ends_with("."):
				return int(said)
	return -1

func _wait(seconds: float) -> void:
	var until := Time.get_ticks_msec() + int(seconds * 1000.0)
	while Time.get_ticks_msec() < until:
		await process_frame

# --- Öbür pencereler ---

## Oyunu açar, gördüğü altını not eder, bir ekleyip kaydeder; öldürülene dek açık kalır.
func _other(name: String) -> void:
	var main := await _open(60.0)
	if main == null:
		quit(1)
		return
	var seen: int = main.inventory.gold
	main.inventory.gold = seen + 1
	main.save_game()
	FileAccess.open(_note(name), FileAccess.WRITE).store_string("%d." % seen)
	await _wait(90.0)
	quit()

## Kilidi alır, sonra ana akışı donar: hiçbir kareyi işlemez.
func _frozen() -> void:
	var Guard: GDScript = load("res://game/scripts/core/one_window.gd")
	var guard: Node = Guard.new()
	root.add_child(guard)
	await guard.enter(func(_key: String) -> void: pass)
	FileAccess.open(_note("donuk"), FileAccess.WRITE).store_string("1.")
	OS.delay_msec(90000)
	quit()

# --- İlk pencere ---

## Payı seçilmediyse üçü de sırayla koşar: `-- devir`, `-- dolu`, `-- donmus`.
func _has(part: String) -> bool:
	return args.has(part) or not (args.has("devir") or args.has("dolu") or args.has("donmus"))

func _first() -> void:
	if _has("devir"):
		await _handover()
	if _has("dolu"):
		await _full_disk()
	if _has("donmus"):
		await _hung()
	_check((load("res://game/scripts/core/roster.gd") as GDScript).kept(PATH).is_empty(), "ezilen kayıt var")
	print("SONUC: %d hata" % fails)
	quit(1 if fails else 0)

func _stop(pids: Array) -> void:
	for pid: int in pids:
		OS.kill(pid)
	await _wait(0.5)

## İkinci pencere kaydedilmemiş ilerlemeyi görür, ilki durur ve bir daha yazmaz; ikincisi çökünce üçüncü beklemeden açılır.
func _handover() -> void:
	var main := await _open(60.0)
	_check(main != null, "ilk pencere açılmadı")
	main.inventory.gold = 100
	main.save_game()
	main.inventory.gold = 777 # Henüz kaydedilmedi.
	var second := _start(["oteki", "iki"])
	var seen := await _heard("iki", 60.0)
	_check(seen == 777, "ikinci pencere ilkinin son hâlini görmedi: %d" % seen)
	if is_instance_valid(main) and not main.is_queued_for_deletion():
		main.save_game()
	await _wait(0.5)
	_check(_gold() == 778, "ilk pencere ikincinin kaydını ezdi: %d" % _gold())
	_check(not is_instance_valid(main), "ilk pencerenin oyunu durmadı")
	var guard := root.get_node_or_null("TekPencere")
	_check(guard != null and guard.stopped() and guard.has_node("Durdu"), "oyuncuya söylenmedi")
	if args.has("resim"):
		await _wait(0.5)
		root.get_texture().get_image().save_png(args[args.find("resim") + 1] + "/durdu.png")
	await _stop([second])
	var third := _start(["oteki", "uc"])
	_check(await _heard("uc", 60.0) == 778, "çöken pencereden sonra açılmadı")
	await _stop([third])

## Kaydedemeyen pencere kapatılmaz, yeni gelen bekler; disk düzelince devreder.
func _full_disk() -> void:
	var one := _start(["oteki", "dolu"])
	var had := await _heard("dolu", 60.0)
	DirAccess.make_dir_absolute(PATH + ".tmp")
	var two := _start(["oteki", "bekleyen"])
	_check(await _heard("bekleyen", 15.0) == -1, "kaydedemeyen pencere kapatıldı")
	DirAccess.remove_absolute(PATH + ".tmp")
	_check(await _heard("bekleyen", 60.0) == had + 1, "disk düzelince devralmadı")
	_check(_gold() == had + 2, "devirden sonra kayıt karıştı: %d" % _gold())
	await _stop([one, two])

## Ana akışı donmuş pencere oyunu kilitlemez.
func _hung() -> void:
	var frozen := _start(["donuk"])
	_check(await _heard("donuk", 60.0) == 1, "donuk pencere kurulamadı")
	var last := _start(["oteki", "acilan"])
	_check(await _heard("acilan", 60.0) >= 0, "donmuş pencere oyunu kilitledi")
	await _stop([frozen, last])
