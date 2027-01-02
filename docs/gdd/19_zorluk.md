# 19 Zorluk ve oyun sonu
Hikâyesi 16: üç zorluk koliyi teslim etmenin üç denemesidir. Sayılar `data_taslak/zorluk.json` (T-F15'te `denge.json: zorluk` olur).

## Üç zorluk
| | Normal (*First attempt*) | Nightmare (*Second attempt*) | Hell (*Final notice*) |
|---|---|---|---|
| Açılır | baştan | BOS_004 Normal'de yenilince | BOS_004 Nightmare'de yenilince |
| Kahraman seviyesi | 1-25 (sınır 30) | 25-45 (sınır 45) | 45-60 (sınır 60) |
| Bölge gücü | haritadaki `guc` (0,7-6,4) | `10 x guc^0,44` (8,5-22,6) | `30 x guc^0,41` (26-64) |
| Bölge hasar gücü | güç^0,66 | aynı | aynı x 0,72 (`hasar_kat`) |
| Direnç cezası (oyuncu) | 0 | -25 | -50 |
| Canavar direnci | - | +10 | +20 (eksi dirençler kalır) |
| Ölünce altın kaybı | %20 | %25 | %30 |
| Şampiyon / benzersiz | taban | +%8 şampiyon, özellik +1 | +%15, özellik +2; sıradanların %12'si tek özellikli |
| Boss | - | hamle arası x0,9 | x0,8 ve bir evre önceki hamleleri de karıştırır |
| Eşya seviyesi | 1-28 | 28-46 | 46-62 |

**Neden düz çarpan değil:** düz çarpan 1. perdeyi çok kolay, 4. perdeyi aşılmaz yapar. Üslü eğri her zorluğu düzgün bir yokuş yapar ve sonraki zorluk öncekinin sonundan bir adım yukarıda başlar.
**Direnç:** oyuncu direnci en çok %75. Hell'de cezayı kapatmak eşyanın asıl işi olur; hiçbir bölge dirençsiz geçilmez değildir, yalnız yavaştır. Canavarda bağışıklık yok (%100 yazılan direnç motorda %75'te kesilir): her kahraman her yeri tek yetenek ağacıyla geçebilir.
**Kurallar:** zorluk kahramana bağlıdır, konaklarda ya da ana menüde seçilir; görevler ve geçitler her zorlukta ayrı tutulur; eşya, altın, sandık ortaktır. Yetenek ve nitelik ödüllü görevler her zorlukta yeniden ödül verir; puan aynıdır, görev altını canavarınki gibi x3 / x7, taş ödülü bir kademe artar (K-30). Puan sıfırlama zorluk başına bir kez ücretsizdir; sonrakiler altınladır: seviye x 60 / 180 / 420 (`denge.json: fiyat.sifirlama`).

## Hesaplanan yokuş (`python3 tools/denge_tam.py`; kaba hesap, oyunda ölçülmedi)
| | Normal | Nightmare | Hell |
|---|---|---|---|
| sıradan canavar ölür | 0,6-2,6 sn | 0,8-2,7 sn | 0,7-2,5 sn |
| şampiyon ölür | 1,8-7,7 sn | 2,4-8,1 sn | 2,0-7,5 sn |
| boss (1/2/3/4) | 44 / 99 / 110 / 141 sn | 92 / 149 / 136 / 144 | 79 / 125 / 112 / 166 |
| en ağır canavar kaç vuruşta öldürür | 6-20 | 3,4-6,5 (ilk bölge 24) | 2,3-4,6 (ilk bölge 15) |
İlk bölge (MAP_009) her zorlukta ısınmadır.

**Oyunda ölçülünce eklenen iki ayar (T-F15):** bölgenin `dayanim`ı Normal'in eşyasına göredir; Kâbus'ta boss canı `boss_can` 0,45 ile, Cehennem'de boss darbesi düz zırh yetmediği için `boss_hasar` 0,75 ile çarpılır. 2.-4. perde boss'larının kendi çarpanı vardır (`boss_perde`, T-F16: canı `boss_can`ın, darbesi `boss_hasar`ın yerine geçer), çünkü ileride yetenekler çok güçlenir. Ölçüm: `tools/denge_dovus.gd -- [perde2-4] kabus|cehennem`, oyunun içinde `tools/bot_zorluk.gd`.

