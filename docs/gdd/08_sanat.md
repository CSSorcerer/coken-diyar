# 08 Sanat kılavuzu
**Hedef:** en az `docs/referans/konsept.jpg` kadar güzel, sonra onu aşan; resim gibi, karanlık ve şiirsel. Kamera sabit eğik.
**Eski düz görünüm silindi (kullanıcı kararı, 2026-12-27).** Bütün bölgeler ve kasaba boyanmış takımlarla çizilir; yeni bölge de baştan böyle yapılır.

## Resim gibi görüntünün kuralları
- **Doku:** her yüzeyde elle boyanmış hissi veren doku (Blender'da üretilir): taş damarı, aşınma, yosun, pas, kir. Düz renk yüzey kalmaz.
- **Biçim:** düzgün kare karo yok; kırık, eğri, farklı boyda taşlar. Aynı parçanın en az 4 çeşidi.
- **Silüet:** her canavar ve kahraman yalnız gölgesinden tanınır. Kenarda ince ışık.
- **Derinlik katmanları:** önde koyu dal ve taş, ortada oyun alanı, arkada sisli dev yapılar, en arkada ay ve gök. Oyun alanının dışı boş siyah kalmaz.
- **Işık pişirilir:** köşe gölgeleri ve yumuşak ışık Blender'da dokuya işlenir; oyunda hesaplanmaz. Hem güzel hem hızlı.
- **Hava:** ışık huzmesi, süzülen toz, yer sisi, kül, yağmur.
- **Hareket:** pelerin, ot, zincir, fener hep kıpırdar. Vuruşta esneme ve kısa donma.
- **Arayüz:** aynı elden çıkmış gibi işlemeli çerçeve, can ve mana küresinde akan sıvı, eşya ve yetenek simgeleri.
- Her bölgenin kendi rengi ve havası olur. Kırmızı yalnız oyuncunun, yeşil canavar gözünün, turuncu tehlikenin rengi; fenerler sıcak sarı; nadirlik renkleri yalnız ganimette.

**Onay kapısı:** önce tek bir küçük sahne bitmiş kalitede yapılır, kullanıcı görür; beğenmeden bütün oyuna yayılmaz.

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
- `bash tools/setup_blender.sh`, sonra `python3 tools/blender/MDL_024.py` → `assets/models/MDL_024.glb` + ortak atlas (`assets/textures/mezarlik_*`).
- Ortak yardımcılar `tools/blender/common.py`. Sabit seed. 1 birim = 1 m, orijin ayak altı, ileri -Z.
- Üçgen ve doku bütçesi `data/models/`; betik denetler. Ayrıntı üçgenle değil dokuyla verilir.
- Önizleme kullanıcıya gösterilir ama beklenmez; beğenmezse söyler.

## Bölge görünümü ve döşeme
- Işık, sis, gök, toz ve ot ayarı: `data/gorunum.json`; harita `gorunum` alanıyla seçer. Her bölgenin havası ayrıdır (test denetler).
- Rastgele bölgeyi `furnisher.gd` tohumla döşer: fenerler giriş-çıkış yolunu aydınlatır; mezar yeri, yas köşesi, mezarcı işi, lahit, boşluk kenarı `prop_groups.gd`dedir; bölge dışı `rim.gd`. Yeni süs = yeni öbek (sebebi olmalı, 15).
- Büyük parça yalnız `#` karoda durur ve yol keser. Kasabanın yerleşimi `data/kasaba.json`.
- Çizim `layers.gd`: parça başına tek çizim, yalnız görünen karolar; harita büyüyünce bütçe artmaz. Kahramanın önüne geçen sütun ve duvar noktalı erir.

## Animasyon (iskelet)
Kemik, ağırlık ve klipler Blender betiğinde kodla verilir: `tools/blender/iskelet.py` (`rig`, `bind`, `clip`). Klip = zaman (0-1) alan işlev.
- Kurye: Skeleton3D + AnimationPlayer (`hero_rig.gd`). Klipler: idle run attack run_attack cast hit die.
- Canavar ve boss: kemik pozları dokuya yazılır (`pose_bank.gd`), MultiMesh içinde gölgelendirici okur; köşe başına en çok 2, model başına en çok 32 kemik. Klip seçimi `swarm_anim.gd`.
- Düşük ve orta kalitede yarı üçgenli hâl kendiliğinden kullanılır; ekran dışındaki canavar çizilmez.
- Oyun içi resim: `bash tools/vitrin.sh <harita> <sira|dovus|olum|boss|kurye:klip:0.5|gez:x:z|gez:yol:0.5|ganimet|tuzak:TRP_001> resim.png [kareler]`.

Yapay zekâ ile üretilen görsel/ses `assets/KAYNAKLAR.md`ye yazılır.
