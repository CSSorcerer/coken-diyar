extends RefCounted
## Örnek köşe (T-F02): yeni görüntünün denendiği küçük bölge. Kayda ve geçitlere karışmaz.

const MAP := "MAP_010"

static func active(main: Node) -> bool:
	return main.map_id == MAP and not main.town.inside

static func toggle(main: Node) -> void:
	if active(main):
		main.load_map(main.town.FIRST_MAP)
		main.town.enter()
		return
	main.load_map(MAP)
	main.town.return_at = Vector3.INF
	main.town._set_zone(false)
	main.town._place(main.start_at)
	main.player.health.invulnerable = 1.5
