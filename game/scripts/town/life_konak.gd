extends Node3D
## 2. ve 3. konağın görevle değişen ayrıntıları (GDD 16). Yosunkapı: on üçüncü tabağın buharı yaklaşana döner (9); kapıdaki yedek çizmeler life_boots.gd'dedir (10).
## Kuyubaşı: makaslar çevrilince bulunan eldiven Cemal'in tezgâhında durur (25); vardiya bitince yirmi üç lamba söner, dumanı kalır (22).

const Chalk := preload("res://game/scripts/town/chalk.gd")
const Boots := preload("res://game/scripts/town/life_boots.gd")
const Sprites := preload("res://game/scripts/fx/sprites.gd")
const PLATE := Vector3(3.3, 1.0, -6.33) ## Sofranın sağ başındaki dolu tabak.
const GLOVE := Transform3D(Basis(Vector3(0.9, 0.1, 0.42), Vector3(0.4, 0.28, -0.87), Vector3(-0.2, 0.95, 0.22)), Vector3(-6.75, 1.34, -3.95))
const SHELF := Vector3(1.4, 1.7, -8.9)
const NEAR := 3.4

var home: Node3D ## settlement.gd
var _main: Node
var _steam := 0.0
var _out := false ## Lambalar söndü mü? Işıkları world.gd `furniture` kaldırır.

func _ready() -> void:
	_main = home.get_parent().main
	if home.place == "MAP_011":
		home.signs.append({"anahtar": "SIGN_PLATE", "yer": PLATE * Vector3(1, 0, 1)})
		var boots := Boots.new()
		boots.name = "Cizmeler"
		boots.home = home
		add_child(boots)
		return
	if _main.quests.status("QST_016") == "bitti":
		var art := Chalk.new()
		art.put("eldiven", GLOVE, 0.42)
		add_child(art.done())
		home.signs.append({"anahtar": "SIGN_GLOVE", "yer": GLOVE.origin * Vector3(1, 0, 1)})
	_out = _main.hero.journey.bosses.has("BOS_003") or _main.Hero.World.son != ""
	if _out:
		home.signs.append({"anahtar": "SIGN_LAMPS", "yer": SHELF * Vector3(1, 0, 1)})

func _process(delta: float) -> void:
	if _main == null or not _main.town.inside:
		return
	_steam -= delta
	if _steam > 0.0:
		return
	var out: Node = _main.get_node("Olaylar").sprites
	var hero: Vector3 = _main.player.position
	if home.place == "MAP_011":
		var gap := hero.distance_to(PLATE * Vector3(1, 0, 1))
		_steam = 0.22 if gap < NEAR else 0.6
		var lean := (hero - PLATE).normalized() * (0.35 if gap < NEAR else 0.0)
		out.fly(Sprites.MIST, Sprites.FACE, PLATE + Vector3(randf_range(-0.06, 0.06), 0.05, 0), Vector3(lean.x + 0.04, 0.42, lean.z), 1.8, 0.16, 0.6, Color(0.98, 0.93, 0.84, 0.6 if gap < NEAR else 0.35), 0.5)
	elif _out:
		_steam = randf_range(0.7, 1.5)
		out.fly(Sprites.MIST, Sprites.FACE, SHELF + Vector3(randf_range(-1.3, 1.3), randf_range(-0.4, 0.5), 0.1), Vector3(0.03, 0.3, 0), 2.4, 0.05, 0.3, Color(0.6, 0.62, 0.7, 0.3))
