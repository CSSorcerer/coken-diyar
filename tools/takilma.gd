extends SceneTree
## Açılış süresi ve takılma ölçümü (GDD 11): bash tools/takilma.sh [kalite] [ana paket klasörü]
## Açılıştan ilk oynanan kareye geçen süreyi, ilk dakikanın ve her perde girişinin en uzun karelerini yazar.
## Küçük pencerede çalışır: çizimin değil işlemcinin (yükleme, pişirme, derleme) payı görünsün.
## `PAKET=klasör`: ana paketten açılır; önce paketsiz kasaba ve MAP_009 sınanır, sonra paketler klasörden "iner".

const ROAD := ["MAP_009", "MAP_001", "MAP_007", "MAP_008", "MAP_012", "MAP_013", "MAP_016", "MAP_004", "MAP_005"]
const STAY := 10.0 ## Her bölgede geçen süre (sn).

var began := 0
var last := 0
var stage := ""
var spent := 0.0
var road: Array = []
var slow: Array = [] ## [ms, betik ms, bölümün kaçıncı saniyesi]
var folder := OS.get_environment("PAKET")
var main: Node
var minute := 0.0
var bad := 0
var script_ms := 0.0 ## Son karede betiklerin payı; kalanı çizimdir (ilk çizimde gölgelendirici derlenir).

class Edge extends Node: ## Karenin başında ve sonunda çalışan iki düğüm betiklerin süresini ölçer.
	var tree: SceneTree
	static var from := 0
	func _process(_delta: float) -> void:
		if process_priority < 0:
			from = Time.get_ticks_usec()
		else:
			tree.script_ms = (Time.get_ticks_usec() - from) / 1000.0

func _initialize() -> void:
	began = Time.get_ticks_usec()
	last = began
	var level := OS.get_cmdline_user_args()
	(load("res://game/scripts/core/settings.gd") as GDScript).values["kalite"] = float(level[0]) if not level.is_empty() else 0.0
	(load("res://game/scripts/ui/menu.gd") as GDScript).skip = true
	stage = "acilis"
	for order: int in [-100000, 100000]:
		var edge := Edge.new()
		edge.tree = self
		edge.process_priority = order
		edge.process_mode = Node.PROCESS_MODE_ALWAYS
		root.add_child.call_deferred(edge)
	change_scene_to_file.call_deferred(ProjectSettings.get_setting("application/run/main_scene"))
	road = Array(OS.get_environment("YOL").split(",", false)) if OS.has_environment("YOL") else ROAD.duplicate()

func _say(what: String) -> void:
	slow.sort_custom(func(a: Array, b: Array) -> bool: return a[0] > b[0])
	print("TAKILMA %-10s %s" % [what, " ".join(slow.slice(0, 5).map(func(e: Array) -> String: return "%d ms (betik %d, %.1f. sn)" % e))])
	slow.clear()
	spent = 0.0

func _process(delta: float) -> bool:
	var now := Time.get_ticks_usec()
	var ms := (now - last) / 1000.0
	last = now
	spent += ms / 1000.0
	slow.append([roundi(ms), roundi(script_ms), spent])
	if stage == "acilis":
		main = current_scene
		if main == null or not main.get("map_id") or root.get_children().any(func(c: Node) -> bool: return c.get_script() and (c.get_script() as Script).resource_path.ends_with("boot.gd")):
			return false
		print("TAKILMA oynanan ilk kare %d ms (motor açılışı dahil %d ms)" % [(now - began) / 1000, Time.get_ticks_msec()])
		_say("acilis")
		main.player.health.setup(1e6)
		stage = "kasaba"
		return false
	if spent < STAY:
		_walk()
		return false
	if stage != "bekle":
		_say(stage)
		if stage == "MAP_009" and folder != "":
			_check(root.get_node("Packs").state == root.get_node("Packs").BROKEN, "paket_1 henüz yok, oyun yine de sürüyor")
			_check(main.swarm_view.swarm.count() > 20 or main.swarm_view.swarm.kind.size() > 0, "MAP_009'da canavar var")
			root.get_node("Packs").folder = folder
	if road.is_empty():
		print("TAKILMA bitti, hata %d" % bad)
		quit(bad)
		return true
	var packs := root.get_node("Packs")
	var next: String = road[0]
	if not packs.has_act(packs.act_of(next)):
		stage = "bekle"
		packs._rest = 0.0
		packs.fetch(packs.act_of(next))
		if spent > 60.0:
			_check(false, next + " paketi açılmadı")
			quit(1)
			return true
		return false
	stage = road.pop_front()
	slow.clear()
	spent = 0.0
	main.load_map(stage)
	main.town.return_at = Vector3.INF
	main.town._set_zone(false)
	main.town._place(main.start_at)
	return false

func _check(ok: bool, what: String) -> void:
	print("%s %s" % ["TAMAM" if ok else "HATA", what])
	bad += 0 if ok else 1

## Kahraman kapıya doğru yürür, canavarlar uyanır, arada vurur.
func _walk() -> void:
	if stage == "bekle" or main.exit_at == Vector3.INF or not stage.begins_with("MAP"):
		return
	var way: Vector3 = main.exit_at - main.player.position
	main.player.position = main.room.nearest_safe(main.player.position + way.normalized() * 0.12)
	var swarm: RefCounted = main.swarm_view.swarm
	if Engine.get_process_frames() % 40 == 0 and swarm.count() > 0:
		var near := 0
		for i in swarm.count():
			if swarm.pos[i].distance_squared_to(main.player.position) < swarm.pos[near].distance_squared_to(main.player.position):
				near = i
		swarm.hit(near, 1e9)
