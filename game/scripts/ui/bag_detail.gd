extends RefCounted
## Çantada seçilen eşyanın kâğıdı: kaydı, kuşanılanla farkı ve düğmeleri (kuşan / tanımla / çıkar, at, kilitle). İşler inventory_screen.gd'dedir.

const Kit := preload("res://game/scripts/ui/ui_kit.gd")
const List := preload("res://game/scripts/ui/ui_list.gd")
const ItemTip := preload("res://game/scripts/ui/item_tip.gd")
const Lock := preload("res://game/scripts/items/item_lock.gd")

static func build(screen: Control, stage: Control, item: Dictionary, on_body: bool) -> void:
	if item.is_empty():
		Kit.label(stage, screen.tr("UI_BAG_HINT" if ItemTip.enabled else "UI_BAG_HINT_TOUCH"), Vector2(560, 500), 20, "Murekkep", Color.TRANSPARENT, 500.0)
		return
	var bag: RefCounted = screen.inventory
	var known: bool = item["tanimli"]
	var free: bool = screen.can_drop.call()
	var worn: Dictionary = {} if on_body else bag.equipped.get(bag.slot_for(item), {})
	# [yazı, iş, kapalı mı]: farede yan yana, telefonda alt alta.
	var acts := [[screen.tr("UI_UNEQUIP"), screen._act.bind("cikar"), false]]
	if not on_body:
		acts = [[screen.tr("UI_EQUIP" if known else "UI_IDENTIFY"), screen._act.bind("kusan" if known else "tanimla"), not screen._able(item)],
			[screen.tr("UI_LOCKED" if Lock.on(item) else ("UI_DROP" if free else "UI_DROP_TOWN")), screen._act.bind("at"), Lock.on(item) or not free]]
	acts.append([screen.tr("UI_UNLOCK" if Lock.on(item) else "UI_LOCK"), screen._lock.bind(screen._selected), false])
	if Kit.phone:
		List.card(stage, Rect2(524, 406, 676, 280), item, bag, worn, acts)
		return
	List.describe(stage, item, bag, Vector2(530, 404), 336.0 if not worn.is_empty() else 665.0)
	if not worn.is_empty():
		List.versus(stage, item, worn, bag, Vector2(880, 408))
	for n in acts.size():
		Kit.button(stage, acts[n][0], Rect2(530 + n * 226, 622, 210, 72), acts[n][1]).disabled = acts[n][2]
