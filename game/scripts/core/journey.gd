extends RefCounted
## Kahramanın yolda biriktirdikleri: yenilen bosslar, okunan mektuplar, duyulan sözler, görülen perde ekranları, son konak.
## Kayıtta `yolculuk` alanıdır; olmayan alan boş sayılır, eski kayıt bozulmaz.

var bosses: Array = []
var letters: Array = [] ## Okunma sırasıyla LETTER_nn.
var heard: Array = [] ## Bir kez söylenen sözlerin anahtarları.
var seen: Array = [] ## Gösterilen perde ekranları (ACT_2_OPEN...).
var hub := "" ## Son dinlenilen konak; "" Fenerli Köy.

func pack() -> Dictionary:
	return {"boss": bosses, "mektup": letters, "soz": heard, "ekran": seen, "konak": hub}

func unpack(saved: Dictionary) -> void:
	bosses = saved.get("boss", []).duplicate()
	letters = saved.get("mektup", []).duplicate()
	heard = saved.get("soz", []).duplicate()
	seen = saved.get("ekran", []).duplicate()
	hub = saved.get("konak", "")

## Listeye bir kez ekler; ilk kezse doğru döner.
static func mark(list: Array, what: String) -> bool:
	if list.has(what):
		return false
	list.append(what)
	return true

## Yenilen bosslara göre varılabilen en ileri perde.
func reach(acts: Array) -> int:
	var n := 1
	for plan: Dictionary in acts:
		if not bosses.has(plan["boss"]):
			break
		n = int(plan["perde"]) + 1
	return mini(n, acts.size())
