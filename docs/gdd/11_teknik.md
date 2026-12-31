# 11 Teknik
## Klasörler
game/scenes · game/scripts/{core,player,enemies,weapons,map,ui} · data/<tür>/<KİMLİK>.json · data/denge.json · assets/{models,audio,textures} · localization · tests · tools · docs

## Mimari
- Autoload: `Db` (hazır: `Db.get_data("ENM_001")`), sonra gerektikçe `Events` (sinyaller), `Save`, `Audio`, `Log`.
- Betik 250 satırı geçerse böl. Tipli GDScript kullan. Sistemler birbirini doğrudan değil `Events` ile haberdar eder.
- Yeni düşman/eşya/oda = yalnız veri + model; kod değişmemeli. Davranış türleri veri dosyasındaki alanla seçilir.
- Stat adları `tools/validate_ids.py: STAT` listesindedir. Yenisi eklenirse o liste, `UI_STAT_*` yazısı ve düz sayıysa `item_text.gd: FLAT` da güncellenir.

## Performans (hedef: en zayıf bilgisayarda bile akıcı)
| Sınıf | Örnek aygıt | Hedef |
|---|---|---|
| En zayıf | 10+ yıllık dizüstü, işlemci içi ekran kartı (Intel HD 4000 dengi), 4 GB bellek | Düşük, 720p, 60 FPS (en az 45) |
| Orta | basit ekran kartı | Orta, 1080p, 60 FPS |
| Güçlü | oyun bilgisayarı | Yüksek, 1080p ve üstü, 60+ FPS |

Kare bütçesi (Düşük kalite, en kalabalık an): çizim çağrısı ≤ 150 · üçgen ≤ 150 bin · doku belleği ≤ 256 MB · oyun mantığı ≤ 6 ms · uçuşan parça ≤ 150. Yüksek kalitede parça ≤ 800.
- **Detay önceden hazırlanır, oyunda hesaplanmaz:** ışık dokuya pişirilir, dokular ortak atlaslarda toplanır, kırılma parçaları Blender'da önceden kesilir.
- Canavar, mermi, parça, hasar yazısı: tek yönetici + dizi + MultiMesh + havuz. Tek tek `_process` veya fizik gövdesi yok. Yerde kalan izlerin sayısı sınırlı, en eskisi solar.
- Kaliteler aynı oyunu gösterir; gölge, parlama, parça sayısı ve çözünürlük değişir. İlk açılışta kalite kendiliğinden seçilir; kare hızı düşerse çözünürlük kendiliğinden iner.
- Her görsel kartta bütçe otomatik ölçülür; aşan kart bitmiş sayılmaz. Gerçek zayıf bilgisayarda deneme yapılmadan "hızlı" denmez.
- Ölçüm: `bash tools/olcum.sh <MAP_xxx|kasaba> <kalite 0-2> [resim.png]`. Boyanmış modeller: `tools/blender/sanat.py`, tek atlas; `--hizli` taslak pişirir.
- Godot üçgen sayacı, uzak hali (LOD) olan çoklu ağı kaç kopya olursa olsun bir kez sayar. Bütçe sayaca göredir; `olcum` gerçek toplamı da "gerçek" diye yazar. `AYRINTI=30 bash tools/olcum.sh MAP_013 0` onu parça parça döker.
- **Sade takım** (düşük kalite, hedef gerçek üçgen <= 200 bin): ekranı dolduran karo, duvar, kule, fener ve küçük mantarın az üçgenli hâli `MDL_nnn_sade.glb`dedir; `python3 tools/blender/sade.py MDL_070` asılından üretir (takım değişince yeniden çalıştır, `.import` [params] asılınınkiyle aynı olmalı). Aynı atlası kullanır, `Models.lean` seçer; sadesi olmayan takım eskisi gibi çizilir. 1. perdeninkiler MDL_024 ve MDL_030; karosu dar taşlı zindanın payı daha yüksektir (betikte `AYRI`). Canavarın yalını `pose_bank.gd: KEEP, THIN`. MDL_024 ya da MDL_030 yeniden pişerse önce `alet_tasi.py`, sonra `sade.py`. Godot'nun kendi sade ağı karonun üstündeki taşı ve karı yuttuğu için karoda kullanılmaz. Yassı parça (kadran, çark, kum) ayrı kuralla azalır (`yassi`), aslıyla yan yana bakış: `tools/sade_bak.gd`.
- **Görüntü taraması:** `tools/gezinti.sh` (haritaları gezer, resim çeker; `CANAVAR=1`, `YAKIN=0.5`, `KALITE2=2`), `tools/gezinti_tabaka.py` (tek tabaka), `tools/titreme.sh` (üst üste binen yüzey, ekran kenarında belirme).
- Yakınlık için uzaysal ızgara (hücre 2 m). Çarpışma = daire mesafesi.