## Oyunda ölçülen (T-F16, `tools/denge_sefer.gd`)
Bot 1. seviyeden başlar, kendi düşürdüğü eşyayı kuşanır, iksirini kendi altınıyla alır. Haritayı bilir, oyalanmaz: süresi insanınkinden çok kısadır, hedef sürelerle doğrudan karşılaştırılmaz; tehlikeden geç kaçar.
| Normal, beş kahraman | Bölge süresi | Bölge başına ölüm | Boss dövüşü | Boss'ta ölüm | Perde sonu seviye |
|---|---|---|---|---|---|
| 1. perde | 0,7-3,9 dk | 0-1 | 0,8-3,4 dk | 0-1 | 9-10 |
| 2. perde | 1,4-4,2 dk | 0-1 | 1,0-2,4 dk | 0-2 | 14-15 |
| 3. perde | 1,3-5,4 dk | 0-2 | 0,7-2,4 dk | 0-3 | 18-19 |
| 4. perde | 2,0-5,1 dk | 0-1 | 1,0-2,0 dk | 0-3 | 23-24 |
Zor denemeler (beklenen kuşamla; Kurye, Şövalye, Saatçi): Kâbus boss 1,6-2,7 dk ve 1-6 ölüm; Cehennem boss 1,6-3,5 dk ve 0-4 ölüm. Cehennem'in 3. ve 4. perde bölgeleri bot için hâlâ serttir (1-18 ölüm; en kötüsü Kurye, MAP_004): bot direnç toplamaz.

**0.24.1 ölçümü** (`bash tools/denge_tur.sh`, tablo `tools/denge_tablo.py`; beklenen kuşam, beş kahramanın ortalaması, bot):
| Yer | Önce | Sonra | Koşu |
|---|---|---|---|
| MAP_006 Normal, dövüş / ölüm | 5,6 dk / 2,1 | 5,2 dk / 2,1 | 10 |
| MAP_006 Kâbus | 3,4 dk / 3,0 | 2,7 dk / 1,4 | 10 |
| MAP_006 Cehennem | 3,3 dk / 5,3 | 2,5 dk / 3,5 | 15 |
| BOS_001 Cehennem, Şövalye (ortanca süre, ortalama ölüm) | 3,8 dk / 3,3 | 2,7 dk / 2,0 | 7 |
| BOS_001 Cehennem, ötekiler (ortalama süre) | 1,1-3,5 dk | 0,7-2,0 dk | 3'er |

Değişen: `MAP_006.dayanim` 4,3 → 3,0; Cehennem `boss_perde.BOS_001` can 0,6 ve hasar 0,6 (önce 1 ve 0,75). 0.21.3'te dokunulmaz boss'un süreli hasardan can vermemesi BOS_002-004'ün süresini değiştirmedi (45'er koşu, önce ve sonra aynı); BOS_001'in eski hâli ölçülmedi. Bot Hamal'ın yanından dolanmaz: Normal'de özel Hamal'a 90 saniyeden çok vurduğu oldu.

**0.26.1 ölçümü** (bot, beklenen kuşam, beş kahraman; süreli hasarın düzeltilmesinden sonra): BOS_004 `boss_perde` Kâbus can 0,82 → 1,25, hasar 0,55 → 0,48; Cehennem can 0,88 → 1,6, hasar 0,36 → 0,4.
| BOS_004 | Önce, dk / ölüm | Sonra, dk / ölüm | Koşu (önce, sonra) |
|---|---|---|---|
| Kâbus | 1,0 / 0,6 | 1,6 / 0,8 | 8, 20 |
| Cehennem | 1,1 / 0,0 | 1,7 / 0,3 | 5, 20 |

Kahramana göre Cehennem: Kurye 1,4, Chicken Mage 1,3, Şövalye 1,7, Nine 1,7, Saatçi 2,5 dk. Öteki bosslara dokunulmadı; Cehennem'de BOS_001 1,2, BOS_002 0,9, BOS_003 1,5 dk (beşer koşu), Kurye ve Chicken Mage'de 0,5-0,8 dk'ya iner.

