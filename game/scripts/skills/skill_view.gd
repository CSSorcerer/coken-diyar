extends Node3D
## Yetenek tuşları ve ilerleyişi. Görüntüsü fx/skill_fx.gd'dedir.

const SkillBook := preload("res://game/scripts/skills/skill_book.gd")

const Resource_ := preload("res://game/scripts/player/resource.gd")
const Shove := preload("res://game/scripts/player/shove.gd")
const Save := preload("res://game/scripts/core/save.gd")

var book := SkillBook.new()
var resource: RefCounted ## Sınıfın kaynak huyu (player/resource.gd).
var player: Node3D
var shove := Shove.new() ## Omuz atılışı (player/shove.gd); verisinde yoksa susar.

## Sahne kapanırken: kitap ile motoru birbirini tutar; bağ kesilmezse kahraman ve sürü bellekte kalır.
func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		book.engine.book = null
		if resource: # Canın ve sürünün sinyallerine bağlıdır, onları da tutar.
			resource.vitals = null
			resource.swarm = null

func use(slot: int) -> void:
	book.use(slot, player.position, Vector3(player.facing.x, 0, player.facing.y))

func _process(delta: float) -> void:
	if player == null:
		return
	for slot in 2:
		if Input.is_action_just_pressed("skill_%d" % (slot + 1)):
			use(slot)
	if resource == null and book.swarm:
		resource = Resource_.new()
		resource.setup(player, Db.get_data(Save.active_class()), book.swarm)
		book.engine.set_meta("kaynak", resource) # Toprak harcayan yetenek (kinds/nine.gd).
		var arsenal: RefCounted = $"../Silahlar".arsenal
		shove.setup(player, Db.get_data(Save.active_class()), book.swarm, func() -> float: return arsenal.damage(arsenal.weapon(arsenal.levels.keys()[0])))
	if resource:
		resource.tick(delta)
		shove.tick()
	book.tick(delta, player.position)
