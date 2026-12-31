extends Node
## Oyun olaylarını sese, sarsıntıya, yazıya ve olay sahnesine (stage.gd) bağlar.

const Ruin := preload("res://game/scripts/wreck/ruin.gd")
const Stage := preload("res://game/scripts/fx/stage.gd")
const Sounds := preload("res://game/scripts/fx/sounds.gd")

## Yıkımı kurar: ses ve sarsıntı buradan geçer, kurallar wreck/ altındadır.
static func _ruin(main: Node) -> Node3D:
	var ruin := Ruin.new()
	main.traps.add_child(ruin)
	ruin.setup(Db.read_json("res://data/denge.json")["yikim"], main.room, main.player, main.swarm_view.swarm)
	ruin.links.connect_all(main.traps, main.skill_view.book)
	ruin.fallers.busy = func(at: Vector3) -> bool:
		return main.ground_loot.drops.any(func(d: Dictionary) -> bool: return d["node"].position.distance_to(at) < 1.6)
	ruin.shake.connect(main.camera.shake)
	ruin.sound.connect(Audio.play)
	main.arsenal_view.arsenal.props = ruin.breakables
	return ruin

## Olayların beş katmanı: görüntüyü sahne kurar, sesi buradan çıkar.
static func _stage(main: Node, ruin: Node3D) -> void:
	var stage := Stage.new()
	stage.name = "Olaylar"
	main.add_child(stage)
	stage.sounded.connect(func(event: String) -> void:
		if Sounds.MAP.has(event):
			Audio.event(Sounds.MAP[event]))
	stage.shaken.connect(main.camera.shake)
	stage.setup(main, ruin)
	for child in main.get_children():
		if child.has_method("follow_lantern"):
			child.follow_lantern(stage)

static func connect_all(main: Node) -> void:
	var swarm: RefCounted = main.swarm_view.swarm
	var ruin := _ruin(main)
	load("res://game/scripts/skills/view_cast.gd").attach(main) # Yeni yetenekler, canavar davranışı ve tuzak olayları.
	_stage(main, ruin)
	swarm.struck.connect(func(at: Vector3, amount: float) -> void:
		main.numbers.add(at, amount))
	swarm.removed.connect(func(_at: Vector3, _data: Dictionary, fell: bool) -> void:
		if fell:
			Audio.play("SFX_010"))
	main.player.health.hurt.connect(func(_amount: float) -> void:
		main.camera.shake(0.35))
	main.room.warned.connect(Audio.play.bind("SFX_004"))
	main.room.fell.connect(func() -> void:
		main.camera.shake(0.12)
		Audio.play("SFX_005"))
	main.traps.sprung.connect(Audio.play.bind("SFX_009"))
	main.skill_view.book.cast.connect(func(behavior: String) -> void:
		main.camera.shake(0.2 if behavior != "iz" else 0.0))
	var rig: Node3D = main.player.get_node("Model")
	main.skill_view.book.cast.connect(rig.cast)
	main.player.health.hurt.connect(rig.hit)
	main.player.health.died.connect(rig.die)
	main.swarm_view.swarm.slammed.connect(func(at: Vector3, radius: float) -> void:
		main.camera.shake(0.45)
		Audio.play("SFX_005")
		main.room.crack(at, radius))
	main.swarm_view.swarm.boss_stage.connect(func(stage: int) -> void:
		main.camera.shake(0.8)
		Audio.play("SFX_004")
		if stage == 3 and not ["kadran", "tasnif", "sokak"].any(func(kind: String) -> bool: return main.traps.land.by.has(kind)): # Bunlar kendi kenarını kendi döker (map/mechanics/).
			main.room.grid.shrink(2))
	main.swarm_view.swarm.removed.connect(func(_at: Vector3, data: Dictionary, _fell: bool) -> void:
		if data.has("evre_esikleri"):
			main.town.say(TranslationServer.translate("UI_ACT_DONE") % TranslationServer.translate(String(data["id"]) + "_NAME"), 4.0))
