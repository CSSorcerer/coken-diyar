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

## Sınır
Detay okunurluğu bozamaz: oyuncu, canavar, tehlike ve ganimet her an seçilir. Detay performans bütçesini aşamaz (11): düşük kalitede katman kalkmaz, parça sayısı azalır.
