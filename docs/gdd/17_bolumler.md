# 17 Bölümler (perde 2, 3, 4)
Hikâyesi 16'da. Sayıların tek yeri veri dosyalarıdır (taslak: `data_taslak/`); buradaki tablolar oradan üretildi. Oda ve kimlik kuralları 06 ve 12'de.

## Yapı
| Perde | Konak | Bölgeler (sıra) | Boss | Hedef seviye |
|---|---|---|---|---|
| 2 The Mushroom Forest | MAP_011 Mossgate Relay | MAP_012 → MAP_002 → MAP_013 → MAP_014 | BOS_002 Mother Vellum | 9-15 |
| 3 The Ice Mine | MAP_015 Pithead Relay | MAP_016 → MAP_003 → MAP_017 → MAP_018 | BOS_003 The Foreman Below | 15-19 |
| 4 The Minute Before | MAP_019 Low Tide Relay | MAP_004 → MAP_006 → MAP_005 → MAP_021 | BOS_004 The Last Postmaster | 19-25 |
| oyun sonu | (konak 4) | MAP_020 Dead Letter Office, gizli MAP_022 Lost Property | - | 25-60 |

**Karar:** planlı üç tema (Batık Şehir, Kül Ocağı, Saat Kulesi) tek perdede birleşti. Kıyı → mektupların yakıldığı ocak → ocağın döndürdüğü saat: aynı makinenin üç katı. Finalin adı MAP_021. BOS_005 ve BOS_006 perde boss'u değildir: ana yolu kapatmayan ek bosslardır (aşağıda "Ek bosslar").

**Fenerli Köy ana ev olarak kalır:** nitelik sıfırlama, büyük sandık ve bilge yalnız oradadır. Her perdede küçük bir **konak** (relay) vardır: 12x12, savaşsız, satıcı + şifacı + sandık + geçit taşı + Wren. Konağın planı haritasının kendi dosyasındadır (`data/maps/MAP_011.json`: `izgara, sus, kisiler, sandik, gecit, kapi, tabela`; taslaktan `taslak_tasi.py` birleştirir); köyle aynı yoldan kurulur (`town/settlement.gd`). Perdelerin sırası `data/perdeler.json`da: konak, ilk bölge, geçitler, arena, boss. Boss ölünce sonraki konağın geçidi açılır: `ACT_n_CLOSE` → `ACT_n+1_OPEN` → konak.

**Geçit taşları (sıra):** Lantern Village · MAP_009 · MAP_001 · MAP_007 · MAP_011 · MAP_002 · MAP_013 · MAP_015 · MAP_003 · MAP_017 · MAP_019 · MAP_004 · MAP_006 · MAP_005 · MAP_020 (oyun sonu). İlk giriş bölgeleri (MAP_012, 016) konağın yanıdır, taş yok. Arenalarda taş yok.

## Harita kuralları
- Bütün odalar 12x12 ve hazır: `data/rooms/ROM_015..060` (kayıtta active, haritaları henüz planned). Denetlenen kurallar: dört kapı açık, zemin tek parça, dört kapıyı birleştiren **en az 2 karo geniş** yol, boşluk ≤ %25, kapıda tuzak yok.
- **Haç kuralı (ROM_034..044):** 5. ve 6. satır ile sütun bütünüyle boştur. Bu yüzden haritanın herhangi bir oda sütununda ya da sırasında düz ray her tohumda döşenebilir.
- Birden geniş haritada (`boyut` 2x4, 4x3) başlangıç alt sıranın ortasıdır; çıkış en uzak karodur. Aynı oda en çok iki kez gelir, dönmüş ve aynalanmış.
- `python3 tools/taslak_denetle.py` her haritayı 60 tohumla kurup tek parça olduğunu sınar.

| Bölge | Odalar |
|---|---|
| Sporewood Path, Mushroom Forest | 015 Yosun kapısı · 016 Eğri patika · 017 Sayfa açıklığı · 018 Devrik ulak arabası · 019 Halka mantarlık · 020 Bataklık gözü · 021 Kök labirenti · 022 Zıplama yarığı · 023 Mektup ağacı · 024 Eski posta çeşmesi |
| The Hollow | 025 Kovuk dehlizi · 026 Lif perdesi · 027 Çürük taban · 028 Okuma odası · 029 Gövdenin kalbi |
| Frostbite Road | 030 Kule ayağı · 031 Donmuş dere · 032 Vagon mezarlığı · 033 Son lamba |
| Ice Mine | 034 Ray kavşağı · 035 Direkli galeri · 036 Çatlak göl · 037 Kuyu ağzı · 038 Yemek odası · 039 Asansör sahanlığı |
| The Still Vein | 040 Durgun damar · 041 Ayna salonu · 042 Buz köprüsü · 043 Nefes mahzeni · 044 Donmuş vardiya |
| Sunken City | 045 Batık sokak · 046 Kurumuş kanal · 047 Pazar meydanı · 048 Asılı dalga · 049 Posta sarayı |
| Ash Furnace | 050 Okunmayan mektuplar · 051 Kül hendeği · 052 Ateşçi yolu · 053 Izgara salonu · 054 Ocağın ağzı |
| Clock Tower | 055 Dişli sahanlığı · 056 Sarkaç kuyusu · 057 Yay merdiveni · 058 Çan katı · 059 Kadran · 060 Bekleme odası |

