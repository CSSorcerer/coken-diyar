extends Node
## Bilgisayarda oyunun tek penceresi yazar (T5). Son açılan pencere kazanır: eskisine sorar, eskisi kaydeder, durur ve yerini bırakır.
## Kilit bir dosya değil, yalnız bu bilgisayarın duyduğu bir kapıdır (127.0.0.1): pencere kapansa da çökse de işletim sistemi kapıyı kendisi bırakır.
## Kapıyı ayrı iş parçacığı dinler: oyun yüklenirken ya da donmuşken de cevap verir. Webde bu işi sayfa yapar (tools/web/kabuk.html "tek").

const Roster := preload("res://game/scripts/core/roster.gd")
const Kit := preload("res://game/scripts/ui/ui_kit.gd")
const FIRST := 46000 ## Her kayıt klasörünün kendi dört kapısı vardır: başka kullanıcının oyunu kapıları doldurmasın.
const GROUPS := 750
const DOORS := 4 ## Biri başka programdaysa sıradaki.
const HOME := "127.0.0.1"
const PATIENCE := 10000 ## Donmuş pencere bu kadar beklenir (ms), sonra yazması kapatılır.
const REPLY := 4000 ## Kapıdaki bu sürede (ms) tanışmazsa başka programdır.
enum { IDLE, ASKED, GO, STAY }

var _server: TCPServer
var _thread: Thread
var _lock := Mutex.new()
var _state := IDLE
var _leaving := false
var _forced := false ## Donmuşken devredildi: son kayıttan sonrası yazılamadı.
var _word := "" ## Aynı kayıt klasörünün pencereleri birbirini bununla tanır.

func _init() -> void:
	name = "TekPencere"
	process_mode = Node.PROCESS_MODE_ALWAYS
	_word = "crumbling-realm " + OS.get_user_data_dir().md5_text()

func _doors() -> Array:
	var from := FIRST + (_word.hash() % GROUPS) * DOORS
	return range(from, from + DOORS)

static func needed() -> bool:
	return not (OS.has_feature("web") or OS.has_feature("mobile"))

## Kilidi alana dek bekler. `tell` oyuncuya söylenecek yazının anahtarını alır. Hiçbir kapı açılamazsa oyun yine açılır; ezilen kayıt o zaman da saklanır (roster.gd).
func enter(tell: Callable) -> void:
	while is_inside_tree():
		var answer := ""
		var server: TCPServer = null
		for port: int in _doors(): # Kapı alındıktan sonra ötekilere de bakılır: önceki pencere sıradaki kapıda olabilir.
			var try := TCPServer.new()
			if try.listen(port, HOME) == OK:
				if server == null:
					server = try
				else:
					try.stop()
				continue
			answer = await _ask(port, tell)
			if answer != "other":
				break
		if answer in ["", "other"]:
			_serve(server)
			return
		if server:
			server.stop()
		if answer == "stay":
			tell.call("UI_ONE_STUCK")
		await get_tree().create_timer(1.0 if answer == "stay" else 0.1).timeout

## Kapıdaki oyunsa devretmesini ister: "go" bıraktı ya da kapandı, "stay" kaydedemediği için bırakmıyor, "other" başka program ya da başka kullanıcının oyunu.
func _ask(port: int, tell: Callable) -> String:
	var peer := StreamPeerTCP.new()
	if peer.connect_to_host(HOME, port) != OK:
		return "other"
	var heard := ""
	var sent := false
	var until := Time.get_ticks_msec() + REPLY
	while Time.get_ticks_msec() < until:
		await get_tree().process_frame
		peer.poll()
		var status := peer.get_status()
		if status == StreamPeerTCP.STATUS_CONNECTED:
			if not sent:
				sent = true
				peer.put_data((_word + "\n").to_utf8_buffer())
			if peer.get_available_bytes() > 0:
				heard += peer.get_string(peer.get_available_bytes()).left(64)
			if heard.begins_with("other"):
				return "other"
			if heard.begins_with("here\n") and heard.length() == 5:
				tell.call("UI_ONE_WAIT")
				until = Time.get_ticks_msec() + PATIENCE + REPLY
				heard += " "
			elif heard.contains("stay\n"):
				return "stay"
			elif heard.contains("go\n"):
				return "go"
		elif status != StreamPeerTCP.STATUS_CONNECTING:
			break # Sustu: tanıştıysa kapanmıştır, yeniden denenir.
	return "go" if heard.begins_with("here") else "other"

