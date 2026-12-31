extends RefCounted
var t: RefCounted
var told: Array[String] = []
func begin(host: RefCounted) -> void:
	t = host
func tick(_d: float) -> void:
	pass
func draw(_s: Node3D, _d: float) -> void:
	pass
