# Crumbling Realm (Çöken Diyar): oyunun bugünkü hâli

**Amaç:** oyunu tek yerden anlatmak. Yalnız bugün kodda ve veride olanı "var" sayar.  
**Son doğrulama:** 2026-12-30, sürüm 0.21.2. Kod ve veri okunarak yapıldı; oyun bu belge için çalıştırılmadı.  
**Kural:** bu belge ile kod çelişirse kod doğrudur, belge düzeltilir.  
**Ayrıntı:** tasarımın uzun hâli `docs/gdd/00` ile `19` arasındadır. O dosyaların bazı sayıları eskidir (bölüm 17).

**Etiketler:** *Kodda doğrulandı* = `data/` ya da `game/scripts/` içinde görüldü. *Yalnız GDD'de* = yazılı ama kodda yok ya da yarım. *Bilinmiyor* = ölçülmedi.

## 1. Vizyon ve direkler
Etiket: tasarım kararı, kaynak [00](gdd/00_vizyon.md).  
Tek kişilik, sabit eğik kameralı, karanlık bir 3D aksiyon RPG. Koliyi sahibine götüren bir ulak, çökmekte olan bir diyarda yürür.
Hedef aygıt Windows bilgisayardır. Telefondaki web sürümü deneme içindir.

**Altı direk:** kalıcı kahraman · ganimet heyecanı · karanlık atmosfer, seyrek mizah · çöken zemin (tehlike ve silah) · resim gibi görüntü · her detayın bir anlamı.

## 2. Ana döngü
Etiket: Kodda doğrulandı (`town/town.gd`, `core/road.gd`, `quests/quests.gd`).

1. Köyde ya da konakta görev ve iksir al, iyileş.
2. Bölgede öbek öbek canavar kes; altın, eşya ve tecrübe topla.
3. Dönüş tomarıyla güvenli yere dön; sat, tak, sakla.
4. Perdenin arenasında boss'u kes, sonraki perdeyi aç.
5. Dört perde bitince sonraki zorluk ve oyun sonu katları açılır.

**Bağlantı:** görev altın ve puan verir, puan yeteneği büyütür, eşya hem silahı hem yeteneği güçlendirir. Bu güç daha sert bölgeyi açar.

## 3. Kontroller
Etiket: Kodda doğrulandı (`core/input_setup.gd`, `player/mouse_control.gd`, `ui/pad.gd`, `ui/touch_controls.gd`).

| Eylem | Fare / klavye | Kumanda |
|---|---|---|
| Yürü | sol tık ya da WASD | sol çubuk |
| Saldır | canavara sol tık, J | X, RT |
| Yetenek 1 | sağ tık, 1 | B |
| Yetenek 2, 3, 4 | 2, 3, 4 | Y, L3, LT |
| Atılma | Boşluk | A |
| Al, konuş, geç | sol tık, F | A (yakında bir şey varsa) |
| Can / mana iksiri | Q / E | LB / RB |
| Çanta, karakter | I, C | sağ, sol yön |
| Yetenek, görev | K, L | yukarı, aşağı yön |
| Harita, dönüş kapısı | Tab ya da M, T | Back, R3 |

- Shift + sol tık: yerinde saldır. Menü: Esc ya da Start. Tam ekran: F11. Klavye tuşları ayarlardan değişir (Esc ve F11 hariç).
- Dokunmatik: solda yüzen çubuk, sağda saldırı, atılma ve dört yetenek; ortada iki iksir. Çanta gibi bir ekran açıkken oyun durur.

## 4. Kahramanlar
Etiket: Kodda doğrulandı (`data/characters/`, `data/skills/`). Ayrıntı: [18](gdd/18_kahramanlar.md).  
Beşi de baştan seçilebilir. Bir kayıtta en çok 8 kahraman durur, sandık ortaktır.

