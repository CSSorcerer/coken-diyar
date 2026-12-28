# 15 Detay ve yıkım (kullanıcı kararı, 2026-12-27: "oyun detay manyağı olacak")
## Ana kural: aşırı detay, her şeyin bir anlamı var (kullanıcı kararı, 2026-12-27)
Oyuna eklenen her olay, eşya, canavar, yapı, ses ve yazı aşırı detaylı olur. Ölçü Red Dead Redemption 2'nin detay özenidir; içeriği, karakteri ve dünyası kopyalanmaz. İstisna yoktur; "sonra detaylandırırız" diye sade bir şey eklenmez.
**Her detayın bir anlamı olur.** Yeni bir şey eklemeden önce dört soru cevaplanır ve cevap kartın raporuna yazılır:
1. **Neden burada?** Kim bıraktı, ne oldu? (Kırık kürek mezarcının yarım kalan işidir.)
2. **Neye tepki verir?** Oyuncu, canavar, ışık, rüzgâr ve çökme ona dokununca ne değişir?
3. **Ne iz bırakır?** Olaydan sonra dünya önceki gibi durmaz.
4. **Zamanla ne olur?** Boştayken de yaşar: titrer, söner, sallanır, ses çıkarır.
Cevabı olmayan süs eklenmez. Aynı şeyin yan yana iki kopyası aynı görünmez ve aynı davranmaz.

**Kural: hiçbir olay tek parça geçmez.** Her olay beş katmanla yapılır; biri eksikse kart bitmiş sayılmaz.
| Katman | Örnek: dikenli plaka |
|---|---|
| 1. Hazırlık | plaka çöker, toz sızar, metal gıcırdar |
| 2. An | dikenler fırlar, kıvılcım, kısa donma, sarsıntı |
| 3. Çevrenin tepkisi | çevre karolar çatlar, tavandan taş dökülür, fenerler sallanır |
| 4. İz | çatlak, kırık taş, kan ya da yanık yerde kalır |
| 5. Ses | hazırlık, vuruş, dökülen taş ayrı ses; 3+ çeşit |

## Olay listesi (her biri beş katmanla)
- **Yürüme:** zemine göre toz, su, yaprak; ayak sesi; pelerin sallanır.
- **Vuruş:** canavar yöne göre savrulur, parça kopar, gövdede iz kalır. Silah türüne göre farklı.
- **Canavar ölümü:** türüne göre dağılır; parçalar yerde kalır, boşluğa yuvarlanır.
- **Yetenek:** yükleme, salınım, çarpma, sönme; çevredeki süsleri kırar.
- **Atılma:** iz, toz halkası, yakındaki otlar eğilir.
- **Ganimet:** sandık açılır, eşya sekerek düşer, nadirliğe göre ışık.
- **Kırılabilirler:** fıçı, sandık, mezar taşı, fener, sütun.
- **Boss:** her evrede arena gözle görülür biçimde yıkılır.
- **Boştayken dünya:** sis akar, fener titrer, yaprak uçar, uzakta silüetler kıpırdar.

## Tavan ve yapı yıkımı
- Tuzak çalışınca, boss vurunca ve zemin çökünce **üstteki yapı da parçalanır**: zindanda tonoz ve kemer, mezarlıkta kırık kemer, kule ve dal.
- Kamera yukarıdan baktığı için tavan oyuncuyu örtmez: kenarda kırık tonoz ve kemerler durur, parçalar ekranın üstünden düşer.
- Küçük parça yalnız görüntüdür. **Büyük parça** yere düşmeden 1 sn önce gölgesi büyür, düştüğü yerde oyuncuya ve canavara hasar verir, karoyu çatlatır.
- Yıkılan yer yıkık kalır (bölge yeniden kurulana kadar).
- Çökmenin güvenlik kuralı geçerlidir: sağlam yol her zaman kalır (06).

### Yıkım sistemi (T-F05; `game/scripts/wreck/`, sayılar `denge.json: yikim`)
| Olay | Ne olur, ne anlatır |
|---|---|
| Düşen büyük taş | üstten kum ve toz sızar, turuncu halkalı gölge 1 sn büyür, taş iner; atılan kurtulur, canavar da ezilir; kırığı ve çatlağı kalır. Girişe, çıkışa, geçide, ganimetin üstüne düşmez |
| Sütun | ilk ağır darbede çatlar ve eğik kalır, ikincide kırılır: dibi titrer, düşeceği yer turuncu yanar, darbenin aksine devrilir. Dibi yolu kesmeyi sürdürür |
| Melek, ağaç, lahit, duvar | melek kaidesinden devrilir, kanadı tanınır; ağaç kökünden yarı sökülür; lahdin kapağı kırılır; duvar yarıya iner ama geçit vermez |
| Fener | yakındaki darbede sallanır, alevi kısılır; devrilince yerde birkaç kez parlar, söner, yağı yeri yakar. Işığı gerçekten gider |
| Mum, mezar taşı, vazo, kitabe | kahramanın vuruşu ve yeteneği de kırar; mum dumanla söner |
| Çöken karo | üstündeki taşlar titrerken zıplar (ilk haberci), karoyla düşer; komşu kenardan taş akar |
| Boştayken | eski yapıdan ara sıra kum ve çakıl dökülür; koşan kahraman yerdeki taşı iter |

