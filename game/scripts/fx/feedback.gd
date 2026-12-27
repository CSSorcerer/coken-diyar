extends Node
## Oyun olaylarını sese, sarsıntıya, yazıya ve patlamaya bağlar.

static func connect_all(main: Node) -> void:
	var swarm: RefCounted = main.swarm_view.swarm
	swarm.struck.connect(func(at: Vector3, amount: float) -> void:
		main.numbers.add(at, amount)
		Audio.play("SFX_001"))
	swarm.removed.connect(func(at: Vector3, _data: Dictionary, fell: bool) -> void:
		if not fell:
			main.bursts.burst(at)
		Audio.play("SFX_010"))
	main.player.health.hurt.connect(func(_amount: float) -> void:
		main.camera.shake(0.35)
		Audio.play("SFX_002"))
	main.player.dashed.connect(Audio.play.bind("SFX_003"))
	main.room.warned.connect(Audio.play.bind("SFX_004"))
	main.room.fell.connect(func() -> void:
		main.camera.shake(0.12)
		Audio.play("SFX_005"))
	main.hero.leveled.connect(Audio.play.bind("SFX_006"))
	main.ground_loot.picked.connect(func(kind: String) -> void:
		Audio.play("SFX_007" if kind != "esya" else "SFX_012"))
	main.skill_view.book.cast.connect(func(behavior: String) -> void:
		main.camera.shake(0.2 if behavior != "iz" else 0.0)
		Audio.play("SFX_003" if behavior == "iz" else "SFX_005"))
	var rig: Node3D = main.player.get_node("Model")
	main.skill_view.book.cast.connect(rig.cast)
	main.player.health.hurt.connect(rig.hit)
	main.player.health.died.connect(rig.die)