- **CHR_001 Courier** (100 can, 50 mana): uzaktan fener asası, koli, iz. Ağaçlar: Lantern, Delivery, Road. 30 yetenek.
- **CHR_002 Chicken Mage** (82 can, 80 Warmth): ateş, civciv sürüsü, tüy. Kaynağı fener yanında iki kat dolar. Dawn, Brood, Feather. 24 yetenek.
- **CHR_003 Fridge Knight** (160 can, 60 Cold): yakın dövüş, dondurma, dayanma. Kaynağı vurunca ve vurulunca dolar, ateşte erir. Cold, Door, Larder. 24 yetenek.
- **CHR_004 Granny Gravedigger** (125 can, 50 Breath): kürek, mezar, ruhlar. Yakınında ölenlerden Soil toplar. Spade, Burial, Old Ways. 24 yetenek.
- **CHR_005 Clockmaker** (100 can, 65 Minutes): zaman ve kurulan makineler. Kaynağı bitince borca girer, canla öder. Seconds, Springs, Regret. 24 yetenek.
- Toplam 126 etkin yetenek: her kahramanda 18 aktif, geri kalanı pasif. Yuvaya dört aktif yetenek konur.
- Yeteneklerin çoğu 10 puana kadar büyür; 12'si 5, 3'ü 2 puanla dolar. Courier kapıları: 1, 6, 12, 18, 24, 30. Ötekiler: 1, 4, 6, 8, 12, 18, 24.
- Silah sınıfa bağlıdır, geri kalan eşyanın çoğu ortaktır. Tek ortak silah Order Thirteen'dir.

## 5. Savaş kuralları
Etiket: Kodda doğrulandı (`combat/blows.gd`, `player/health.gd`, `skills/status.gd`, `data/denge.json`). Ayrıntı: [01](gdd/01_oynanis.md), [04](gdd/04_silah_yetenek.md).

- **Beş hasar türü:** fiziksel, ışık, ateş, buz, zehir. Direnç en çok %75'tir.
- **Kritik:** yalnız eşyadan gelir. Taban 1,5 kat, şans en çok %60. Yeteneğe işlemez.
- **Savunma:** darbeden düşülür; darbenin en az %25'i geçer. Büyülü türlerde yarısı işler. Kalkan şansla bütün darbeyi keser, en çok %50.
- **Atılma:** boşluğu aşar; o sırada canavar vuramaz. Kahramana göre 2,2 ile 3 saniyede yeniden dolar.
- **Durum etkileri:** yanık, zehir, kanama, yavaşlama, donma, sersemleme, korku, işaret, bağlanma, zayıflık, solgunluk. Donan %25, sersemleyen %50 fazla hasar alır. Boss donmaz ve korkmaz.
- **Can kendiliğinden dolmaz:** iksir, şifacı, seviye atlama, yetenek ya da eşya doldurur. Kemerde 4 iksir durur; biri canın ya da mananın %40'ını verir.
- **Düşmek** canın %20'sini götürür. **Ölünce** köyde ya da konakta uyanırsın; taşınan altının %20'si düştüğün yerde kalır (Nightmare %25, Hell %30). Eşya ve seviye gitmez.
- **Çevre silahtır:** tuzak, düşen taş ve çöken zemin canavarı da vurur.

## 6. Gelişim
Etiket: Kodda doğrulandı (`core/hero.gd`, `skills/skill_book.gd`, `data/denge.json`).  
Her seviye 5 nitelik ve 1 yetenek puanı verir, canı ve kaynağı doldurur.

- Strength: savunma +1, ağır eşyanın şartı. Dexterity: hasar +%3. Vitality: azami can +%5. Energy: azami kaynak +%5, dolumu +%3.
- Görevler de puan verir. Bir denemedeki 25 görevin toplamı 17 yetenek, 28 nitelik puanıdır.
- Bütün puanlar güvenli yerde geri alınabilir: kahraman başına, **her zorlukta bir kez**.

### Zorluklar
Etiket: Kodda doğrulandı (`core/difficulty.gd`, `data/denge.json: zorluk`). Ayrıntı: [19](gdd/19_zorluk.md).

