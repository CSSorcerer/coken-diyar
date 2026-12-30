extends Node3D
## Son bildirimde Elif (GDD 19): kahraman yanında durunca bir adım yaklaşır, elini koliye değdirir; koli ısınır, o gülümser ve yerine döner.
## Ayak izi bırakmaz.

const Sprites := preload("res://game/scripts/fx/sprites.gd")
const CALL := 2.5 ## Kahraman bu kadar yakında durursa (m).
const STEP := 1.5 ## Yerinden en çok bu kadar ayrılır.
const PACE := 1.1
const AGAIN := 14.0

var girl: Node3D ## villager.gd
var _main: Node
var _from := Vector3.ZERO
var _rest := 2.0
var _held := 0.0

func setup(node: Node3D, main: Node) -> void:
	girl = node
	_main = main
	_from = node.position

func _process(delta: float) -> void:
	if _main == null or not _main.town.inside:
		return
	_rest -= delta
	var hero: Vector3 = _main.player.position
	var goal := _from
	if _held > 0.0:
		_held -= delta
		goal = girl.position
	elif _rest <= 0.0 and hero.distance_to(_from) < CALL:
		var beside := hero + (girl.position - hero).normalized() * 0.75
		goal = _from + (beside - _from).limit_length(STEP)
		if girl.position.distance_to(beside) < 0.16:
			_touch(hero)
	girl.position = girl.position.move_toward(goal, PACE * delta)

func _touch(hero: Vector3) -> void:
	_held = 2.4
	_rest = AGAIN
	girl.talk()
	var marks: Node3D = _main.player.get_node("Model").marks
	if marks:
		marks.touch()
	var fx: Node3D = _main.get_node("Olaylar")
	fx.sprites.burst(Sprites.SPARK, Sprites.FACE, hero + Vector3(0, 1.1, 0), 5, 0.6, 1.4, 0.12, Color(1.0, 0.74, 0.34), 1.0, -0.6)
	fx.flash(hero + Vector3(0, 1.0, 0), Color(1.0, 0.72, 0.35), 1.5, 1.4, 3.5)
	Audio.event("koli_isinir", hero)
