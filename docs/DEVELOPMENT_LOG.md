# GELİŞTİRME GÜNLÜĞÜ
Amaç: projede ne yapıldığını, neden yapıldığını, neyin sınandığını ve neyin açık kaldığını kalıcı olarak saklamak. En yeni kayıt üsttedir.

Kaynak: git geçmişi, `docs/DEGISIKLIKLER.md`, `docs/DURUM.md` ve onun eski sürümleri. Tarihler commit tarihidir (Europe/Istanbul). Sebep veya sınama sonucu bu kaynaklarda bulunmuyorsa "kayıtta yok" yazar; bu, işin sınanmadığı anlamına gelmez, sonucun yazılmadığı anlamına gelir.

## Üç belgenin iş bölümü
| Belge | Ne tutar | Ne zaman değişir |
|---|---|---|
| `DEVELOPMENT_LOG.md` | Ne, neden, hangi sınama, ne açık kaldı. Eski kayıt silinmez | Her işin sonunda üste bir kayıt |
| `DEGISIKLIKLER.md` | Sürüm başına tek satır: oyunda ne değişti | Sürüm numarası değişince |
| `DURUM.md` | Yalnız bugünkü durum: sıradaki iş, yarım kalan, açık hata, notlar (en çok 25 satır) | Her işin sonunda, eskisi üzerine yazılır |

## Kayıt nasıl eklenir
Bu şablonu kopyala, "Kayıtlar" başlığının hemen altına koy. Çalıştırılmayan sınamayı çalıştırılmış gibi yazma. Eski kayıtta yanlış varsa silme, altına "Düzeltme (tarih)" satırı ekle.

```
### YYYY-AA-GG, sürüm (PR no): kısa başlık
- Yapılan:
- Neden:
- Dokunulan sistemler:
- Sınama ve sonucu:
- Açık kalan:
```

# Kayıtlar