| | Normal | Nightmare | Hell |
|---|---|---|---|
| Hikâyedeki adı | First attempt | Second attempt | Final notice |
| Açılış | baştan | Normal'de BOS_004 | Nightmare'de BOS_004 |
| Seviye sınırı | 30 | 45 | 60 |
| Senin direncin | 0 | -25 | -50 |
| Canavar direnci | 0 | +10 | +20 |
| Altın çarpanı | 1 | 3 | 7 |
| Set ve benzersiz şansı | 1 kat | 2 kat | 3,5 kat |

- Canavar gücü eğriyle artar. Boss hamlelerinin aralığı Nightmare'de 0,9, Hell'de 0,8 katına iner.
- Yeni canavar özellikleri gelir (bölüm 8). Hell'de sıradan canavarların %12'si de bir özellik taşır.
- Görev, geçit ve boss kaydı zorluğa ayrıdır. Eşya, altın, seviye ve sandık seninle gelir.
- Zorluk kahraman listesinden ya da güvenli yerdeki geçit haritasından seçilir.

## 7. Dünya
Etiket: Kodda doğrulandı (`data/perdeler.json`, `data/maps/`, `localization/metin.csv`). Ayrıntı: [06](gdd/06_haritalar.md), [17](gdd/17_bolumler.md).  
Ana ev **Lantern Village**'dır: satıcı, şifacı, bilge, sandık, geçit taşı. Eşyayı ücretsiz tanıyan bilge yalnız buradadır.
Öteki perdelerin **konağında** satıcı, şifacı, sandık, geçit taşı ve Wren vardır. İyileşmek ücretsizdir.

| Perde | Güvenli yer | Bölgeler (sırayla) | Arena ve boss |
|---|---|---|---|
| 1 | Lantern Village | MAP_009 Graveyard Road, MAP_001 Crumbling Graveyard, MAP_007 Buried Crypt | MAP_008 Warden's Arena, BOS_001 Grave Warden |
| 2 | MAP_011 Mossgate Relay | MAP_012 Sporewood Path, MAP_002 Mushroom Forest, MAP_013 The Hollow | MAP_014 The Reading Ring, BOS_002 Mother Vellum |
| 3 | MAP_015 Pithead Relay | MAP_016 Frostbite Road, MAP_003 Ice Mine, MAP_017 The Still Vein | MAP_018 Lamplake, BOS_003 The Foreman Below |
| 4 | MAP_019 Low Tide Relay | MAP_004 Sunken City, MAP_006 Ash Furnace, MAP_005 Clock Tower | MAP_021 The Minute Before, BOS_004 The Last Postmaster |

- 60 hazır oda vardır. Savaş bölgeleri bu odalardan rastgele dizilir; arena ve konaklar sabittir. MAP_010 kullanımdan kalkmış bir örnektir.
- Başka bölgeye geçince ya da oyun kapanınca bölge yeniden kurulur. Ölünce ya da köye dönünce bıraktığın gibi kalır.
- **Çökme:** karo 1,5 sn uyarır, düşer, 8 sn sonra geri gelir. Zemin en çok %25 eksilir ve sağlam yol hep tek parça kalır.
- Kendiliğinden çöken bölgeler: MAP_001, 003, 004, 005, 008, 017, 020. Öteki üç boss arenası dövüş ilerledikçe bozulur.
- **13 tuzak** (TRP) vardır; canavara da vurur. Ayrıntı: [07](gdd/07_tuzaklar.md).

### Perdelerin tehlikesi ve boss'u
| Perde | Tehlikeler | Boss (evre) ve hamleleri |
|---|---|---|
| 1 | diken, alev, sallanan çan, aç mezar, yanan mektup | Grave Warden (3): kürek zemini kırar, arena daralır |
| 2 | zehirli spor (ateşle patlar), zıplatan şapka, sönen ışık | Mother Vellum (3): sayfa yelpazesi, spor, kendine çekme |
| 3 | kaygan buz, vagon, karanlık, rüzgâr, soğuk, zaman balonu | The Foreman Below (3): balyoz, buz nefesi, vagon, kırılan göl |
| 4 | asılı dalga, su perdesi, bant, kül yağmuru, dönen dişli, duran zaman | The Last Postmaster (4): damga, ışınlanma, ibre, zamanı durdurma |

