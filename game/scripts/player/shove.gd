extends RefCounted
## Omuz atılışı (CHR verisi `atilma.hasar`): atılırken değdiği canavara bir kez vurur ve kenara iter. Sayılar CHR verisindedir.

const Harm := preload("res://game/scripts/enemies/harm.gd")

signal bumped(at: Vector3)

var player: Node3D
var swarm: RefCounted
var cfg := {}
var weapon_damage := Callable()
var _hit: Array = []
var _on := false

func setup(hero: Node3D, class_data: Dictionary, monsters: RefCounted, damage: Callable) -> void:
	player = hero
	swarm = monsters
	cfg = class_data.get("atilma", {})
	weapon_damage = damage
	if cfg.has("hasar"):
		hero.dashed.connect(func() -> void:
			_hit.clear()
			_on = true)

func tick() -> void:
	if not _on:
		return
	if not player.is_dashing() or player.carried:
		_on = false
		return
	var way := Vector3(player.facing.x, 0, player.facing.y)
	for i in range(swarm.count() - 1, -1, -1):
		var gap := Vector3(swarm.pos[i].x - player.position.x, 0, swarm.pos[i].z - player.position.z)
		if swarm.falling[i] > 0.0 or swarm.mind[i].has("gizli") or gap.length() > float(cfg.get("genislik", 1.0)) + swarm.girth(i) or _hit.any(func(m: Dictionary) -> bool: return is_same(m, swarm.mind[i])):
			continue
		_hit.append(swarm.mind[i])
		var out := way.cross(Vector3.UP) * (1.0 if gap.dot(way.cross(Vector3.UP)) >= 0.0 else -1.0) * float(cfg.get("savur", 0.8)) + way * 0.4
		if swarm.boss_index() != i and swarm.ground.is_walkable(swarm.pos[i] + out) and not swarm.ground.is_blocked(swarm.pos[i] + out):
			swarm.pos[i] += out
		bumped.emit(player.position + way * 0.6)
		var who: Dictionary = swarm.mind[i]
		swarm.hit(i, float(weapon_damage.call()) * float(cfg["hasar"]) if weapon_damage.is_valid() else 1.0)
		if i < swarm.count() and is_same(who, swarm.mind[i]): # Ölmediyse sersemler.
			Harm.afflict(swarm, i, "sersem", 1.0, float(cfg.get("sersem", 0.4)))