## Dünyada ne değişir (sayı değil görüntü)
| | Nightmare | Hell |
|---|---|---|
| gök | doğu ufku bir ton açık; ay daha alçak | doğuda ince bir şerit; ay yok |
| köy | nüfus tahtasında yeni bir sayı; Aldous takvim tutmaya başlar | herkes pencereden doğuya bakar |
| canavar | yeşil gözde altın benek | altın çoğunlukta; ölünce daha uzun parlar (*varmaya* yakınlar) |
| koli | ipi değişmiş, ikinci damga vurulmuş | üç damga, köşesi ezik, daha sıcak |
| Wren | bir basamak daha yakın durur | elini koliye değdirir |
| son konak | Night Clerk "number two" der | askı boştur: üniforma işe çıkmış |

**Kodda (T-F15 D5):** `core/world.gd` + `data/dunya.json`. Dünyanın adı: ilk deneme "", `1`, `1b` (ikincisi teslim edildi), `2`, `teslim`, `iade`. Gök ve ışık `map/theme.gd dressed`, göz `boya.gdshaderinc goz_altin`, köy `town/life_koy.gd` (nüfus 37'den başlar, her boss'ta bir artar, hiç azalmaz), koli `player/parcel_marks.gd`, Wren ve memur `town/settlement.gd`, sözler `NPC_nnn_{T2,T3,TESLIM,IADE}`, sayfalar `ACT_n_{OPEN,CLOSE}_{2,3}` ve `END_{ONE,TWO,HERO,HOME}_CHR_nnn`, açılış menüsü `ui/menu_scene.gd` (varılan perdenin havası, teslimde güneş, iadede adının yazılı olduğu kapı). Sondan sonra Wren konaklarda durmaz; yerinde ıslak bir pul kalır (QST_025 sürüyorsa bitene dek bekler). Resim: `DUNYA=2 bash tools/vitrin.sh kasaba gez:0:2 a.png`.

## Canavar özellikleri
T-F11'in dokuzu her zorlukta vardır: `hizli zirhli atesli cagiran isinlanan aura vampir tas bolunen` (`enemies/traits.gd`). Zorlukla gelen yedi yeni (`UI_TRAIT_*`):
| Kimlik | Ad | Etki | En erken |
|---|---|---|---|
| buzlu | Frostbound | vurunca yavaşlatır, ölünce 1,2 sn sonra donduran halka (önceden belli) | Nightmare |
| zehirli | Mouldered | ardında zehir izi | Nightmare |
| yansitan | Return to sender | 4 sn'de bir 1 sn mermi yansıtır (yüzeyi parlar) | Nightmare |
| kalkanli | Registered | öbek arkadaşları ölmeden %50 az hasar; aralarında kırmızı ip görünür | Nightmare |
| golgeli | Redacted | adı ve can çubuğu siyah şeritli, yakınındaki fenerler kısılır | Hell |
| zamansiz | Undated | yavaşlatma ve sersemletme yarı süre | Hell |
| ikiz | In duplicate | iki tane; canları ortak | Hell |
Birlikte gelmez: `yansitan + atesli`, `isinlanan + ikiz`, `kalkanli + tas` (haksız ölüm olmasın); `traits.gd: CLASH`a eklenir.

## Ganimet
- Nightmare: büyülü x1,25, nadir x1,5, set ve benzersiz x2, altın x3. Hell: x1,3 / x2 / x3,5 / x7.
- Eşya seviyesi bölge gücünden: `s = canavar bölgesinin hedef seviyesi + 1` (şampiyon +2, benzersiz ve boss +3).
- **Akıllı düşüş:** silahların %60'ı oynanan sınıfın silahıdır.
- Boss ilk kesişte zorluk başına bir garanti benzersiz; tekrar kesişte %35.
- Üst sürüm benzersizler yok: her benzersiz her zorlukta düşebilir, seviyesi düştüğü yere göre atılır; böylece sevilen eşya eskimez.
- Kahraman setleri (17) Nightmare'tan, "Final Notice" adlı 6 benzersiz (ITM_240-245) yalnız Hell'den: eşyada `zorluk` yazan yalnız o denemede düşer, `siklik` 0,3 ile seyrektir. Hesapla bir Hell turunda ortalama 2,3 tane (`tools/ganimet_final.gd`).

