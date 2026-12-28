extends RefCounted
## Nine'nin sözleri. Mezar Bekçisi kocasıdır: birbirlerini tanırlar, dövüş boyunca konuşurlar, son sözü o söyler (GDD 16, 18).
## Sözler town.say ile görünür; canavar, görev ve kasaba kodu bilmez.

const HUSBAND := "BOS_001"
const LOW := 0.25
const LOW_WAIT := 90.0

var main: Node
var said := {} ## Bu karşılaşmada söylenenler.
var line := "" ## Son söylenen anahtar.
var _queue: Array = [] ## [bekleme, konuşan, anahtar]
var _low := 0.0

func setup(main_node: Node, book: RefCounted) -> void:
	main = main_node
	book.swarm.removed.connect(func(_at: Vector3, data: Dictionary, _fell: bool) -> void:
		if data["id"] == HUSBAND:
			_queue = [[1.6, "CHR_004", "CHR_004_BOS_4"]])

## Karşılaşma: o önce konuşur ("geç kaldın"), Nine cevap verir; canı azaldıkça yine seslenir.
func meet(health: float) -> void:
	if not said.has("ilk"):
		said["ilk"] = true
		_queue = [[0.8, HUSBAND, "BOS_001_CHR_004"], [3.6, "CHR_004", "CHR_004_BOS_1"]]
	elif health < 0.62 and not said.has("orta"):
		said["orta"] = true
		_queue.append([0.4, "CHR_004", "CHR_004_BOS_2"])
	elif health < 0.3 and not said.has("son"):
		said["son"] = true
		_queue.append([0.4, "CHR_004", "CHR_004_BOS_3"])

func tick(delta: float) -> void:
	var swarm: RefCounted = main.swarm_view.swarm
	var at: int = swarm.boss_index()
	if at >= 0 and swarm.kind[at] == HUSBAND:
		if swarm.awake[at] == 1:
			meet(swarm.hp[at] / swarm.full_hp(HUSBAND, 0))
	elif _queue.is_empty():
		said.clear()
	_low = maxf(_low - delta, 0.0)
	var health: RefCounted = main.player.health
	if _low <= 0.0 and _queue.is_empty() and health.hp > 0.0 and health.hp < health.max_hp * LOW:
		_low = LOW_WAIT
		_queue.append([0.2, "CHR_004", "CHR_004_LOW"])
	if _queue.is_empty():
		return
	_queue[0][0] -= delta
	if _queue[0][0] <= 0.0:
		var next: Array = _queue.pop_front()
		line = next[2]
		main.town.say("%s: %s" % [TranslationServer.translate(String(next[1]) + "_NAME"), TranslationServer.translate(line)], 4.0)
