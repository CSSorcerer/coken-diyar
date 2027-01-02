# KARARLAR

Kalıcı kararlar ve sebepleri. En yeni üstte. Bir karar değişirse eskisi silinmez, "değişti" diye işaretlenir ve yenisi eklenir.

**Kim** satırı üç şeyden biridir: *Kullanıcı* (kendi sözüyle), *Geliştirme* (iş sırasında verilmiş, belgede ya da kodda yazılı), *Koddan görülen* (kod böyle, kararın kaydı bulunamadı).

**Yeni kayıt biçimi:** numara ve başlık, tarih, kim, karar, sebep, etkilediği sistemler.

## K-38 Tarayıcının geç kayıt hatası sayfada izlenir
- **Tarih:** 2027-01-02, 0.26.1. **Kim:** Kullanıcı altı işi seçti ("Hepsini yap"); yolu Geliştirme seçti.
- **Karar:** Motor bu hatayı oyuna vermez; sayfa (`kabuk.html`) depo işlemlerini kendisi izler, oyun sorar. Kayıt biçimi değişmedi. Hata sürerken sekme kapanırsa tarayıcı da sorar. K-24'ün webdeki eksiğini kapatır.

## K-37 Grafik: hazır ayar her şeyi belirler, elle seçilen üstündür
- **Tarih:** 2027-01-01, 0.26.0. **Kim:** Kullanıcı bütün AA grafik ayarlarını ve ayak izlerini istedi; hangilerinin nasıl yapılacağını Geliştirme seçti.
- **Karar:** Dört hazır ayar `data/grafik.json`da her seçeneğin sırasını söyler. Oyuncunun tek tek seçtiği hazır ayarın üstündedir; hazır ayar yeniden seçilince ona bağlı olanlar bırakılır, ekran ve renk ayarları kalır. Model ve canavar ağları yine üç kademelidir (Ultra = High'ın ağları).
- **Sebep:** Low'un bedeli artmasın: pahalı işlerin hepsi Low'da kapalıdır ve düğümü hiç kurulmaz. Fener gölgesi çizim sayısını üçe katladığı için yalnız Ultra'dadır.
- **Motorun sınırı:** Compatibility çizicide SSAO, parlama, MSAA ve anizotropik süzme hazırdır; hacimsel sis, ekran yansıması, FXAA, alan derinliği ve hareket bulanıklığı yoktur, kendi gölgelendiricimizle yapıldı. Alan derinliği ekran satırına göredir (kamera sabit eğik). TAA, DLSS, FSR ve ışın izleme bu çizicide yoktur, eklenmedi.
- **Etkiler:** ayarlar, görüntü, ayak izi. Ayar dosyasına `grafik` alanı eklendi; oyun kaydı değişmedi.

## K-36 Şimdilik yapılmayacaklar
- **Tarih:** 2027-01-01. **Kim:** Kullanıcı (rapordaki önerileri onayladı).
- **Karar:** Başarımlar, bulut kaydı, yeni bölüm ve altıncı kahraman şimdilik yok. Gerçek aygıt, oyun kolu, insanla denge, ses dinleme ve kalite turu denemelerini kullanıcı zamanı gelince kendisi ister.

## K-35 Zorlukta azalan öğe hasarı yazılır
- **Tarih:** 2027-01-01, 0.25.14. **Kim:** Kullanıcı önerimizi onayladı.
- **Karar:** Ateş, buz, ışık ve zehrin Nightmare'de %10, Hell'de %20 az vurması yetenek kâğıdında yazar. Güç değişmedi. Sayılar `denge.json: canavar_direnc`ten okunur.

## K-34 Duvar arkasına ve gömülüye vuran yetenekler kalır
- **Tarih:** 2027-01-01. **Kim:** Kullanıcı ("şimdilik kalsın" önerisini onayladı).
- **Karar:** 53 yeteneğin duvar arkasına, 45'inin gömülü canavara vurması hata sayılmaz, dokunulmaz.

## K-33 Yalnız yürüyen hızlı kanar
- **Tarih:** 2027-01-01, 0.25.14. **Kim:** Kullanıcı önerimizi onayladı.
- **Karar:** 1,5 kat kanama, canavar gerçekten yol alırken işler (son 0,15 saniyede kıpırdadıysa). Duran düz kanar; yavaşlatılmış ama yürüyen de hızlı kanar.
- **Etkiler:** Kurye'nin sicimi (SKL_045), Chicken Mage'in diken yelpazesi (SKL_120) duran hedefte zayıflar. Denge yeniden ölçülmedi.

## K-32 SET_002 ve SET_003 Kurye'nindir
- **Tarih:** 2027-01-01, 0.25.14. **Kim:** Kullanıcı önerimizi onayladı.
- **Karar:** İki setin altı parçası yalnız CHR_001'e düşer. Kimlikler değişmedi; başka kahramanların elindeki parçalar silinmez, takılır ve sayılır.

## K-31 Bölünenin ödülü paylaşılır
- **Tarih:** 2027-01-01, 0.25.14. **Kim:** Kullanıcı önerimizi onayladı; paylaşma biçimini Geliştirme seçti.
- **Karar:** Tecrübe parçalara eşit bölünür. Ganimet bölünmez, son ölen parçadan, bölünmemiş canavarınki gibi (rütbesiyle) bir kez düşer. Parça doğacak yer yoksa ödülü bölünen verir.
- **Sebep:** yarım eşya olmaz; şampiyonun kesin ganimeti de ikiye katlanmaz.
- **Etkiler:** 4. perdenin tecrübesi bir parça düşer; denge yeniden ölçülmedi.

## K-30 Görev altını zorlukla canavar altını kadar büyür
- **Tarih:** 2027-01-01, 0.25.13. **Kim:** Kullanıcı düzeltilmesini istedi; ölçüyü Geliştirme seçti.
- **Karar:** görev altını Nightmare'de 3, Hell'de 7 katıdır (GDD 19'un altın çarpanı, `denge.json: zorluk.ganimet`). Taş ödülü her denemede bir kademe artar (en çok 3). Yetenek ve nitelik puanı aynı kalır, GDD 19 gereği her denemede yeniden verilir. Eşya ödülü zaten kahramanın seviyesindendir.
- **Sebep:** yeni sayı icat etmeden, görevin canavar altınına oranı Normal'deki gibi kalır. Puanı büyütmek kahramanı hesaplanan yokuşun dışına çıkarırdı.
- **Etkiler:** görev defteri, ödül, ekonomi. Zorluk dengesi yeniden ölçülmedi.

## K-29 Son açılan pencere kazanır
- **Tarih:** 2027-01-01, 0.25.9. **Kim:** Kullanıcı T5'in düzeltilmesini istedi; yolu Geliştirme seçti.
- **Karar:** Oyun ikinci kez açılınca eski pencere kaydeder, durur ve "Play here" düğmeli bir yazı gösterir; yenisi o kayıtla açılır. Oyuncuya önceden sorulmaz. Kaydedemeyen pencere kapatılmaz, yenisi bekler. Cevap vermeyen pencere bilgisayarda 10, webde 9 saniye beklenir, sonra yazması kapatılır.
- **Sebep:** telefonda arkada unutulan sekme yüzünden her açılışta soru çıkmasın. Dosya kilidi çöküşte kalır; kapıyı işletim sistemi, web kilidini tarayıcı kendisi bırakır. Kayıt biçimi değişmedi.
- **Etkiler:** açılış, kayıt, web sayfası.

## K-28 Slow Wick'in yanığı bir borçtur, yığın değildir
- **Tarih:** 2027-01-01, 0.25.8. **Kim:** Geliştirme (kullanıcı T15'in düzeltilmesini istedi).
- **Karar:** SKL_034 ışık hasarının yazılan payını 3 saniyeye yayılan bir toplam olarak ekler (`status.gd apply`, `owed`). Üç yığın sınırına takılmaz, ödenmeden silinmez, başka yanıkları büyütmez ve uzatmaz.
- **Sebep:** yığın kuralı payı bozuyordu: ışın ve hale payın yaklaşık yarısını, sık atılan Light Chain iki katını yakıyordu. K-27'ye göre yazılan davranış işlemediği için kod düzeldi.
- **Ölçü (tek kukla, SKL_034 10. seviye, darbe + yanık toplamı):** SKL_030 ışını +%38, SKL_035 halesi +%34, SKL_033 feneri +%7, SKL_019 +%2, beklemesi doldukça atılan SKL_032 −%36. 1. seviyede ışın +%6, SKL_032 −%9.
- **Menzil ve aralar:** oynanış değişmedi, kâğıt düzeldi. Yazılan menzil merminin değdiği en uzak yerdir (yol ve merminin kalınlığı). Yandaşın arası ortalamadır. Güvercinde yazan, iki dalış arası dinlenmedir; dalışın yolu hedefe göre eklenir.
- **Etkiler:** Kurye'nin fener ağacı, yetenek kâğıdı. Yeniden denge ölçümü yapılmadı.

## K-27 Kâğıt ile oyun çelişince güç korunur
- **Tarih:** 2027-01-01, 0.25.3. **Kim:** Geliştirme (kullanıcı hataların bulunmasını istedi, denge değişikliği istemedi).
- **Karar:** Yazılan davranış hiç işlemiyorsa (menzil, blok, mum) ya da bedelsiz işliyorsa kod düzelir. Kod bilinçli bir kuralı uyguluyor ve kâğıt onu söylemiyorsa (yığılma, sersemliğin kendi darbesini büyütmesi) kâğıt düzelir.
- **Etkiler:** yetenek, denge. Moth Prayer ve Standing Order'ın sürekli bedelsiz işlemesi bittiği için Nine ve Şövalye bir parça zayıflar; yeniden denge ölçümü yapılmadı.

## K-26 Çanta ve sandık dolmaz
- **Tarih:** 2027-01-01, 0.25.1. **Kim:** Kullanıcı ("inventory'yi sınırsız yap, oyuncular sıkıntı çekmesin"). Sandığın da sınırsız olması, süzgeç ve topla düğmeleri Geliştirme'nin yorumu.
- **Karar:** Genişlik 10 kare kalır, satırlar gerektikçe aşağı uzar, ekran kaydırılır. "Çanta dolu" diye bir durum yoktur: satın alma, kumar, geri alma, görev ödülü, koli, yerden toplama ve eşya çıkarma yer yüzünden takılmaz.
- **Kayıt biçimi:** değişmedi (`x`, `y`). Eski kayıtta sığmadığı için `kenar`da bekleyen eşya ilk açılışta çantaya döner; tanınmayan eşya beklemeye devam eder (K-24).
- **Hız:** ekranda yalnız görünen satırlar kurulur (`S/ui/lazy_leaf.gd`). 2000 eşyada bu makinede çanta 12 ms'de açılır, kayıt 16 ms ve 233 KB'dir; web ve telefonda daha yavaştır.
- **Etkiler:** eşya, satıcı, sandık, tezgâh, görev, Dead Letter Office, kayıt.

## K-25 İki ek boss ana yolun dışındadır
- **Tarih:** 2026-12-31, 0.24.0. **Kim:** Kullanıcı ikisinin yapılmasını istedi, ayrıntı vermedi; tasarımın tamamı Geliştirme.
- **Karar:** BOS_005 The Sorting Engine, Dead Letter Office'in her beşinci katındadır (görev QST_030). BOS_006 No Fixed Address yalnız Nightmare ve Hell'dedir: Mother Vellum yenilince Edric'in QST_031'i MAP_031'in taşını uyandırır. İkisi de yenilmeden oyun biter; hikâyeyi, perdeleri ve sonları değiştirmez.
- **Sebep:** kimlikler planlıydı ama bütün perdeler doluydu. Biri oyun sonunu, öteki tekrar oynayışı zenginleştirir.
- **Kurallar:** güvenli yer altın yanar ve yürüyerek yetişilir. Ek boss köyün nüfusuna sayılmaz (`core/world.gd`). Benzersizleri yalnız kendilerinden düşer (`yalniz_boss`). MAP_031 ayrı web paketidir (paket 6).
- **Etkiler:** boss, oyun sonu, görev, ganimet, seyahat, paketler.

## K-24 Oyuncunun kaydı hiçbir durumda sessizce kaybolmaz
- **Tarih:** 2026-12-31, 0.23.0. **Kim:** Kullanıcı istedi (eksik listesi), ayrıntıyı geliştirme seçti.
- **Karar:** Açılamayan ya da daha yeni sürümlü dosya `save_kept_<neden>_<özet>.json` adıyla saklanır; saklanamazsa üstüne yazılmaz. Tanınmayan eşya kayıtta kenarda durur. Yazma hatası oyuncuya söylenir. Saklanan dosyalar kendiliğinden silinmez.
- **Kayıt biçimi:** sürüm 3 kaldı. Yalnız isteğe bağlı alan eklendi: kahramanda `kenar`, üst düzeyde `sandik_kenar`, eşyada `kenar`.
- **Hata raporu:** hiçbir yere gönderilmez, yalnız oyuncu kopyalar. Klasör, kullanıcı, bilgisayar ve kahraman adları silinir.

## K-23 Atılma sütundan ve duvardan geçmez
- **Tarih:** 2026-12-30, 0.22.1. **Kim:** Geliştirme.
- **Karar:** Beş kahramanın atılması da her kare hızında sütunda ve duvarda durur; Saatçi (CHR_005) ayrıcalıklı değildir. Boşluk aşılmaya devam eder. Işınlanma yetenekleri (SKL_224 gibi) bu kuralın dışındadır.
- **Sebep:** `gdd/18` Saatçi için yalnız "anında atlar" der, sütundan söz etmez. 60 karede zaten geçmiyordu; 30 karede 60 denemenin 15'inde geçiyordu.

## K-22 Oyun yalnız İngilizcedir
- **Tarih:** 2026-12-30, 0.22.0. **Kim:** Kullanıcı ("herhangi Türkçe herhangi bir ad varsa hepsini İngilizceye çevir. Hatta Türkçeyi tamamen sil. Türkçe dilini kaldır.").
- **Karar:** Türkçe dil seçeneği, `tr` yazı sütunu ve Türkçe başlık resmi kaldırıldı. Ekrandaki kişi adları da İngilizcedir; yeni içerikte Türkçe kişi ya da yer adı kullanılmaz. K-12'nin yerini alır.
- **Kapsam dışı:** kod, dosya adları, yorumlar ve belgeler Türkçe kalır. Kimlikler, yazı anahtarları, oyun kaydı ve kayıt klasörünün adı değişmedi. Ayar dosyasındaki eski `language` artık okunmaz ve yazılmaz.
- **Yeni adları geliştirme seçti.** Bir kişi her yerde aynı adı taşır:

| Kim | Eski | Yeni |
|---|---|---|
| NPC_001, satıcı | Husnu | Hobb |
| NPC_002, şifacı | Nermin | Nell |
| NPC_003, bilge | Rifat | Aldous |
| NPC_005, konakçı | Idris | Edric |
| NPC_006, otacı | Sabiha | Sorrel |
| NPC_007, lamba hemşiresi | Zehra | Lucy |
| NPC_008, dokuz parmaklı | Cemal | Clem |
| NPC_009, kayıkçı | Nazli | Merrin |
| NPC_010, ateşçi | Yusuf | Silas |
| NPC_011, pullu kız | Elif | Wren |
| BOS_004, Posta Müdürü | Halim | Hallam |
| Mektuptaki kedi | Mustafa | Mortimer |
| Madenciler | Halil, Bekir, Osman, Musa, Kadir, Ibrahim | Harvey, Becket, Oswald, Moses, Conrad, Abram |
| Adlı canavarlar | Mouldy Hasan, Echo Emine, Brine Riza | Mouldy Horace, Echo Emmeline, Brine Reuben |

- **Etkiler:** yazılar, ayarlar, menü, web açılışı, sınamalar.

## K-21 Altı hata düzeltilir
- **Tarih:** 2026-12-30, 0.21.3. **Kim:** Kullanıcı ("Evet, bilinen 6 hatayı düzelt").
- **Karar:** H1-H6 düzeltildi; K-19'un yerini alır. Uyanmış rün sözü eşyayı mühürler: yeni yuva açılmaz.
- **Etkiler:** eşya, savaş, tuzaklar, Saatçi, web açılışı.

## K-20 Kalıcı belgeler
- **Tarih:** 2026-12-30. **Kim:** Kullanıcı.
- **Karar:** Her oturumda önce `CLAUDE.md` ve ilgili sistem belgesi okunur. Var olan belgelerin üzerine yazılmaz.
- **Sebep:** Var olan sistemler anlaşılmadan değiştirilmesin.

## K-19 Altı hataya şimdilik dokunulmaz (değişti: K-21)
- **Tarih:** 2026-12-30. **Kim:** Kullanıcı ("Şimdilik dokunma").
- **Karar:** Analizde bulunan H1-H6 kullanıcı istemeden düzeltilmez.
- **Sebep:** Belirtilmedi.

## K-18 Alınmamış kat kolisi kayıtta saklanır
- **Tarih:** 2026-12-30, 0.21.2. **Kim:** Kullanıcı ("Saklansın").
- **Karar:** Dead Letter Office'te kat bitip koli alınmadan oyun kapanırsa koli açılışta verilir. Ölünce yine kaybolur.
- **Etkiler:** oyun sonu, kayıt.

## K-17 Ses yolları yalnız dosyada kurulur
- **Tarih:** 2026-12-30, 0.21.0. **Kim:** Geliştirme.
- **Karar:** Ses yolları `default_bus_layout.tres`te durur, kodda `add_bus` çağrılmaz.
- **Sebep:** Godot'nun web hatası (godotengine/godot#119026) sesi hoparlörden koparıyordu; 0.20.0'a dek webde ses yoktu.
- **Etkiler:** ses, web.

## K-16 Sayılar veridedir
- **Tarih:** Kayıtta yok. **Kim:** Geliştirme (`CLAUDE.md`, `gdd/11_teknik.md`).
- **Karar:** Can, hasar, süre gibi sayılar `data/`da durur.
- **Sebep:** Denge kod değiştirmeden ayarlansın.

## K-15 Biten iş sorulmadan yayınlanır
- **Tarih:** 2026-12-28. **Kim:** Kullanıcı ("Sormadan ekle").
- **Karar:** Sınamaları geçen, istenmiş iş ana dala eklenir ve yayınlanır. İstenmemiş işi başlatma izni değildir.

## K-14 Web indirmesi paketlere bölünür
- **Tarih:** 2026-12-28 ve sonrası, 0.13.0'dan başlayarak. **Kim:** Geliştirme, kullanıcının yavaş açılış geri bildirimi üzerine.
- **Karar:** Ana paket küçük kalır; bölümler ve kahramanlar arkada iner. Sınırlar ana pakette 18 MB, ötekilerde 12 MB.
- **Etkiler:** açılış, yolculuk, kahraman seçimi.

## K-13 İşler alt ajanlara bölünür
- **Tarih:** 2026-12-27. **Kim:** Kullanıcı.
- **Karar:** Büyük işler parçalara bölünür, her ajan kendi kopyasında çalışır.

## K-12 Oyunun dili İngilizcedir (değişti: K-22)
- **Tarih:** 2026-12-27. **Kim:** Kullanıcı.
- **Karar:** Ekrandaki her yazı varsayılan olarak İngilizcedir. Türkçe karşılıklar yazı dosyasında durur ve başlangıç menüsünden seçilebilir.

## K-11 Her şey detaylı ve anlamlı olur
- **Tarih:** 2026-12-27. **Kim:** Kullanıcı.
- **Karar:** Her olay beş katmanla yaşanır ve her detayın bir anlamı vardır (`gdd/15_detay.md`).

## K-10 Eski görüntü kaldırıldı
- **Tarih:** 2026-12-27, 0.12.0 ile yapıldı. **Kim:** Kullanıcı.
- **Karar:** Bütün bölgeler yeni boyanmış görüntüye geçti, eskisi silindi.

## K-09 Hedef Windows, deneme web
- **Tarih:** 2026-12-27. **Kim:** Kullanıcı.
- **Karar:** Asıl ürün Windows sürümüdür, zayıf bilgisayarda da akıcı olmalıdır. Kontrol fare ve klavye. Dokunmatik, telefondan deneme için korunur. Mağaza planda yok.

## K-08 Diablo 2 tarzı aksiyon RPG
- **Tarih:** 2026-12-27. **Kim:** Kayıtta yok (`gdd/00_vizyon.md`).
- **Karar:** Oyun roguelite'tan kalıcı kahramanlı ARPG'ye çevrildi. Çok oyunculu yok.
- **Etkiler:** Bazı eski kimlikler "kaldırılmış" oldu.

## K-07 Kimlikler kalıcıdır
- **Tarih:** Kayıtta yok. **Kim:** Geliştirme (`gdd/12_kimlikler.md`).
- **Karar:** Kimlik değişmez, silinmez, yeniden kullanılmaz.
- **Sebep:** Kayıtlar içeriğe kimlikle başvurur.

## K-06 Kayıt tek JSON dosyasıdır
- **Tarih:** Kayıtta yok. **Kim:** Geliştirme.
- **Karar:** Sürüm numaralı tek dosya, yedekli yazma, eski sürümden dönüşüm.
- **Etkiler:** bütün ilerleme.

## K-05 Canavarlar düğüm değil dizidir
- **Tarih:** Kayıtta yok. **Kim:** Geliştirme (`gdd/11_teknik.md`).
- **Karar:** Tek yönetici, diziler ve MultiMesh. Fizik gövdesi yok.
- **Sebep:** Zayıf bilgisayarda performans.

## K-04 Modeller kodla üretilir
- **Tarih:** Kayıtta yok. **Kim:** Geliştirme (`CLAUDE.md`).
- **Karar:** Modeller Blender Python betikleriyle üretilir, GLB olarak saklanır.

## K-03 Tarayıcı ayarları
- **Tarih:** Kayıtta yok. **Kim:** Geliştirme (`gdd/11_teknik.md`).
- **Karar:** Webde iş parçacığı ve servis işçisi kapalı. Basis Universal denendi, büyük geldiği için seçilmedi.

## K-02 Eklenti kullanılmaz
- **Tarih ve sebep:** Kayıtta yok. **Kim:** Koddan görülen.
- **Durum:** Oyunda üçüncü taraf eklenti ve GDExtension yok.

## K-01 Motor sürümü sabittir
- **Tarih:** Kayıtta yok. **Kim:** Geliştirme (`CLAUDE.md`).
- **Karar:** Godot 4.7.2, Compatibility çizici. Kendiliğinden yükseltilmez.