## Yeni bölge mekaniği (harita `mekanik` listesi)
Her biri tohumla yerleşir, tek yöneticide dizidir, çizimi MultiMesh. Kahraman, canavar ve boss aynı kurala uyar. Hepsi beş katmanlı (15).
**Çatı** (`map/mechanics/mechanics.gd`, sayılar `data/mekanik.json`, haritanın satırı üstüne yazar): `traps.land` olarak durur; türler `spores, caps, glowcaps, ice, cracking, rails, dark, wind, still, chill, belt, ash, halt, cogs`. Bilinmeyen tür sessizce atlanır. Başkasının kullanacağı kapılar: `affects(yer)` (yavas, kaygan, ray, karanlik, spor, sapka, ruzgar, sicak), `heat(yer, r)` ateş, `blow(yer, r)` darbe, `slick(yer, r, sn)` kaygan leke, `soothe(yer, r)` yatışan yer (QST_010), `by["ziplatan_sapka"].put(karo, true)` boss şapkası, `by["soguk"].soup` çorba, `by["ray"].lines`, `by["durus"].close()` kulede zamanı bir daha durdurmaz ve tuzakları yarı hızlandırır (QST_023), `did` sinyali (`spor_patlar, sapka, mantar_soner, fener_yandi, ruzgar, suya_dustu, ayaz_doldu`). Fareyle yürüyen `room.costly` karolarının çevresinden dolaşır; döşeyici `grid.reserved` karoya süs koymaz.
**Köprü** (`kopru`, `buz_koprusu`): döşeyici iki karoluk boşluğu gerçekten yürünür ve çökmez yapar. **Merdiven, mektup mantarı, kovuğun ağzı** görünümün `mekanik` alanındadır (perde paketi böyle ayrılır).
| tur | Kural | Hazırlık → an → çevre → iz → ses |
|---|---|---|
| `spor_bulutu` | bulutta kalan zehirlenir; ateş bulutu **patlatır** (yarıçapın 1,3 katı, zincirleme) | mantar şişer, solungaç sesi → puf → otlar yatar, güvercinler havalanır → yerde sarı toz → 3 çeşit "puf", patlamada boğuk gümleme |
| `ziplatan_sapka` | üstüne basan 7 m ileri zıplar (bastığı yöne, boşluk aşar, havada vurulmaz); yuvarlanan kütük seker | şapka çöker → fırlatır → spor döker, komşu şapka sallanır → ayak izi çukuru yavaş dolar → derin "bom" |
| `parlak_mantar` | **mavi** ışık gömülü mektuptur, yaklaşınca kısılır; vurunca söner ve bir kez fısıldar. Yitik Güvercin ve Fener Yutan ışığı izler | ışık titrer → kısılır → gölgeler uzar → sönük mantar gri kalır → fısıltı |
| `kaygan_buz` | ivme ve fren `ivme` ile çarpılır (0,35); atılma 1,3 kat gider; ateş 6 sn eritip normal zemin yapar | parlak yüzey, içinde ışık → kayma → kar savrulur → tırnak izi, iki şerit → buz gıcırtısı |
| buz çökmesi (`cokme_gorunum: buz`) | 06'daki karo kuralının aynısı; görünümü çatlayan buz, altı kara su; düşen donarak çıkar (yavaş 2 sn) | beyaz çatlak + orantılı turuncu kenar → kırılır → komşu karoda çatlak → su yeniden donar, daha mat → üç perde çatlama |
| `ray` | düz hat; Kaçak Vagon ve Başıboş Vagon üstünde gider; makas çevrilince durur | ray titrer, çakıl zıplar → vagon → kıvılcım, sarkıt düşer → kömür izi → uzaktan gelen uğultu |
| `karanlik` | fenerler seyrek; `fener_oran`. Işıksız yerde görüş 5 m, Fener Yutan 1,3 kat hızlı. Vurulan fener söner, etkileşimle yanar | alev kısılır → söner → gölgeler uzar, gözler açılır → is lekesi → fitil cızırtısı |
| `ruzgar` | 2,5 sn iter (2,2 m/sn), mermileri saptırır | uzak uğultu, bayrak döner → kar bandı geçer → fenerler yana yatar, sarkıt düşer → ayak izleri silinir → üç perde uğultu |
| `durgun_balon` | zamanın yavaşladığı küre: içindeki her şey 0,55 hız, mermi 0,25. **Silahtır:** mermiyi içinde bırak, çıkınca vursun | havada asılı kar taneleri → ses boğulur, renk solar → içindeki alev kıpırdamaz → çıkınca biriken kar hepsi birden düşer → tek, uzayan nota |
| `soguk` | 45 sn'de ayaz göstergesi dolar; doluysa %25 yavaş. Fener, ateş varili, ateş yeteneği ve **çorba tası** ısıtır. Öldürmez | nefes buharı koyulaşır, ekran kenarı kırağılanır, kahraman ellerini ovuşturur → ısınınca damla damla su → diş takırtısı, sonra derin bir nefes |
| `asili_dalga` | havada duran su parçası; altında kalanın gölgesi koyulaşır, 1,2 sn sonra iner, savurur, ateşi söndürür | damla → iner → balık sıçrar → birikinti (elektrik değil, yalnız ayna gibi yansır). Su 4,5 sn sonra damla damla yerine döner; mermi yalnız uğuldatır, ağır yetenek erken indirir; canavarı da vurur; alanındaki fener ve mum söner (`hanging.gd`) |
| `su_perdesi` | mermi durdurur, yürüyerek geçilir; donmuş hâli duvardır (soğuk yetenek 4 sn dondurur) | perde titrer → mermi içine saplanıp asılı kalır → balık yön değiştirir → yerde ıslak hat → boğuk şlap. Geçenin ateşi söner; ateş donmuş perdeyi çözer (`curtain.gd`) |
| `bant` | üstündekini 2 m/sn taşır; mektup yığını akar | makara gıcırdar → kayar → üstteki mektuplar ocağa düşüp parlar → bantta ayak izin uzaklaşır → zincir sesi |
| `kul_yagmuru` | 5 sn görüş 0,6; ateşli canavarlar kendini belli eder | baca öksürür → kül iner → fenerler kızarır → yerde kül tabakası, izler görünür → boğuk hışırtı |
| `durus` | **kulede zaman durur:** 1 sn önce bütün dişliler yavaşlar, "tık" sesi; 2 sn boyunca canavar, mermi, tuzak ve düşen karo donar; **kahraman yürür ama vuramaz**. Yer seçme anıdır. QST_023 kapatır | dişliler ağırlaşır → tık, renkler solar → havadaki toz durur → devam edince her şey yarım adım kayar → tek tik, sonra sağırlık |
| `cark` | zeminde dönen 3x3 dişli, üstündekini döndürür | diş atlar → döner → komşu dişli ters döner → yağ halkası → düzenli takırtı |

---

# Perde 2: The Mushroom Forest
**Hava:** mor-lacivert gece, mavi ve kehribar ışık, spor kıvılcımı. Ağaç kalmamış gibidir; dev mantarlar eski ulak kasabası **Last Post**'un (Son Posta) çatılarını delip çıkmıştır. **Anlam:** dağıtılmayan mektuplar toprağa karıştı, mantarlar kelimeyle beslendi. Mavi ışık gömülü mektup, kehribar yaşayan biridir. Oyuncu ilk kez dünyanın *konuştuğunu* duyar.

**Mossgate Relay:** Edric'in konağı; çatısı yosun, içeriden on üç kişilik sofra görünür. Köyden farkı: ses var. Tabak, su, tahta.

| Bölge | Ruh hâli | Yerleşim |
|---|---|---|
| MAP_012 Sporewood Path | merak; mavi alacakaranlık, ay görünür | 2x4 uzun yol, geniş açıklıklar. 5 sönük yol feneri (QST_010) yolun üstünde: yakılan her fener 6 m çevresini kalıcı aydınlatır, orada spor bulutu oluşmaz |
| MAP_002 Mushroom Forest | büyülenme ve kaybolma; mor | 4x3 açık orman, ortası çeşme meydanı (ROM_024). Zıplatan şapkalar boşlukların iki yakasındadır ve kestirme açar; ana yol hiçbir zaman onlara muhtaç değildir |
| MAP_013 The Hollow | boğucu, sıcak kahverengi, tek ışık mantarlar | 3x3, dev mantarın gövdesi; "duvarlar" lif ve solungaç. Merkez ROM_029: on ikinci ulak |
| MAP_014 The Reading Ring | tören | 14x14 arena, kırk tabure |

