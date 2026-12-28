extends RefCounted
## Kahramanın yanında ne var (town.gd için): kişi, geçit taşı, kapı, merdiven, görev nesnesi; tıklanabilen yerler ve düğme yazısı.

const Acts := preload("res://game/scripts/core/acts.gd")
const NEAR := 2.6 ## Kişiye bu kadar yaklaşınca konuşulur (m).

var town: Node3D
var main: Node3D

## En yakın iş: NPC kimliği, "gecit", "cikis", "nesne"; yoksa "".
func find() -> String:
	var at: Vector3 = main.player.position
	if at.distance_to(town.settlement.gate_at if town.inside else main.exit_at) <= 2.0:
		return "cikis"
	if not town.inside and main.has_node("Emanetler") and not main.get_node("Emanetler").close.is_empty():
		return "nesne"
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
			var next: String = town.next_place()
			return "%s: %s" % [town.tr("UI_TRAVEL_ACT" if town.inside or Acts.is_hub(next) else "UI_DESCEND"), town.tr(next + "_NAME")]
		"nesne":
			return main.get_node("Emanetler").offer()
	return town.tr(town.near + "_NAME")
