extends Node3D
## Bölgede kalan izler (GDD 16): Lamba Gölü'nde çocuk fenerinin buzdaki yuvarlağı (32), Bekçi'nin arenasında mezara inen ışık (7).
## Oyunu değiştirmez; road.gd'nin çocuğudur.

const Glow := preload("res://game/scripts/fx/glow.gd")
const Sprites := preload("res://game/scripts/fx/sprites.gd")
const LAKE := "MAP_018"
const YARD := "MAP_008"
const CALM := 6.5 ## Bekçi'nin ölüm sahnesi bitene dek (sn).

var _main: Node
var _place := ""
var _print := Vector3.INF
var _grave: MeshInstance3D
var _ring: MeshInstance3D ## Buzda kalan yuvarlak iz.
var _wait := -1.0
var _stood := 0.0
var _later: Array[String] = [] ## Okunan söz bitince söylenecekler.

func _ready() -> void:
	_main = (get_parent() as Node).main
	_main.swarm_view.swarm.removed.connect(_fell)

func _fell(at: Vector3, data: Dictionary, _dropped: bool) -> void:
	if data["id"] == "BOS_001" and _main.map_id == YARD:
		_wait = CALM
		_print = at

func _process(delta: float) -> void:
	_speak()
	var place := "%s%d" % [_main.map_id, _main.map_seed]
	if place != _place:
		_place = place
		_leave()
	if _main.town.inside or _print == Vector3.INF:
		visible = false
		return
	visible = true
	if _main.map_id == LAKE:
		_stand(delta)
	elif _wait > 0.0:
		_wait -= delta
		if _wait <= 0.0:
			_light_grave()
	elif _grave:
		var now: Vector3 = _grave.scale
		_grave.scale = now.move_toward(Vector3.ONE * (1.0 + 0.05 * sin(Time.get_ticks_msec() * 0.0016)), delta * 0.5)

func _leave() -> void:
	_print = Vector3.INF
	_later.clear()
	_wait = -1.0
	_stood = 0.0
	if _grave:
		_grave.queue_free()
		_grave = null
	if _ring:
		_ring.queue_free()
		_ring = null
	if _main.map_id != LAKE:
		return
	var near := 4.0 # Ortadaki küçük mum halkası (arena_groups.gd _lake).
	for list: Array in _main.room.painted.props.values():
		for prop: Dictionary in list:
			if prop["tur"] == "mumlar" and (prop["at"] as Vector3).length() < near:
				near = prop["at"].length()
				_print = prop["at"]
	if _print == Vector3.INF: # O karo doluydu: mum yok ama fenerin izi yine buzda.
		_print = _main.room.nearest_safe(Vector3(0, 0, 3.2))
	_ring = Glow.disc(Color(1.0, 0.7, 0.36, 0.3), 1.5)
	_ring.position = _print + Vector3(0, 0.05, 0)
	add_child(_ring)

## Üstünde durunca koli ısınır; bir kez de söylenir.
func _stand(delta: float) -> void:
	if _main.player.position.distance_to(_print) > 1.5:
		_stood = 0.0
		return
	var before := _stood
	_stood += delta
	if before < 0.6 and _stood >= 0.6:
		var fx: Node3D = _main.get_node("Olaylar")
		var at: Vector3 = _main.player.position
		fx.sprites.mark(Sprites.RIPPLE, _print, 0.7, 2.6, Color(1.0, 0.76, 0.4, 0.6), 0.0, 0.6, 1.8)
		fx.sprites.burst(Sprites.SPARK, Sprites.FACE, at + Vector3(0, 1.1, 0), 4, 0.5, 1.4, 0.12, Color(1.0, 0.74, 0.34), 1.0, -0.5)
		fx.flash(at + Vector3(0, 1.0, 0), Color(1.0, 0.72, 0.35), 1.2, 1.2, 3.0)
		Audio.event("koli_isinir", at)
		var marks: Node3D = _main.player.get_node("Model").marks
		if marks:
			marks.touch()
		_tell("TRACE_LAKE")

func _light_grave() -> void:
	_grave = Glow.disc(Color(1.0, 0.8, 0.45, 0.8), 3.0)
	_grave.position = _print + Vector3(0, 0.07, 0)
	_grave.scale = Vector3.ONE * 0.05
	add_child(_grave)
	var fx: Node3D = _main.get_node("Olaylar")
	fx.sprites.fly(Sprites.GHOST, Sprites.FACE, _print + Vector3(0, 3.6, 0), Vector3(0, -1.6, 0), 2.2, 0.9, 0.3, Color(1.0, 0.82, 0.5, 0.9), 1.0)
	_tell("TRACE_GRAVE_CHR_004" if _main.class_id == "CHR_004" else "TRACE_GRAVE")

## Kendiliğinden söylenir: ekranda okunan söz varsa bitmesini bekler. Bölgeden çıkılınca söylenmemiş söz düşer, işaretlenmez.
func _tell(key: String) -> void:
	if not _later.has(key):
		_later.append(key)
	_speak()

func _speak() -> void:
	if _later.is_empty() or _main.get_node("Emanetler").busy():
		return
	var key: String = _later.pop_front()
	var journey: RefCounted = _main.hero.journey
	if journey.mark(journey.heard, key):
		_main.get_node("Emanetler").tell(tr(key))
