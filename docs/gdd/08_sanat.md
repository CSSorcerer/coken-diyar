# 08 Sanat kılavuzu
Hedef hava: `docs/referans/konsept.jpg`. Kamera sabit eğik (izometrik hissi).
- Stylized low-poly, pahlı kenar, düz renk + köşe rengi. Büyük doku yok.
- Ortam soğuk ve karanlık. Kırmızı yalnız oyuncunun, yeşil canavar gözünün, turuncu tehlikenin rengi. Fenerler sıcak sarı. Eşya nadirlik renkleri yalnız ganimette.

| Renk | Hex | | Renk | Hex |
|---|---|---|---|---|
| gökyüzü | 0F0E20 | | pelerin | C8332B |
| taş açık | 6A7396 | | koli | B98A52 |
| taş koyu | 2E2D4C | | düşman gövde | 15151F |
| yosun | 2F6B52 | | düşman göz | 3DFF9A |
| fener | FFD36B | | tehlike | FF7A2E |

- Okunabilirlik: 256 px görüntüde oyuncu, canavar, ganimet ve boşluk ayırt edilmeli.
- Işık: 1 yönlü (bilgisayarda gölgeli) + oyuncu feneri + en çok 6 nokta ışık. Bilgisayarda kenar yumuşatma ve parlama; telefonda kapalı.

## Model üretimi: Blender
Bütün modeller **Blender** ile Python betiğinden üretilir; elle modelleme ve hazır paket yok.
- `bash tools/setup_blender.sh`, sonra `python3 tools/blender/MDL_001.py` → `assets/models/MDL_001.glb` + `/tmp/MDL_001.png` önizleme.
- Ortak yardımcılar `tools/blender/common.py`. Sabit seed. 1 birim = 1 m, orijin ayak altı, ileri -Z.
- Üçgen bütçesi `data/models/`; betik denetler.
- Önizleme kullanıcıya gösterilir ama beklenmez; beğenmezse söyler.

## Animasyon (iskelet yok)
Karakter ayrı parçalardır (govde, kafa, kollar, ayaklar, koli, asa), AnimationPlayer ile döndürülür. Canavarlar tek parça; zıplama ve ezilme kodla.

Yapay zekâ ile üretilen görsel/ses `assets/KAYNAKLAR.md`ye yazılır.
