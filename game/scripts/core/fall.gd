extends Node
## Ölüm (GDD 01): düştüğün bölge olduğu gibi kalır. Kesen dökülür, altının bir kısmı düştüğün yerde seni bekler;
## kasabada uyanır, geri yürürsün. Geçidi olmayan yere (arena) "düştüğün yer" yolu açılır.

var main: Node3D
var share := 0.2

func setup(main_node: Node3D, denge: Dictionary) -> void:
	main = main_node
	share = denge["olum_altin_kaybi"]
	add_to_group("olum")
	main.player.health.died.connect(_fallen)

func _fallen() -> void:
	var lost := int(main.inventory.gold * share)
	main.inventory.gold -= lost
	if lost > 0:
		main.ground_loot.drop({"tur": "altin", "miktar": lost}, main.player.last_solid)
	main.get_node("Emanetler").caption.modulate.a = 0.0
	main.save_game()
	main.get_node("Ui/Son").open()

## Kasabada uyanma: bölge silinmez, yalnız havadaki mermi ve inen kürek susar.
func revive() -> void:
	var swarm: RefCounted = main.swarm_view.swarm
	swarm.shots.clear()
	swarm.slams.clear()
	main.arsenal_view.arsenal.shots.clear()
	main.town.enter()
	main.town.fallen = main.map_id
	var health: RefCounted = main.player.health
	health.hp = health.max_hp
	health.mana = health.max_mana
	health.invulnerable = 1.0
	health.changed.emit()
	main.player.get_node("Model").revive()
	main.save_game()
