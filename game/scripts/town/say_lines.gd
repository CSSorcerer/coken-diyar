extends RefCounted
## Kişinin sıradaki sözü (GDD 16). Sıra: kahramanı tanır (HI_CHR), yenilen bossu duyar (BOS), işini anlatır (TALK),
## dünyanın bu hâlini söyler (T2, T3, TESLIM, IADE: core/world.gd), yeni perdeyi söyler (ACT), süren işi sorar (WAIT) ve boş zamanında IDLE sözlerini döndürür.
## Bir kez söylenenler `journey.heard`da durur ve kayda girer.

const World := preload("res://game/scripts/core/world.gd")
const Acts := preload("res://game/scripts/core/acts.gd")

var _turn := {} ## Kişi -> döngüdeki sırası.

static func exists(key: String) -> bool:
	return TranslationServer.translate(key) != key

## Söz anahtarı; söyleyecek sözü yoksa "".
func next(npc: String, hero_class: String, journey: RefCounted, quests: RefCounted) -> String:
	for key: String in _once(npc, hero_class, journey, quests):
		if exists(key) and journey.mark(journey.heard, key):
			return key
	var pool: Array = []
	if World.voice() != "" and exists("%s_%s" % [npc, World.voice()]):
		pool.append("%s_%s" % [npc, World.voice()])
	for id: String in quests.state:
		if quests.status(id) == "aktif" and quests.defs[id]["veren"] == npc and exists(id + "_WAIT"):
			pool.append(id + "_WAIT")
	for n in range(1, 4):
		if exists("%s_IDLE_%d" % [npc, n]):
			pool.append("%s_IDLE_%d" % [npc, n])
	if pool.is_empty():
		return ""
	var at := int(_turn.get(npc, 0))
	_turn[npc] = at + 1
	return pool[at % pool.size()]

func _once(npc: String, hero_class: String, journey: RefCounted, quests: RefCounted) -> Array:
	var out := ["%s_HI_%s" % [npc, hero_class]]
	if World.voice() != "":
		out.append("%s_%s" % [npc, World.voice()])
	for plan: Dictionary in Acts.all():
		if journey.bosses.has(plan["boss"]):
			out.append("%s_%s" % [npc, plan["boss"]])
	for boss: String in journey.bosses: # Ek bosslar (GDD 17): perdelerin ardından.
		if not out.has("%s_%s" % [npc, boss]):
			out.append("%s_%s" % [npc, boss])
	var offer: String = quests.offer_of(npc)
	if offer != "" and quests.status(offer) == "yok":
		out.append(offer + "_TALK")
	var act: int = journey.reach(Acts.all())
	if act > 1: # Yalnız varılan son perdenin sözü: eskisi artık haber değildir.
		out.append("%s_ACT_%d" % [npc, act])
	return out
