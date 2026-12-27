# DEMO kartları — sırayla, her kart yeni oturum
Boy: K küçük, O orta. Kart büyük çıkarsa böl (T-D05a, T-D05b). "Oku" sayıları docs/gdd/ dosya numarasıdır.

## T-D01 (K) Depo ve derleme denetimi
Model: Sonnet
Oku: 11
Yap: Godot kur, testleri çalıştır, Actions sonucunu denetle, kırıksa düzelt. Kullanıcıya Pages ayarını adım adım anlat.
Bitti: telefonda dönen karo ve sürüm yazısı görünüyor.

## T-D02 (O) Hareket, kamera, dokunmatik
Model: Sonnet
Oku: 01, 10, data/characters/CHR_001.json
Yap: Kapsül oyuncu, düz zemin, yumuşak takip kamerası, atılma, yüzen çubuk ve düğmeler.
Bitti: telefonda ve klavyede hareket + atılma çalışıyor.

## T-D03 (O) Karo ızgarası ve çökme
Model: Opus
Oku: 06, data/denge.json
Yap: 12x12 tek oda, durum makinesi, güvenlik kuralı, MultiMesh. Test: 1000 rastgele çökmede sağlam karolar hep tek parça.
Bitti: test geçiyor; karolar uyarıp düşüyor, geri iniyor.

## T-D04 (K) Düşme, can, ölüm
Model: Sonnet
Oku: 01, 06
Yap: Boşluğa düşme, dokunulmazlık, can barı, yeniden başlat.
Bitti: düşünce can gidiyor ve güvenli karoya dönülüyor.

## T-D05 (O) Düşman sürüsü
Model: Opus
Oku: 03, 11, data/enemies/ENM_001.json, data/waves/WAV_001.json
Yap: Tek yönetici, uzaysal ızgara, MultiMesh, dalga doğumu, boşluğa düşme.
Bitti: 150 düşman dolaşıyor, FPS ekranda, çukura düşen ölüyor.

## T-D06 (K) Fener Asası ve hasar
Model: Sonnet
Oku: 04, data/weapons/WPN_001.json
Yap: Otomatik hedef, mermi, hasar, ölüm.
Bitti: düşmanlar ölüyor; hasar formülü testli.

## T-D07 (O) Tecrübe ve seviye kartları
Model: Sonnet
Oku: 01, 04, 14
Yap: Taşlar, çekim, seviye, 3 kart ekranı, stat toplama.
Bitti: kart seçimi gücü gerçekten değiştiriyor (test).

## T-D08 (K) Vuruş hissi, ilk tur
Model: Sonnet
Oku: 01
Yap: Parlama, sarsıntı, hasar yazısı, ölüm patlaması, geçici sesler; 5 dakikalık deneme turu.
Bitti: 5 dk kesintisiz oynanıyor.

## T-D09 (K) KARAR NOKTASI: eğlenceli mi?
Model: Sonnet
Oku: 14
Yap: Kullanıcı 3 tur oynar. Sorular: düşmanı çukura çekmek zevkli mi, haksız ölüm var mı, bir tur daha ister misin? Yalnız sayı ve his ayarla.
Bitti: kullanıcı açıkça 'devam' dedi. Demediyse bu kart tekrarlanır, yeni içerik eklenmez.

## T-D10 (O) Prosedürel harita
Model: Opus
Oku: 06, data/maps/MAP_001.json
Yap: 3x3 oda, döndürme, aynalama, tohum. Test: 200 tohumda zemin tek parça, aynı tohum aynı harita.
Bitti: her girişte farklı harita, tohum ekranda.

## T-D11 (O) Blender altyapısı + karo ve sütun
Model: Sonnet
Oku: 08, data/models/MDL_006.json
Yap: common.py, MDL_006, MDL_007, önizleme.
Bitti: kullanıcı önizlemeyi onayladı, oyunda görünüyor.

## T-D12 (O) Kurye modeli
Model: Opus
Oku: 08, 02, data/models/MDL_001.json
Yap: Parçalı model, önizleme.
Bitti: onaylandı, bütçe içinde.

## T-D13 (K) Kurye animasyonları
Model: Sonnet
Oku: 08, 02
Yap: idle, run, dash, hit, die.
Bitti: oyunda akıcı geçişler.