### 2027-01-02, 0.26.1: Süreli hasar, son boss, görüntü turu, tarayıcı kaydı
- Yapılan: (1) süreli hasarın artan süresi sonraki vuruşa taşınır; (2) BOS_004 Kâbus ve Cehennem'de daha dayanıklı; (3) Kül Ocağı'nın izleri kabartmalı, tabanın yönü de düzeldi (ters dönüyordu); (4) su yansımasında ince parçaların bıraktığı kırık şerit ve benek kalktı; (5) tarayıcı deposuna inmeyen kayıt duyulur, söylenir, yeniden denenir; (6) boss3, boss5, boss6 yürüyüşleri derlemede.
- Neden: kullanıcı incelemede çıkan altı işin hepsini istedi.
- Dokunulan sistemler: `status.gd`, `denge.json`, `ash.gd`, `yansima.gdshader`, `save_notice.gd`, `report.gd`, `kabuk.html`. Kayıt biçimi değişmedi.
- Ölçüm: süreli hasar 60 karede ~%3, 30 karede ~%6 az vuruyordu, şimdi tam. Son boss Cehennem 1,1 → 1,7 dk, Kâbus 1,0 → 1,6 dk (bot, 20'şer koşu; `gdd/19`). Yeni üç yürüyüş derlemeyi yaklaşık 25 sn uzatır.
- Sınama ve sonucu: `bolum_kare`, `bolum_uyari`, `uyari_oyun` genişledi; yeni `tools/web/depo.mjs` derlenmiş gerçek oyunla da geçti. Görüntü turu: bölgelere High ve Ultra'da, beş kahraman yürürken bakıldı; Medium turu sürüyor.
- Açık kalan: bölgelerin denge turu sürüyor, sonucu henüz yok. Gerçek telefonda ve Windows'ta denenmedi. Cehennem'de BOS_001-003 Kurye ve Chicken Mage'e karşı kısa sürer (0,5-0,8 dk), dokunulmadı.

### 2027-01-01, 0.26.0: Grafik ayarları ve kabartmalı ayak izleri
- Yapılan: (1) Ayarlar > Graphics sayfası, beş sekme, 27 seçenek, hazır ayar Low/Medium/High/Ultra; (2) `graphics_view.gd` ve gölgelendiriciler `hacim`, `yansima`, `son_kat`; motorun SSAO'su; fener gölgesi; (3) `footprints.gd`, `iz.gdshader`: yedi taban, bölgeye göre renk, derinlik, ıslaklık; (4) ot sıklığı oyunda değişir; (5) kare sınırı "yavaş aygıt" sayılmaz.
- Neden: kullanıcı AA oyunlardaki grafik ayarlarının hepsini ve ayak izlerini istedi (K-37).
- Dokunulan sistemler: ayarlar, menü, ışık, olay resimleri, ot, yıkım parça sayısı, rapor, kendiliğinden kalite. Oyun kaydı değişmedi; ayar dosyasına `grafik` eklendi.
- Ölçüm (bulut, yazılım çizici, MAP_009; yalnız sayım, hız değildir), 0.25.14 → 0.26.0: orta 181 → 180 çizim, 242 → 246 bin üçgen; yüksek 194 → 193 çizim, 364 → 359 bin üçgen; düşük şimdi 105 çizim, 92 bin üçgen (eskisi bu işte ölçülmedi). Ultra 577 çizim, 1,23 milyon üçgen: farkı fener gölgesidir.
- Sınama ve sonucu: yeni `bolum_grafik.gd`, `grafik_oyun.gd` (ekransız ve opengl3 ile; gölgelendirici hatası yok); `klavye`, `dokunus`, `ekran_duzen` (`grafik1-5`, fare ve dokunmatik, en büyük yazı) genişledi. `test_sampiyon_ve_yerlesim` rastgele "bölünen" özelliğinde düşüyordu (0.25.14'ten beri), sınama düzeldi.
- Açık kalan: yeni seçeneklerin kare hızına etkisi gerçek ekran kartında ve telefonda ölçülmedi. Orta ayar artık ortam gölgesi de çizer. Ay ve fener gölgesinin parlaklığı resim karşılaştırılarak dengelendi, birebir değildir. Yansıma yalnız ekranda görüneni yansıtır. V-sync, pencere boyu Windows'ta denenmedi.

### 2027-01-01, 0.25.14: İlk girişteki donma, kapanışta eşya uyarısı ve onaylanan kararlar
- Yapılan: (1) yeni bölgeye geçiş perdesi (`passage.gd`, `ahead.gd jobs`, `models.gd let_go`); (2) kapanışta "yerde eşya kaldı" sorusu, webde tarayıcının kendi sorusu; (3) `LETTER_20` ve iz sözleri sırasını bekler; (4) adda rakam kalır; (5) T40, "Please wait." ile "Wren"; (6) kararlar K-31, K-32, K-33, K-35.
- Neden: kullanıcı ilk girişteki donmayı kendi denemesinde gördü, kalan hataların düzeltilmesini ve önerilerin uygulanmasını istedi.
- Dokunulan sistemler: bölge geçişi, modeller, kapanış, hikâye sözleri, büyük harita, kahraman adı, canavar ödülü, ganimet, kanama, yetenek kâğıdı. Kayıt biçimi değişmedi.
- Donmanın webdeki sebebi: takımı değişen bölgede atlas ve ağların açılması, kurulum ve ilk çizim aynı kareye düşüyordu (webde `ahead.gd` takımları önceden yüklemez, iş parçacığı yok).
- Ölçüm (bulut, başsız Chromium, WebGL yazılım çizici, 480x270, kalite 1, yayındaki 0.25.13 motoru ve yerelde çıkarılan paket; birer koşu; gerçek aygıt değildir). Bu çizicide sıradan kare zaten 160-320 ms olduğundan yanında o bölgenin ortancası yazar. Önce, en uzun kare: MAP_001 338 (197), MAP_007 582 (274), MAP_008 371 (161), MAP_012 711 (213), MAP_013 369 (275), MAP_016 884 (220), MAP_011 842 (179) ms. Sonra, perdenin dışında kalan en uzun kare: 229, 331, 320, 227, 286, 399, 222 ms; bunların çoğu önceki ya da yeni bölgenin sıradan karesidir, MAP_016'daki 399'un sebebi aranmadı. Yükleme kareleri perdenin arkasında çoğu 30-80 ms; kurulum karesi 160-280, ilk çizim 260-700 ms ve ikisi de perdenin arkasında.
- Bedeli: geçiş bu yavaş çizicide 1,5-2,8 sn karanlık sürer (kararma ve açılma hariç). Gerçek telefonda ve ekran kartında ne kadar sürdüğü ölçülmedi.
- Sınama ve sonucu: yeni `perde_oyun.gd`, `bolum_karar.gd`, `bolum_onhazirlik.test_gecis_hikaye_takimlarini_bilir`; `kilit_oyun.gd`, `dunya_oyun.gd`, `ekran_duzen.gd` (`harita_19_tabela`) ve `telefon.mjs` genişledi. Karar, söz ve T40 sınamaları eski kodda düşüyordu. `hizli.sh` (555), `yuruyus.sh` (18) ve yetenek ekranının düzeni (fare, dokunmatik, iki yazı boyu) geçti.
- Açık kalan: kurulumun kendisi (`load_map` ~70-130 ms) hâlâ tek karedir, yalnız görünmez. İlk bölge dışında perde paketi inerken bekleme ekranı ayrıca çıkar. Bölünme, kanama ve set değişikliğinden sonra denge yeniden ölçülmedi. Telefonda sekme kapanışı sorulmayabilir; gerçek telefonda denenmedi.

### 2027-01-01, 0.25.13: Ender çökme, bölge girişi ve küçük kusurlar
- Yapılan: (1) ses ipliğinin silinmiş belleği okuması önlendi (`audio.gd _wait_mixer`); (2) sonradan konan süs bütün bölgeyi yeniden sınamaz (`solids.gd grow`), bölge betikleri kasabada açılır (`ahead.gd _learn`); (3) T39, Courier'ın tanıtımı, "Dodged" yazısı ve sesi, QST_007 mumları, görev ödülleri (K-30).
- Neden: kullanıcı açık hata listesinin hepsini istedi.
- Dokunulan sistemler: ses, süs çarpması, ön hazırlık, görevler, çanta ve satıcı kâğıdı, darbe yazıları. Kayıt biçimi değişmedi.
- Çökme: ayrıntı ve kanıt SYSTEM_INVENTORY "Ender motor çökmesi, sebep bulundu".
- Ölçüm (bulut, yazılım çizici, `MESA_SHADER_CACHE_DISABLE=true`, kalite 0, üçer koşu, önce → sonra; gerçek aygıt değildir): giriş karesi MAP_009 265-336 → 159-290 ms; MAP_001 159-227 → 171-240 ms, yani bu bölgede kısalmadı. Giriş karesinin betik payı (`load_map` dışında) MAP_009 26-32 → 10-11 ms. Ardından gelen takılmanın betik payı MAP_009 50-59 → 18-20, MAP_001 61-67 → 15-23 ms; `load_map` MAP_009 ~65, MAP_001 ~82-108 ms, belirgin değişmedi.
- Bulgu: ilk çizimin sonrakilerden 60-90 ms uzun olması yazılım çizicinin kendi derlemesidir (yığın örneğinde LLVM); girişten sonra derlenen gölgelendirici programı yok. Gerçek ekran kartında bu payın olup olmadığı ölçülmedi.
- Sınama ve sonucu: yeni `bolum_kusur.gd`, `mum_oyun.gd`, `bolum_hiz.test_sonradan_konan_sus_yolu_kapatmaz`, `bolum_onhazirlik.test_bolge_betikleri_onceden_acilir`, `ekran_duzen.gd` `canta_uzun` ve soluk yazı; `hizli.sh`, `yuruyus.sh` (17) (ses düzeltmesinden önce burada, sonra derlemede) geçti. Ses düzeltmesiyle yol4 300 ve pencere 40 kez koştu: çökme ve hata yok. Eski sıklık ~200 koşuda 1 olduğundan 300 temiz koşu tek başına kanıt sayılmaz (rastlantı payı ~%22); asıl kanıt isteyerek üretilen çökmedir.
- Açık kalan: giriş karesinin kendisi (bölgeyi kurma ve çizim). Yakılan mumlar yeni kurulan haritada başka taşların başındadır. Web, telefon, gerçek ekran kartı, kalite 1-2 ve öbür bölgeler ölçülmedi; ses kilidinin webde karşılığı yoktur.

### 2027-01-01, 0.25.12: Bölge girişindeki takılma ve ender motor çökmesi
- Yapılan: süs engellerinin "yol kapanıyor mu" sınaması (`S/map/solids.gd _open_ways`) karo başına 25 bitle yapılır, boş listede hiç yapılmaz; kaldırdığı daireler öncekiyle aynıdır. `S/core/ahead.gd` ekransız çizicide arka planda yüklemez.
- Neden: sınama her girişte iki kez 76-166 ms sürüyordu (girişte ve ikinci karede, hikâye süsleri dizilince), üstüne boş listeyle bir kez daha bütün harita taranıyordu. Çökme için bak SYSTEM_INVENTORY "Ender motor çökmesi".
- Dokunulan sistemler: süs çarpması, sıradaki bölgenin ön hazırlığı.
- Ölçüm (bulut, yazılım çizici, `MESA_SHADER_CACHE_DISABLE=true`, kalite 0; gerçek aygıt değildir; önce iki, sonra üç koşu): giriş karesi MAP_009 367-370 ms'den 202-278 ms'ye, MAP_001 322-350 ms'den 166-253 ms'ye. Ardından gelen karenin betik payı MAP_009'da 105-110'dan 53-56'ya, MAP_001'de 182-202'den 63-67 ms'ye. `load_map` 151'den 68'e, 292'den 104 ms'ye (birer koşu). Oynanan ilk kare 24,6 sn'den 23,4-24,0 sn'ye: uzamadı.
- Sınama ve sonucu: yeni `bolum_hiz.test_hizli_yol_acma_ayni` (beş bölge, 12 rastgele oda: eski yöntemle aynı) ve `bolum_onhazirlik`; `hizli.sh` 538, bütün yürüyüşler, yol3 ve yol4 geçti.
- Ek düzeltme: derlemede `hikaye3` düştü. Sebep bu iş değil: ana dalda da MAP_004 haritalarının bir kısmında çekmece dolabı (`tales_drawer.gd`) kedinin 1,1 m dibine konuyordu. Dolap artık öteki hikâyelerin düğmesinden en az 3,6 m uzakta yer arar; 41 haritada hep kondu. Sınama: `hikaye3_oyun.gd`, sabit harita 980416.
- Açık kalan: girişte kalan sürenin çoğu çizimdir; girişten sonra derlenen gölgelendirici programı yok (Mesa dökümü). Motor çökmesinin gittiği kanıtlanamadı. Web, telefon, gerçek ekran kartı, kalite 1-2 ve öbür bölgeler ölçülmedi.

### 2027-01-01, 0.25.11: Kahraman ve zorluk değişiminde bellek geri dönüyor (T27)
- Yapılan: birbirini tutan altı RefCounted halkası bulundu; sahne kapanırken bağları kesiliyor (`war.gd`, `skill_view.gd`, `view_cast.gd`, `mechanics.gd`), `act3_boss_view.gd` üst nesnesini zayıf tutuyor. Sistemler aynı.
- Neden: kullanıcı açık sorunların düzeltilmesini istedi.
- Dokunulan sistemler: özel güçler, yetenek kitabı, sınıf kaynağı, yetenek görüntüsü, bölge hikâyeleri, 3. perde boss görüntüsü; yalnız kapanışları.
- Sınama ve sonucu: yeni `bellek_oyun.gd` (derlemede koşar). 60 değişim, ilk iki turdan sonraki 40 değişimde: önce +1469 nesne ve +30,43 MB, sonra +13 nesne ve +0,10 MB. Eski kodda düşüyor. Bir kezlik tarama: 24 bölgenin hepsi açılınca da bırakılmayan nesne yok, önbellek dolduktan sonraki 30 değişimde +0,3 MB.
- Sınama notu: ilk derlemede 40 değişimde bir kez düştü: hikâyenin dibinde dururken kapanan sahnede `tales.gd close` da bağ tutuyordu. Düzeldi; sınama bu durumu artık her seferinde kurar.
- Açık kalan: ses ve doku önbelleği ilk iki turda dolar, bu sızıntı değildir. Ölçüm ekransız motorda yapıldı; ekran kartı belleği, web ve gerçek aygıt ölçülmedi.

### 2027-01-01, 0.25.10: Kesilen ve değen yazılar (T38)
- Yapılan: satıcı rafında uzun özellikler alt alta yazılır, gerekince sayfa kayar; klavye ve kol yardım satırı koyu şeritte, boş kenarda durur; büyük haritada adlar işaretin altına, üstüne ya da yanına yerleşir. Tezgâhtaki taş listesi tek sütun oldu, telefonda uzun ad iki satır.
- Neden: kullanıcı bilinen açık sorunların düzeltilmesini istedi.
- Dokunulan sistemler: satıcı, tezgâh, menü çerçevesi, büyük harita. Kayıt biçimi değişmedi.
- Sınama ve sonucu: `ekran_duzen.gd` artık "…" ile kısalan yazıyı, birbirine değen harita adını ve yardım satırını da yakalar; eski kodda düşüyordu. Yeni ekranlar: `satici_dolu`, `harita_11/15/19`; `kol` ya da `klavye` eki her ekranı yardım satırıyla açar. Bütün ekranlar fare ve dokunmatikte, üç yazı boyunda, 1280, 1560, 1600 ve 960x720'de kusursuz; yardım satırı aynı ölçülerde denendi. Resimlere bakıldı.
- Açık kalan: T39. Gerçek telefon ve gerçek oyun kolu denenmedi.

### 2027-01-01, 0.25.9: İki pencere birbirinin kaydını ezmiyor (T5)
- Yapılan: tek pencere kilidi ve devir (K-29). Webde arkaya giden sekme kaydı hemen tarayıcının deposuna indirir; eskiden arkada kare çizilmediği için bekleyebiliyordu.
- Neden: kullanıcı bilinen açık sorunların düzeltilmesini istedi.
- Dokunulan sistemler: açılış, kayıt, web sayfası.
- Sınama ve sonucu: `pencere_oyun.gd` gerçek süreçlerle devir, çökme, dolu disk ve donma; devir payı eski kodda düşüyor, şimdi üçü de geçiyor. `tools/web/pencere.mjs` Chromium'da, yayındaki 0.25.7 motoru ve yeni sayfayla: devir, kapanan ve donan sekme geçiyor.
- Sınama notu: `pencere_oyun.gd` bir toplu koşuda motor çökmesiyle düştü (açılan ikinci pencere); yığın izi alınamadı. Ardından 140 açılışta ve 20 koşuda yinelenmedi; bilinen ender ekransız çökme olabilir, tahmindir.
- Açık kalan: Windows'ta, Safari ve Firefox'ta, gerçek telefonda denenmedi. Eski sürümü hâlâ açık duran sekme kilidi bilmez; yenilenince düzelir. Donmuş pencerenin son kayıttan sonraki ilerlemesi kurtarılamaz, yazı bunu söyler.

### 2027-01-01, 0.25.8: Yetenek kâğıdında menzil, ara ve Slow Wick (T15)
- Yapılan: on yeteneğin yazılan menzili merminin değdiği yere, yandaş ve güvercin araları gerçeğe uyduruldu; SKL_034 yazılan payı tam yakar (K-28).
- Neden: kullanıcı bilinen açık sorunların tek tek düzeltilmesini istedi.
- Dokunulan sistemler: yetenek motoru, durum etkileri, yetenek kâğıdı.
- Sınama ve sonucu: `bolum_yetenek_sayi.gd`ye dört sınama; menzil, ara ve yanık sınamaları eski kodda düşüyor, şimdi geçiyor. `hizli.sh` 535 sınama 0 hata, `yetenek_oyun.gd` geçti. Ölçüm: `tools/yetenek_sayi.gd -- ozel o_t15`.
- Açık kalan: denge botla yeniden ölçülmedi, boss üstünde ayrıca ölçülmedi; kâğıt gerçek aygıtta görülmedi.

### 2027-01-01, 0.25.7: Görüntü ve tarayıcı (baştan sona test, son parça)
- Yapılan: T35-T37 (bak SYSTEM_INVENTORY).
- Neden: kullanıcı baştan sona test istedi.
- Dokunulan sistemler: canavar renkleri, adlar, küre yazısı.
- Sınama ve sonucu: `bolum_kare.gd`ye iki sınama; ikisi de eski kodda düşüyor, şimdi geçiyor. Canlı 0.25.4 masaüstü Chromium'da 2000 eşyalık kayıtla açıldı: köy, çanta, kaydırma, kapama ve tarayıcıdaki kayıt (239 KB) çalışıyor, konsolda hata yok.
- Sınama notu: `ekran_duzen.gd` söz ekranlarında "SECOND ATTEMPT" etiketini ekran dışında sayar; eğik çizimin yerini bilmediği için, önceki sürümde de aynı.
- Açık kalan: T38. Resmine bakılmayanlar: orta ve düşük kalitede bölgeler, dövüş anındaki bosslar, tuzak ve yıkım sahneleri, Kâbus ve Cehennem özellikleri. Çizim kartı olmayan makinede kare hızı ölçülemedi; gerçek telefon ve bilgisayar denenmedi.

### 2027-01-01, 0.25.6: Eşya sayıları (baştan sona test, 5. parça)
- Yapılan: T28-T32 (bak SYSTEM_INVENTORY).
- Neden: kullanıcı baştan sona test istedi.
- Dokunulan sistemler: eşya, set, tezgâh, ganimet, karakter kartı, özel güçler.
- Sınama ve sonucu: yeni `bolum_esya_sayi.gd`. Alt ajan 227 eşyayı beş sınıfta 7250 kez takıp çıkardı, 1,5 milyon düşüş ve 12.000 rastgele işlem denedi: kaybolan ya da çoğalan eşya yok.
- Açık kalan: T33 (karar). 13 özel güç için yalnız var olan sınamalara güvenildi.

### 2027-01-01, 0.25.5: Kod incelemesi ve 3.-4. perde (baştan sona test, 4. parça)
- Yapılan: T21-T25 (bak SYSTEM_INVENTORY). Lost Property 0.23.4'ten beri kapalıydı.
- Neden: kullanıcı baştan sona test istedi.
- Dokunulan sistemler: 4. perde hikâyeleri, tuzak, perde ekranı, su perdesi, hücum, silah ve süreli yeteneklerin sayacı, çanta.
- Sınama ve sonucu: yeni `bolum_kare.gd`, `giris_oyun.gd`; `sonrasi_oyun.gd`, `olum_oyun.gd` ve `giris_oyun.gd` derlemede koşar. Lost Property satırı eski kodda düşüyor, şimdi geçiyor. MAP_016 ve MAP_004 girişi test ajanının tohumlarıyla ayrıca doğrulandı; `giris_oyun.gd` bu ikisini eski kodda yakalamıyor.
- Açık kalan: T26 (bölünen canavarın ödülü, karar), T27 (küçük bellek artışı), yol4 motor çökmesi. Kare hızı değerleri büyütülmüş `delta` ile ölçüldü, zayıf bilgisayarda değil.

### 2027-01-01, 0.25.4: 1. ve 2. perde, web paketleri, yazılar (baştan sona test, 3. parça)
- Yapılan: T17-T20 (bak SYSTEM_INVENTORY).
- Neden: kullanıcı baştan sona test istedi.
- Dokunulan sistemler: seyahat, görev, tuzak, görev ekranı, web paketleri.
- Sınama ve sonucu: yeni `olum_oyun.gd` ve `bolum_paket.gd` satırı düzeltmeden önce düşüyor, sonra geçiyor. 1-2. perdede bölge başına 60 tohum ve üç zorlukta görevler alt ajanla denendi: ulaşılamayan yer ve çökme yok. Araçlar: `tools/harita_tarama.gd`, `tools/gorev_dene.gd`.
- Açık kalan: gerçek telefon denenmedi; zor denemelerde harita taraması yapılmadı.

### 2027-01-01, 0.25.3: Yetenek kâğıdı ile gerçek etki (baştan sona test, 2. parça)
- Yapılan: T8-T14 ve T16 (bak SYSTEM_INVENTORY). 126 yeteneğin hepsi kuklaya karşı ölçüldü; 67'si uyuyordu, 59'unda en az bir fark vardı, çoğu yazı farkı.
- Neden: kullanıcı baştan sona test istedi. Kod ile kâğıt çeliştiğinde ve kodu değiştirmek dengeyi oynatacaksa kâğıt düzeltildi (K-27).
- Dokunulan sistemler: yetenek motoru, kitabı ve yazısı, blok, çanta kâğıdı.
- Sınama ve sonucu: yeni `bolum_yetenek_sayi.gd`; ölçüm aracı `tools/yetenek_sayi.gd`.
- Açık kalan: T15 ve denge notları. Boss üstünde sayılar ayrıca ölçülmedi, görüntü ve ses bu parçada sınanmadı.

### 2027-01-01, 0.25.2: Kayıt ve ayar hataları (baştan sona test, 1. parça)
- Yapılan: T1-T7 (bak SYSTEM_INVENTORY "Baştan sona test"). Derleme betiği, motorun dokuları yeniden işlerken ender çökmesinde ikinci turla sürer.
- Neden: kullanıcı oyunun baştan sona sınanmasını istedi. T1, 0.25.1'deki sınırsız çantanın getirdiği hataydı.
- Dokunulan sistemler: kayıt, yedek yükleme, kahraman seçimi, ayarlar, kayıt uyarısı. Kayıt biçimi değişmedi.
- Sınama ve sonucu: yeni `bolum_kayit_saglam.gd`, `kayit_derin_oyun.gd`, `kayit_yazilamaz_oyun.gd`, `kayit_yarim_oyun.gd`; düzeltmeden önce derin ve yazılamaz yürüyüşleri düşüyordu, şimdi geçiyor.
- Açık kalan: gerçek Windows, telefon ve gerçekten dolu disk denenmedi.

### 2027-01-01, 0.25.1: Sınırsız çanta ve sandık
- Yapılan: çanta ve sandık dolmaz, satırlar aşağı uzar, ekran kaydırılır; tür süzgeci ve topla düğmesi (çanta, satıcı, sandık). "Bag is full" yolları kalktı. Sığmadığı için kayıtta bekleyen eşyalar çantaya döner.
- Neden: kullanıcı oyuncuların çanta sıkıntısı çekmemesini istedi. Sandık ve süzgeç Geliştirme'nin yorumu.
- Dokunulan sistemler: eşya, satıcı, geri alma, kumar, görev ödülü, Dead Letter Office kolisi, yerden toplama, çanta, satıcı, sandık ve tezgâh ekranları.
- Sınama ve sonucu: yeni `tests/bolum_canta.gd`; `dokunus_oyun.gd`ye parmakla kaydırma, bekleyip taşıma ve süzgeç eklendi. "Dolu çantada bir şey değişmez" diyen eski sınamalar yeni kurala çevrildi (dolu çanta artık yok). Sonuçlar PR'da.
- Ölçüm (bu makine, `tools/canta_olcum.gd`): 500 eşyada çanta 9 ms, kayıt 4 ms / 58 KB; 2000 eşyada 12 ms, 16 ms / 233 KB.
- Açık kalan: gerçek telefonda ve zayıf bilgisayarda denenmedi.

### 2027-01-01, 0.25.0: Yazılı olup yapılmamış içerik: çevre hikâyeleri, Final Notice, yüksek ekler, altınla sıfırlama
- Yapılan: GDD 16 tablosunun eksik satırları (1-6, 10-21, 24, 26-31, 34, 40, 44-46) süsü, tepkisi, izi ve sesiyle oyunda. Yalnız Hell'den düşen altı Final Notice eşyası (ITM_240-245). 30 yeni ek (AFX_070-099, seviye 32-49). Puan sıfırlamanın ilki ücretsiz, sonrakiler altınla. GAME_DESIGN bölüm 16'daki eskimiş hata satırı düzeldi.
- Neden: kullanıcı eksiklerin hepsini istedi. 25. seviyeden sonra yeni ek yoktu, Cehennem'de düşen nadir eşyanın eklerinin %71'i ilk bölgelerin ekiydi.
- Dokunulan sistemler: bölge mekaniği (`tales*.gd`), 2. konak, yıkım (pul), mektup, ganimet, özel güçler, yetenek ekranı, denge verisi. Kayda yeni alan yok, `journey.heard` kullanılır.
- Yolda düzelen eski hatalar: duvara yaslı kahraman aynı karonun içine tıklanınca yerinde sayıyordu (`path_finder.gd`); sonradan konan süs engeli geçidi kapatabiliyordu (`solids.place`); görev nesnesi başka düğmenin üstüne konabiliyordu.
- Sınama ve sonucu: `tests/run.gd` üç pay 0 hata; `hikaye1_oyun` 42, `hikaye2_oyun` 40 tohumda 0 hata; `hikaye3_oyun` 24 tohumda 0 hata. Ekran resimlerine bakıldı.
- Denge (bot; insan denemesi değil; beş kahraman, ikişer tohum, `tools/denge_tur.sh`, ekler kapalı → açık): Cehennem ilk boss 1,8 → 1,4 dk, son boss 1,3 → 1,0 dk, alınan hasar son bossta yarıya iner; Kâbus ilk boss 1,3 → 1,15 dk, son boss 1,4 → 1,05 dk. İlk sayılar daha güçlüydü, kısıldı ve seyreltildi. Final Notice: hesapla bir Hell turunda ortalama 2,3 tane; botta eski benzersizlerle aynı düzeyde, ölçüm gürültülü.
- Açık kalan: son boss Cehennem'de hedefin (1,5-3 dk) altında kalabilir, boss sayılarına dokunulmadı. Telefon ve zayıf bilgisayarda denenmedi, yeni sesler kulakla dinlenmedi.

### 2026-12-31, 0.24.2: The Sorting Engine'de haksız hasar
- Yapılan: BOS_005 `degme` 0,3 (gövdeye değmek darbesinin %30'u; BOS_006 ile aynı).
- Neden: 5. oturum Saatçi'nin 3. evrede canının 2-9 katı yaralandığını ölçtü. Hasarın çoğu işaretli darbeden değil gövdeye değmektendi: uyarısı yok, yutma da kahramanı oraya çekiyor.
- "9 kat"ın sebebi sınamaydı: dövüş sürerken eşya olayı botun kuşamını siliyor, zırhsız ölçülüyordu. Her koşuda bir kez görülen %28'lik "darbe" de azami canın o anda düşmesiydi. `boss5_oyun.gd` kuşamı her karede geri koyar. 0.24.0 kaydındaki "%34" ve %28 değerleri bu yüzden geçersizdir.
- Ölçüm (bot, Saatçi, Normal, 3 tohum): 3. evre toplamı 1,7-2,6 candan 1,0'a indi. Beş kahraman, üç zorluk, 20 koşu: 0 hata; en ağır darbe %9 (düşmek %20), iki saniyede en çok %36; süre Normal 99-150, Nightmare 49-113, Hell 47-121 sn.
- Açık kalan: insan denemedi. İşaretli darbeler zırhla %2-9'a iniyor; boss kolay gelebilir, karar insan denemesiyle verilmeli.

### 2026-12-31, 0.24.1: Baştan sona denge ölçümü
- Yapılan: MAP_006 canavarlarının dayanıklılığı (4,3 → 3,0) ve Cehennem'de BOS_001'in canı ile hasarı düşürüldü. Sayılar ve ölçüm `gdd/19`da. Ölçüm araçları: `tools/denge_tur.sh`, `denge_tablo.py`; `denge_sefer.gd` tohumla tekrarlanabilir oldu, beklenen kuşam giyilemeyen eşyayı saymaz.
- Neden: beş kahraman üç zorlukta botla yürütüldü. MAP_006 komşularının iki katından çok öldürüyordu; BOS_001 Cehennem'de iki kahramanda 3 dakikalık hedefi aşıyordu.
- Dokunulan sistemler: yalnız `data/`; sınamalar ve araçlar.
- Sınama düzeltmeleri (üçü de sınamadaydı): `boss4_oyun.gd` son sayfayı iki kez sayıyordu; `test_yazi_farki_gorunur` her koşuda başka tezgâhı ölçüyordu; `dunya_oyun.gd` `DUNYA` seçilmeden düşüyordu. boss4, son ve dunya yürüyüşleri derlemeye girdi.
- Toslayan (0.23.2) ilk bölgeleri zorlaştırmadı: Normal'de MAP_009 0,8 dk, MAP_001 2,0 dk, ölüm 0; önce ve sonra aynı (30'ar koşu). BOS_006: 58-193 sn, 10 koşunun 10'u bitti.
- Açık kalan: bölge turu tek tohumlu ve 0.23.2'den önceki kodla koştu, yalnız MAP_004-006 çok tohumla yinelendi. BOS_005 Normal'de Saatçi'yi 3. evrede canının 2-9 katı kadar yaralıyor (ötekiler en çok 1,1; dört koşu), ayarlanmadı. Yüksek seviye ekleri (PR 56) ölçüme girmedi. Dengeyi insan denemedi.

### 2026-12-31, 0.24.0: İki ek boss
- Ne: BOS_005 The Sorting Engine (Dead Letter Office, her 5. kat; MAP_030, QST_030, ITM_230-232) ve BOS_006 No Fixed Address (Nightmare/Hell; MAP_031, QST_031, ENM_045, ITM_233-235). Kendi modelleri (MDL_130-132), 40 ses, 4 müzik, ölüm sahneleri, paket 6.
- Neden: kullanıcı planlı iki boss'un yapılmasını istedi; tasarım geliştirmenindir (K-25).
- Sınama: `hizli.sh`, `boss5_oyun` (beş kahraman, üç zorluk), `boss6_oyun` (beş kahraman Nightmare ve Hell; birleştirmeden sonra beşi), `boss2`, `boss3`, `sonrasi`, `son`, `eski`, `degis`. Bot süreleri: makine Normal 106-144, Nightmare 59-170, Hell 50-107 sn; ev Nightmare 59-158, Hell 57-189 sn. En ağır tek darbe canın %34'ü.
- İş sırasında düzeltilen: ayıklama hamlesindeki `kez` motorun dövüş boyu hakkıyla karışıyordu, asıl hamle dövüşte en çok 3 kez geliyordu (`dalga` oldu).
- Açık kalan: insan oynamadı; sesler kulakla dinlenmedi; gerçek telefon ve zayıf bilgisayarda denenmedi. `boss4_oyun` ana dalda da düşüyor.

### 2026-12-31, 0.23.3: Yazı boyu ve renk körlüğü işaretleri
- Yapılan: Ayarlar'a Readability sayfası: üç yazı boyu ve renk körlüğü işaretleri (nadirlik baklavaları ve sözcüğü, ▲▼ karşılaştırma, can artı / mana baklava, taralı ve çift konturlu tehlike).
- Neden: kademe ve tehlike yalnız renkle anlatılıyordu, yazı boyu ayarı yoktu.
- Dokunulan sistemler: arayüz yazısı, ayarlar, eşya tahtası, yerdeki ad ve tehlike işareti (`leke.gdshader`).
- Sınama ve sonucu: birim sınamaları ve kilit, klavye, eski, degis, durus, boss2 yürüyüşleri hatasız. `ekran_duzen` dört en-boyda, üç boyda: fare 0 kusur, dokunma 1 (haritada iki ad birbirine değer).
- Ayrıca: 0.22.2'nin yayınını `yol4_oyun.gd`nin rastlantısı durdurdu; düzeltmesi 0.23.0'da.
- Açık kalan: gerçek telefon ve ekran kartında ölçülmedi. Bir düzen koşusunda motor bir kez çöktü (signal 11), 20 tekrarda dönmedi, sebebi bulunmadı.

### 2026-12-31, 0.23.2: Kalıcı delikler ve kesilen sözler
- Yapılan: Toslayan'ın hücumu kalıcı delikleri tanır. Kendiliğinden gelen hikâye sözü okunanı kesmez, sırasını bekler. Çıkışın dibindeki hikâyeye dokunulabilir. `yol4_oyun.gd` tohumla tekrarlanabilir.
- Neden: delik notu ROM_001'i suçluyordu; ölçüm sorunun odada değil Toslayan'da olduğunu gösterdi. yol4'ün düşmesinin bir kısmı oyunun hatasıydı.
- Dokunulan sistemler: canavarlar, 4. perde hikâyeleri, kasaba ve çıkış düğmesi.
- Ölçüm (sekiz oda, oda başına 5 tohum, 589 canavar, kahraman vurmuyor): kahraman dururken düşen 95'ten 0'a, yalnız yürürken 183'ten 64'e indi (61'i kahramanın çekildiği hücumlar; 3'ünün sebebine bakılmadı).
- Sınama ve sonucu: `bolum_bosluk.gd` (4), `test_konak4_soz_sozu_kesmez`; yol4 eskiden düşen 8 tohumda 8, yeni 32 tohumda 32 geçti.
- Açık kalan: Toslayan artık kendiliğinden ölmediği için MAP_001 ve MAP_009 biraz zorlaşmış olabilir, denge turunda bakılacak. Ender motor çökmesi SYSTEM_INVENTORY'de.

### 2026-12-31, 0.23.1: Bölgede takılma ve hız
- Yapılan: açılış, oyunda gerçekten kullanılan gölgelendirici çeşitlerini ısıtır (ay ışığı, fenersiz yer, iskeletli ağ, toz). Küçültülmüş görüntünün çeşitleri menüde arkada ısınır. Ekran dışında uyuyan canavar seyrek işlenir. Yol ağı saklanır, yalnız değişen karosu yenilenir.
- Neden: MAP_001'e girişten 3 sn sonraki 1,4 sn'lik takılma. Kare boyunca 3-4 gölgelendirici programı derleniyordu, betik payı 20-50 ms'ydi; ısıtma yanlış çeşitleri derliyordu.
- Dokunulan sistemler: açılış, otomatik kalite, canavarlar, yol bulma.
- Ölçüm (bulut, yazılım çizici, boş önbellek `MESA_SHADER_CACHE_DISABLE=true`, kalite 0, üçer koşu; gerçek aygıtın süresi değildir): MAP_009'un en uzun karesi 1,97-2,35 sn'den 0,36-0,46 sn'ye, MAP_001'inki 0,70-1,35 sn'den 0,44-0,65 sn'ye indi (kalan, giriş karesidir; ondan sonraki en uzunu 0,19 sn). Oynanan ilk kare 25-27 sn, değişmedi. 150 uyuyan canavarın kare başına işi 4,8 ms'den 2,1 ms'ye, karo yolu araması 1,3 ms'den 0,05 ms'nin altına indi (başsız, 3 koşunun ortancası).
- Bedeli: ısıtma sürerken menüde ya da kasabada 0,5-0,9 sn'lik tek tek kareler (önce en çok 0,2 sn).
- Sınama ve sonucu: `bolum_hiz.gd`, `hizli.sh`, boss2, eski, degis, durus geçti.
- Açık kalan: web, telefon, gerçek ekran kartı ve kalite 2'de ölçülmedi.

### 2026-12-31, 0.23.0: Kayıt güvenliği ve hata raporu
- Yapılan: yazma hatası yakalanır ve ekranda söylenir; açılamayan ve daha yeni sürümlü kayıt ayrı adla saklanır; ayarlarda "Saves & report" ekranı (kaydı dosyaya alma, denetleyip onayla yükleme, saklananlar); tanınmayan eşya, ek ve taş kenarda durur; hata günlüğü ve kopyalanan rapor.
- Neden: kullanıcı eksik listesinin yapılmasını istedi. Bozuk kaydın üstüne yazılıyor, tanınmayan eşya siliniyordu.
- Dokunulan sistemler: kayıt, çanta, Ölü Mektuplar Dairesi emaneti, menü, web sayfası, açılış (yeni ilk autoload `Report`).
- Sınama ve sonucu: yeni `bolum_kayit`, `bolum_kenar`, `bolum_uyari`, `bolum_tasima`, `bolum_rapor`; tam yürüyüş `uyari_oyun`, `tasima_oyun` (derlemede de koşar). Birleşince içe aktarma denetiminin kenar biçimini yanlış bildiği ve hasarlı v1/v2 kaydın açılışta hataya düştüğü bulundu, ikisi sınamayla düzeltildi.
- Açık kalan: gerçek telefon, Windows'un dosya penceresi, Safari ve gerçekten dolu disk denenmedi. Webde tarayıcı deposuna geç yazılırken çıkan hata yakalanamaz. Satılan eşyanın içindeki kenar parçaları da gider. Tanınmayan yetenek ve görev hâlâ atlanır.

### 2026-12-31, 0.22.2: Eşya kilidi, geri alma, klavye odağı, lisans ekranı
- Yapılan: eşya kilidi; satıcıda son sekiz satışı geri alma; değerli eşya yerde kalınca bölge silinmeden önce soru; menülerde klavye odağı ve kolla kaydırma; emeği geçenler ve lisanslar ekranı; `assets/KAYNAKLAR.md` tamamlandı, denetimi `tools/kaynak_denetle.py`.
- Neden: kullanıcı oyundaki eksiklerin hepsinin yapılmasını istedi.
- Dokunulan sistemler: eşya, tezgâh, satıcı, geçit, menüler. Kayda yalnız isteğe bağlı `kilit` anahtarı eklendi. Son seçimde oklar artık hemen seçmez, Enter onaylar.
- Sınama ve sonucu: 389 birim sınaması, `kilit_oyun`, `klavye_oyun`, `dokunus`, `durus`, `eski`, `degis`, `boss2`, `son` hatasız. `dunya_oyun` 1 hata verir, 0.22.0'da da aynı.
- Açık kalan: gerçek kol ve telefonda denenmedi. Oyunu kapatırken yerdeki eşya için uyarı yok.

### 2026-12-30, 0.22.1: Atılma ve dinlenme kare hızından bağımsız
- Yapılan: atılmanın bir karedeki yolu 0,5 m'lik parçalarla denetlenir. Evine dönemeyen canavar her kare hızında 12,5 saniyede yerleşir (`denge.json: akil.donus_sn`).
- Neden: 30 karede CHR_005 60 denemede 15, 15 karede 58 kez duvardan geçiyordu; 10 karede CHR_001 de 15 kez. `rests` sayacı her karede sabit 0,016 artıyordu.
- Dokunulan sistemler: hareket, canavar aklı.
- Sınama ve sonucu: `bolum_atilma.gd` ve `bolum_dinlenme.gd` (düzeltmeden önce düştü, sonra geçti); dokunus, maymun, boss2, yetenek (CHR_001, CHR_005) yürüyüşleri 0 hata.
- Açık kalan: canavar hücumlarında aynı hata olabilir, denenmedi. Gerçek aygıtta denenmedi.

### 2026-12-30: Derlemeye dört tam yürüyüş, tam kimlik kilidi
- Yapılan: `tests/yuruyus.sh` (boss2, eski, degis, durus) derlemeye eklendi. Kimlik kilidi 120'den 989'a çıktı (946 etkin, 43 kaldırılmış; 2 planlı dışarıda). Python kitaplıklarının sürümü `tools/requirements.txt`te.
- Neden: bütün sahneyi açan yürüyüşlerin yalnız dördü (yol3, yol4, dokunus, maymun, `run.gd` içinden) otomatik koşuyordu; belge hiçbirinin koşmadığını yazıyordu, düzeltildi.
- Dokunulan sistemler: derleme ve araçlar. Oyun değişmedi, sürüm numarası aynı.
- Sınama ve sonucu: dört yürüyüş geçti; olmayan sınama adı betiği kırıyor (denendi). `requirements.txt` yalnız deneme kipinde (`--dry-run`) çözüldü, Blender kurulup model üretilmedi.
- Açık kalan: boss3, boss4, son, sonrasi, dunya, olay, yetenek yürüyüşleri derlemede yok.

### 2026-12-30, 0.22.0: Yalnız İngilizce
- Yapılan: 21 Türkçe kişi adı konuşma, görev, mektup, eşya, canavar ve web açılış yazılarında İngilizce oldu (liste: DECISIONS K-22). Dil düğmesi, `tr` sütunu ve `baslik_tr.webp` kaldırıldı. GDD'deki kişi adları da yenilendi.
- Neden: kullanıcı istedi.
- Dokunulan sistemler: arayüz ve ayarlar, yazılar, hikâye verisinin iç adları, web açılışı. Oyun kaydının biçimi değişmedi; ayar dosyasından `language` çıktı.
- Sınama ve sonucu: `hizli.sh` 376 sınama, 0 hata; yenisi Türkçe ayarlı oyuncunun İngilizce açıldığını ve öteki ayarlarının kaldığını denetler. `ekran_duzen.gd` fare ve dokun, dört en-boyda 0 kusur. eski, son, sonrasi, durus ve dunya (1, 2, teslim, iade) yürüyüşleri temiz. Resimle bakılanlar: ayarlar, satıcı, görevler, köy, son konak.
- Açık kalan: gerçek telefonda ve Windows'ta denenmedi. `dunya_oyun.gd` `DUNYA` değişkeni verilmeden koşarsa düşer (eski kodda da).

### 2026-12-30, 0.21.3 (PR 51): Bilinen altı hata (H1-H6)
- Yapılan: H1 uyanmış söz yeni yuvayı engeller, eskiden bozulmuş eşyanın sözü geri gelir. H2, H3 kaçınılan ya da bloklanan darbe etki bırakmaz, vampiri beslemez; tuzaklar da öyle. H4 dokunulmaz canavar süreli hasardan can kaybetmez, ondan can ve mana emilmez. H5 Ana Zemberek sağ tık bırakılınca boşalır. H6 web açılışı eski pakette beklemez, yenileme düğmesi çıkar; yeni dosya eskisinden kısaysa da hemen anlaşılır.
- Neden: kullanıcı istedi.
- Dokunulan sistemler: eşya ve tezgâh, savaş, tuzak, Saatçi, açılış, paketler. Kayıt biçimi değişmedi.
- Sınama ve sonucu: her hata önce sınamada gösterildi, sonra düzeltildi. `hizli.sh` 375 sınama, 0 hata (önceki bir koşuda `test_konak4_yuruyusu` rastlantıyla düştü). boss2, boss3, boss4, son, yetenek, eski, maymun, dokunus, degis, bayat yürüyüşleri temiz. `dene.mjs` oturumda sahte dosyalarla koştu; gerçek derlemeyle Actions'ta koşar.
- Açık kalan: `yol4_oyun.gd` rastlantıyla düşüyor (0.21.2 kodunda da). Gerçek fare ve telefonda denenmedi. H4 yüzünden boss dövüşleri biraz uzayabilir (tahmin).

### 2026-12-30, sürüm değişmedi: Kalıcı belgeler
- Yapılan: `CLAUDE.md` sonuna çalışma kuralları eklendi; `docs/` altında altı yeni belge oluşturuldu.
- Neden: her yeni oturum mimariyi ve kuralları belgelerden okuyarak başlasın.
- Dokunulan sistemler: yalnız belgeler. Kod değişmedi, oyun sürümü 0.21.2 kaldı.
- Açık kalan: analizde bulunan altı hata (bir alttaki kayıt).

### 2026-12-30, sürüm değişmedi: Salt okuma mimari analizi
- Yapılan: proje 14 başlıkta kod okunarak incelendi. Hiçbir dosya değişmedi.
- Neden: kullanıcı, çalışan oyuna dokunmadan yapının anlaşılmasını istedi.
- Dokunulan sistemler: yok. Bulgular kod okumaya dayanır.
- Açık kalan: bulunan altı hata `SYSTEM_INVENTORY.md` içindedir. Kullanıcı düzeltilmelerini şimdilik istemedi.

### 2026-12-30, 0.21.2 (PR 49): Alınmamış koli kayıtta saklanır
- Yapılan: Ölü Mektuplar Dairesi'nde biten katın alınmamış kolisi kayda yazılır, oyun kapanırsa açılışta verilir.
- Neden: katı bitirip koliyi almadan oyunu kapatan oyuncu ödülünü kaybediyordu. 0.21.0'da bu, karar bekleyen konu olarak yazılmıştı.
- Dokunulan sistemler: oyun sonu katları, kayıt.
- Sınama ve sonucu: 371 sınama, 0 hata; `sonrasi_oyun` yürüyüşü, 0 hata.
- Açık kalan: gerçek telefonda deneme yazılı değil.

### 2026-12-30, 0.21.1 (PR 46, 47, 48): Web sesinin ölçülmesi
- Yapılan: `?ses=1` ses deneyi önce kendi kare saatine geçirildi (PR 46), sonra kare kare beklemeye alındı (PR 47). Kahraman paketi beklenirken de zamanlayıcı yerine kare sayılmaya başlandı (PR 48).
- Neden: 0.21.0'daki ses düzeltmesini yayındaki sayfada doğrulamak. Zamanlayıcının bırakılma sebebi ayrıntısıyla kayıtta yok.
- Dokunulan sistemler: web sesi deneyi, web'de paket bekleme.
- Sınama ve sonucu: ses canlı sayfada bir bulut tarayıcısında ölçüldü, 22 ölçümün 22'si doğru.
- Açık kalan: gerçek telefonda ses ölçülmedi.

### 2026-12-30, 0.21.0 (PR 45): Ses, görüntü, dokunmatik ve oynanış taraması
- Yapılan: iş beş kolda yürüdü (web sesi, sesler, ekran, görüntü, hata). Web sesi geldi; Tavuk, Nine ve Saatçi'nin derlenmeyen yetenek görüntüleri düzeldi; ölünce takılan ekran, telefonda yazı ve düğme boyları, geri tuşu, karanlık bölgeler, eski kayıtların açılması ve görev hataları düzeltildi.
- Neden: web'de ses yolları kodla ekleniyordu (`add_bus`) ve bu bütün sesi susturuyordu. Kayıp yetenek görüntüleri 0.20.0'dan kalan bir hataydı. Taramayı başlatan istek bu kaynaklarda yazılı değil.
- Dokunulan sistemler: ses, web sayfası, dokunma, ekranlar, yetenek görüntüleri, kayıt, görevler, karo ve bölge görünümü.
- Sınama ve sonucu: 681 ses ölçüldü. Her betiği derleyen `tests/derle.gd` ile ekran, dokunma akışı ve eski kayıt sınamaları eklendi. Toplam sınama sonucu kayıtta yok.
- Açık kalan: alınmayan kat kolisi için karar (0.21.2'de çözüldü).

### 2026-12-30, 0.20.0 (PR 44): Oyun sonu, hikâye ekranları, denge, hafiflik (T-F15, T-F16)
- Yapılan: Ölü Mektuplar Dairesi (sonsuz katlar), Kayıp Eşya, mektupların kapanışı; dünyanın denemeye ve sona göre değişmesi; denge ayarı; açılışın hafiflemesi. İşin çoğu 29 Aralık akşamı commit edildi, 30 Aralık'ta birleşti.
- Neden: GDD'nin son iki kartı. Denge, bot ölçümlerine göre değişti.
- Dokunulan sistemler: oyun sonu, hikâye, menü, yetenek ve boss sayıları, web paketleri, kalite seçimi, yol bulma, bölge geçişi.
- Sınama ve sonucu: bütün oyun botla ölçüldü (tablolar `docs/gdd/19_zorluk.md`). Ana indirme 25 MB'tan 17 MB'a indi, her bölge düşük kalitede 200 bin üçgenin altında.
- Açık kalan: dengeyi insan denemedi; gerçek telefonda ve zayıf bilgisayarda ölçüm yok. MAP_001'e girişten 3 saniye sonra bir kez 1,4 saniyelik takılma görüldü, sebebi bulunmadı. BOS_005 yalnız planlı.

### 2026-12-29, 0.19.0 (PR 43): Son bölüm, iki son, Saatçi, zorluklar (T-F14, T-F15 D1-D3)
- Yapılan: 4. bölüm açıldı (sekiz canavar, beş görev, Son Posta Müdürü, iki son); beşinci kahraman Saatçi; Kâbus ve Cehennem denemeleri. İş 28 Aralık gecesi başladı.
- Neden: `TAM.md` planının sıradaki kartları; hikâye baştan sona oynanır hâle geldi.
- Dokunulan sistemler: bölge, boss, görev, kahraman, zorluk, kayıt (v3: deneme başına görev, geçit, boss), eşya, son ekranı, web paketi (4. perde ikiye bölündü).
- Sınama ve sonucu: teslim akışı fare, tuş ve dokunuşla sınandı (`tests/son_oyun.gd`); dövüş ve zorluk botları yazıldı. Bunlar koliye yürünemeyen bir kilidi ve betik hatalarını ortaya çıkardı, düzeltildi. Toplam sonuç kayıtta yok.
- Açık kalan: MAP_005 düşük kalitede 211 bin üçgendi, hedef 200 bin (0.20.0'da çözüldü).

### 2026-12-28, 0.18.0 (PR 42): Mezarcı Nine ve 4. bölümün yerleri (T-F14 ilk dalga)
- Yapılan: dördüncü kahraman Mezarcı Nine; 4. bölümün yer, tuzak, canavar ve son boss modelleri.
- Neden: T-F14 iki dalgaya bölündü; önce görünüş, sonra davranış.
- Dokunulan sistemler: kahraman, yetenek türleri, modeller, bölge mekanikleri, sınama düzeni.
- Sınama ve sonucu: sınamalar `tests/hizli.sh` ile üç pay yan yana koşmaya başladı (yaklaşık 40 sn). Sonuç kayıtta yok.
- Açık kalan: 4. bölümün haritaları kapalıydı (0.19.0'da açıldı).

### 2026-12-28, 0.17.0 (PR 41): Buz Madeni ve Buzdolabı Şövalyesi (T-F13)
- Yapılan: 3. bölüm (yedi canavar, Alttaki Ustabaşı, beş görev), üçüncü kahraman, kahraman başına ayrı paket.
- Neden: planın sıradaki kartı; düşük kalitede sade karo ve duvarlar üçgen yükünü düşürmek için eklendi.
- Dokunulan sistemler: bölge, canavar, boss, kahraman, web paketleri. BOS_002 arena dayanımı 5.4'ten 3.4'e indi (sebebi kayıtta yok).
- Sınama ve sonucu: 2. ve 3. bölümde üçgen yükü en çok 200 bin ölçüldü. Baştan sona yürüyüş sınaması eklendi; sonucu kayıtta yok.
- Açık kalan: MAP_007'de 341 bin üçgen, zayıf bilgisayarda denenmedi (üçgen yükü 0.20.0'da çözüldü).

### 2026-12-28, 0.16.0 (PR 40): Mantar Ormanı ve Tavuk Büyücüsü (T-F12)
- Yapılan: 2. bölüm (yedi canavar, Parşömen Ana, altı görev, mektup günlüğü, bölge mekanikleri) ve ikinci kahraman. Dip dibe atışın beklemeyi atlatması düzeldi.
- Neden: planın sıradaki kartı. Perde sesleri ayrı pakete alındı, ana web paketi sınırı 24'ten 27 MB'a çıktı.
- Dokunulan sistemler: bölge, canavar aklı, boss, görev, günlük, kahraman, tuzak, web paketleri. BOS_002 arena dayanımı 3.4'ten 5.4'e çıktı.
- Sınama ve sonucu: 2. bölüm haritalarında 180 ile 416 bin arası üçgen ölçüldü. Sınama sonucu kayıtta yok.
- Açık kalan: üçgen yükü yüksekti (0.17.0'da 200 bine indi).

### 2026-12-28, 0.15.0 (PR 39): Eşya, yetenek ve canavar derinliği (T-F09, T-F10, T-F11)
- Yapılan: 118 yeni eşya, tezgâh, kahraman ekranı, yan görevler, 30 yetenek, durum etkileri, üç canavar, iki tuzak. Seviye sınırı 15'ten 30'a çıktı.
- Neden: `TAM.md` Aşama 2, "temel oynanışı derinleştir". Canavar can çarpanı 2.0 denge benzetimiyle birlikte geldi.
- Dokunulan sistemler: eşya, savaş kuralları, yetenek motoru, kayıt (çok kahraman), görev, web paketleri.
- Sınama ve sonucu: ganimet ve denge benzetimi, dayanım denemesi yapıldı; sonuçların özeti kayıtta yok.
- Açık kalan: MAP_012 ve MAP_016 o sırada kapalı deneme bölgesiydi.

### 2026-12-28, 0.14.0 (PR 38): Olay katmanları, arayüz, sesler (T-F06, T-F07, T-F08)
- Yapılan: adım, vuruş, ölüm, yetenek ve ganimet görüntüleri; çizilmiş arayüz; 120 ses ve 12 müzik.
- Neden: `TAM.md` Aşama 1, "görüntü, detay, hız".
- Dokunulan sistemler: olay sahnesi, arayüz, ses, web boy sınırı (20'den 24 MB'a).
- Sınama ve sonucu: kasabada çizim sayısı 145'ten 112'ye indi. Diğer sınama sonucu kayıtta yok.

### 2026-12-28, 0.13.0 (PR 37): Yıkım sistemi ve hızlı açılış (T-F05, T-F17)
- Yapılan: kırılan sütun, mezar, duvar ve fenerler, düşen tavan taşı; küçük web paketi ve yeni yükleme sayfası.
- Neden: yıkım planın kartıydı; hızlı açılışın gerekçesi kayıtta yok.
- Dokunulan sistemler: süsler, tuzak ve boss bağları, web paketi, açılış sahnesi.
- Sınama ve sonucu: indirme 113 MB'tan 24,5 MB'a indi. Her süs türünün kırılışı için sınama yazıldı; sonucu kayıtta yok.
- Süreç kararı: kullanıcı "Sormadan ekle" dedi; sınamaları geçen kart sorulmadan ana dala eklenir.

### 2026-12-28, 0.12.0 (PR 36): Bütün bölgeler yeni görüntüde, ana dil İngilizce (T-F04)
- Yapılan: kasaba, mezarlıklar, yeraltı mezarı ve arena boyandı; eski görüntü silindi; oyun İngilizce açılır.
- Neden: 0.10.0'daki örnek görüntü bütün oyuna yayıldı. Dil kararının gerekçesi kayıtta yok.
- Dokunulan sistemler: bölge görünümü, köylüler, eşya, sandık, tuzak modelleri, dil (eski kayıtlar korunur).
- Sınama ve sonucu: görüntü bütçesi yol boyunca ölçülmeye başladı; sonuç kayıtta yok.

### 2026-12-27, 0.11.0 (PR 35): İskeletli kahraman ve canavarlar (T-F03)
- Yapılan: Kurye, üç canavar ve Mezar Bekçisi yeni boyalı modeller ve iskelet animasyonları aldı.
- Neden: planın sıradaki kartı. Kullanıcı onaylamadan ana dala ekleme yapılmayacaktı.
- Dokunulan sistemler: kahraman ve canavar modelleri, ölüm görüntüsü.
- Sınama ve sonucu: kayıtta yok.
- Açık kalan: eski bölgelerin görüntüsü (0.12.0'da yenilendi).

### 2026-12-27, 0.10.0 (PR 34): Hız ölçümü ve örnek köşe (T-F01, T-F02)
- Yapılan: çizim ve kare ölçümü, kendiliğinden kalite, boyanmış küçük mezarlık köşesi (MAP_010).
- Neden: yeni görüntü bütün oyuna yayılmadan önce kullanıcı küçük bir örnekte görsün diye karar noktası kondu.
- Dokunulan sistemler: ölçüm, kalite ayarı, menü, modeller.
- Sınama ve sonucu: görüntü bütçesi ölçülür; sayılar kayıtta yok.
- Açık kalan: kullanıcı kararı (sonraki kart aynı gün yapıldı).

# İlk sürümler (hepsi 2026-12-27)
Sürüm başına sınama sonucu kayıtta yok; `DURUM.md` o sırada çoğu kart için "telefonda denenecek" diyordu.

### 21:54 ile 22:05, sürüm değişmedi (PR 32, 33): Tam sürüm planı
- Yapılan: Steam sona ertelendi, tam sürüm yolu yazıldı; ardından GDD'ye resim gibi görüntü, detay, yıkım ve zayıf bilgisayar bütçesi eklendi, mağaza işleri plandan çıktı.
- Neden: hedef "en zayıf Windows bilgisayarda bile akıcı" olarak yazıldı.

### 21:09 ile 21:45, 0.9.1 ile 0.9.6 (PR 25-31): Bilgisayara uyarlama (T-S01..T-S07)
- Yapılan: fare ve klavye (0.9.1, PR 25), görüntü kalitesi (0.9.2, PR 26), fareyle çanta, benzersiz eşya ve set (0.9.3, PR 27), tuzak, Mezarlık Yolu, geçit ekranı ve harita (0.9.4, PR 28), oyun kolu ve tuş atama (0.9.5, PR 29), Windows indirmesi ve tarayıcıdaki tuş adı hatası (0.9.6, PR 30, 31).
- Neden: kullanıcı hedefi Android'den Windows'a, kontrolü fare ve klavyeye çevirdi. Dokunmatik, telefondan deneme için kaldı.
- Açık kalan: Windows sürümünün gerçek bilgisayarda denenmesi (T-S08) karar noktasıydı; sonucu kayıtta yok.

### 20:32 ile 20:51, 0.0.18 ile 0.9.0 (PR 18-24): Modeller, zindan, menü, demo (T-R14..T-R20)
- Yapılan: Blender ile kodla üretilen modeller (0.0.18-0.0.20), yeni canavar davranışları (0.0.21), Yeraltı Mezarı ve üç evreli Mezar Bekçisi (0.0.22), menü, ayar, ışık ve müzik (0.0.23), Android demosu (0.9.0).
- Neden: demo planının kartları.
- Açık kalan: müzik, zorluk ve düğme yerleri için kullanıcı görüşü bekleniyordu; T-R13 karar noktasının (30 dakika oynama) sonucu kayıtta yok.

### 19:52 ile 20:12, 0.0.9 ile 0.0.17 (PR 8-17): Aksiyon RPG'ye dönüş (T-R01..T-R12)
- Yapılan: GDD Diablo 2 tarzına çevrildi (PR 8). Elle saldırı ve küreler, canavar öbekleri, seviye ve nitelikler, büyük harita, ganimet ve çanta, yetenek ağacı, iksir ve kayıt, Fenerli Köy, görevler (PR 9-17).
- Neden: tür değişti; dalgalar, otomatik ateş ve üç kart ekranı bu yüzden kalktı. Kararın gerekçesi kayıtta yok.
- Açık kalan: ROM_001'in kalıcı delikleri canavarları çok yutuyor; not `DURUM.md`de hâlâ duruyor.

### 18:45 ile 19:36, 0.0.1 ile 0.0.8 (PR 1-7): İlk oynanır sürüm (T-D01..T-D08)
- Yapılan: GDD, kimlik sistemi, iskelet ve derleme hattı (0.0.1, doğrudan ana dala). Hareket ve kamera, çöken karolar, düşme ve ölüm, düşman sürüsü, silah, seviye kartları, vuruş hissi (0.0.2-0.0.8, sırayla PR 1-7).
- Neden: demo planının ilk kartları; oyun o sırada roguelite idi.
- Sınama ve sonucu: web sürümü telefonda açıldı (T-D01). 5 dakikalık bot turunda 144 düşman silahla öldü, 249'u boşluğa düştü.
