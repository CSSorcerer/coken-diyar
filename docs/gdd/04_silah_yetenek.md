# 04 Silah, yetenek, seviye kartı
Veri: `data/weapons/`, `data/skills/`, `data/upgrades/`.
| Kimlik | Ad | Etki |
|---|---|---|
| WPN_001 | Fener Asası | en yakına ışık topu |
| WPN_002 | Dönen Koliler | çevrede döner, vurur |
| WPN_003 | Posta Kuşu | uzaktaki en güçlü hedefe dalar |
| SKL_001 | Koli Fırlat | alan hasarı; vurduğu karoları hemen UYARI durumuna sokar |
| SKL_002 | Fren İzi | atılmanın arkasında yanan iz (ayrı tuşu yok) |
| SKL_010..018 | yetenek ağacı | Güç 010-012, Hız 013-015, Hayatta kalma 016-018; `on_kosul` sırasıyla |

- Silah 1. seviyeyle başlar; `seviyeler` listesindeki her satır bir sonraki seviyenin değişikliğidir (en çok 5).
- Seviye atlayınca oyun durur, 3 farklı kart çıkar. `en_cok` dolan kart çıkmaz. Silah kartı: yoksa verir, varsa seviye artırır.
- Uygun kart kalmadıysa "%20 can" kartı gelir.
- Tam sürüm: 15 silah, silah birleşimleri, karakter başına 25 düğüm.
