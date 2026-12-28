extends RefCounted
## Bölge mekaniğinin görüntüsü olay sahnesinin havuzundan çizilir: ek çizim çağrısı olmaz. Kurallar map/mechanics/ altındadır.

var s: Node3D

func start() -> void:
	pass

func tick(delta: float) -> void:
	if s.field():
		s.main.traps.land.draw(s, delta)