## 8. Canavarlar
Etiket: Kodda doğrulandı (`data/enemies/`, `enemies/traits.gd`, `enemies/mind.gd`). Ayrıntı: [03](gdd/03_dusmanlar.md).  
**28 tür:** 1. perdede 6, 2. perdede 7, 3. perdede 7, 4. perdede 8. Hepsi en az bir haritada kullanılır.

- Öbek hâlinde beklerler, sonsuz dalga yoktur. Bir bölgede en çok 150 canavar durur.
- Öbek aklı: sırayla saldırır, etrafını sarar, kaçıp yardım getirir, yanındaki öbeği uyandırır.
- **Şampiyon:** 3 kat can, 1 özellik. **Benzersiz:** 8 kat can, 2 özellik, kendi adı. İkisi de daha iyi ganimet verir.
- 9 temel özellik: Swift, Armoured, Burning, Summoning, Blinking, Rallying, Leeching, Stoneskin, Splitting.
- Nightmare'den sonra: Frostbound, Mouldered, Return to sender, Registered. Yalnız Hell: Redacted, Undated, In duplicate.

## 9. Eşya ve ekonomi
Etiket: Kodda doğrulandı (`data/items/`, `items/loot.gd`, `items/sockets.gd`, `items/trade.gd`). Ayrıntı: [05](gdd/05_esya_ganimet.md).  
**10 yuva:** silah, yan el, başlık, zırh, eldiven, kemer, ayakkabı, iki yüzük, muska. Çanta ve sandık dolmaz: 10 kare genişliktedir, satırlar eşya geldikçe aşağı uzar (K-26). Tür süzgeci ve topla düğmesi vardır.  
**Nadirlikler:** sıradan (beyaz), büyülü (mavi, 1-2 ek), nadir (sarı, 3-4 ek), set (yeşil), benzersiz (altın).  
**215 eşya:** 104 taban, 45 benzersiz, 36 set parçası (10 set), 18 taş (6 tür, 3 kademe), 12 rün.

- **90 ek** (AFX); 30'u yalnız Kâbus ve Cehennem'in eşya seviyelerinde (32-49) çıkar. Büyülü ve üstü tanımsız düşer; tomar ya da köydeki bilge açar.
- 4 set bir kahramana özeldir (Courier dışındakiler). 45 benzersizin 27'sinde özel güç vardır.
- **Yuva:** tezgâhta parayla açılır. Takılan taş çıkmaz. Üç aynı taş ya da rün bir üst kademe olur.
- **8 rün sözü:** yalnız sıradan eşyada, rünler doğru sıradaysa ve bütün yuvalar doluysa uyanır.
- **Satıcı:** iksir, tomar ve 4 eşya satar. Eşyayı değerinin %25'ine alır. Güvenli yere her girişte eşyası yenilenir.
- **Kumar (Sealed bundles):** yuvayı seçersin, içindekini bilmezsin.
- **Boss:** Normal'de her kesişte benzersiz verir. Nightmare ve Hell'de ilk kesiş kesin, tekrar %35'tir.
- 31. seviyenin üstünde düşen eşyanın hasarı ve zırhı ayrıca büyür (`items/growth.gd`).

## 10. Hikâye, görevler ve sonlar
Etiket: Kodda doğrulandı (`data/quests/`, `core/last_post.gd`, `ui/ending_screen.gd`). Hikâyenin nedeni: [16](gdd/16_hikaye.md).  
Saat, varmasından korkulan bir haber yüzünden durdurulmuştur. Hiçbir şey varmayınca diyar çöker. Canavarlar yolda kalmış olanlardır. Koli, Postmaster'ın kızı Wren'in hâlâ yanan feneridir. Wren her konakta senden önce belirir.