## T-D14 (O) Düşman modelleri
Model: Sonnet
Oku: 08, 03
Yap: MDL_002, 003, 004; zıplama/ezilme hareketi.
Bitti: üçü 256 px'te ayırt ediliyor.

## T-D15 (K) Mezarlık dekoru
Model: Sonnet
Oku: 08, 06
Yap: MDL_008..011, tohumlu serpiştirme.
Bitti: harita mezarlık gibi, FPS düşmedi.

## T-D16 (K) Işık, sis, parçacık
Model: Sonnet
Oku: 08
Yap: Palet, fener ışığı, glow, sis, toz.
Bitti: konsept görselin havasına yakın; kullanıcı onayladı.

## T-D17 (O) Gözcü ve Toslayan
Model: Sonnet
Oku: 03, data/enemies/ENM_002.json, data/enemies/ENM_003.json
Yap: İki davranış, mermi, hücum uyarısı.
Bitti: dalgalarda doğru dakikada geliyorlar.

## T-D18 (K) İki yeni silah
Model: Sonnet
Oku: 04, data/weapons/
Yap: WPN_002, WPN_003, 5 seviye.
Bitti: kartla alınıp yükseltiliyor.

## T-D19 (K) Koli Fırlat ve Fren İzi
Model: Sonnet
Oku: 04, data/skills/SKL_001.json, data/skills/SKL_002.json
Yap: Yetenek düğmesi, bekleme göstergesi.
Bitti: koli karoları çökertiyor.

## T-D20 (O) Üç tuzak
Model: Sonnet
Oku: 07, data/traps/
Yap: TRP_001..003, T karolarına tohumlu dağıtım.
Bitti: oyuncuya ve düşmana vuruyor, önceden belli oluyor.

## T-D21 (O) Ganimet ve envanter
Model: Sonnet
Oku: 05
Yap: Üretim, yerde ışık, Tak/Bırak, 4 yuva. Test: 10.000 düşüşte oranlar tutuyor.
Bitti: takılan eşya gücü değiştiriyor.

## T-D22 (O) Mezar Bekçisi
Model: Opus
Oku: 03, 06, data/bosses/BOS_001.json
Yap: MDL_005 + 3 evre.
Bitti: yenilebiliyor; 3 evre belirgin.

## T-D23 (K) Tam tur ve sonuç ekranı
Model: Sonnet
Oku: 01, 14
Yap: 12 dk akış, Ruh Parası, sonuç.
Bitti: baştan sona bir tur oynanıyor.

## T-D24 (O) Kayıt sistemi
Model: Sonnet
Oku: 11, 13
Yap: Save, yedek, taşıma iskeleti, bozuk dosya testi.
Bitti: kapat-aç sonrası para duruyor.

## T-D25 (K) Yetenek ağacı
Model: Sonnet
Oku: 04, 10
Yap: 9 düğüm ekranı, kalıcı etki.
Bitti: açılan düğüm sonraki turda çalışıyor.

## T-D26 (O) Menüler, HUD, ayarlar
Model: Sonnet
Oku: 10
Yap: Ana menü, duraklat, ayarlar, TR/EN, kumanda.
Bitti: tüm yazılar iki dilde.

## T-D27 (O) Ses ve müzik
Model: Sonnet
Oku: 09
Yap: Audio sistemi, eksik dosyada sessizlik, sakin/savaş geçişi.
Bitti: kullanıcının koyduğu OGG kimliğiyle çalıyor.

## T-D28 (K) İlk 60 saniye
Model: Sonnet
Oku: 00, 01
Yap: Yazısız öğretme: ilk çatlak, ilk sürü, ilk düşen düşman.
Bitti: yeni biri açıklama almadan oynuyor.

## T-D29 (O) Performans ve denge
Model: Opus
Oku: 11, 14
Yap: En yoğun anı ölç, en pahalı işi düzelt; 5 tur geri bildirimi.
Bitti: hedef FPS ve tempo tutuyor.

## T-D30 (K) Demo 0.1.0
Model: Sonnet
Oku: 13
Yap: Yayın listesi, kimlik kilidi, etiket.
Bitti: Windows exe gerçek bir bilgisayarda baştan sona oynandı.
