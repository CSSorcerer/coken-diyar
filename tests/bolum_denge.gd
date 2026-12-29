extends RefCounted
## T-F16'da ölçerken bulunan hataların sınamaları: harita kenarı, kayıt, bölge değişimi.

var t: SceneTree ## tests/run.gd

func _room(look := "") -> Node3D:
	var room: Node3D = (load("res://game/scripts/map/tile_room.gd") as GDScript).new()
	var rows: Array = []
	for y in 9:
		rows.append(".".repeat(9))
	room.build(rows, JSON.parse_string(FileAccess.get_file_as_string("res://data/denge.json"))["karo"], 0.0, 3, look)
	return room

## Harita dışı yürünmez: kenar karosu sağlam diye canavar dışarı itilip vurulmaz kalıyordu.
func test_harita_kenari_duvardir() -> void:
	var room := _room()
	t.check(room.is_walkable(Vector3(8.9, 0, 0)) and not room.is_blocked(Vector3(8.9, 0, 0)), "kenar karosu yürünür olmalı")
	for at: Vector3 in [Vector3(9.1, 0, 0), Vector3(0, 0, -9.1), Vector3(-40, 0, 40)]:
		t.check(not room.is_walkable(at) and room.is_blocked(at), "harita dışı yürünüyor: %s" % at)
	var s: RefCounted = t._swarm()
	s.ground = room
	s.spawn("ENM_001", Vector3(8.5, 0, 0), 0.0)
	for k in 240:
		s.walk(0, 1.0 / 60.0, Vector3(20, 0, 0), 1.0)
	t.check(s.pos[0].x < 9.0, "canavar haritadan çıktı: %s" % s.pos[0])
	room.free()
