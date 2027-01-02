extends SceneTree
## Kayıt uyarısı gerçek sahnede (0.23): bozuk dosyayla açılış, yazılamayan kayıt, tutulan çıkış, sahne yeniden kurulunca süren uyarı.
## `XDG_DATA_HOME=$(mktemp -d) godot --headless --fixed-fps 60 --script tests/uyari_oyun.gd`; resim için xvfb ile `-- <klasör> [dokun]`.

const Save := preload("res://game/scripts/core/save.gd")
const Roster := preload("res://game/scripts/core/roster.gd")
const PATH := Save.PATH
const BLOCK := PATH + ".bak" ## Yedeğin yerinde dolu bir klasör: ad değiştirme başarısız olur.

var step := -1
var wait := 0
var fails := 0
var args: PackedStringArray
var Notice: GDScript

func _check(ok: bool, what: String) -> void:
	if not ok:
		fails += 1
		print("  - adım %d: %s" % [step, what])

func _own() -> Control:
	return current_scene.get_node("KayitUyari").get_child(0)

func _shot(name: String) -> void:
	if not args.is_empty():
		root.get_texture().get_image().save_png("%s/%s.png" % [args[0], name])

func _click(at: Vector2) -> void:
	for down: bool in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = down
		e.position = root.get_final_transform() * at
		e.global_position = e.position
		root.push_input(e)

func _process(_delta: float) -> bool:
	if step == -1:
		args = OS.get_cmdline_user_args()
		Notice = load("res://game/scripts/ui/save_notice.gd")
		var settings: GDScript = load("res://game/scripts/core/settings.gd")
		settings.values["kalite"] = 0.0
		settings.as_phone = args.has("dokun")
		FileAccess.open(PATH, FileAccess.WRITE).store_string("{yarım")
		change_scene_to_file("res://game/scenes/main.tscn")
		step = 0
		wait = 50
		return false
	if current_scene and args.has("dokun"):
		current_scene.touch.visible = true
	if wait > 0:
		wait -= 1
		return false
	var main: Node = current_scene
	wait = 50
	match step:
		0:
			_check(Notice.wanted() == "UI_SAVE_BROKEN UI_SAVE_FRESH UI_SAVE_KEPT" and _own()._box != null, "bozuk dosya söylenmedi: " + Notice.wanted())
			_shot("bozuk")
			main.road._cues.clear()
			if main.menu._panel == null: # Açılış menüsü başsız koşuda kendiliğinden gelmez.
				main.menu.open(true)
			var closer: Button = _own()._box.get_children().filter(func(c: Node) -> bool: return c is Button)[0]
			_click(_own()._box.get_global_rect().position + Vector2(120, 40)) # Yazıya basmak kapatmaz.
			_check(Notice.wanted() != "", "yazıya basınca kapandı")
			_click(closer.get_global_rect().get_center())
			_check(Notice.wanted() == "", "mühre basınca kapanmalı")
		1:
			_check(_own()._box == null, "kutu gitmedi")
			main.menu.close()
			Save.hold = false
			main.save_game()
			_check(Roster.fault == "", "ilk kayıt yazılmalı")
			DirAccess.remove_absolute(BLOCK)
			DirAccess.make_dir_absolute(BLOCK)
			FileAccess.open(BLOCK + "/dolu", FileAccess.WRITE).store_string("x")
			main.save_game()
			_check(Roster.fault == "yazma", "yazma hatası kurulmadı")
		2:
			main.road._cues.clear()
			paused = false
			_check(Notice.wanted() == "UI_SAVE_FAILED", "yazılamayan kayıt söylenmedi")
			_shot("yazilamadi")
			main.menu._quit()
		3:
			_check(Notice.wanted().ends_with("UI_SAVE_QUIT"), "çıkış tutulmadı")
			_shot("cikis")
			Notice.dismiss()
			root.propagate_notification(Node.NOTIFICATION_WM_CLOSE_REQUEST)
			_check(not auto_accept_quit, "pencere kapatma tutulmadı")
			root.propagate_notification(Node.NOTIFICATION_WM_CLOSE_REQUEST)
			_check(auto_accept_quit, "ikinci kapatma geçmeli")
			reload_current_scene()
		4:
			main.road._cues.clear()
			paused = false
			_check(Notice.wanted().begins_with("UI_SAVE_FAILED") and _own()._box != null, "sahne yeniden kurulunca uyarı kayboldu")
			Notice.dismiss()
		5:
			_check(Notice.wanted() == "UI_SAVE_BADGE", "damga kalmalı")
			_shot("damga")
			DirAccess.remove_absolute(BLOCK + "/dolu")
			DirAccess.remove_absolute(BLOCK)
			main.save_game()
		6:
			_check(Notice.wanted() == "UI_SAVE_AGAIN", "düzeldiği söylenmedi: " + Notice.wanted())
			_shot("duzeldi")
			wait = 300
		7:
			_check(_own()._box == null, "kısa yazı kalktı mı")
			Notice.late = "QuotaExceededError" # Web: dosya yazıldı, tarayıcı deposuna inmedi (kabuk.html diyarDepo).
			Notice._told = -INF
			Roster._last.erase(PATH)
			wait = 60
		8:
			_check(Notice.wanted() == "UI_SAVE_STORE" and _own()._box != null, "depoya inmeyen kayıt söylenmedi: " + Notice.wanted())
			_shot("depo")
			wait = 60 * 21
		9:
			_check(Roster._last.has(PATH), "kendiliğinden yeniden yazmadı")
			Notice.late = ""
		10:
			_check(Notice.wanted() == "UI_SAVE_AGAIN", "deponun düzeldiği söylenmedi: " + Notice.wanted())
			print("UYARI: %d hata" % fails)
			quit(1 if fails else 0)
			return true
	step += 1
	return false
