extends RefCounted
## Kahramanın dosyadaki kaydı ile oyundaki kaydı arasındaki çeviri (GDD 19). Görev, geçit, sıfırlama hakkı, yenilen boss,
## perde ekranı ve son konak her denemede ayrıdır: dosyada {"normal": ..., "kabus": ...}, oyunda yalnız seçili denemeninki.

const SPLIT := ["gorevler", "gecitler", "sifirlandi"]
const ROAD := ["boss", "ekran", "konak", "kat"] ## `yolculuk` içindekiler. Mektup ve duyulan söz ortaktır.

## Dosyadaki `kept`in üstüne yazılacak hâl; öbür denemelerin kaydı korunur.
static func fold(flat: Dictionary, kept: Dictionary) -> Dictionary:
	var tier: String = flat.get("zorluk", "normal")
	var out := flat.duplicate()
	_split(out, kept, SPLIT, tier)
	if flat.has("yolculuk"):
		out["yolculuk"] = (flat["yolculuk"] as Dictionary).duplicate()
		_split(out["yolculuk"], kept.get("yolculuk", {}), ROAD, tier)
	return out

static func _split(out: Dictionary, kept: Dictionary, keys: Array, tier: String) -> void:
	for key: String in keys:
		if out.has(key):
			var all: Dictionary = kept.get(key, {}).duplicate()
			all[tier] = out[key]
			out[key] = all

## Seçili denemenin düz hâli. Denemeye ilk kez giren, yolun başındadır.
static func unfold(kept: Dictionary) -> Dictionary:
	var tier: String = kept.get("zorluk", "normal")
	var out := kept.duplicate(true)
	_pick(out, SPLIT, tier)
	_pick(out.get("yolculuk", {}), ROAD, tier)
	if not out.has("gecitler"):
		out["gecitler"] = ["MAP_009"]
	return out

static func _pick(out: Dictionary, keys: Array, tier: String) -> void:
	for key: String in keys:
		if not out.has(key):
			continue
		var all: Dictionary = out[key]
		if all.has(tier):
			out[key] = all[tier]
		else:
			out.erase(key)

## v2 -> v3: eski kayıttaki her şey Normal'indir.
static func wrap(old: Dictionary) -> Dictionary:
	var out := fold(old, {})
	if out.has("seviye"):
		out["zorluk"] = "normal"
		out["denemeler"] = ["normal"]
		if not out.has("gecitler"): # Geçitlerden önceki kayıtlar mezarlıkta başlıyordu.
			out["gecitler"] = {"normal": ["MAP_009", "MAP_001"]}
	return out