**Canavarlar** (sayılar bölge gücünden önce; 1. perdedekiler 10-40 can, 8-18 hasar)
| Kimlik | Ad | Can | Hız | Hasar | Tec. | Rol | Silüet | Anlamı ve davranışı | Ölümü |
|---|---|---|---|---|---|---|---|---|---|
| ENM_010 | Capling (Şapkacık) | 14 | 3.1 | 9 | 1 | pusu, öbek | minik şapka; yerde duran mantardan ayrılmaz | çocuk mektuplarının üstünde bitti, alnında pul var | puf diye söner, küçük bulut |
| ENM_011 | Bellcap (Çan Mantarı) | 40 | 1.5 | 12 | 3 | destek, ağır | üstü yosunlu çan, iki kısa bacak, sallanınca dil görünür | şapelin yutulan çanı; ses vermeden iyileştirir ve zehirler | çan devrilir, son bir gerçek ses çıkar, büyük bulut |
| ENM_012 | Rootwalker (Kökayak) | 31 | 2.2 | 18 | 3 | dalgıç | kök yumağı, sırtında yön levhası | adresi arayan kök; yerin altından gider, altında belirir | düğüm çözülür, yerde delik kalır |
| ENM_013 | Lost Pigeon (Yitik Güvercin) | 18 | 3.4 | 10 | 2 | uçan nişancı, ışığa gelir | yosunlu güvercin, bacağında zarf tüpü | adresi bulamayan posta güvercini; tek işaret olarak ışığın çevresinde döner, feneri söndürür | tüy saçılır, zarf açılır |
| ENM_014 | Log Drover (Kütük Yuvarlayan) | 50 | 1.9 | 23 | 4 | hücumcu, seker | tekerlek gibi yuvarlanan kütük, iki yanında kol | posta arabasının tekerleği içinde büyüyen ağaç; duvardan ve şapkadan 2 kez seker | boyuna yarılır, içinden dingil çıkar |
| ENM_015 | Borrowed Voice (Ödünç Ses) | 34 | 2.4 | 16 | 4 | tuzakçı nişancı | arkadan kapüşonlu bir insan; önden boş, içi mantar | okuduğu mektubun sahibinin sesini takınır, çağırır ve çeker | ses dağılır, boş pelerin yere iner |
| ENM_016 | Sporeling (Spor Yavrusu) | 6 | 3.8 | 5 | 0.3 | çağrılan sürü | bir karış | bosun harfleri | küçük puf |

**Şampiyon ve benzersizler:** şampiyonun gözü değil *mührü* parlar (alnında pul). Adlar `ENM_nnn_TITLE_n` (T-F11 düzeni). Bölgeye özgü: Lady Mildew (Bellcap) öldüğünde bulutları iyileştirir, Echo Emmeline (Borrowed Voice) iki yanıltıcı kopya bırakır.