## Web açılışı (telefon, yavaş bağlantı)
Sınır: ana paket inerken ≤ 18 MB (`index.pck.bin`, gzip), her perde paketi ≤ 12 MB (`tools/boyut.sh`, aşarsa derleme kırılır) + motor ~10 MB.
- **Perde paketleri:** ana pakette (0) kasaba ve ilk bölge (MAP_009) durur; 1. perdenin gerisi (mezarlık canavarları, zindan, ilk boss, müzikleri) `paket_1.pck`tir. 2, 3 ve 4. perdenin yalnız kendisinin kullandığı takım, canavar ve müzik `paket_2.pck`, `paket_3.pck`... olur; ana paket onlarsız açılır. Liste `data/paketler.json`; **yeni model, takım, canavar ya da müzik ekleyen `python3 tools/paketler.py` çalıştırır** (`--denetle` Actions'ta). `core/packs.gd`, oyuncu önceki perdedeyken arkada indirir, koparsa dener; yetişmezse geçişte `ui/road_screen.gd` bekletir. Yeni bir geçiş yolu `Packs.open_road(harita, yeniden)` sorar. Bilgisayar ve Android'de her dosya içeridedir. Betik ve sahne bu dosyaları `preload` ile istemez.
- **`paket` alanı:** 4. perdenin ikinci yarısı (ocak, kule, son arena, oyun sonu) `paket_5.pck`tir; haritanın `paket` alanı perdesinden önce gelir. MAP_009'unki 0'dır. Bir canavarı ya da süsü ilk bölgeye koymak onu ana pakete taşır. Paket sınırı 12 MB (`tools/boyut.sh`).
- **Bellek:** takımın atlası bölgesine girilince yüklenir, başka bölgeye geçince düşer (`Models.hold`); kasabanınki durur.
- **İki doku ayarı, tek kaynak `tools/doku_ayar.py`.** Tür dosya adından anlaşılır: `_renk` boya, `_kabartma` kabartma. Depodaki `.import`lar bilgisayar ayarıdır (ekran kartı biçimi: 2048 dokuda boya 2,8 MB, kabartma 5,6 MB bellek). Web ayarı kayıplı WebP + yarı boy kabartma + gölge ağı olmayan modeldir; yalnız `tools/build.sh`in geçici kopyasında uygulanır.
- **Yeni doku ekleyen:** resmi koy → `godot --headless --import` → `python3 tools/doku_ayar.py` → yeniden `--import`. `--denetle` Actions'ta çalışır, ayarı bozuk doku derlemeyi kırar.
- WebP ekran kartında açılmış durur: web belleği bilgisayarın yaklaşık iki katıdır (0.12'de 117 MB'a karşı 53 MB). Web de 256 MB'ı aşmaz. Basis Universal denendi: 2048 boya 14 MB iniyordu, seçilmedi.
- **Açılış sayfası** `tools/web/kabuk.html`; resmi `tools/kapak.gd` + `tools/web/kapak.py`, son hâli `tools/web/bitir.py` (boylar, özetler, sıkışık motor `index.wasm.bin`). Sınaması `node tools/web/dene.mjs build/web`.
- **Kahraman paketleri:** `paket_102.pck` (Chicken Mage), `paket_103.pck` (Fridge Knight), `paket_104.pck` (Granny): model, doku, arayüz atlası, ses. Kahraman seçilince ya da kaydı açılınca iner (1–2 MB); bağlantı koparsa bekleme satırı yazar ve yeniden dener. Portreler ana pakettedir.
- **İkinci açılış:** dosyalar tarayıcı deposunda içerik özetiyle durur. Sayfa her yayında yeni özet taşır, eskisi silinir; motor değişmediyse yalnız oyun paketi iner. Godot'nun PWA/servis işçisi bilerek kapalı: bütün sekmeler kapanmadan eski sürümü göstermeyi sürdürebilir.
- **İlk sahne** `boot.tscn`: doku, canavar pozları, betikler ve kasabayı karelere bölerek hazırlar. `core/warm.gd` sahnede kurulu her çizim türünü (saklı efektler dahil) perde arkasında bir kez çizdirir: gölgelendirici oyunda derlenmez. Efekt düğümü açılışta kurulu olmalı; sonradan kurulan ısınmaz.
- **Sıradaki bölge** `core/ahead.gd` ile yürürken hazırlanır (yakında canavar yokken; atlas ön yüklemesi yalnız bilgisayarda).
- **İlk kalite** `core/device.gd`: ekran kartı adı, çekirdek ve bellekten; yavaş çıkarsa `auto_quality.gd` indirir ve sonraki açılış oradan başlar (`oto_kalite`).
- **Açılış ve takılma ölçümü:** `bash tools/takilma.sh 0 [paket klasörü]`. Klasör verilince yalnız ana paketle açılır, öteki paketler sonradan görünür.

## Kayıt (`user://save.json`)
- Sürüm 2 (`core/roster.gd`): `save_version`, `game_version`, `secili`, `sonraki`, `sandik` (ortak), `kahramanlar` (no, ad, oynama süresi, sınıf, seviye, tecrübe, nitelik, yetenek, envanter, kuşanılan, altın, görevler, geçitler). Ayarlar ayrı dosyadadır. Sürüm 1 (tek kahraman) açılırken çevrilir, eski dosya `save_v1.json` olarak da durur.
- Kasabaya girişte, seviye atlayınca ve çıkışta kaydedilir. Geçici dosyaya yaz → eskisini `save.bak` yap → adını değiştir. Bozuksa yedeği aç.
- Format değişince `migrations.gd` + `tests/kayitlar/vN.json` testi.
- Bilinmeyen eşya, ek ve taş: `kenar`da sakla, tanınınca geri koy (0.23.0). Bilinmeyen yetenek: atla. `deprecated`: `replaced_by`ye çevir.

## Test ve derleme (hazır ve denendi)
- `tests/run.gd`: `test_` ile başlayan her fonksiyon çalışır. Autoload adlarına değil, script'i `load()` ederek eriş.
- `tests/derle.gd`: oyunun her betiği derleniyor mu? `tests/hizli.sh` ve Actions koşar; run.gd ses düğümü isteyen betikleri göremez.
- `.github/workflows/derle.yml`: her push'ta doğrulama + test + derleme. Asıl ürün Windows sürümü ("Artifacts"ta `CokenDiyar-Windows`); web sürümü kullanıcının denemesi içindir ve yalnız ana daldan GitHub Pages'e gider.
- İlk `--import`ta metin.*.translation bulunamadı hatası normaldir, ikinci çalıştırmada kaybolur.
- Actions hatasında yalnız kırılan adımın son 30 satırına bak.
- APK (yalnız deneme): `tools/build_apk.sh`, telefondan indirme: https://cssorcerer.github.io/coken-diyar/CokenDiyar.apk. İmza `tools/android/debug.keystore` (herkese açık deneme anahtarı; Play mağazası için gizli anahtar gerekir). Anahtar değişirse güncelleme eskisinin üstüne kurulmaz.

## Web sesi
- **0.20.0'a dek telefonda hiç ses yoktu.** Sebep Godot'nun açık hatası (github.com/godotengine/godot/issues/119026, 4.3-4.7.2): webde `AudioServer.add_bus()` varsayılan `-1` ile çağrılınca sayfadaki veri yolu dizisi karışır; ardından `set_bus_send(Dunya, Efekt)` Master'ı hoparlörden koparıp kapalı döngü kurar. Bilgisayarda karıştırıcı başka olduğu için duyulmaz.
- **Kural:** veri yolları yalnız `default_bus_layout.tres`'te kurulur (Master, Muzik, Efekt, Dunya; her yol kendinden öncekine gider). Oyun içinde `add_bus`, `move_bus`, `remove_bus` yasak (tests/bolum_websesi.gd).
- Webde çalma yolu "örnek" (Sample): zayıf telefonda kare düşse de ses kesilmez. Veri yolu etkileri orada çalışmaz.
- Kilit: `tools/web/kabuk.html` `diyarSes` pencereye gelen her dokunuşta sesi uyandırır, sekme arkadayken durdurur. Açılamazsa günlüğe yazar.
- Bekçi: sesler başladığı halde hoparlöre 8 sn hiçbir şey gitmiyorsa oyun "akış" yoluna geçer (`core/web_sound.gd`). Karar çıkınca ölçer sökülür.
- **Ses deneyi:** oyunun adresi + `?ses=1`. WebGL istemez; düğmeye basılınca olay, müzik ve çevreyi iki yoldan çalar, hoparlöre gideni ölçüp yazar. Son satır `RESULT: 22 right, 0 wrong` olmalı.
