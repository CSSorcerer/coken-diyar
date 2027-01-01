# MİMARİ

Oyunun kodunun bugün nasıl kurulu olduğunu anlatır.

- **Son doğrulama:** 2026-12-30, sürüm 0.21.2, kod okunarak. Bu belge için oyun ayrıca çalıştırılmadı.
- **Çelişki olursa kod haklıdır.** Belgeyi düzelt.
- Tahminler "Tahmin:" ile başlar. Bilinmeyenler en sonda toplanır.
- Sistemlerin durumu ve bilinen hatalar: [SYSTEM_INVENTORY.md](SYSTEM_INVENTORY.md). Kararların sebebi: [DECISIONS.md](DECISIONS.md). Ayrıntılı teknik kurallar: [gdd/11_teknik.md](gdd/11_teknik.md).
- Kısaltma: `S/` = `game/scripts/`.

## 1. Genel bakış

- Motor Godot 4.7.2, GDScript, Compatibility çizici. Eklenti ve GDExtension yok.
- `project.godot` depo kökündedir, `game/` içinde değildir.
- Kod 300 betik, yaklaşık 37.500 satır. Sahne dosyası yalnız iki: `game/scenes/boot.tscn` ve `main.tscn`. Geri kalan her şey kodla kurulur.
- Hedef Windows. Web sürümü deneme içindir. Android derlemesi de var.

| Klasör | İçinde ne var |
|---|---|
| `game/scripts` | Oyun kodu |
| `game/shaders` | 25 gölgelendirici |
| `data` | Her içerik için bir JSON, ayrıca `denge.json`, `paketler.json`, `id_registry.json` |
| `assets` | Üretilmiş model, doku, ses, yazı tipi |
| `localization/metin.csv` | Ekrandaki yazılar (`keys,en`; tek dil, K-22) |
| `tests` | Birim sınamaları ve `*_oyun.gd` tam yürüyüşleri |
| `tools` | Blender, ses, doku, web ve ölçüm araçları |
| `docs/gdd` | Ayrıntılı tasarım |

## 2. Katmanlar

```
data/ (JSON)  ->  Db (autoload)
                   |
   kurallar: S/combat S/enemies S/skills S/items S/map S/quests S/player
                   |  sinyaller ve doğrudan çağrılar
   görüntü ve ses: S/fx  *_view.gd  S/skills/view_*.gd  Audio (autoload)
                   |
   arayüz: S/ui
```

- **Autoload dört tane:** `Report` (hata günlüğü, ilk sırada), `Db` (veri), `Audio` (ses), `Packs` (web içerik paketleri).
- **`main` ortak bağlamdır.** `S/core/main.gd` bütün sistemleri kurar; öteki betikler ona `main.` ile ulaşır (92 dosyada yaklaşık 1.100 kullanım). En çok kullanılan üyeler: `player`, `town`, `hero`, `quests`, `inventory`, `swarm_view`.
- Ortak bir olay yolu (`Events`) yoktur. Yaklaşık 60 sinyal ve doğrudan çağrılar kullanılır.
- Kural ile görüntü ayrıdır, iki istisna dışında (bölüm 11).

## 3. Açılış sırası

1. **Web sayfası** `tools/web/kabuk.html`: motoru ve ana paketi indirir, yarım indirmeyi sürdürür, içerik özetini denetler.
2. **`S/core/boot.gd`:** kaliteyi seçer, kayıttaki kahramanın paketini bekler, modelleri ve canavar pozlarını kare kare hazırlar.
3. **`main.tscn` kurulur**, `S/core/warm.gd` gölgelendiricileri perde arkasında ısıtır.
4. **`main.gd _ready`**, bu sırayla: zorluk ve dünya, tuşlar, oyuncu, canavar sürüsü, tuzaklar, ilk bölge (`MAP_009`), silahlar, kahraman, ganimet, yetenekler, kemer ve kayıt, kasaba, görev yolu, atmosfer, fare, menü, harita, düzen, oyun kolu, ses ve geri bildirim, son olarak `town.enter()`.
5. Oyun kasabada, menü açık ve durmuş halde başlar.

**Sıra önemlidir.** `SoundEvents.hook`, `Feedback.connect_all`dan önce gelmelidir. `load_map`, `road.office`i `road.setup`tan önce kullanır.

Kahraman ya da zorluk değişince `reload_current_scene()` çağrılır: `main` yeniden kurulur, `boot` çalışmaz. Birbirini tutan sayımlı nesneler (RefCounted) kendiliğinden bırakılmaz: sahibi olan düğüm `NOTIFICATION_PREDELETE`te bağı keser ya da alt nesne üstünü `weakref` ile tutar; `tests/bellek_oyun.gd` bakar.

## 4. Bölge, kasaba ve hareket

