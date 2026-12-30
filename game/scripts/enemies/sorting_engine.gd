extends RefCounted
## Ayıklama Makinesi'nin (BOS_005, GDD 17 "Ek bosslar") hamleden bağımsız kuralları. Hafızası `s.packs[KEY]`te durur: bölge silinince gider.
## `s`: sürü, `i`: boss'un sırası.

const KEY := -13

## Her kare, boss olsun olmasın (boss_moves.gd tick_signs).
static func tick(_s: RefCounted, _delta: float) -> void:
	pass

## Doğruysa boss bu karede aklını kullanmaz.
static func holds(_s: RefCounted, _i: int, _delta: float) -> bool:
	return false

## Aldığı hasarın çarpanı: zayıf anı.
static func open(_s: RefCounted, _i: int) -> float:
	return 1.0
