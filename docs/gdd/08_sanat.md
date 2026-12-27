# 08 Sanat kılavuzu
Hedef hava: `docs/referans/konsept.jpg` (oyun içi daha sade olur; yalnız modelleme kartlarında bak).
- Stylized low-poly, pahlı kenar, düz renk + köşe rengi. Büyük doku yok.
- Ortam soğuk ve karanlık. Kırmızı yalnız oyuncunun, yeşil yalnız düşman gözünün, turuncu yalnız tehlike ve efsane ganimetin rengi. Fenerler sıcak sarıdır.

| Renk | Hex | | Renk | Hex |
|---|---|---|---|---|
| gökyüzü | 0F0E20 | | pelerin | C8332B |
| taş açık | 6A7396 | | koli | B98A52 |
| taş koyu | 2E2D4C | | düşman gövde | 15151F |
| yosun | 2F6B52 | | düşman göz | 3DFF9A |
| fener | FFD36B | | tehlike | FF7A2E |

- Okunabilirlik testi: 256 px ekran görüntüsünde oyuncu, düşman ve boşluk hemen ayırt ediliyor mu?
- Işık: 1 yönlü (gölgeli) + oyuncu feneri + ekranda en çok 6 nokta ışık. Gerisi emissive, glow, sis.

## Model üretimi
- `bash tools/setup_blender.sh`, sonra `python3 tools/blender/MDL_001.py`. Betik → `assets/models/MDL_001.glb` + `/tmp/MDL_001.png` önizleme (256 px, düşük örnek).
- Ortak yardımcılar `tools/blender/common.py` (malzeme, pah, dışa aktarma, önizleme). Sabit seed. 1 birim = 1 m, orijin ayak altı, ileri yön -Z (Godot).
- Üçgen bütçesi `data/models/` dosyasında; betik sonunda sayıyı yazdırıp bütçeyi denetler.
- Önizlemeyi kullanıcıya göster, onay al. En çok 2 düzeltme turu; sonra devam et.

## Animasyon (iskelet yok)
Karakter ayrı parçalardır: govde, kafa, kol_sol, kol_sag, ayak_sol, ayak_sag, koli, asa; her parçanın orijini eklem yerinde. Godot'da AnimationPlayer ile döndürülür: idle, run, dash, hit, die.
Düşmanlar tek parçadır; zıplama ve ezilme kodla/shader ile. Bu yöntem ucuzdur ve tarza uyar.

Yapay zekâ ile üretilen her görsel/ses `assets/KAYNAKLAR.md`ye yazılır.
`tools/blender/ref_sahne.py` konsept görselin betiğidir; yalnız malzeme örneği gerekirse grep ile bak.