- **25 görev:** 1. perdede 8, 2. perdede 5, 3. perdede 5, 4. perdede 5. Ayrıca Wren'in görevi QST_025 ve oyun sonu görevi QST_026.
- Görev türleri: kes, topla, kullan, süreyle taşı, katı bitir. Her perdenin açılış ve kapanış yazısı vardır.
- **24 mektup:** kesilen canavarın yanında ya da oyun sonunda bulunur. Hepsi okununca 2 yetenek puanı ve 2400 altın verir.

**Sonlar:** Normal'de Postmaster koliyi almaz. Nightmare'de imzalar ama geri verir. Hell'de seçim senindir:
- **Deliver the parcel:** haber varır, güneş doğar.
- **Return it to Wren:** kız eve gider, kapıya senin adın yazılır.

Her kahramanın kendi son cümlesi vardır. Gökyüzü, köy ve ana menü ilerlemene ve seçtiğin sona göre değişir (`core/world.gd`).

## 11. Oyun sonu
Etiket: Kodda doğrulandı (`endgame/`, `data/maps/MAP_020.json`, `map/mechanics/tales_drawer.gd`).  
**MAP_020 Dead Letter Office:** BOS_004 yenilince Night Clerk'ün QST_026 görevi açılır; görevi alınca geçidi uyanır.
- Katların üst sınırı yoktur. Her kat bir öncekinden %12 güçlüdür.
- Canavarların %75'i kesilince merdiven açılır: ya inersin ya kolini alıp çıkarsın.
- Ölünce yalnız o katın kolisi gider, altın kaybolmaz. Biten katın alınmamış kolisi kayıtta saklanır.
- Her üç katta bir kural eklenir. Altı kural vardır, en çok üçü birden geçerlidir: Handle with Care, Do Not Bend, Postage Due, Overdue, Registered Post, Burn After Reading.

**Ek bosslar (0.24.0, K-25), ana yolu kapatmazlar:**
- **The Sorting Engine (BOS_005):** dairenin her beşinci katı onun salonudur (MAP_030). Zemin yedi şerittir: turuncuya baskı iner, altın güvenlidir. Bant durunca makine sıkışır ve daha çok hasar alır. Görev QST_030.
- **No Fixed Address (BOS_006):** adresini unutmuş, yürüyen ev. Yalnız Nightmare ve Hell; o denemede Mother Vellum yenilince Edric QST_031'i verir, MAP_031 The Street That Fell'in taşı Act II kâğıdında uyanır. Pencere ışığı güvenli yerdir, kapısı açıkken zayıftır.

**MAP_022 Lost Property:** gizli bölge. Sunken City'de ipten düşen çorabı bulunca dolabı kalıcı açılır.

## 12. Sanat ve ses
Etiket: yön GDD'den ([08](gdd/08_sanat.md), [09](gdd/09_ses.md), [15](gdd/15_detay.md)); sayılar kayıttan doğrulandı.

- Elle boyanmış görünüm; modeller Blender'da kodla üretilir. 64 model kaydı etkindir.
- Renk dili: kırmızı oyuncu, yeşil canavar gözü, turuncu tehlike, sıcak sarı fener.
- Bütün sesler kodla sentezlenir: 268 ses, 23 müzik kaydı. Oyun yalnız İngilizcedir (K-22).

**Beş katman kuralı:** her olay hazırlık, an, çevrenin tepkisi, iz ve sesle yaşanır. Biri eksikse iş bitmiş sayılmaz. Yeni her detay dört soruya cevap verir: neden burada, neye tepki verir, ne iz bırakır, zamanla ne olur?

**Bilinmiyor:** her olayın gerçekten beş katmanı taşıdığı bu belge için tek tek denetlenmedi.

## 13. Sistemler nasıl bağlanır
Etiket: Kodda doğrulandı.

