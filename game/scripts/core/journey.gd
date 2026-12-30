extends RefCounted
## Kahramanın yolda biriktirdikleri: yenilen bosslar, okunan mektuplar, duyulan sözler, görülen perde ekranları, son konak.
## Kayıtta `yolculuk` alanıdır; olmayan alan boş sayılır, eski kayıt bozulmaz.

var bosses: Array = []
var letters: Array = [] ## Okunma sırasıyla LETTER_nn.
var heard: Array = [] ## Bir kez söylenen sözlerin anahtarları.
var seen: Array = [] ## Gösterilen perde ekranları (ACT_2_OPEN...).
var son := "" ## Seçilen son: "teslim" ya da "iade" (GDD 16); boş: henüz seçilmedi.
var deneme := 0 ## Müdür'e kaç kez teslim denendi: kapıdaki kâğıt, saatin vuruşu.
var kat := 0 ## Ölü Mektuplar Dairesi'nde bitirilen en derin kat (her denemede ayrı).
var emanet: Array = [] ## Dairenin yukarı postaladığı, daha alınmamış eşyalar.
var emanet_altin := 0
var koli := {} ## Biten katın daha alınmamış kolisi (dead_office.gd parcel). Oyun o anda kapanırsa açılışta verilir.
var hub := "" ## Son dinlenilen konak; "" Fenerli Köy.

func pack() -> Dictionary:
	return {"boss": bosses, "mektup": letters, "soz": heard, "ekran": seen, "konak": hub, "son": son, "deneme": deneme, "kat": kat, "emanet": emanet, "emanet_altin": emanet_altin, "koli": koli}

func unpack(saved: Dictionary) -> void:
	bosses = saved.get("boss", []).duplicate()
	letters = saved.get("mektup", []).duplicate()
	heard = saved.get("soz", []).duplicate()
	seen = saved.get("ekran", []).duplicate()
	hub = saved.get("konak", "")
	son = saved.get("son", "")
	deneme = int(saved.get("deneme", 0))
	kat = int(saved.get("kat", 0))
	emanet = saved.get("emanet", []).duplicate(true)
	emanet_altin = int(saved.get("emanet_altin", 0))
	koli = saved.get("koli", {}).duplicate(true)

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
