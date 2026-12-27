# 05 Eşya, ganimet, ekonomi
Veri: `data/items/` (taban), `data/affixes/` (ek), oranlar `data/denge.json: ganimet`.
**Yuvalar:** silah, yan el, başlık, zırh, eldiven, kemer, ayakkabı, 2 yüzük, muska.
| Nadirlik | Renk | Özellik |
|---|---|---|
| sıradan | beyaz | yalnız taban |
| büyülü | mavi | 1-2 ek |
| nadir | sarı | 3-4 ek |
| set | yeşil | parça bonusları (TAM) |
| benzersiz | altın | sabit adlı özellikler |

- **Envanter:** 10x4 ızgara; eşyalar 1x1, 1x3, 2x2, 2x3 yer kaplar. **Sandık:** kasabada, 10x8.
- Mavi ve üstü **tanımlanmamış** düşer; Tanıma Tomarı veya kasabadaki bilge açar.
- **Altın:** yerden kendiliğinden toplanır. Satıcıdan iksir, tomar, eşya alınır; eşya satılır.
- **İksir kemeri:** 4 yuva (can, mana).
- Eşyaya yerde dokununca alınır; adı nadirlik renginde yazar. Envanterde dokun: karşılaştır, kuşan, bırak.
- Saklama: `{"item":"ITM_003","nadirlik":"nadir","ekler":[["AFX_002",0.05]],"tanimli":true}`. Atılan değer kayıtlıdır.
- Benzersiz eşya düşünce ışık sütunu ve SFX_008.
- Benzersiz ve set eşyaların özellikleri sabittir (`data/items`: `sabit`, `set`); set güçleri `data/sets/SET_*.json`. Boss her zaman bir benzersiz bırakır.
- Fare: üstüne gelince bilgi ve karşılaştırma, sağ tık kuşan / tanımla / çıkar, sürükle taşı, çantanın dışına bırakınca yere at.
- TAM: yuvalı eşyalar, taşlar, rünler.
