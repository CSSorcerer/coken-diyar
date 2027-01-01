extends RefCounted
## Ekran ve dokunma sınamaları (P9). Hızlı bakışlar burada; gerçek sahneli akış, düzen ve rastgele dokunuş ayrı süreçte, geçici kayıtla.

const Kit := preload("res://game/scripts/ui/ui_kit.gd")

var t: SceneTree

func test_dokunma_parmaklari() -> void:
	load("res://game/scripts/core/input_setup.gd").ensure() # Tuşları başka sınamanın kurmuş olmasına güvenilmez: paylar dosya sayısıyla kayar.
	var pad: Control = load("res://game/scripts/ui/touch_controls.gd").new()
	pad.size = Vector2(1560, 720)
	t.root.add_child(pad)
	pad.size = Vector2(1560, 720)
	t.check(pad.action_at(pad.button_center()) == "attack", "ortası saldırı")
	t.check(pad.action_at(pad.button_center() + pad.DASH_OFFSET) == "dash", "atılmanın ortası atılma")
	pad._press(1, pad.button_center())
	pad._press(2, pad.button_center())
	pad._release(1)
	t.check(Input.is_action_pressed("attack"), "ikinci parmak basılıyken bırakılmaz")
	pad._sleep(true)
	t.check(not Input.is_action_pressed("attack"), "ekran açılınca bırakılır")
	pad._sleep(false)
	t.check(Input.is_action_pressed("attack"), "ekran kapanınca sürer")
	pad.let_go()
	t.check(not Input.is_action_pressed("attack") and pad._fingers.is_empty(), "odak gidince unutulur")
	pad.free()
	Kit.phone = false

func test_telefon_yazisi() -> void:
	Kit.phone = true
	t.check(Kit.px(13) == 24 and Kit.tall(60.0) >= 88.0, "telefonda yazı ve düğme tabanı")
	t.check(Kit.fit("W".repeat(40), 200.0, 24) == 20, "telefonda 20'nin altına inmez")
	Kit.phone = false
	t.check(Kit.px(13) == 13 and Kit.fit("W".repeat(40), 200.0, 24) == 13, "farede 13")
	t.check(Kit.rows("a b c", 1000.0, 20) == 1 and Kit.rows("a\nb", 1000.0, 20) == 2, "satır sayısı")

func test_dokunus_akisi() -> void:
	_walk("tests/dokunus_oyun.gd", [])

func test_duzen_telefon() -> void:
	_walk("tests/ekran_duzen.gd", ["hepsi", "dokun", "1560x720"])

func test_duzen_fare() -> void:
	_walk("tests/ekran_duzen.gd", ["hepsi", "fare", "1280x720"])

## T38: klavyenin yardım satırı en büyük yazıda da boş yerde durur; rafta ve haritada yazı kesilmez, birbirine değmez.
func test_duzen_yardim() -> void:
	_walk("tests/ekran_duzen.gd", ["satici_dolu,satici,harita2,harita_11,harita_15,harita_19,tezgah,zorluk,gorev2,canta2,baslik2", "fare", "1280x720,960x720", "yazi=2", "klavye"])

func test_maymun() -> void:
	_walk("tests/maymun_oyun.gd", ["7", "240"])

## Başka bölümün sahne yürüyüşü.
func walk_for(tree: SceneTree, script: String, extra: Array) -> void:
	t = tree
	_walk(script, extra)

func _walk(script: String, extra: Array) -> void:
	var home := OS.get_environment("XDG_DATA_HOME")
	var temp := OS.get_temp_dir().path_join("ekran_%d_%d" % [OS.get_process_id(), Time.get_ticks_usec()])
	DirAccess.make_dir_recursive_absolute(temp)
	OS.set_environment("XDG_DATA_HOME", temp)
	var out: Array = []
	var code := OS.execute(OS.get_executable_path(), ["--headless", "--path", ProjectSettings.globalize_path("res://"), "--fixed-fps", "60", "--quit-after", "30000", "--script", script, "--"] + extra, out, true)
	OS.set_environment("XDG_DATA_HOME", home)
	OS.execute("rm", ["-rf", temp])
	var said := String(out[0]) if not out.is_empty() else ""
	t.check(code == 0 and said.contains("SONUC: 0") and not said.contains("SCRIPT ERROR"), "%s: " % script + "\n".join(Array(said.split("\n")).filter(func(l: String) -> bool: return l.contains("  - ") or l.contains("SCRIPT ERROR") or l.contains("SONUC"))))
