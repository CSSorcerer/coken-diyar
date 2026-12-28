extends Node3D
## Silahları ilerletir, kahramanı vurduğu yöne çevirir. Mermiyi fx/bolts.gd çizer.

const Arsenal := preload("res://game/scripts/weapons/arsenal.gd")

var arsenal := Arsenal.new()
var player: Node3D
var mouse_attack := false

func setup(defs: Dictionary, swarm: RefCounted, target: Node3D, first: String) -> void:
	arsenal.defs = defs
	arsenal.swarm = swarm
	arsenal.give(first)
	player = target

func _process(delta: float) -> void:
	if player == null:
		return
	player.get_node("Model").arm(arsenal.levels.keys()[0])
	var facing := Vector3(player.facing.x, 0, player.facing.y)
	var aimed := arsenal.tick(delta, player.position, mouse_attack or Input.is_action_pressed("attack"), facing)
	if arsenal.weapon(arsenal.levels.keys()[0]).get("tur", "") == "savurma":
		player.get_node("Model").phase = arsenal.swings.phase
	if aimed != Vector3.ZERO:
		player.face(Vector2(aimed.x, aimed.z))
