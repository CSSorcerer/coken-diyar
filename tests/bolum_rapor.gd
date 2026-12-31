extends RefCounted
## Hata günlüğü ve bildirim metni (core/report.gd): kişisel iz kalmaz, tekrar eden hata ucuz, dosya sınırlı, önceki açılış okunur.

const Report := preload("res://game/scripts/core/report.gd")
const Roster := preload("res://game/scripts/core/roster.gd")
const PATH := "user://sinama_hatalar.json"

var t: SceneTree

func _wipe() -> void:
	Report.start()
	Report.path = PATH
	Report.errors.clear()
	Report._known.clear()
	Report.before = {}
	if FileAccess.file_exists(PATH):
		DirAccess.remove_absolute(PATH)

func _done() -> void:
	_wipe()
	Report.path = "user://errors.json"

func _put(text: String) -> void:
	var file := FileAccess.open(PATH, FileAccess.WRITE)
	file.store_string(text)
	file.close()

func test_kisisel_iz_kalmaz() -> void:
	for row: Array in [
		["open C:\\Users\\Ayşe Gül\\AppData\\x.json failed", "open <home>\\AppData\\x.json failed"],
		["C:/Users/Ayşe Gül/save.json", "<home>/save.json"],
		["\"c:\\\\Users\\\\bob\\\\a.txt\"", "\"<home>\\\\a.txt\""],
		["C:\\Users\\Ayşe Gül", "<home>"],
		["/home/mehmet/.local/share/x", "<home>/.local/share/x"],
		["file:///Users/Jane Roe/Library/x", "file://<home>/Library/x"],
		["/data/user/0/com.oyun/files/a", "<app>/com.oyun/files/a"],
		["/storage/emulated/0/Download/a", "<storage>/Download/a"],
		["/storage/1A2B-3C4D/a", "<storage>/a"],
		["\\\\EVPC\\Paylas\\a.txt", "<share>\\a.txt"],
		["/Volumes/Jane Disk/a", "<drive>/a"],
		["mail ayse.gul+x@posta.com.tr now", "mail <email> now"],
		["from 192.168.1.24:8080", "from <ip>:8080"],
		["ip 10.0.0.7.", "ip <ip>."],
		["fe80::1c2d:3e4f, 2001:db8:0:1:2:3:4:5 and ::1", "<ip>, <ip> and <ip>"],
		["https://site.io/a/b.html?key=abc&x=1 end", "https://site.io/a/b.html?<removed> end"],
		["https://bob:pw@site.io/a", "https://site.io/a"],
		["id 123e4567-e89b-12d3-a456-426614174000", "id <id>"],
		["ali said: ALI_save.json, Ali! alive, Khalid", "<name> said: <name>_save.json, <name>! alive, Khalid"],
		["Gölge Kız fell. Gölge Kızıl stayed", "<name> fell. Gölge Kızıl stayed"],
		["O'Brien-X fell", "<name> fell"],
	]:
		var got := Report.scrub(row[0], ["Gölge Kız", "O'Brien-X", "ali"])
		t.check(got == row[1], "temizlenmedi: %s -> %s" % [row[0], got])

func test_gereksiz_silinmez() -> void:
	for line: String in ["res://game/scripts/core/main.gd:120", "Invalid call. Nonexistent function 'foo' in base 'Nil'.", "Class::method failed at 1.5, size 1280x720", "Godot 4.7.2.stable, 12:34:56", "a cat ate a hat", "user://save.json", "@Node@23 has no parent", "a/b \\n c"]:
		t.check(Report.scrub(line, ["a", "x"]) == line, "fazla silindi: %s -> %s" % [line, Report.scrub(line, ["a", "x"])])

func test_aygitin_adlari() -> void:
	var old := OS.get_environment("USERNAME")
	OS.set_environment("USERNAME", "a")
	t.check(not Report.private_words().has("a"), "tek harfli kullanıcı adı aranmamalı")
	OS.set_environment("USERNAME", "Zeynep")
	OS.set_environment("COMPUTERNAME", "ZEYNEP-PC")
	Roster._cache["user://sinama_ad.json"] = {"kahramanlar": [{"no": 1, "ad": "Nurhayat"}]}
	var text := Report.scrub("zeynep on ZEYNEP-PC as Nurhayat in " + OS.get_user_data_dir() + "/save.json")
	t.check(text == "<name> on <name> as <name> in user://save.json", "aygıt adları kaldı: " + text)
	Roster._cache.erase("user://sinama_ad.json")
	t.check(Report.scrub("Nurhayat") == "<name>", "silinen kahramanın adı da silinmeli")
	Report._names.clear()
	OS.set_environment("USERNAME", old)
	OS.unset_environment("COMPUTERNAME")

func test_tekrar_ucuz_ve_sayili() -> void:
	_wipe()
	var from := Time.get_ticks_usec()
	for i in 20000:
		Report.hear(2, "res://a.gd", 5, "Aynı hata")
	var each := (Time.get_ticks_usec() - from) / 20000.0
	t.check(Report.errors.size() == 1 and Report.errors[0]["sayi"] == 20000, "tekrar eden hata tek kayıt olmalı")
	t.check(each < 60.0, "tekrar eden hata pahalı: %.1f us" % each)
	for i in 500: # Yazısı her karede değişen hata.
		Report.hear(0, "res://b.gd", 9, "Yer %d" % i)
	t.check(Report.errors.size() == 1 + Report.PER_LINE and Report._known.size() == Report.errors.size(), "aynı satırın yazıları birleşmeli: %d" % Report.errors.size())
	_done()

