extends RefCounted
## Saatçi'nin sözleri (GDD 16, 18). Dört boss'un dördü de (ve yürüyen ev) onun durdurduğu dakikada kalmıştır; hepsinden sırayla özür diler, son sözü Halim'e söyler.
## Sözler town.say ile görünür (view_nine_words.gd'nin yolu); Müdür'ün kendi cümlesini boss'un dosyaları söyler, burada yalnız cevabı vardır.

const LOW := 0.25
const LOW_WAIT := 90.0
const TALK := { ## Boss -> [ilk söze kadar bekleme, orta sözün can oranı].
	"BOS_001": [1.6, 0.5], "BOS_002": [5.0, 0.5], "BOS_003": [5.0, 0.5], "BOS_004": [6.5, 0.45], "BOS_005": [9.4, 0.5], "BOS_006": [9.8, 0.5]}

var main: Node
var said := {} ## Bu karşılaşmada söylenenler.
var line := "" ## Son söylenen anahtar.
var _queue: Array = [] ## [bekleme, anahtar]
var _low := 0.0

func setup(main_node: Node, book: RefCounted) -> void:
	main = main_node
	book.swarm.removed.connect(func(_at: Vector3, data: Dictionary, _fell: bool) -> void: farewell(data["id"]))

func meet(boss: String, health: float) -> void:
	if not TALK.has(boss):
		return
	if not said.has("ilk"):
		said["ilk"] = true
		_queue = [[TALK[boss][0], "CHR_005_%s_1" % boss]]
	elif health < TALK[boss][1] and not said.has("orta"):
		said["orta"] = true
		_queue.append([0.4, "CHR_005_%s_2" % boss])

func farewell(boss: String) -> void:
	if TALK.has(boss):
		_queue = [[2.4, "CHR_005_%s_3" % boss]]

func tick(delta: float) -> void:
	var swarm: RefCounted = main.swarm_view.swarm
	var at: int = swarm.boss_index()
	if at >= 0:
		if swarm.awake[at] == 1:
			meet(swarm.kind[at], swarm.hp[at] / swarm.full_hp(swarm.kind[at], 0))
	elif _queue.is_empty():
		said.clear()
	_low = maxf(_low - delta, 0.0)
	var health: RefCounted = main.player.health
	if _low <= 0.0 and _queue.is_empty() and health.hp > 0.0 and health.hp < health.max_hp * LOW:
		_low = LOW_WAIT
		_queue.append([0.2, "CHR_005_LOW"])
	if _queue.is_empty():
		return
	_queue[0][0] -= delta
	if _queue[0][0] <= 0.0:
		line = _queue.pop_front()[1]
		main.town.say("%s: %s" % [TranslationServer.translate("CHR_005_NAME"), TranslationServer.translate(line)], 4.0)
