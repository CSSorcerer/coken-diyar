extends Node3D
## Yetenek tuşları ve ilerleyişi. Görüntüsü fx/skill_fx.gd'dedir.

const SkillBook := preload("res://game/scripts/skills/skill_book.gd")

const Resource_ := preload("res://game/scripts/player/resource.gd")
const Save := preload("res://game/scripts/core/save.gd")

var book := SkillBook.new()
var resource: RefCounted ## Sınıfın kaynak huyu (player/resource.gd).
var player: Node3D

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
	if resource:
		resource.tick(delta)
	book.tick(delta, player.position)
