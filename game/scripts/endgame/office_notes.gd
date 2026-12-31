extends RefCounted
## Şerhlerin sahadaki hâli. Haritayı değiştirenler office_floor.gd'de uygulanır; buradakiler oyun sürerken işler:
## `patlar` kırılan her şey 0,7 sn sonra patlar (turuncu çember önce görünür, canavarı da vurur) · `zirhli` ışınlanan yok, herkes zırhlı.

const Moves := preload("res://game/scripts/enemies/boss_moves.gd")
const Traits := preload("res://game/scripts/enemies/traits.gd")
const Sprites := preload("res://game/scripts/fx/sprites.gd")
const Floor := preload("res://game/scripts/endgame/office_floor.gd")
const Hall := preload("res://game/scripts/endgame/office_hall.gd")
const BLAST := "bakim_patlar"
const MOST := 6 ## Aynı anda bekleyen patlama: sütun dizisi ekranı doldurmasın.

var main: Node3D
var cfg := {} ## MAP_020 `kademe`.
var active: Array = []
var _look := 0.0
var _hooked := false

func hook(main_node: Node3D) -> void:
	main = main_node
	main.swarm_view.swarm.did.connect(func(what: String, at: Vector3, data: Dictionary) -> void:
		if what == BLAST:
			_burst(at, data["yari"]))

## Yıkım sonradan kurulur: ilk katta bağlanır.
func begin(notes: Array, rules: Dictionary) -> void:
	active = notes
	cfg = rules
	main.loot.due = Floor.has_rule(active, "taksa", cfg)
	if not _hooked and main.arsenal_view.arsenal.props:
		_hooked = true
		main.arsenal_view.arsenal.props.w.heard.connect(func(what: String, at: Vector3) -> void:
			if what.begins_with("kirilir_") and Floor.has_rule(active, "patlar", cfg) and not main.town.inside:
				arm(at))
	_dress()

func end() -> void:
	active = []
	main.loot.due = false

func tick(delta: float) -> void:
	_look -= delta
	if _look <= 0.0:
		_look = 0.5
		_dress()

## Sonradan doğan da (bölünen, çağrılan) şerhe uyar.
func _dress() -> void:
	if not Floor.has_rule(active, "zirhli", cfg):
		return
	var s: RefCounted = main.swarm_view.swarm
	for i: int in s.count():
		var gifts: Array = s.traits[i]
		if gifts.has("zirhli") or s.defs[s.kind[i]].has("evre_esikleri"): # Makinenin zırhı kendinindir: dövüşü uzamaz.
			continue
		for ban: String in Traits.CLASH["zirhli"] + ["isinlanan"]:
			gifts.erase(ban)
		gifts.append("zirhli")

func arm(at: Vector3) -> void:
	var s: RefCounted = main.swarm_view.swarm
	if not Hall.quiet(s) or s.omens.filter(func(o: Dictionary) -> bool: return o["ad"] == BLAST).size() >= MOST:
		return
	var rule: Dictionary = cfg["serhler"]["SERH_BAKIM"]
	Moves.warn(s, Moves.AREA, at, Vector2.ONE * float(rule["yari"]) * 2.0, 0.0, rule["sure"])
	s.omens.append({"ad": BLAST, "pos": Vector3(at.x, 0, at.z), "yari": float(rule["yari"]), "left": float(rule["sure"]), "hasar": float(rule["hasar"]) * s.damage_power, "nasil": {"tur": "ates"}, "id": ""})
	Audio.event("fitil", at)

func _burst(at: Vector3, radius: float) -> void:
	var stage: Node3D = main.get_node("Olaylar")
	stage.flash(at + Vector3(0, 0.8, 0), Color(1.0, 0.62, 0.28), 3.4, 0.35, radius * 2.4)
	stage.sprites.burst(Sprites.LETTER, Sprites.TUMBLE, at + Vector3(0, 0.6, 0), 5, 3.2, 1.6, 0.26, Color(1.0, 0.82, 0.6), 0.3, 3.0)
	stage.sprites.burst(Sprites.SPARK, Sprites.STREAK, at + Vector3(0, 0.4, 0), 9, 5.5, 0.6, 0.3, Color(1.0, 0.55, 0.2), 1.0, 6.0)
	stage.sprites.mark(Sprites.PUFFRING, at, radius * 2.0, 0.5, Color(1.0, 0.7, 0.4, 0.6), 0.0, 0.6, 1.5)
	stage.puff(at, 6, radius * 0.8, 0.4)
	stage.gust(at, radius * 3.0, 0.9, 0.6)
	main.camera.shake(0.22)
	Audio.event("patlama_carpar", at)
	(func() -> void: # Sürünün dolaşması bitince: vurulan listeden düşer.
		main.swarm_view.swarm.damage_area(at, radius, float(cfg["serhler"]["SERH_BAKIM"]["canavar"]) * main.swarm_view.swarm.power, "ates")
		main.arsenal_view.arsenal.props.strike(at, radius * 0.8, 14.0)).call_deferred()