- Oyuncu yeni bölgeye `S/core/passage.gd` perdesinin arkasında geçer: yükleme karelere bölünür, `go` çağrısı `main.load_map`i çalıştırır. Geçiş bu yüzden çağrıdan birkaç kare sonra biter; `town.travel` dönünce bölge kurulmuş sayılmaz (ekransızda hemen kurulur).
- `main.load_map` bölgeyi hazır odalardan rastgele dizer; sonra karolar, çıkış, tuzaklar, süsler ve canavarlar gelir.
- Kasaba ve bölge sahnede birlikte durur. `S/town/town.gd _set_zone` birini açar, ötekini kapatır.
- Kahraman fizik gövdesi değildir. `S/player/player.gd` her karede yürütür; X ve Z ayrı denenir, böylece duvarda kayar.
- Karo zemini `S/map/tile_room.gd` ve `tile_grid.gd`dedir. Çöken karolar sağlam zemini hep tek parça bırakır.
- Fareyle yürüyüşte yol `S/map/path_finder.gd` (A*) ile bulunur. Canavarlar yol bulmaz, yana sapar.
- Kamera perspektiftir, sabit açıyla yaklaşık 45 derece aşağı bakar (`S/player/follow_camera.gd`). Döndürme ve yakınlaşma yok.

## 5. Savaş

**Silah darbesi, kahramandan canavara** (`S/weapons`, `S/combat/blows.gd`, `S/enemies/harm.gd`):

1. (silah hasarı + eklenen hasar) × (1 + hasar bonusu)
2. × özel güçler, × kritik (1,5 kat ve ekleri; şans en çok %60)
3. × canavarın zırh, kalkan ve zaaf çarpanları, × (1 - direnç), × etki zayıflığı
4. element hasarı eklenir (kendi direncinden geçer)
5. can emme (en çok %12), etkiler, darbe sonrası güçler

**Yetenek hasarı** ayrı yoldan gider (`S/skills/engine.gd touch`, sonra `swarm.hit`). Kritik, can emme ve eklenen element hasarı almaz. Tahmin: bu bilerek yapılmış.

**Canavardan kahramana** (`harm.gd strike_hero`, `S/player/health.gd damage`):

1. Bir karede yalnız en ağır darbe sayılır.
2. Atılırken ya da dokunulmazken yok sayılır.
3. Kaçınma, blok, direnç (en çok %75), zırh (büyüye yarım), kalan en az %25, mana kalkanı, koruma, can.
4. Ardından kısa dokunulmazlık (yaklaşık 0,5 sn).

Süreli hasar dokunulmazlığı aşar. Düşmek azami canın %20'sini götürür. Ölünce altının %20, %25 ya da %30'u (zorluğa göre) düşülen yerde kalır, bölge korunur, kahraman kasabada uyanır.

## 6. Canavarlar

- Tek yönetici: `S/enemies/swarm.gd`. Canavarlar düğüm değil, aynı sırada tutulan 17 dizidir. En çok 150.
- Ölen, dizinin sonuncusuyla yer değiştirir. Döngüler bu yüzden sondan başa gider.
- Her tür tek MultiMesh ile çizilir (`swarm_view.gd`).
- Davranış seçimi `brain.gd`dedir, veri alanına göre. Uyanma, sürü sırası ve kaçma `mind.gd`dedir.
- `s.mind[i]` canavarın durum sözlüğüdür; anahtarları düz yazıdır.
- **`s.packs` içinde ayrılmış sayılar var:** -7 ve -9 (4. bölüm), -11 (son boss), -19 (geç özellikler). Gerçek sürüler 0 ve üstüdür.
- Bosslar: `BOS_001` kendi beynini (`boss_brain.gd`), `BOS_002`-`BOS_006` veriyle tanımlı hamle motorunu (`boss_moves.gd`, `moves/`) kullanır.
- Zorluk tek yerden gelir: `S/core/difficulty.gd` ve `denge.json: zorluk`.

## 7. Yetenekler

- 126 etkin yetenek, `data/skills/`. `x` sayısının yanında `x_seviye` (artış) ve `x_tavan` (sınır) olabilir.
- `skill_book.gd` öğrenme, yuva, mana ve bekleme; `engine.gd` ve `engine_live.gd` işleyiş; `kinds/` takılabilir davranışlar; `view_*.gd` görüntü.
- Yeni yetenek: veri dosyası, kimlik, iki yazı, simge, gerekirse `kinds/` dosyası ve sınıf görüntüsü.

## 8. Eşya, ganimet ve nitelikler

- Eşya bir sözlüktür: `item, nadirlik, ekler, tanimli, seviye, yuvalar, ad, soz`.
- Canavar ölünce `swarm.removed`, `loot.drops`u çağırır; düşen şey `ground_loot.gd`dedir.
- `inventory.changed` sinyali kahramanın niteliklerini yeniden hesaplatır.
- Nitelikler: `bonus + gear + brief` toplanır, temel değerle bir kez çarpılır (`S/player/stats.gd`).

## 9. Kayıt

