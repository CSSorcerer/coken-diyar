# 05 Eşya ve ganimet
Veri: `data/items/` (taban), `data/affixes/` (ek özellik), oranlar `data/denge.json: ganimet`.
| Nadirlik | Renk | Ek sayısı |
|---|---|---|
| siradan | beyaz | 0 |
| buyulu | mavi | 1 |
| nadir | sarı | 2-3 |
| efsane | turuncu | 3, değerler üst yarıdan |

- 4 yuva: tilsim, giysi, ayakkabi, ugur. Eşya yalnız o tur için geçerlidir.
- Eşya değeri = `temel` + ekler. Aynı ek bir eşyada iki kez çıkmaz.
- Üretilen eşya şöyle saklanır: `{"item":"ITM_003","nadirlik":"nadir","ekler":[["AFX_002",0.05]]}`. Atılan değer kayıtlıdır; sonraki güncellemede oranlar değişse de eşya bozulmaz.
- Yerdeki eşyaya dokununca küçük karşılaştırma: "Tak" / "Bırak". Bırakılan eşya Ruh Parası'na döner (1/2/5/20).
- `sans`: siradan dışındaki ağırlıkları (1 + şans) ile çarpar.
- Efsane düşünce ışık sütunu ve SFX_008.