func test_boy_sinirli() -> void:
	_wipe()
	for i in 300:
		Report.hear(0, "res://c%d.gd" % i, i, "x".repeat(5000))
	t.check(Report.errors.size() == Report.LIMIT and Report._known.size() == Report.LIMIT, "liste sınırlı olmalı")
	t.check(Report.errors[0]["yer"] == "res://c0.gd:0" and Report.errors.back()["yer"] == "res://c299.gd:299", "ilk ve son hatalar kalmalı")
	Report.save(false)
	t.check(FileAccess.get_file_as_bytes(PATH).size() < 16384, "dosya sınırlı olmalı")
	_done()

func test_onceki_acilis() -> void:
	_wipe()
	Report.hear(2, "res://boss.gd", 41, "C:\\Users\\Can\\a.txt yok")
	Report.save(false) # Kapanış yazılmadı: çöktü.
	t.check(not FileAccess.get_file_as_string(PATH).contains("Can"), "dosyada kişisel iz var")
	Report.errors.clear()
	Report._known.clear()
	Report.before = Report._past(PATH)
	t.check(Report.before["closed"] == false and Report.before["ago"] == 1 and Report.before["errors"].size() == 1, "çöken açılış okunmalı")
	var text := Report.text(null)
	t.check(text.contains("ERRORS OF THE PREVIOUS RUN: 1") and text.contains("res://boss.gd:41") and text.contains("ERRORS THIS RUN: none"), "önceki hata bildirimde yok")
	t.check(text.contains("NO, it stopped unexpectedly"), "yarıda kesildiği yazmalı")
	Report.save(true) # Sorunsuz kapanan açılış eskisini unutturmaz.
	var older := Report._past(PATH)
	t.check(older["ago"] == 2 and older["errors"].size() == 1, "eski hatalar taşınmalı")
	for i in 3:
		Report.before = Report._past(PATH)
		Report.save(true)
	t.check(Report._past(PATH)["errors"].is_empty(), "eski hatalar sonsuza dek taşınmamalı")
	_done()

func test_bozuk_dosya() -> void:
	_wipe()
	t.check(Report._past(PATH).is_empty(), "olmayan dosya")
	for bad: String in ["", "{\"errors\": [", "[]", "7", "{\"errors\": 3, \"closed\": true}", "{\"errors\": []}", "x".repeat(70000)]:
		_put(bad)
		t.check(Report._past(PATH).is_empty(), "bozuk dosya okunmamalı: " + bad.left(30))
	_put("{\"closed\": false, \"errors\": [5, {}, {\"yer\": 1}, {\"tur\": 99, \"yer\": \"a\", \"yazi\": \"b\", \"sayi\": 1, \"an\": 0, \"son\": 0}], \"before\": 4}")
	Report.before = Report._past(PATH)
	t.check(Report.before["errors"].size() == 1 and Report.text(null).contains("NO, it stopped"), "yalnız sağlam satır okunmalı")
	_done()

func test_sahnesiz_bildirim() -> void:
	_wipe()
	for tree: SceneTree in [null, t]:
		var text := Report.text(tree)
		for word: String in ["Game: " + FileAccess.get_file_as_string("res://version.txt").strip_edges(), "Engine: Godot 4.", "System: ", "CPU: ", "GPU: ", "RAM: ", "Screen: ", "Layout: ", "Quality: ", "Resolution scale: ", "FPS: ", "Region: unknown", "Hero: unknown", "Play time", "Last save: "]:
			t.check(text.contains(word), "bildirimde yok: " + word)
	_done()

func test_yarim_sahne() -> void:
	var code := GDScript.new()
	code.source_code = "extends Node\nvar map_id := \"MAP_009\"\nvar hero := RefCounted.new()\nvar town: Node\n"
	code.reload()
	var half: Node = code.new()
	var out := PackedStringArray()
	t.check(Report._dig(half, "town/inside", false) == false and Report._dig(half, "hero/level", "?") == "?" and Report._dig(null, "a", 1) == 1, "yarım sahnede eksik değer")
	Report._game(out, half)
	var text := "\n".join(out)
	t.check(text.contains("Region: MAP_009 Graveyard Road") and text.contains("Hero: unknown, level unknown"), "yarım sahne: " + text)
	half.free()

func test_gercek_hata_gunluge_duser() -> void:
	_wipe()
	push_error("sınama: gerçek hata")
	push_warning("sınama: gerçek uyarı")
	var worker := Thread.new()
	worker.start(func() -> void: push_warning("sınama: başka iş parçacığı"))
	worker.wait_to_finish()
	t.check(Report.errors.size() == 3, "üç kayıt olmalı: %d" % Report.errors.size())
	if Report.errors.size() == 3:
		t.check(Report.errors[0]["yer"].begins_with("res://tests/bolum_rapor.gd:") and Report.errors[0]["tur"] == 0 and Report.errors[1]["tur"] == 1, "betik satırı ve tür: %s" % [Report.errors])
	t.check(Report.text(t).contains("sınama: gerçek hata"), "gerçek hata bildirimde yok")
	_done()