## Oyun sonu
1. **Dead Letter Office (MAP_020):** son boss'tan sonra Night Clerk'ten görev (QST_026, tekrarlı); alınınca 4. perdenin haritasında geçit taşı uyanır. Ocak ve kule odalarından rastgele katlar, tek görünüm (`olu_mektuplar`). Her kat bir öncekinden %12 güçlü (can ve tecrübe; hasar güç^0,66). Canavarların %75'i kesilince merdiven açılır: ya inilir ya koli alınıp çıkılır. İnilen katların kolisi yukarı postalanmıştır; **ölünce yalnız o katınki gider** (altın da düşmez, çünkü kata dönülmez). Yeniden girişte 1. kat ya da bitirilen her üç katın sonrası seçilir. En derin kat denemeye özel kaydedilir (`yolculuk.kat`), kahraman ekranında durur; verilmeyi bekleyen koli `yolculuk.emanet`tedir. Biten katın alınmamış kolisi `yolculuk.koli`de saklanır: oyun o anda kapanırsa açılışta verilir (kullanıcı, 2026-12-30). Sayıların hepsi `MAP_020.json: kademe`, kod `game/scripts/endgame/`.
   **Şerhler:** 3 katta bir yenisi eklenir, en çok üçü birden geçerlidir (dördüncüsü gelince en eskisinin üstü çizilir); her biri koliye bir eşya ekler. Üstteki şeritte damga olarak hep görünür, kata girince ne yaptığı bir fişte okunur.
   | Şerh | Bütün katta |
   |---|---|
   | Handle with Care | kırılan her şey 0,7 sn sonra patlar (turuncu çember); canavarı da vurur |
   | Do Not Bend | ışınlanan ve göz kırpan yok, herkes zırhlı |
   | Postage Due | altın düşmez, eşya iki kat düşer |
   | Overdue | zemin üç kata yakın sık çöker |
   | Registered Post | her öbeğin başında bir şampiyon |
   | Burn After Reading | durmadan kül yağar, Kül Kâtibi hep vardır |
2. **Mektuplar:** her kat okunmamış bir `LETTER_nn` verir. Defterde (`ui/letters_screen.gd`) her mektubun altında Gece Memuru'nun notu durur: ona ne oldu (`LETTER_nn_FATE`). Yirmi dördü okununca bir kez kapanış açılır (`endgame/letters_close.gd`): zarflar sırayla mühürlenir, defterin son sütunu dolar, 2 yetenek puanı ve altın verilir. Kapanışta boss çağrılmaz. **Her beşinci kat** The Sorting Engine'in salonudur (BOS_005, 17 "Ek bosslar").
3. **Bölge tekrarı:** temizlenen bölgeler yeni tohumla kurulur, günde değil istendiğinde.
4. **Beş kahraman, tek sandık:** ikinci kahraman yarı sürede büyür (sandıktaki eşya). Son sahneler her kahramanda farklı bir cümle taşır.
Süre, seri ya da "her gün gir" zorlaması yok.

## Hedef süreler
| | İlk oyun | Alışmış oyuncu |
|---|---|---|
| Perde 1 | 1,5-2 saat | 45 dk |
| Perde 2 | 2,5 saat | 1 saat |
| Perde 3 | 2,5 saat | 1 saat |
| Perde 4 | 3 saat | 1,2 saat |
| **Normal** | **~10 saat** | ~4 saat |
| Nightmare | 8 saat | 4,5 saat |
| Hell | 9 saat | 5,5 saat |
| 60. seviye ve kat 20 | +10 saat | |
Ölçü: bölge başına 12-20 dk, boss 1,5-3 dk, konakta 2-4 dk. (Vizyondaki "15+ saat" karşılanır.)

## Kod sözleşmesi (T-F15)
- `hero.difficulty: String`; kayıt sürümü artar, eski kayıt `normal` olur. `gorevler`, `gecitler` zorluk başına sözlük; göç eskisini `normal` altına koyar (`tests/kayitlar`).
- `core/difficulty.gd` (yeni, durağan): `power(map)`, `damage_power(map)`, `resist_penalty()`, `loot_factor(rarity)`, `trait_count(rank)`. Çağıranlar: `main.gd load_map` (`swarm.power`, `swarm.damage_power`), `loot.gd`, `traits.gd`, `health.gd`.
- `swarm.damage_of` ve `traps` hasarı `damage_power` kullanır; can ve tecrübe `power`.