- Tek dosya: `user://save.json`, sürüm 3. En çok 8 kahraman ve ortak sandık.
- Yazma sırası: `.tmp`, eski dosya `.bak`, ad değiştirme. Okunamazsa `.bak` denenir; açılamayan dosya önce `save_kept_*` adıyla saklanır (0.23.0).
- `S/core/save.gd` dönüştürür, `roster.gd` dosyayı tutar, `migrations.gd` eski sürümü çevirir, `attempts.gd` zorluğa özel alanları ayırır, `journey.gd` hikâye ilerlemesini tutar.
- Aynı anda tek pencere yazar (0.25.9): son açılan eskisine sorar, eskisi kaydedip durur (`one_window.gd`, webde `kabuk.html` `tekPencere`).
- Kayıt anları: 10 saniyede bir, seviye atlama, ölüm, bölge değişimi, bazı ekranların kapanması, oyunun arkaya atılması.
- Yerdeki eşya kayda girmez.
- Alınmamış Dead Letter Office kolisi `yolculuk.koli`dedir (0.21.2).

## 10. Arayüz, ses ve web paketleri

- Ekranlar 1280×720'ye göre `S/ui/ui_kit.gd` ile kodla kurulur. Açılan ekran oyunu durdurur; ekranları yöneten ortak bir yer yoktur.
- Dokunma ve oyun kolu, klavyeyle aynı girdi adlarına basar.
- Ses yolları yalnız `default_bus_layout.tres`te kurulur: Master, Muzik, Efekt, Dunya. Oyun içinde `add_bus` webde sesi keser.
- Webde ana pakette kasaba ve ilk bölge (`MAP_009`) vardır. 1. bölümün gerisi, öteki bölümler ve 2-5. kahramanlar ayrı paketlerdedir (`data/paketler.json`, `S/core/packs.gd`). Bilgisayar sürümünde hepsi içeridedir.

## 11. Bağlantı tablosu

| Sistem | Kullandığı | Onu kullanan |
|---|---|---|
| Veri (`Db`) | `data/` | Neredeyse hepsi |
| Açılış | `Packs`, `Save`, modeller | `main` |
| Hareket | Karo, zemin, nitelik, etki | Canavar, tuzak, yetenek, efekt, menü kamerası |
| Savaş | Eşya, nitelik, zorluk | Ganimet, tecrübe, efekt, ses, görev |
| Canavar | Karo, etki, zorluk | Savaş, yetenek, ganimet, görev, oyun sonu |
| Yetenek | Kahraman, nitelik, canavar, zemin | Alt çubuk, dokunma, kayıt, eşya güçleri |
| Eşya | Kahraman, denge | Nitelik, savaş, kayıt, görev, arayüz |
| Kayıt | Kahraman, eşya, yetenek, görev, yolculuk | Açılış, menü, kahraman seçimi |
| Görev ve hikâye | Canavar, bölge, yazılar | Kasaba, yolculuk, oyun sonu |
| Arayüz | Hepsini okur | Oyuncu |

**Bilinen istisnalar:**
- `S/skills/view_cast.gd` görüntü betiğidir ama 3. ve 4. yetenek tuşunu okur ve `book.player`ı bağlar. Silinirse kontrol bozulur.
- `S/items/loot.gd`nin iksir ve dönüş tomarı şansı çalışırken `main.gd`den yazılır.

## 12. Bozulmaz kurallar

1. Kimlik değişmez, silinmez, yeniden kullanılmaz ([gdd/12_kimlikler.md](gdd/12_kimlikler.md)).
2. Can, hasar, süre gibi sayılar `data/`da durur.
3. Kayıt biçimi değişirse sürüm artar, dönüşüm ve eski kayıt örneği eklenir.
4. Çağrılan ve bölünen canavar ganimet ve tecrübe çoğaltmaz. Ganimet dinleyicisi veriyi `loot.yield_of`tan geçirir.
5. Kuşanma sığmazsa eski hâline döner.
6. Ses yolu kodla eklenmez.
7. `project.godot`taki kullanıcı klasörü adı değişmez; değişirse eski kayıtlar bulunmaz.
8. Yeni model ya da müzik eklenince `python3 tools/paketler.py` çalışır.

## 13. Derleme ve yayın

`.github/workflows/derle.yml` her gönderimde kimlik, doku ve paket denetimi, `tests/run.gd`, `tests/derle.gd`, üç derleme ve boyut sınırını koşar. Web sitesi yalnız ana daldan yayınlanır. Tam yürüyüşlerden yol3, yol4, dokunus ve maymun `run.gd`nin, boss2, boss4, son, dunya, eski, degis, durus, uyari ve tasima `tests/yuruyus.sh`nin içinde orada koşar; öteki `*_oyun.gd`ler elle çalıştırılır.

## 14. Eski belgelerle farklar

- [gdd/11_teknik.md](gdd/11_teknik.md) `Events`, `Save` ve `Log` autoload'larından söz eder; kodda yoklar.
- Aynı belge kayıt sürümünü 2 yazar; kodda 3'tür.
- `gorevler/TAM.md` içindeki `tests/bot.gd` yoktur.
- `BASLA.md` ilk günkü denemeyi anlatır.

## 15. Bilinmeyenler

- Gerçek telefonda ve zayıf bilgisayarda kare hızı.
- 150 canavarda telefondaki işlem yükü.
- Yetenek hasarının kritik almamasının bilerek olup olmadığı.