### Mother Vellum (BOS_002)
**Silüet:** 4 m, eğik dev şapka; altında binlerce solungaç-sayfa, ortasında açılıp kapanan cilt; gövdesinden mühür mumları sızar. Yürümez, *kayar* (0,9). **Ne anlatır:** kendisine yazılmış tek satırı arıyor.
| Evre | Can | Ne yapar | Nasıl belli olur | Arena |
|---|---|---|---|---|
| 1 Salutation | %100-70 | sayfa yelpazesi (7), kök darbesi, spor bulutu | sayfalar turuncu yanar, 0,8 sn; darbe halkası | kırk tabure eğilir |
| 2 The Letter | %70-40 | + 6 spor yavrusu; + **satır okuma:** ekran boyu 14 mermilik düz satır, içinde 2 kelimelik boşluk (geçilecek yer altın yanar) | boss kitabı açar, satır önce yerde yazı olarak belirir, 1,4 sn | 4 fener söner, yerlerine mavi mantar biter; karanlıkta satır daha okunur |
| 3 Yours Truly | %40-0 | + kovalayan 4 kök; + çağrı: 2 sn kendine çeker, ardından alan darbesi | sevdiğinin sesi: ekran kenarları ısınır, turuncu çember boss'un dibinde | dış 2 halka çöker, geride 4 zıplatan şapka kalır: çekilirken şapkaya basmak kurtarır |
**Bulmaca gibi tatlar:** ateş bulutu patlatır (boss'a da vurur); satır okurken arkasındaysan 1,5 kat hasar. **Ölüm:** sayfalar tek tek kopup havada durur, hepsi aynı anda yere iner; kapak kapanır; 3 sn tam sessizlik. **Kalan iz:** arena ortasında kapalı kitap, mühürlü.

**Tuzaklar:** Puffball (TRP_010): basınca 0,7 sn şişer, 2,2 m zehir; önce vurursan boşa patlar. Snare Root (TRP_011): kök bileği tutar, 1,6 sn çok yavaş; atılma koparır; kök vurulan canavarı da tutar.

**Görevler:** 010 yol fenerleri · 011 konuşan mektuplar (taşırken ekranda fısıltı; 6'sı da çantadayken Ödünç Sesler sana daha uzaktan gelir) · 012 çanlar · 013 on üçüncü tabak · 014 boss.

---

# Perde 3: The Ice Mine
**Hava:** beyaz-mavi soğuk, turuncu yağ lambaları. **Anlam:** diyarı havada tutan buz buradan sökülüp Saat'e götürüldü. Ocak **tek bir anda** dondu: kazma havada, çay bardakta. Vardiya bitmedi.

**Pithead Relay:** ortasında sürekli yanan ocak (yanında ayaz sıfırlanır), 23 lamba rafı, Clem'in makas atölyesi.

| Bölge | Ruh hâli | Yerleşim |
|---|---|---|
| MAP_016 Frostbite Road | yalnızlık; açık gökyüzü, tipi | 2x4 yol, rüzgâr, kaygan lekeler, donmuş dere, maden kulesi ufukta gittikçe büyür |
| MAP_003 Ice Mine | çalışan bir yerin düzeni, ama kimse yok | 3x3, ray haçı, buz çöker, merkez asansör sahanlığı (ROM_039) |
| MAP_017 The Still Vein | kutsal sessizlik; mor-lacivert, havada asılı toz (hızı 0) | 3x3, durgun balonlar, ayaz göstergesi, içinde şafak kalmış blok (16 #30) |
| MAP_018 Lamplake | yeraltı gölü | 15x15 arena, iki ray, 8 lamba |

**Canavarlar** (sayılar bölge gücünden önce; 1. perdedekiler 10-40 can, 8-18 hasar)
| Kimlik | Ad | Can | Hız | Hasar | Tec. | Rol | Silüet | Anlamı ve davranışı | Ölümü |
|---|---|---|---|---|---|---|---|---|---|
| ENM_020 | Shiftman (Vardiyacı) | 21 | 2.5 | 12 | 1 | yakın, yeniden kalkar | kazmalı, kasklı, beli bükük | vardiyası bitmeyen madenci. %60 olasılıkla donup heykel olur, 3,5 sn sonra kalkar; heykele bir kez daha vur | buz heykel olup kırılır, plakası düşer |
| ENM_021 | Lamp Eater (Fener Yutan) | 32 | 3.6 | 14 | 3 | pusu, karanlık | dört kollu, gözsüz, karnı içeriden parlar | sönen lambaların yağını içer; ışıkta küçülür | karnındaki ışık patlar, çevre 3 sn aydınlanır |
| ENM_022 | Canary (Kanarya) | 26 | 2.0 | 13 | 3 | uyandıran, koni | insan boyu kuş kafesi, içinde tüylü boşluk | ötmeyi kimse bitirtmedi. Şarkısı 14 m'deki öbekleri uyandırır; 1,4 sn içinde vurulursa susar | kafes kapısı açılır, sessizlik |
| ENM_023 | Runaway Tub (Başıboş Vagon) | 68 | 1.6 | 26 | 4 | ağır hücumcu | tekerlekli kömür vagonu, önünden iki donmuş el | durdurulamayan yük. Rayda 1,3 kat hızlı; kırığı mermi gibi saçılır | devrilir, tekerlek döner |
| ENM_024 | Pit Pony (Ocak Atı) | 46 | 3.0 | 20 | 3 | sıçrayan, buz izi | kısa bacaklı, gözleri bağlı at | güneşi hiç görmedi; Tavuk Büyücüsü'nün ışığına bir an bakar | diz çöker, yavaşça yatar |
| ENM_025 | Hanging Sister (Sarkıt) | 42 | 0.0 | 17 | 3 | tavandan inen kule | baş aşağı rahibe gibi sarkıt, elleri kavuşuk | tavanda dua eden buz; gölgesi büyür, iner, orada kalıp üçlü atar | boyuna çatlar, düşer |
| ENM_026 | Half-Shift (Yarım Vardiyacı) | 10 | 2.0 | 9 | 0.5 | çağrılan | belden yukarısı | asansörden yarısı çıkan | ufalanır |

**Şampiyonlar:** göğüs plakası parlar.  The Other Oswald (Shiftman): iki kez kalkar; öldüğünde yalnız bir plaka bırakır, üstünde ad yok. Overtime (Runaway Tub): hücumu duvarda biter bitmez yeniden başlar.

### The Foreman Below (BOS_003)
**Silüet:** 3,5 m, gövdesi asansör kafesi; içinde yanan lamba (zayıf yeri, ışığı görünür), bir kolu buz kırma balyozu, omzunda düdüksüz zincir. Sakalı sarkıt.
| Evre | Can | Ne yapar | Nasıl belli olur | Arena |
|---|---|---|---|---|
| 1 Clock In | %100-70 | balyoz (buzu çatlatır), soğuk nefes konisi (dondurur), tek vagon | nefes: kafesin lambası maviye döner; vagon: ray titrer, turuncu şerit | sağlam göl |
| 2 Lights Down | %70-40 | + 5 Yarım Vardiyacı, + sarkıt yağmuru (6 gölge) | lambayı avucuyla kapatır | lambalar söner, 3'ü kalır; yakmak için etkileş (1 sn): yanan lambanın 4 m'sinde boss 1,2 kat hasar alır |
| 3 No Whistle | %40-0 | + üç vagon birden, + **omuz hücumu** 9 m: duvara ya da vagona çarparsa 2,5 sn sersemler | ayağını üç kez yere vurur | dış 2 halka kırılır, 5 ada kalır; adalar yavaşça sallanır, aralarında hep en az 2 karo geniş buz köprüsü |
**Tatlar:** vagon boss'a da çarpar (azami canının %4'ü, vagon başına bir). Ateş yeteneği kırılan karoyu geç dondurur. **Ölüm:** yukarıdan düdük sesi (Lucy); balyozu bırakır, lambasını kendi söndürür, asansör kafesi boş kalır. **İz:** gölün altında ışıklar görünür, yukarı doğru gider.

**Kurallar (koddaki hâli; sayılar veride):**
- Vardiyacı buz tutarken yanıyorsa donamaz: ateş onu bir kerede öldürür. Heykel kırılınca 1 m yanındaki heykel de kırılır. Adlı olan iki kez kalkar.
- **Işık zayıflatır** (`isik_zaaf`): yanan lambanın dibinde Fener Yutan ve Ustabaşı 1,2 kat hasar alır. Yutan içerken ağır darbe alırsa lamba yanık kalır; ne kadar yuttuysa ölümü o kadar aydınlıktır.
- Kanarya yalnız 14 m içinde uyuyan öbek varsa öter; tek darbe susturur. Uyandırdıkları peşini bırakmaz.
- Vagon raydaysa ve kahraman hatta yakınsa ray boyunca gider. Ocak Atı suya atlamaz; ışık türü darbe onu bir an durdurur (5 sn'de bir).
- Sarkıt tavandayken vurulmaz; 4 m yaklaşanın önüne iner.
- Ustabaşı: vagonlar hamleden bağımsız yürür (`act3_carts.gd`). Hücumu buzun kenarında, duvarda ya da vagonda biterse sersemler. Balyoz karoyu çatlatır; kırık suya değen ateş donmayı 5 sn geciktirir.
- Denemek için: `bash tools/vitrin.sh MAP_018 perde3:usta:koni resim.png 50,72` (sahneler `tools/vitrin_perde3.gd` başında); dövüş `tests/boss3_oyun.gd`; denge `tools/denge_dovus.gd -- perde3`.

**Tuzaklar:** Icicle Rack (TRP_012): basınca raf titrer, 0,9 sn sonra 1,5 m'ye sarkıtlar iner, dondurur; kırık buz 4 sn kaygan kalır. Runaway Cart (TRP_013): makas başlı ray hattı; 7 sn'de bir, 1,2 sn uğultu, hattaki herkesi savurur.

**Görevler:** 015 isim plakaları · 016 üç makas (TRP_013 kapanır) · 017 kanaryalar · 018 çorba (150 sn; düşersen ya da ağır darbede tas dökülür, ocaktan yenisi alınır; taşırken ayaz dolmaz) · 019 boss.

---

# Perde 4: The Minute Before
Üç bölge aynı makinenin parçaları: deniz durduruldu, mektuplar yakıldı, ısıyla saat durduruldu.

**Low Tide Relay:** kuru kıyıda, yan yatmış posta gemisinin gövdesi. Yukarıda asılı deniz. Night Clerk'in palto askısı burada bekler.

| Bölge | Ruh hâli | Yerleşim |
|---|---|---|
| MAP_004 Sunken City | huşu; camgöbeği, suyun içinden gelen hareketli ışık | 3x3, geniş cadde ve kuru kanal; merkez posta sarayı (ROM_049); asılı dalgalar, su perdeleri; çöken zemin |
| MAP_006 Ash Furnace | suçluluk; kızıl-siyah, kül yağışı | 3x3, bantlar, ızgaralar, mektup yığınları; merkez ocağın ağzı (ROM_054) |
| MAP_005 Clock Tower | tören ve gerilim; pirinç ve ay | 2x4 yukarı tırmanış (yol "yukarı" gider: her sırada arka plandaki şehir küçülür), dişliler, sarkaçlar, duruşlar; merkez bekleme odası |
| MAP_021 The Minute Before | saatin kadranının üstü | 15x15 arena; zemin camdan kadran, altında dev dişliler, on iki rakam |

**Canavarlar** (sayılar bölge gücünden önce; 1. perdedekiler 10-40 can, 8-18 hasar)
| Kimlik | Ad | Can | Hız | Hasar | Tec. | Rol | Silüet | Anlamı ve davranışı | Ölümü |
|---|---|---|---|---|---|---|---|---|---|
| ENM_030 | Drowned Clerk (Boğulmuş Memur) | 20 | 2.7 | 10 | 1 | yakın, damgalar | cübbesinden su akan memur, elinde defter | dalga inerken masasındaydı; damgası işaretler | içindeki su boşalır, giysi kalır |
| ENM_031 | False Lantern (Sahte Fener) | 48 | 3.0 | 17 | 3 | pusu | sokak feneri; altında ağız | balığın feneri. Bazen sahte altın parıltısı gösterir (%25). Gerçek fenerden farkı: böcek konmaz, alevi rüzgâra ters eğilir | ışık son bir kez davet eder, söner |
| ENM_032 | Barnacle Porter (Midyeli Hamal) | 86 | 1.7 | 15 | 4 | kalkanlı ağır | kapı kadar geniş, önü midye kaplı | limandan sandık taşıyan hamal. Önden %80 az hasar; ağır yetenek kabuğu kırar | kabuk saçılır, altından sıradan bir adam çıkar, kül olur |
| ENM_033 | Ash Scribe (Kül Kâtibi) | 37 | 2.1 | 11 | 3 | yelpaze, yakar | yanık kâğıt cübbe, yüzü yanan bir mektup | yakılanların hepsini ezbere bilen kâtip | satır satır yanar |
| ENM_034 | Slag (Cüruf) | 60 | 1.8 | 14 | 4 | bölünen, ateş izi | erimiş cam ve kömür yığını, içinde okunmayan yazı | yanmayan mürekkep. Ölünce ikiye bölünür | çekirdek soğur, cam olur |
| ENM_035 | Ticker (Tıkırdak) | 34 | 5.2 | 14 | 2 | tık-tık yürüyen | pirinç tazı, yay kuyruk | kulenin bekçi köpeği; hepsi aynı anda yürür, aynı anda durur (0,7 sn) | yayı boşalır, kendi çevresinde döner |
| ENM_036 | Second Hand (Saniye Kolu) | 68 | 2.6 | 18 | 5 | düellocu | saat ibresinden bacaklar, tek kılıç | kaybolan saniyelerin kolu. Durduğu an vurursan savuşturur; sersemletme savuşturmayı bozar | ibre yere saplanır, titrer |
| ENM_037 | The Unsigned (İmzasız) | 31 | 3.6 | 13 | 1.5 | çağrılan, atılır | içi boş gri ulak üniforması | henüz işe alınmamış ulaklar | üniforma çöker, düğmeler yuvarlanır |

**Oyundaki kuralları** (`enemies/act4.gd`: Memur, Fener, Hamal · `act4_ash.gd`: Kâtip, Cüruf · `act4_brass.gd`: Tıkırdak, Saniye Kolu, İmzasız; verideki `akil` seçer, görüntü `act4_view.gd` + `act4_show.gd`, ölümler `fx/deaths_act4.gd` + `deaths_clock.gd`):
- Memur `damga`: yolu 0,5 sn yanar, ıslak yaprak uçar, işaretler (+%20 hasar alırsın). Sersemleyen damgasını düşürür.
- Fener: öbeği uyansa da dibine (2,8 m) gelinmeden ya da vurulmadan kıpırdamaz; kalkarken 0,5 sn uyarıyla ağzını kapar. Yemi kalkınca kaybolur.
- Hamal `kalkan`: önden 130° içinde %80 tutar, saniyede 1,5 radyan döner (yanından dolan). Tek darbede canının %35'i ya da birikip canı kadarı kabuğu kırar; altındaki adam hızlıdır ama yarım vurur.
- Kâtip: beş yol 0,5 sn yanar, yanan beş mektup birden uçar. Kül yağarken Kâtip ve Cüruf külün içinden parlar.
- Cüruf: saniyede bir turuncu halkalı köz bırakır (3 sn). Ölünce 0,7 sn ayrılır (dokunulmaz, zararsız), iki yarısı %35 canla kalkar; yarılar bir daha bölünmez.
- Tıkırdak: tek saat bütün sürü içindir (`tik` / `tak`). Adımın yönü baştan kilitlidir; dururken ısırmaz: vurma zamanıdır.
- Saniye Kolu: beyaz halkalı kılıç duruşunda vurulan savuşturulur (turuncu değil: tehlike yaklaşmak değil vurmaktır), sersem ya da donma duruşu bozar. Kırpılır, yanında belirir, 0,6 sn sonra saplar, 0,9 sn açık kalır.
- İmzasız: atılıp sarılır, yarım saniye tutar; atılma kurtarır.
- Zaman durunca hepsi (mermi, uyarı, köz, düşen karo, kulenin tıkı) olduğu yerde kalır: `tests/durus_oyun.gd`.

**Yol:** konak (MAP_019) ya da son arena (MAP_021) veride değilse yol onsuz işler: `core/acts.gd` `door` (perdenin kapısı: konak, yoksa ilk bölge) ve `leads` (çıkış; verisi olmayan yere merdiven konmaz). Verileri gelince kendiliğinden araya girerler, kod değişmez.
**Denemek için:** `bash tools/vitrin.sh MAP_005 perde4:saniye resim.png 90,130` (sahneler `tools/vitrin_canavar4.gd`); bölge dengesi `tools/denge_gezi.gd` (gerçek sahne), öbek dengesi `tools/denge_dovus.gd -- perde4`.

**Şampiyonlar:** göz ışığının çevresinde pirinç çember.  Addressee: Fish (Drowned Clerk): her vuruşta bir balık düşürür, balık yere değmez. Quarter To (Ticker): dört saniyede bir üç adım birden atar.

### The Last Postmaster (BOS_004)
**Silüet:** 2,6 m, ince uzun; kuyruklu üniforma, sırtında boş çanta, elinde damga çekici, öbür elinde yelkovan. Yüzü mektup kâğıdı kadar beyaz; gözü **yeşil**: o da yolda kalmış. Koli'ye bakmamaya çalışır (başı hep ters yöne döner; anlamlı bir animasyon ayrıntısı).
| Evre | Can | Ne yapar | Nasıl belli olur | Arena |
|---|---|---|---|---|
| 1 Office Hours | %100-75 | mektup yelpazesi (9), damga (işaretler: +%25 hasar alırsın), ışınlanıp vurma | mektuplar turuncu mühürlü; varacağı yerde gölge | kadran karanlık |
| 2 Staff | %75-50 | + 4 İmzasız; + **akrep süpürür** (kadranda 6 sn'de tam tur, üstünden atıl) | rakamlar sırayla yanar | kadran ışığı yanar; akrebin 1 sn önceki yolu turuncu |
| 3 One Minute | %50-25 | + **zamanı durdurur:** 16 mermi havada donar, sonra hepsi iner; güvenli alan işaretli; + bir kez canını 4 sn öncesine sarar (en çok %5) | bütün sesler kesilir, tik sesi geriye işler | dış 2 halka **saat yönünde** sırayla çöker |
| 4 The News | %25-0 | akrep ve yelkovan birlikte, üç kovalayan damga; ışınlanmaz, yürür | konuşur: *If the news never comes, it never happened.* | cam kadran kırılır; yelkovan, akrep ve göbek köprü kalır |
**Bitiş (`son: teslim`):** can 0 olunca ölmez, diz çöker. Etkileşim tuşu: **Deliver**. Zorluğa göre 16'daki son oynar; Hell'de seçim çıkar. Bütün mermiler zarf olup yere iner. **İz:** masa, siyah kenarlı zarf, açık kapı.

**Tuzaklar:** The Returning Tide (TRP_014, şehir), Return Press (TRP_015, ocak ve kule: "RETURNED" damgalı pres, bastığına işaret koyar), Steam Grate (TRP_016, ocak), Pendulum (TRP_017, kule).

**Görevler:** 020 gemi çanları · 021 sahte fenerler · 022 gönderen adresi · 023 üç regülatör (`durus` kapanır, tuzaklar yarı hızlanır: kule nefes alır) · 024 son teslimat · 025 Wren'in dört pulu (perde başına bir: P1 melek kutusu, P2 on ikinci ulağın çizmesi, P3 yemek masası, P4 bekleme salonu) · 026 ölü mektuplar (tekrarlı).

**Gizli bölge MAP_022 Lost Property:** Sunken City'de bir çamaşır ipinden düşen **tek çorap** (`UI_UNIQUE_SOCK`'un eşi) çantadayken posta sarayındaki dolap açılır. İçerisi diyarın kaybettiği her şeydir: çoraplar, tek küpeler, şemsiyeler, bir köy. Canavarlar kaybolmuş eşyaya bağlıdır; bol ganimet; nadir absürt mizahın tek yoğun yeri. Girişte tek yazı: *Please wait.*
Oyunda: saat vurunca ipten bir çorap düşer (`mechanics/tales_drawer.gd`), alınınca ortadaki sarayın "LOST PROPERTY" çekmecesi açılır ve hep açık kalır. İçeride on dört raf, her birinin okunan fişi (`data/kayip.json`, `TALE_K_*`, `mechanics/tales_lost.gd`); en uzaktaki bankta çorabın eşi bekler, yanına konunca bir kez adlı eşya ve altın bırakır. Yalnız 4. perdenin canavarlarını kullanır: ek indirme istemez. Çıkışı konağa açılır.

---

## Ek bosslar (BOS_005, BOS_006)
Tasarım: geliştirme, 2026-12-30 (kullanıcı ikisinin yapılmasını istedi, ayrıntı vermedi; DECISIONS K-25). İkisi de ana yolu, perdeleri ve sonları değiştirmez; yenilmeden oyun biter. `data/perdeler.json: ek_bosslar`.
**Ortak kural:** her darbe önce turuncu, güvenli yer **altın** yanar. Güvenli yere kahraman hiç atılmadan yürüyerek yetişir (uyarı süresi x 4 m/sn). Tek darbe tam canın yarısından çoğunu almaz (beklenen kuşamla).

### The Sorting Engine (BOS_005)
**Nerede:** Dead Letter Office'in her beşinci katı (5, 10, 15...) rastgele oda değil onun salonudur: MAP_030 The Sorting Hall. Kat aynı güç kuralıyla büyür; o yenilince kat biter, koli hazırdır. Görev QST_030 (Night Clerk, QST_026 bir kez bitince).
**Kimdi:** loncanın büyük ayıklama makinesi. Saat durduğunda haznesinde tek mektup kaldı: zarfın adres yeri boştu. "Bulunamadı" gözü o gece doldu, makine kapatılmadı. **Ne istiyor:** o mektuba bir göz. **Son sözü:** *...Sorted.*
**Silüet:** 3,6 m; pirinç ve ceviz dolap, önü kırk mektup gözü; kuğu boynunda **yeşil** okuma merceği (gözü), solunda damga presi, sağında mektup tırmığı, tepesinde çan ve üç makara; yürümez, paletli bantta kayar.
| Evre | Can | Ne yapar | Nasıl belli olur | Arena |
|---|---|---|---|---|
| 1 First Sort | %100-70 | mektup yelpazesi; damga presi (alan); **ayıklama** (`tasnif`): salon boyuna yedi şerittir, turuncu şeritlere baskı iner, altın şerit güvenlidir; ardından tersi | mercek o yana döner, şeridin başındaki gözler yanar, 1,3 sn | düzgün salon |
| 2 Return to Sender | %70-35 | + **bant** (`bant_akit`): şeritler 6 sn yürür, komşu şerit ters yöne; + 3 İmzasız | makaralar döner, oklar akar | zemindeki bantlar uyanır, duvardaki gözler boşalır |
| 3 Final Sort | %35-0 | + **yutma** (`cekme`): haznesine çeker, ardından halka; ayıklama üç kez üst üste | hazne kapağı açılır, turuncu halka | iki dış şerit çöker, beşi kalır |
**Değme:** gövdesine sürtünmek darbesinin %30'udur (`degme`): uyarısı yoktur ve yutma oraya çeker. **Karşılık:** bant durunca makine 2,5 sn **sıkışır**: kapağı açık, dişlileri takılı, 1,3 kat hasar alır. Baskı kendi İmzasızlarını da ezer. **Ölüm (~8 sn):** çan bir kez çalar, kırk göz sırayla kapanır, son mektup tırmığın ucunda havada kalır; mercek ona bakar, yeşilden altına döner, mektubu "Bulunamadı"dan alıp boş bir göze koyar. **İz:** sönmüş dolap salonda durur, tek gözünde ışık.
**Salon (yapılan):** şeritler 4 m, 22 m; desende her şeridin yanında öbür renkten bir komşu vardır, uyarı 1,3 sn: en uzak yer 4 m yürüyüştür. Uyanış 2,5 sn (hasar almaz); makine 2,4 m'den fazla yaklaşmaz ve dövüşü bırakıp uyumaz. Yutarken bantlar durur. Kat makine durunca biter, merdiven son sahneden sonra (8,8 sn) açılır; çağrılan İmzasızlar sayılmaz. Şerhlerden Handle with Care (şeritler okunurken patlama kurmaz), zırh (makineye değil) ve Postage Due işler; ötekiler o katta kenara konur ama koliye eşyasını yine ekler. QST_030, dairede bir kat bitince verilir (`en_az_kat`).

### No Fixed Address (BOS_006)
**Nerede:** yalnız Nightmare ve Hell: MAP_031 The Street That Fell. O denemede Mother Vellum yenilince Edric (NPC_005) QST_031'i verir; görev alınınca Act II kâğıdında geçit taşı uyanır. Yenildikten sonra da gidilir.
**Kimdi:** düşen bir köyün evi. Ona kimse yazmayınca nerede olduğunu unuttu; temelinden kalktı, adresini arıyor. İçinde hâlâ sofra kurulu. **Ne istiyor:** kapısını çalan biri. **Son sözü:** *...Wipe your feet.*
**Silüet:** 4 m; iki katlı, eğri çatılı ahşap ev; dört temel kazığı bacak, bacası eğik, kapısı ağız, iki üst penceresi **yeşil** göz, kapı numarasının yeri boş, posta kutusu sallanır.
| Evre | Can | Ne yapar | Nasıl belli olur | Arena |
|---|---|---|---|---|
| 1 Knock First | %100-70 | temel vuruşu (alan); kapıdan ocak nefesi (koni, ateş); kiremit yağmuru | kazık kalkar; kapı aralanır, içeriden turuncu ışık; çatı titrer | sessiz sokak, fenerler yanar |
| 2 Anyone Home | %70-35 | + **davet** (`davet`): sokak kararır, üç pencere ışığı yere **altın** düşer; çan çalınca ışığın dışında kalan ayaz alır; + 3 Kaçak Sandalye | pencereler tek tek yanar, 2,4 sn | fenerlerin yarısı söner |
| 3 Moving Day | %35-0 | + **taşınma** (hücum, 10 m): çite ya da kenara çarparsa 2,5 sn sersemler; davette iki ışık | dört ayağını yere vurur | sokağın dış halkası düşer |
**Karşılık:** kapısı açıkken (nefes ve ardından 1,5 sn) önden vurana 1,3 kat hasar alır. **Ölüm (~8 sn):** yerine çömelir, kazıkları toprağa girer, pencereler yeşilden altına tek tek döner, baca tüter, kapı aralanır, eşikte fener. **İz:** ev sokakta kalır, pencereleri yanar.
**Kaçak Sandalye (ENM_045, Runaway Chair):** evle birlikte kalkıp gelen sofra sandalyesi; dört ayağıyla koşar, devrilerek vurur, ganimetsizdir.
**Kodda:** `enemies/stray_house.gd` (uyanış, kapı, pencere, sersemlik), `moves/davet.gd`, `map/mechanics/lost_street.gd`, `map/street_groups.gd`, `fx/deaths_house.gd`; sınama `tests/bolum_ev.gd`, `tests/boss6_oyun.gd`. Yaklaşınca 2,4 sn uyanır, bu sürede vurmaz. Arena 15x13: iki karoluk dış halka parsel parsel düşer, orta 11x9 kalır; çit yalnız dört köşededir. Sönen fener yanında durunca yeniden yanar. Işığın dışında kalan sandalye donar. Kapı uyarıdan başlayarak zayıftır. Ev yetenekle sersemlemez; gövdesine sürtünme hasarı darbesinin %30'udur (`degme`). Bölgenin taşı vardır (arenalar içinde tek). Bot süresi `denge.json: boss_perde` ile ayarlıdır, insan denemedi.

## Bosslar: ortak dövüş sözleşmesi
`beyin: hamle` olan boss, `hamleler` listesinden evresine açık ve bekleme süresi dolmuş hamleyi seçer (aynı hamle art arda gelmez; en uzun bekleyen önceliklidir), `hamle_ara` kadar dinlenir. `uyari` boyunca turuncu işaret yerdedir ve hedef kilitlidir. Hasar = boss hasarı x hamle `hasar` x bölge hasar gücü. Hamle türleri: yelpaze, alan (`desen`: kovala), halka, koni, cagir, spor_bulutu, oku, cekme, kok_vur, vagon, sarkit_yagmuru, hamle, isinlan_vur, ibre_supur, zaman_dur, geri_sar, davet, tasnif, bant_akit. Kod `boss_brain.gd`yi bölmez; `boss_moves.gd` yeni dosyadır ve BOS_001 eski yolunda kalır.

## Güç eğrisi
`python3 tools/denge_tam.py` (kaba hesap; oyun denemesi değildir). Normal sonuçları:
| Bölge | Güç | Seviye | Sıradan ölür | Şampiyon | Boss | Kaç darbede ölünür |
|---|---|---|---|---|---|---|
| Graveyard Road | 0.7 | 1-3 | 0.6 sn | 1.8 sn | - | 20.7 |
| Crumbling Graveyard | 1.0 | 3-7 | 0.9 sn | 2.7 sn | - | 11.8 |
| Buried Crypt | 1.6 | 7-9 | 1.0 sn | 3.0 sn | - | 11.2 |
| Warden's Arena | 1.0 | 9-9 | 0.2 sn | 0.7 sn | 44 sn | 12.3 |
| Sporewood Path | 1.9 | 9-10 | 1.5 sn | 4.4 sn | - | 11.2 |
| Mushroom Forest | 2.2 | 10-13 | 1.5 sn | 4.6 sn | - | 8.2 |
| The Hollow | 2.6 | 13-14 | 1.5 sn | 4.6 sn | - | 12.1 |
| The Reading Ring | 2.4 | 14-15 | 0.2 sn | 0.6 sn | 99 sn | 9.0 |
| Frostbite Road | 3.0 | 15-16 | 1.3 sn | 3.8 sn | - | 10.3 |
| Ice Mine | 3.5 | 16-17 | 1.7 sn | 5.2 sn | - | 6.4 |
| The Still Vein | 4.1 | 17-19 | 2.0 sn | 6.0 sn | - | 6.0 |
| Lamplake | 3.8 | 19-19 | 0.4 sn | 1.1 sn | 110 sn | 6.2 |
| Sunken City | 4.7 | 20-21 | 2.1 sn | 6.2 sn | - | 7.8 |
| Ash Furnace | 5.5 | 21-22 | 2.2 sn | 6.6 sn | - | 8.9 |
| Clock Tower | 6.4 | 22-24 | 2.1 sn | 6.2 sn | - | 6.2 |
| The Minute Before | 6.0 | 24-25 | 1.2 sn | 3.5 sn | 141 sn | 4.8 |
- **Bölge hasar gücü ayrı:** hasar = taban x `guc^0.66` (can ve tecrübe `guc` ile). Yoksa ileri bölgede iki darbede ölünür. Harita `guc` alanı aynı kalır; `swarm.gd: damage_of` üs alır.
- Seviye sınırı Normal'de 30 olmalı (şimdi `en_cok_seviye` 15; T-F12'de değişir).
- Silah taban hasarı hedefi: eşya seviyesi s için `10 x 1.048^s` (s12: 17,5 · s24: 31 · s45: 82 · s60: 166).
- Bu tablo kaba hesaptır. Oyunda ölçülen süreler, ölümler ve boss'lar: 19. Boss canı (T-F16): 1900 / 3500 / 2600 / 1450. Mahzenin (MAP_007) hasar gücü de güç^0,66'dır.

## Ganimet (perdeye özgü benzersizler; ITM kimliğini T-F15 verir)
| Perde | Benzersiz (ad · yuva · özellik) |
|---|---|
| 2 | *Unsent* · muska · yetenek hasarı, öldürünce bir fısıltı metni · *Mossgate Slippers* · ayakkabı · zehir direnci, spor bulutunda hız · *Reader's Lamp* · yan el · mavi mantarları söndürmez, ışık hasarı · *The Twelfth's Satchel* · kemer · iksir yeri +1 |
| 3 | *Twenty-Four* · başlık · yirmi dördüncü lamba: karanlıkta görüş · *Clem's Tenth* · eldiven · saldırı hızı; bir parmağı boş · *Hot Soup* · kemer · can dolumu, ayaz dolmaz · *The Whistle* · muska · nara yarıçapı |
| 4 | *Order Thirteen* · silah (WPN_018) · işaretliye hasar · *High Water* · zırh · ateş direnci, su perdesi mermi iter · *Quarter To* · yüzük · yetenek beklemesi · *The Black-Edged Letter* · yan el · açılamaz; taşıdıkça hasar artar, can azalır |
Setler: Late Shift (3 parça, P3), Office Hours (4 parça, P4), Dawn College, Cold Hearth, Sexton's Sunday Best, Regulator's Apprentice (kahraman setleri, Kâbus'tan sonra).

Kimlikler: benzersizler ITM_181-192 (tablodaki sırayla), SET_005 Late Shift (ITM_193-195), 006 Office Hours (196-199), 007 Dawn College (200-203), 008 Cold Hearth (204-207), 009 Sexton's Sunday Best (208-211), 010 Regulator's Apprentice (212-215). Güçleri `combat/powers_late.gd`.

## Görev türleri (yeni sözleşme)
`tur`: `oldur` (bugünkü), `topla` (yerden ya da `dusurur` canavarından), `etkiles` (haritada `nesne`; `sayi` tane tohumla konur, çıkış yolundan en çok 8 karo uzak), `tasi` (`sure` içinde götür), `bitir` (haritayı bitir). Alan `tur` yoksa `oldur`. `sonuc` görev bitince bölge mekaniğini ya da tuzağı kapatır. Sözler `QST_nnn_TALK` (verirken), `_BACK` (teslimde), `_FIND/_DONE` (yerinde). Ek sözler: `_WAIT` (iş sürerken), `_DO` (kullanma düğmesi), `_FOUND_n` (n. nesnede), `_WHISPER_n` (taşınırken; veride `fisilti`: kaç tane). `nesne`: `yer` (yol, merkez, issiz, mezar), `parca`, `yanar` (kullanınca takımın yanan parçası olur, kalıcıdır), `kalir`, `sonra`, `isik`. `haritalar`: her bölgede bir tane. `yer: ray` hattın kendi makasıdır (`cevrilir`: o hattın vagonu durur). `dusurur, dusme_sans, dusme_artis`: parça o canavardan düşer, her boş dönüşte olasılık artar. `yedek`: hedef canavarın verisi yokken geçerli alanlar. `yeniden, dokulur` (tasi): kap dökülür ya da soğursa görev düşmez, konağın `ocak`ında dolar; süre yalnız görevin bölgesinde işler (`quests/soup.gd`). Boss'u önceden yenen kahraman boss görevini hazır alır. Boss, okunan mektup, duyulan söz kayıtta `yolculuk` alanındadır.
**Henüz verisi olmayan canavar:** haritadaki `yedek` listesi kullanılır (`core/acts.gd: living`); asıl kimliklerden biri bile gelince kendiliğinden düşer.

## Süs listesi (takım parçaları)
Ortak parça adları her takımda aynıdır (`zemin_0..15, sutun, sutun_kirik, fener, mumlar, moloz_0..4, kule_0..2`), böylece döşeyici ve yıkım yeni tema için kod istemez. Tema parçaları `data_taslak/models/MDL_070, 080, 090, 091, 104.json: parcalar`. **Orman ve maden takımlarını yapan işçilerin gerçek parça adları farklıysa onlarınki geçerlidir;** döşeyici kartı listeyi GLB'den okur.
**Döşeyici stilleri:** `kovuk` ormanın, `damar` madenin öbeklerini başka havayla kullanır; arenalar `map/arena_groups.gd` (`okuma_halkasi`: kırk dinleyici, `lamba_golu`: sekiz lamba). `orman` (`map/forest_groups.gd`) ve `maden` (`map/mine_groups.gd`); `#` karoda ne duracağı `furnisher.gd: STANDS`. Yatay iki dolu karoya kervan, ev ya da kulübe oturur. Yüzü olan parça ve madenin `duvar_1`, `duvar_3`'ü kameraya bakar (en çok 25°). Işık yalnız `fener`de kendiliğindendir, öbür alev `f.glow(yer)` ister. `ziplatan`, `spor_kesesi` ve oyunda işi olan ray süs diye konmaz: mekanik ve tuzak koyar.
**Ocak, kule, son arena** (`map/groups_brass.gd`, takım MDL_091): biçimler `ocak`, `kule`, `kadran_ustu`. Kule aynı takımı kullanır, korlu karoların yerine `saat_*` gelir (görünümün `mekanik` eşlemesi); `zemin_es` gösterişli karoyu düz eşiyle seyreltir. Kulede tam üç `regulator` durur (QST_023) ve kırılmaz.
**Kadran** (`map/dial.gd`, `kadran.gdshader`; görünümde `"zemin": "kadran"`): rakamlar, kollar ve alttaki çarklar gölgelendiricidedir. Boss `Dial.put(ad, sayı)` ile yönetir: `isik` 0-1, `yanan` 0-12 rakam, `akrep` ve `yelkovan` radyan (saat yönü), `uyari` akrebin önündeki turuncu yay, `kirik` 0-1; `Dial.pace` 0 iken çarklar durur; `Dial.numeral_at(saat)` rakamın yeri.
**Ortak kırıklar** MDL_092: ocak ve kule adları olduğu gibi kullanır; şehir kendi taşını görünümün `yikim.yerine` alanıyla eşler (`"sutun_alt": "mermer_alt"`, `sutun_ust`, `sutun_yatik`, `parca_1..4` -> `mermer_parca_0/1`, `cam_parca_0/1`).
**Denenen bölge:** `"deneme": true` olan harita (MAP_012, MAP_016) `data/`dadır ama oyundan gidilmez, paketi inmez; 1. perdenin canavarıyla ölçülür, asıl listesi `asil` alanındadır. Canavarı gelince `asil` geri yazılır, `deneme` silinir.