# --- Kapıdaki pencere ---

func _serve(server: TCPServer) -> void:
	_server = server
	if server:
		_thread = Thread.new()
		_thread.start(_listen)

func _get_state() -> int:
	_lock.lock()
	var now := _state
	_lock.unlock()
	return now

func _set_state(now: int) -> void:
	_lock.lock()
	_state = now
	_lock.unlock()

func _listen() -> void:
	while not _leaving:
		if not _server.is_connection_available():
			OS.delay_msec(50)
			continue
		var peer := _server.take_connection()
		if not _knows(peer):
			peer.put_data("other\n".to_utf8_buffer())
			peer.disconnect_from_host()
			continue
		peer.put_data("here\n".to_utf8_buffer())
		_set_state(ASKED)
		var until := Time.get_ticks_msec() + PATIENCE
		while _get_state() == ASKED and not _leaving and Time.get_ticks_msec() < until:
			OS.delay_msec(20)
		if _leaving:
			return
		if _get_state() == STAY:
			_set_state(IDLE)
			peer.put_data("stay\n".to_utf8_buffer())
			peer.disconnect_from_host()
			continue
		if _get_state() == ASKED: # Ana akış donmuş: uyanınca yeni pencerenin kaydını ezmesin.
			Roster.closed = true
			_forced = true
			_set_state(GO)
		_server.stop()
		peer.put_data("go\n".to_utf8_buffer())
		OS.delay_msec(200) # Yazı gitmeden bağlantı kapanmasın.
		peer.disconnect_from_host()
		return

func _knows(peer: StreamPeerTCP) -> bool:
	var heard := ""
	var until := Time.get_ticks_msec() + REPLY - 1000
	while Time.get_ticks_msec() < until and not _leaving:
		peer.poll()
		if peer.get_status() != StreamPeerTCP.STATUS_CONNECTED:
			return false
		if peer.get_available_bytes() > 0:
			heard += peer.get_string(peer.get_available_bytes()).left(200)
			if heard.contains("\n") or heard.length() > 200:
				return heard == _word + "\n"
		OS.delay_msec(10)
	return false

func stopped() -> bool:
	return Roster.closed

func _process(_delta: float) -> void:
	if _get_state() == ASKED:
		get_tree().call_group("kayit", "save_game") # Seçim ekranında `hold` açıktır, yazacak bir şey yoktur.
		if Roster.fault != "": # Kaydedemeyen pencere kapanmaz: ilerlemesi yalnız burada duruyor.
			_set_state(STAY)
			return
		Roster.closed = true
		_set_state(GO)
	if Roster.closed and not has_node("Durdu"):
		_stop_game()

## Oyun sahneden kalkar, yerine yazı gelir.
func _stop_game() -> void:
	var tree := get_tree()
	for one: Node in [tree.current_scene, tree.root.get_node_or_null("Acilis")]:
		if one and not one.is_queued_for_deletion():
			one.queue_free()
	AudioServer.set_bus_mute(0, true)
	tree.paused = false
	tree.set_deferred("auto_accept_quit", true)
	_draw_stopped()

func _draw_stopped() -> void:
	var above := CanvasLayer.new()
	above.name = "Durdu"
	above.layer = 110
	add_child(above)
	var dark := ColorRect.new()
	dark.color = Color("07080f")
	dark.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	above.add_child(dark)
	var middle := Control.new()
	middle.set_anchors_preset(Control.PRESET_CENTER)
	dark.add_child(middle)
	for row: Array in [["UI_ONE_TITLE", 40, Color("ffd894"), -120.0], ["UI_ONE_FORCED" if _forced else "UI_ONE_SAVED", 22, Color("cbb68f"), -40.0]]:
		var line := Kit.label(middle, tr(row[0]), Vector2(-400, row[3]), row[1], "", row[2], 800.0)
		line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	Kit.button(middle, tr("UI_ONE_HERE"), Rect2(-250, 70, 240, 60), _come_back)
	Kit.button(middle, tr("UI_QUIT"), Rect2(10, 70, 240, 60), func() -> void: get_tree().quit())

## Oyun baştan açılır ve kilidi öbür pencereden ister.
func _come_back() -> void:
	OS.set_restart_on_exit(true, OS.get_cmdline_args())
	get_tree().quit()

func _exit_tree() -> void:
	_leaving = true
	if _thread and _thread.is_started():
		_thread.wait_to_finish()
	if _server:
		_server.stop()