- Kim yıkar: boss küreği, hücum eden Toslayan (duvara çarpınca), tuzak, düşen taş, devrilen sütun. Kahraman yalnız küçükleri kırar.
- Boss 2. evre: fenerlerin yarısı ve kenardaki dev sütunlar sırayla yıkılır. 3. evre: kenar çökerken taş yağar; Bekçi ölünce durur.
- Parça takımı: MDL_037 mezarlık ve arena, MDL_038 zindan (`gorunum.json: yikim`). Kasabada yıkım yoktur.
- Küçük parça, toz, leke ve izlerin üst sınırı kaliteye göredir; en eski iz yere batar. Sabit yıkılan yapı solmaz.
- Görmek için: `bash tools/vitrin.sh MAP_009 yikim:<sutun|melek|agac|fener|tavan|tuzak|karo> resim.png 40,90,150`, arena için `MAP_008 yikim:<boss|boss3>`.

## Olay katmanları (T-F06; `game/scripts/fx/`, sayılar `data/olay.json`)
Olay sahnesi `stage.gd`; her olay bir parçadır. Yalnız görüntü ve ses isteği üretir: hasar, süre ve ganimet değişmez (`tests/olay_oyun.gd` denetler).
| Olay | Ne olur, ne anlatır |
|---|---|
| Yürüme | ayak izi klibe uyar; taşta toz, mahzende su ve sonra ıslak iz, köyde saman. Toslayan taşı zıplatır, Gözcü değmeden kırağı bırakır, Tümsek tırnağıyla çizer, Bekçi yeri çatlatır |
| Vuruş | mermi fenerden doğar, içinde camın baklavası vardır. Gövde savrulur, kısa donar; kabuk kıymığı, bez, taş ve kor ya da mezar toprağı kopar. **Fenerin ışığı yarada kalır:** can azaldıkça çatlaklar derinleşir, zamanla kora döner |
| Silah | Son Teslimat ardından zarf, Bekçinin Küreği toprak döker |
| Tümsek ölür | çatlaklarından ışık sızar, kabuğu ikiye açılır, dikenleri yere saplanır, içindeki yeşil ışık kaçar |
| Gözcü ölür | kefen boşalıp çöker (gövdesi yoktu), gözü düşer, yuvarlanır, titreyip söner |
| Toslayan ölür | sırt plakaları patlar, gövde yere iner, korları soğur ve tüter |
| Bekçi ölür | 6 sn: diz çöker, gömdüğü dokuz ruh tek tek çıkar, feneri düşüp söner, küreği saplanır, toprağa döner |
| Göz ateşi | içinde gözbebeği olan yeşil alev; dışını tehlikenin turuncusu yalar |
| Işık Patlaması | ışık fenere çekilir, fener yemini yere çizilir, alev halkası koşar, is ve altın toz kalır |
| Koli Fırlat | koli açılır; içinden birinin yarım kalan işi çıkar: torununa çorap, çocuğa tahta at ve resim, bir evin anahtarı, komşuya ekmek |
| Fren İzi | topuktan kıvılcım, yanan şerit, kalan lastik ve is izi |
| Atılma | pelerinin kendi pozunda hayali, toz halkası, yatan ot, eğilen alev, inişte topuk kayması |
| Ganimet | ölenden kavisle çıkar, seker, türüne göre ses; ışığı nadirliği söyler; altın çantaya akar. Benzersizde Kurye fenerini kaldırıp bakar |
| Anlar | seviye arması, iksir (şişe arkaya atılır), yarada pelerin kırpığı, düşük canda nabız, ölümde koliden saçılan mektuplar ve ayrılan ışık, uyanış, açık bekleyen dönüş kapısı, geçit işaretleri, merdivenin soluğu |
| Boştayken | karga kemiğin başında bekler, fare yiyeceğin yanında, yarasa karanlıkta; hepsi kaçar. Kenardan bakan, boşluğun dibinden geçen kafileyi görür |

- Bütün resimler tek atlas ve tek çizimdir (`olay_renk.png`, `tools/blender/olay_atlas.py`; `sprites.gd`, `olay.gdshader`): hareketi ekran kartı hesaplar. Uçan parça sınırı yıkımla ortaktır.
- Kopan gövde parçaları canavarın kendi modelinden kesilir (`remains.gd`). Yeni canavar: `data/olay.json: beden` ve istenirse `remains.gd` kesimi.
- Hava dalgası (`stage.gust`) otu yatırır, alevi eğer, sisi açar, hayvanı kaçırır.
- Yeni ses gelince yalnız `sounds.gd` tablosu değişir; adım, nabız ve fare sesi orada boş bekler.
- Görmek için: `bash tools/vitrin.sh MAP_009 olay:<ad> resim.png 31,45,60`; adlar `tools/vitrin_olay.gd` başında.

- Bölge mekaniği ve 2.-3. perde tuzakları: `bash tools/vitrin.sh MAP_012 mekanik:<ad> resim.png 40,90` (adlar `tools/vitrin_mekanik.gd` başında); taslaktaki harita da çekilir ve ölçülür.

## Sınır
Detay okunurluğu bozamaz: oyuncu, canavar, tehlike ve ganimet her an seçilir. Detay performans bütçesini aşamaz (11): düşük kalitede katman kalkmaz, parça sayısı azalır.
