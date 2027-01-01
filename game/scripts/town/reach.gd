extends RefCounted
## Kahramanın yanında ne var (town.gd için): kişi, geçit taşı, kapı, merdiven, görev nesnesi; tıklanabilen yerler ve düğme yazısı.

const Acts := preload("res://game/scripts/core/acts.gd")
const NEAR := 2.6 ## Kişiye bu kadar yaklaşınca konuşulur (m).

var town: Node3D
var main: Node3D

## En yakın iş: NPC kimliği, "gecit", "cikis", "nesne"; yoksa "".
func find() -> String:
	var at: Vector3 = main.player.position
	var gate: float = at.distance_to(town.settlement.gate_at if town.inside else main.exit_at)
	var thing: Dictionary = main.get_node("Emanetler").close if not town.inside and main.has_node("Emanetler") else {}
	if gate <= 2.0 and [tale(), thing].all(func(near: Dictionary) -> bool: return near.is_empty() or gate <= at.distance_to(near["at"])): # Çıkışın dibindeki hikâye ve görev nesnesi de kullanılabilsin: yakın olan kazanır.
		return "cikis"
	if not thing.is_empty():
		return "nesne"
	if not tale().is_empty():
		return "hikaye"
	if at.distance_to(town.waypoint_at if town.inside else main.start_at) <= 1.6 and (town.inside or town._has_waypoint()):
		return "gecit"
	if town.inside:
		var best := NEAR
		var found := ""
		for person: Dictionary in town.people:
			if at.distance_to(person["konum"]) <= best:
				best = at.distance_to(person["konum"])
				found = person["veri"]["id"]
		return found
	return ""

## 4. perdenin yanında durulan küçük hikâyesi (map/mechanics/tales.gd); yoksa {}.
func tale() -> Dictionary:
	return main.traps.land.by["hikaye"].close if not town.inside and main.traps.land.by.has("hikaye") else {}

## Tıklanabilen yerler (player/mouse_control.gd).
func spots() -> Array[Vector3]:
	var out: Array[Vector3] = [town.settlement.gate_at if town.inside else main.exit_at]
	if town.inside or town._has_waypoint():
		out.append(town.waypoint_at if town.inside else main.start_at)
	if town.inside:
		for person: Dictionary in town.people:
			out.append(person["konum"])
	else:
		for thing: Dictionary in main.get_node("Emanetler").things:
			out.append(thing["at"])
		if main.traps.land.by.has("hikaye"):
			for spot: Dictionary in main.traps.land.by["hikaye"].spots:
				out.append(spot["at"])
	return out

## Yanındaki şeyin düğmesinde ne yazar?
func text() -> String:
	match town.near:
		"":
			return ""
		"gecit":
			var known: Array = main.hero.waypoints
			return "%s: %s" % [town.tr("UI_WAYPOINT"), town.tr(String(known[0]) + "_NAME")] if town.inside and known.size() == 1 else town.tr("UI_WAYPOINT")
		"cikis":
			if not town.inside and main.road.office.n > 0:
				return main.road.office.door_text()
			var next: String = town.next_place()
			return "%s: %s" % [town.tr("UI_TRAVEL_ACT" if town.inside or Acts.is_hub(next) else "UI_DESCEND"), town.tr(next + "_NAME")]
		"nesne":
			return main.get_node("Emanetler").offer()
		"hikaye":
			return main.traps.land.by["hikaye"].offer()
	return town.tr(town.near + "_NAME")

# --- Sahada kalan ganimet ---

## Oraya gidilince saha yeniden mi kurulur? (town.travel) Düştüğü yere dönen, yerdeki altınını ve yaraladığı boss'u bulur: hedefi kalmamış görev orada bölgeyi sıfırlamaz.
func rebuilds(map: String) -> bool:
	return map != main.map_id or not Acts.extra_of(Db, map).is_empty() and main.swarm_view.swarm.boss_index() < 0 or main.road.office.waiting and map == main.road.office.MAP or map != town.fallen and main.quests.starved(map, Db.get_data(map).get("dusmanlar", []), main.swarm_view.swarm)

func at_office_door() -> bool:
	return not town.inside and main.road.office.n > 0 and main.road.office.cleared

## Oraya gidilince sahada yatanlar geri alınmaz mı olur? Geçidi olmayan yerden (arena) konağa çıkmak da öyledir.
func abandons(map: String) -> bool:
	if not Acts.is_hub(map):
		return rebuilds(map)
	return not town._has_waypoint() and town.fallen != main.map_id and not _gate_back(map)

## Sahaya hâlâ dönülebilir mi? Bırakılmış daire katına ve çıkılmış arenaya dönülmez.
func reachable() -> bool:
	if main.road.office.n > 0 and main.road.office.waiting:
		return false
	return not town.inside or town.return_at != Vector3.INF or town._has_waypoint() or town.fallen == main.map_id or _gate_back(town.settlement.place)

func _gate_back(hub: String) -> bool:
	return hub != "" and Db.get_data(hub).get("cikis", "") == main.map_id