| Kaynak | Neyi etkiler |
|---|---|
| Bölge gücü (`guc`) | canavar canı, hasarı ve tecrübesi; tuzak hasarı; altın |
| Bölge eşya seviyesi | hangi taban ve ekin düşebileceği |
| Zorluk | bölge gücü, direnç, ganimet oranı, canavar özellikleri, seviye sınırı |
| Çeviklik ve eşya hasarı | hem silah hem yetenek hasarı |
| Eşyanın öğe hasarı | aynı türdeki yetenek hasarı |
| Fener ve ateş | ışık, canavar davranışı, iki kahramanın kaynağı |
| Görev | bazı tehlikeleri kapatır: QST_016 vagonu, QST_023 zaman durmasını |
| Boss yenilmesi | sonraki perde, dünya görünümü, yeni zorluk |

## 14. Planlı ama yapılmamış
Etiket: Yalnız GDD'de (kodda yok ya da yarım).

- **Yalnız Hell'den düşen "Final Notice" benzersizleri:** GDD 19'da altı tane yazılı, eşya verisinde yok.
- **Çevre hikâyelerinin bir kısmı:** GDD 16'daki 46 satırdan bazılarının tepkisi yazılmamış ya da süsü hiç yok. Listesi o dosyadadır.
- Eski seviye kartları (UPG, 9 kayıt), dalga sistemi (WAV_001) ve 9 eski yetenek `deprecated` durumundadır. Oyunun parçası değildir.

**Grafik (0.26.0):** Low, Medium, High, Ultra hazır ayarları ve 27 seçenek; kahramanın tabanına ve zemine göre kabartmalı ayak izi. Ayrıntı: [SYSTEM_INVENTORY](SYSTEM_INVENTORY.md) 15b.

## 15. Bilerek yapılmayanlar
Etiket: karar GDD'de, yokluğu veri ve kod taramasıyla uyumlu.

- Çok oyunculu yok ([00](gdd/00_vizyon.md)). "Her gün gir" zorlaması yok ([19](gdd/19_zorluk.md)). Sonsuz canavar dalgası yok ([03](gdd/03_dusmanlar.md)).
- Eşyanın eskimesi, tamir gerekmesi yok ([05](gdd/05_esya_ganimet.md)). Haritadaki `dayanim` alanı canavar canı içindir.

## 16. Bilinmeyenler ve bilinen sınırlar
**Bilinmiyor:**
- Denge botlarla ayarlandı, insan oynayışıyla ölçülmedi.
- Gerçek telefonda ve zayıf bilgisayarda hız ölçümü yok. 60 FPS bir hedeftir, sonuç değildir.
- Oynama süresi ölçülmedi. GDD 19'daki 10 saat (Normal) tahmindir.
- MAP_001 girişinde bir kez görülen 1,4 saniyelik takılmanın sebebi bulunmadı ([DURUM](DURUM.md)).

**Düzelmiş eski sınırlar:** ilk analizde görülen altı hata (H1-H6) 0.21.3'te düzeldi; kaçınılan ya da bloklanan darbe artık zehir ve yavaşlatma bırakmaz, vampir canavarı beslemez. Liste [SYSTEM_INVENTORY.md](SYSTEM_INVENTORY.md) "Bilinen hatalar"dadır.
- Kalan kural: rün sözü uyanmış eşyaya yeni yuva açılamaz (`items/sockets.gd`); bu bilerek böyledir.

## 17. GDD'nin eskiyen yerleri
Fark varsa buradaki sayı koddandır; GDD dosyaları değiştirilmedi. Görülen farklar:
- **04, 17:** ağaç başına 10 yetenek yalnız Courier'da; puan sıfırlama her zorlukta bir kez ücretsiz, sonra altınla, bütün güvenli yerlerde.
- **05:** 72 taban, 25 benzersiz, 3 set yazar; bugün 104, 45 ve 10'dur.
- **19:** başka sınıfın silahı hiç düşmez (%60 kuralı yok); Normal'de tekrar kesilen boss da benzersiz verir; kahraman setleri Normal'in son bölgelerinde de düşebilir.
- **16-19:** `data_taslak/` içindeki taslak sayılara gönderme yapar; o klasörde yalnız iki ek dosya kaldı.

**Güncelleme:** kahraman, bölge, canavar, eşya, görev ya da kural değişince bu belge de değişir. Sayı önce `data/` içinde sayılır, sonra tarih ve sürüm yenilenir.
