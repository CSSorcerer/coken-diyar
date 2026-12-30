# 18 Dört yeni kahraman
Nedenleri ve sesleri 16'da. Veri: `data_taslak/characters, skills, weapons`; model sözleşmesi `data_taslak/models/MDL_110..117`. Ekrandaki ad ve açıklamalar İngilizcedir (`SKL_nnn_NAME/_DESC`).

## Ortak sözleşme
- **Boy ve ölçü:** Kurye 1,7 m sayılır. Kemik ≤ 48, üçgen ≤ 9000, doku 1024 (kabartma 512). Silüet kuralı: 256 px'te birbirinden ve canavarlardan ayrılır. **Kırmızı** her kahramanda bir yerde vardır (oyuncunun rengi, 08): Kurye pelerin, Tavuk ibik ve atkı, Buzdolabı kapağa bağlı kurdele, Nine yazma, Saatçi astar.
- **Koli** her kahramanda görünür: Tavuk kanadının altında, Buzdolabı'nın üstüne kayışla bağlı, Nine'nin sırt sepetinde, Saatçi'nin askılı tezgâhında. Karanlıkta ipinden ışık sızar.
- **Fener** herkeste vardır (oyuncu ışığı): ibikteki alev · kapak ışığı · kürek sapındaki fener · göğüsteki lamba-saat.
- **Klipler:** `idle run attack run_attack cast hit die` + sınıfa özel. `rest`: 20 sn boş durunca. Soluma, göz kırpma, kumaş ve tüy hareketi her klipte. Vuruş anı saldırı klibinin %45'idir.
- **Yetenek alanları T-F11 motorununkidir** (`skills/engine.gd`): `davranis` = mermi (`adet` + `yay` = yelpaze, `delme`), zincir, nova (`koni` varsa yarım açı, radyan; `nara` = yalnız etki), kapan, taret, kanal, guclen (`statlar`), atil, isinlan, isaret; `etki: {ad: {guc, sure, guc_seviye, hasarla}}`, `x_seviye` puanla büyür, `satir/sutun` ağaçtaki yeridir. Hasar türleri: fiziksel, isik, ates, buz, zehir. Etkiler: yanik, yavas, donma, zehir, sersem, korku, kanama, isaret, bagli.
- **Motora eklenecek üç yeni tür:** `alan` (yerde kalan bölge: `yaricap, sure, ara`, `uyari`, `desen: cizgi`), `yoldas` (yürüyen yandaş: `birim, adet, can, sure 0 = kalıcı`), `aura` (kahramanla gelen halka). Yeni **ek alanlar:** `geri_doner, seker, patla_yaricap, cikar, bosluga_iter, donmusa_carpan, iyilestir, iyilestir_sn, kalkan_oran, azalt, olmez, dirilt, yansit_mermi, yanki, geri_sar, can_geri, tekrar, gom, giremez, catlat, kiskirt, bitince, bosluk_gecer`. Her birinin anlamı yeteneğin İngilizce açıklamasında ve tabloda; sayılar veride. Motoru büyütmeden önce kahramanı yapan işçi bunları `skills/kinds/<tür>.gd` olarak ekler.
- Yetenek seviye kapıları 1 / 4 / 6 / 8 / 12 / 18 / 24; en çok 10 puan, son yetenek 5. **Sinerji:** `sinerji` listesindeki yeteneğe konan her puan bu yeteneğe %5 hasar verir.
- Eşya: silahlar `sinif` ile kısıtlıdır, diğer her şey ortaktır. Sandık bütün kahramanlarca paylaşılır.
- **Açılma:** beş kahraman da baştan seçilebilir (kilit yok; oyuncu denemek için on saat beklemesin). Kahraman seçiminde `CHR_nnn_INTRO` okunur.

| | Kurye | Chicken Mage | Fridge Knight | Granny | Clockmaker |
|---|---|---|---|---|---|
| Can / kaynak | 100 / 50 | 82 / 80 | 160 / 60 | 125 / 50 | 100 / 65 |
| Hız | 6,0 | 5,9 | 5,2 | 5,5 | 6,1 |
| Uzaklık | uzak | uzak | dibinde | dibinde, tuzakla orta | dibinde ya da kurulumla uzak |
| Atılma | düz atılış, yanan iz | süzülme, boşluk aşar | omuz, vurur | yerin altından | anında atlar |
| Oyuncu ne hisseder | hep hareket | sürü sahibi, kırılgan, parlak | ağır, durdurulamaz | sabırlı, yeri hazırlar | satranç, hatayı geri alır |
| Zorluk | kolay | orta | kolay | orta | zor |

---
### Yeni kahraman nasıl eklenir (S8'de kuruldu)
- `CHR_xxx.json`: `agaclar`, `kaynak` (ad, renk, huy: `fener_yaninda`, `vurunca`, `hasar_alinca`, `borc`, `toprak`; `player/resource.gd`), `govde` (kemikler, ayak izi, `ses`; `player/hero_rig.gd`). `govde.ses` "tavuk" ise `tavuk_<olay>` sesi ortak olayın yerine çalar.
- Yeni yetenek türü `skills/kinds/`: `alan` (yerde süren), `yoldas` (çağrı; en çok sayısı veride), `aura`. Görüntü: `view_cast.gd` `OWN` tablosuna sınıfın `view_*.gd` dosyası; ses `SKL_xxx_salinir`, `SKL_xxx_<olay>` (`data/ses_olaylari.json`).
- Sınıf silahı ve eşyası: eşyada `sinif` ve `silah` (`items/class_gear.gd`); başka sınıfa düşmez.
- Arayüz: `python3 tools/arayuz/atlas.py --kahraman CHR_xxx` sınıfın kendi atlasını yapar; ortak atlas değişmez.
- Yakın dövüş silahı: `tur: "savurma"`, `aci` (derece), `menzil` (`weapons/swings.gd`). Omuz atılma: `atilma.tur: "omuz"` + `hasar, genislik, savur, sersem` (`player/shove.gd`). Taban zırh: `savunma`. `kaynak.ocak_yaninda` ateş yanında erime.
- S8'de gelen türler ve alanlar: `nefes` (tutulan koni, `biriktir`/`birikince`), `kiskirt`, `bitince: "halka"`, `azalt`, `olmez`, `iyilestir` (`hemen`), `iyilestir_sn`, `yansit_mermi`, `seker`, `donmusa_carpan` (`skills/kinds/nefes, kiskirt, kiler`).
- S8a'da gelenler (`skills/kinds/nine.gd`): `tunel` türü (yerin altından geçer, çıkışta vurur); alanlar `toprak_harcar`, `tek` (alan bir kez vurur), `catlat`, `gom`, `engel`, `giremez`, `olunce {iyilestir, toprak}`, `dirilt`, `mana_sn`, `desen: sira`. Gövdede `silah_klibi {WPN: klip}` ve `portre_boy`. Yandaş görüntüsü: `view_brood.gd build()` başka modelle de kurulur (`view_grave_folk.gd`).
- S8b'de gelenler (`skills/kinds/saatci.gd`, `saatci_iz.gd`, görüntü `view_clock*.gd`): `kur` ve `cark` türleri; alanlar `geri_doner`, `mermi_yavas`, `mermi_dondur`, `geri_sar`, `can_geri`, `yanki`, `tekrar`, `bekleme_sifirla`, `iz_etki`, `bitince {guc, sure}`; silahta `pay`, `deler`, `geri_doner`; sınıfta `zamansiz`.
- Portre ana pakettedir: `python3 tools/arayuz/atlas.py --portre` (bütün kahramanlar tek `kahraman_portre.webp`).
- **Kahraman paketi:** Kurye dışındaki kahramanın modeli, dokusu, arayüz atlası ve sesleri `paket_1NN.pck` olur (NN = CHR numarası). `tools/paketler.py` listeyi yapar (sesler `SES_KAHRAMAN`), `core/packs.gd` seçilince ya da kayıttan açılınca indirir; inmeden oyun başlamaz, seçme ekranı paketsiz çalışır.
- Deneme: `KAHRAMAN=CHR_xxx bash tools/vitrin_yetenek.sh ...`; denge: `tools/denge_dovus.gd`da `BUILDS` ve `HEN`/`KNIGHT` gibi bir liste.

## CHR_002 Chicken Mage (`MDL_110`, çağrılar `MDL_114`)
**Görünüş:** 1,45 m dik duran, geniş gövdeli yaşlı tavuk; gri-altın tüy, uçları yıpranmış lacivert medrese cübbesi (içi yıldız haritası işlemeli, bazı yıldızlar sökülmüş), kırmızı atkı, boynunda söndürülmemiş küçük fener. İbiği düşük bir **alev gibi** yanar; kaynağı azalınca kısılır. Kanat uçları el gibi asa tutar. Gözlük yok, şapka yok: gülünç değil, *kıdemli*. Asa: ucunda sönük güneş taşı tutan kıvrık çoban değneği (WPN_010) ya da rüzgâr horozu (WPN_011).
**Hareket:** yürürken baş geride kalıp sonra yetişir; koşarken eteği toplar; durunca toprağı bir kez eşeler, utanıp bırakır. `glide` süzülme, `call` ötüş (göğüs şişer, gök bir an açılır), `channel` huzme, `rest` tek ayak, baş kanatta. `die`: tüyler yukarı çıkar, cübbe yavaş iner.
**Kaynak: Warmth (Sıcaklık).** Hızlı dolar (3/sn), fenere 4 m yakınken iki katı. Buz bölgelerinde ayaz göstergesini yavaşlatır.
**Farkı:** kendi zayıf, sürüsü çalışır. Civcivler kalıcıdır (`sure: 0`), ölünce 6 sn sonra yumurtadan çıkar; bölge geçince gelirler; adları yoktur ama her biri ayrı yürür.
**Silah:** WPN_010 yakan mermi, uzun; WPN_011 kısa üçlü tüy yelpazesi. **Başlangıç eşyası:** WPN_010, Eski Pul, 2 can 3 mana iksiri.

**Dawn** (Şafak, `safak`)
| Kimlik | Ad | Tür | Sev. | Ne yapar | Sayı |
|---|---|---|---|---|---|
| SKL_100 | First Light | mermi | 1 | Yakan bir ışık kıvılcımı atar. | 9 kaynak, 0.9 sn, 13+5.5, yanik 3 sn |
| SKL_101 | Sunseed | yer alanı | 6 | Yere sarısı yanan bir yumurta kırar. | 16 kaynak, 4 sn, 18+7.5, yanik 2 sn |
| SKL_102 | Warm Hands | pasif | 4 | Ateş hasarı artar. | +0.08 ates_yuzde/puan |
| SKL_103 | Cockcrow | nara | 6 | Güneşi çağırır; karanlıkta doğanlar kaçar. | 14 kaynak, 9 sn, 14+6, korku 2 sn |
| SKL_104 | Daybreak Ring | halka | 12 | Çevrene genişleyen bir şafak halkası yayar. | 20 kaynak, 5 sn, 34+12.5, yanik 3 sn |
| SKL_105 | Early Riser | pasif | 8 | Sıcaklık daha çabuk dolar. | +0.1 mana_dolum/puan |
| SKL_106 | Sunbeam | kanal | 18 | Tuttuğun sürece yakan bir ışık huzmesi. | 28 kaynak, 3 sn, 26+8.5, yanik 2 sn |
| SKL_107 | The Sun, Briefly | yer alanı | 24 | Küçük bir güneş doğar, beş saniye kalır. | 45 kaynak, 40 sn, 64+18, yanik 4 sn |

**Brood** (Kuluçka, `kulucka`)
| Kimlik | Ad | Tür | Sev. | Ne yapar | Sayı |
|---|---|---|---|---|---|
| SKL_110 | Hatchlings | yoldaş | 1 | Yanında savaşan civcivler çıkarır. | 18 kaynak, 6 sn, 6+2.5 |
| SKL_111 | Thrown Egg | mermi | 6 | Patlayan yumurta; bazen içinden civciv çıkar. | 12 kaynak, 2.5 sn, 22+8 |
| SKL_112 | Brooding Heat | pasif | 4 | Çağırdıkların daha sert vurur. | +0.1 cagri_hasar/puan |
| SKL_113 | Buried Egg | kapan | 12 | Basınca patlayan bir yumurta gömer. | 16 kaynak, 5 sn, 42+14, sersem 0.6 sn |
| SKL_114 | Mother's Wing | güçlenme | 12 | Sana ve civcivlerine kalkan verir. | 22 kaynak, 16 sn |
| SKL_115 | Full Clutch | pasif | 8 | Bir civciv daha. | +1 cagri_adet/puan |
| SKL_116 | Old Redcomb | yoldaş | 18 | Dev bir horoz ruhu iner ve seni korur. | 40 kaynak, 30 sn, 26+9, kanama 3 sn |
| SKL_117 | Everything Hatches | halka | 24 | Bütün yumurtalar aynı anda çatlar. | 45 kaynak, 45 sn, 130+38 |

**Feather** (Tüy, `tuy`)
| Kimlik | Ad | Tür | Sev. | Ne yapar | Sayı |
|---|---|---|---|---|---|
| SKL_120 | Quill Fan | yelpaze | 1 | Kanatan tüyler savurur. | 9 kaynak, 1.2 sn, 7.5+3.2, kanama 3 sn |
| SKL_121 | Flutter | atılma vuruşu | 6 | Boşluğun üstünden süzülür, ardında ağır tüyler bırakır. | 12 kaynak, 5 sn, 16+6 |
| SKL_122 | Hollow Bones | pasif | 4 | Daha hızlı yürürsün. | +0.04 hiz/puan |
| SKL_123 | Moulting Cloud | yer alanı | 12 | Canavarların göremediği bir tüy bulutu. | 18 kaynak, 8 sn, 13+4.5, yavas 1 sn |
| SKL_124 | Pecking Order | işaret | 12 | Hedefi işaretler: herkes ona saldırır. | 10 kaynak, 6 sn, isaret 8 sn |
| SKL_125 | Down Coat | pasif | 8 | Savunman artar. | +1 savunma/puan |
| SKL_126 | Updraft | halka | 18 | Çevreni geri iter; kenardakiler düşer. | 20 kaynak, 7 sn, 54+17 |
| SKL_127 | The Long Migration | kanal | 24 | Hayalet sürü ekranı boydan boya geçer. | 72 kaynak, 35 sn, 60+18, yavas 1 sn |

**Kurulumlar:** *Dawn* yakıp patlatma (spor bulutlarını zincirler) · *Brood* işaretle ve sürüyü sal: `SKL_124` + 110 + 116 · *Feather* uçurumdan itme (126) ve kanama. Karma: `SKL_113` gömülü yumurta + `SKL_103` korku: kaçan canavar yumurtaya basar.

---
## CHR_003 Fridge Knight (`MDL_111`, eşya ve mermiler `MDL_117`)
**Görünüş:** 1,95 m; gövdesi krem emaye bir soğuk dolabın ta kendisi: yuvarlatılmış köşe, menteşeli göğüs kapağı, krom sürgü, kenarlarda pas ve çatlak emaye, altında dövme demir bacaklar. Kolları kiler zincirli zırh. Miğfer küçük bir buzluk kapağı, ızgarasından soğuk buhar. Tabela yanda: PERISHABLE. KEEP UPRIGHT. (SIGN_16). Sürgüye bağlı kırmızı kurdele: sahibinin dönerken tanıması için. Kapağın aralığından **sıcak sarı ışık**. Çağdaş mutfak eşyası gibi değil, tarikat zırhı gibi: perçin, arma (kapalı ocak), el yapımı.
**Hareket:** ağır, dik; dönerken bütün gövde döner. Boşta uğuldar, uğultu kesilince 1 sn herkes sessizleşir. `guard` kapanır (kolları içeri), `breath` kapağı aralar, `shoulder`, `open` tam açılır (ışık patlar), `rest`: oturur, kapağını iki eliyle tutar. `die`: diz çöker ama kapak açılmaz.
**Kaynak: Cold (Soğuk).** Neredeyse kendiliğinden dolmaz (0,6/sn); **vurunca +3, vurulunca +4**. Ateş yanında azalır. Savaşa girmek zorundadır.
**Farkı:** ortada durur, dondurur, kırar. Kiler ağacı ekip değil *kendi* için pişirir; iksire en az muhtaç kahraman.
**Silah:** WPN_012 Ice Tongs (hızlı, yavaşlatır), WPN_013 Larder Cleaver (ağır, kanatır); ikisi de `tur: savurma` (önündeki yayı biçer). Taban zırhı `savunma: 10`. **Başlangıç eşyası:** WPN_012, Teslimat Kalkanı, 4 can iksiri.

**Cold** (Soğuk, `soguk`)
| Kimlik | Ad | Tür | Sev. | Ne yapar | Sayı |
|---|---|---|---|---|---|
| SKL_140 | Frost Swing | koni | 1 | Önündekileri biçer ve yavaşlatır. | 8 kaynak, 1.2 sn, 20+6, yavas 2 sn |
| SKL_141 | Open a Crack | kanal | 6 | Tuttukça soğuk üfler; üçüncü nefeste dondurur. | 23 kaynak, 3 sn, 12+4.5, donma 0.8 sn |
| SKL_142 | Thicker Ice | pasif | 4 | Soğuk hasarı artar. | +0.08 buz_yuzde/puan |
| SKL_143 | Ice Cubes | yelpaze | 6 | Seken buz küpleri savurur. | 12 kaynak, 3 sn, 12+5, yavas 1.5 sn |
| SKL_144 | Cold Floor | yer alanı | 12 | Durduğun yeri buza keser. | 18 kaynak, 8 sn, 14+5, yavas 1 sn |
| SKL_145 | Never Defrost | pasif | 8 | Donma ve yavaşlatma uzar. | +0.06 etki_sure/puan |
| SKL_146 | Shatter | halka | 18 | Donmuş düşmanlar parçalanır. | 20 kaynak, 5 sn, 54+17.5 |
| SKL_147 | Deep Winter | yer alanı | 24 | Çevrende kısa ve gerçek bir kış başlar. | 45 kaynak, 45 sn, 52+13, donma 1.2 sn |

**Door** (Kapak, `kapak`)
| Kimlik | Ad | Tür | Sev. | Ne yapar | Sayı |
|---|---|---|---|---|---|
| SKL_150 | Door Slam | atılma vuruşu | 1 | Atılır ve kapıyı çarparsın. | 10 kaynak, 4 sn, 22+10, sersem 0.8 sn |
| SKL_151 | Shut Tight | güçlenme | 6 | Kapanırsın; açılınca soğuk patlar. | 14 kaynak, 12 sn |
| SKL_152 | Enamel Plate | pasif | 4 | Savunman artar. | +2 savunma/puan |
| SKL_153 | Rattle | nara | 6 | Düşmanları kendine çeker, gelen zarar azalır. | 12 kaynak, 10 sn |
| SKL_154 | Swing Wide | halka | 12 | Kapıyı savurur, çevrendekileri iter. | 16 kaynak, 5 sn, 44+18 |
| SKL_155 | Heavy Hinges | pasif | 8 | Darbeyi kesme şansı. | +0.03 blok/puan |
| SKL_156 | Polished Front | güçlenme | 18 | Mermiler atana döner. | 20 kaynak, 14 sn |
| SKL_157 | Standing Order | aura | 24 | Süre boyunca ölemezsin, gelen zarar %30 azalır. | 45 kaynak, 60 sn, 5+0.5 sn |

**Larder** (Kiler, `kiler`)
| Kimlik | Ad | Tür | Sev. | Ne yapar | Sayı |
|---|---|---|---|---|---|
| SKL_160 | Warm Plate | güçlenme | 1 | Canını zamanla doldurur. | 16 kaynak, 10 sn |
| SKL_161 | Tinned Goods | mermi | 6 | Seken ağır bir konserve atar. | 9 kaynak, 1.5 sn, 28+9, sersem 0.3 sn |
| SKL_162 | Well Stocked | pasif | 4 | Azami canın artar. | +0.06 can/puan |
| SKL_163 | Milk of Courage | güçlenme | 12 | Hız ve hasar verir. | 18 kaynak, 18 sn |
| SKL_164 | The Jar at the Back | yer alanı | 12 | Zehirli bir kavanoz kırar. | 16 kaynak, 7 sn, 18+7, zehir 4 sn |
| SKL_165 | Leftovers | pasif | 8 | Öldürdükçe canın dolar. | +2 oldurme_can/puan |
| SKL_166 | Set the Table | yer alanı | 18 | İyileştiren bir sofra kurar. | 24 kaynak, 24 sn |
| SKL_167 | The Kept Meal | güçlenme | 24 | Saklanan yemeği açarsın: tam can ve büyük güç. | 40 kaynak, 120 sn |

**Kurulumlar:** *Shatter* 141 ile dondur, 146 ile kır (donmuşa 2,5 kat; donma T-F11'in kuralıyla `yavas` birikince de olur) · *Door* 153 ile topla, 151 ile kapan, açılınca patla · *Larder* 164 zehir + 166 sofrada dur. `SKL_167` hikâyesi: 16, "On ikinci ulak ve saklanan yemek".

---
## CHR_004 Granny Gravedigger (`MDL_112`, ruhlar `MDL_115`)
**Görünüş:** 1,5 m, kamburu dik bir yaşlı kadın; koyu yün palto (cepleri dolu: ip, çivi, şeker), kırmızı çiçekli yazma, bilekte nazarlık, çamurlu erkek çizmesi (kocasının). Sırtında sepet. **Küreği** boyundan uzun, ağzı parlak; sapında fener asılı. Yüz: derin çizgi, sakin göz; kızgın değil, meşgul.
**Hareket:** küreği baston gibi kullanır; koşunca omzuna atar, beklenmedik kadar çevik. `dig` tek hamle, `emerge` topraktan önce kürek çıkar, `scold` parmak sallar, `rest` küreğe yaslanıp paltosundan çay çıkarır. Mezar taşının yanından geçerken eliyle dokunur (4 m içinde, dakikada bir). `die`: "Not yet" der gibi oturur, kürek dik kalır.
**Kaynak: Breath (Nefes)** + **Soil (Toprak):** 6 m içinde ölen her canavar 1 toprak verir (en çok 5; sepette dolar, çevresinde filizli kesek olarak döner). Sıradaki Burial yeteneği hepsini harcar, toprak başına %12 güçlenir. Taban zırhı `savunma: 10`.
**Farkı:** savaş yerini önce hazırlar; çukur, mum, tuz. Zemini kırabildiği için çöken bölgelerde en tehlikeli kahramandır (`catlat`).
**Silah:** WPN_014 Gravedigger's Spade, WPN_015 Cemetery Pike (uzun, delen). **Başlangıç eşyası:** WPN_014, Yamalı Yelek, 3 can iksiri, bir demlik (süs; `rest`te görünür).

**Spade** (Kürek, `kurek`)
| Kimlik | Ad | Tür | Sev. | Ne yapar | Sayı |
|---|---|---|---|---|---|
| SKL_180 | Flat of the Spade | koni | 1 | Küreğin düzüyle vurur, sersemletir. | 6 kaynak, 1.4 sn, 32+15, sersem 0.5 sn |
| SKL_181 | Break Ground | yer alanı | 6 | Önünde bir çizgi boyunca yeri yarar. | 14 kaynak, 3.5 sn, 28+11, yavas 1.5 sn |
| SKL_182 | Strong Back | pasif | 4 | Hasarın artar. | +0.08 hasar/puan |
| SKL_183 | Headstone | yer alanı | 12 | Mezar taşı düşürür; taş bir süre yolu keser. | 18 kaynak, 6 sn, 64+22, sersem 0.8 sn |
| SKL_184 | Under and Up | tünel | 12 | Yerin altından geçer, çıkarken savurur. | 14 kaynak, 6 sn, 38+14 |
| SKL_185 | Callused | pasif | 8 | Savunman artar. | +2 savunma/puan |
| SKL_186 | Upheaval | halka | 18 | Çevrende bütün zemini kaldırır. | 22 kaynak, 7 sn, 60+20, sersem 0.5 sn |
| SKL_187 | Six Feet | yer alanı | 24 | Çukur açar; canı azalan düşman gömülür. | 45 kaynak, 45 sn, 140+40, 3 sn açık, sınır %20+2 |

**Burial** (Gömü, `gomu`)
| Kimlik | Ad | Tür | Sev. | Ne yapar | Sayı |
|---|---|---|---|---|---|
| SKL_190 | Open Grave | kapan | 1 | Düşeni tutan bir çukur kazar. | 12 kaynak, 4 sn, 26+10, bagli 2.5 sn |
| SKL_191 | Grave Candle | kule | 6 | Işık atan bir mum diker. | 16 kaynak, 6 sn, 10+4, yanik 2 sn |
| SKL_192 | Good Soil | pasif | 4 | Çukur ve mumların güçlenir. | +0.09 tuzak_hasar/puan |
| SKL_193 | Rest Now | işaret | 6 | İşaretler; ölünce sana can ve toprak verir. | 8 kaynak, 5 sn, isaret 7 sn |
| SKL_194 | Borrowed Hands | yer alanı | 12 | Topraktan çıkan eller düşmanı tutar. | 18 kaynak, 8 sn, 16+6, bagli 0.55 sn |
| SKL_195 | Keep the Names | pasif | 8 | İşaret ve yavaşlatma uzar. | +0.06 etki_sure/puan |
| SKL_196 | Procession | yoldaş | 18 | Dört fenerci ruh sıra olup yürür. | 32 kaynak, 24 sn, 22+8, yanik 2 sn |
| SKL_197 | Everyone I Buried | yoldaş | 24 | Gömdüğün herkes on saniye yanında durur. | 50 kaynak, 60 sn, 34+10 |

**Old Ways** (Eski Usul, `eski`)
| Kimlik | Ad | Tür | Sev. | Ne yapar | Sayı |
|---|---|---|---|---|---|
| SKL_200 | Strong Tea | güçlenme | 1 | 8 sn boyunca can ve nefes yeniler. | 14 kaynak, 14 sn |
| SKL_201 | Scolding | nara | 6 | Düşmanı kaçırır; 4 sn gelen darbe %20 azalır. | 12 kaynak, 9 sn, 10+4, korku 2 sn |
| SKL_202 | Stubborn | pasif | 4 | Azami canın artar. | +0.06 can/puan |
| SKL_203 | Salt Circle | yer alanı | 12 | Sıradan canavarların giremediği bir çember. | 20 kaynak, 14 sn, 12+5, yanik 1 sn |
| SKL_204 | Moth Prayer | aura | 12 | Çevrende ışıklı güveler döner ve yakar. | 20 kaynak, 20 sn, 12+4, isaret 2 sn |
| SKL_205 | Old Eyes | pasif | 8 | Daha iyi ganimet. | +0.05 sans/puan |
| SKL_206 | Lay to Rest | zincir | 18 | Altın ışık düşmandan düşmana atlar. | 20 kaynak, 4 sn, 46+15, yavas 1 sn |
| SKL_207 | Not Yet | güçlenme | 24 | Süre içinde ölürsen kalkarsın. | 40 kaynak, 90 sn |

**Kurulumlar:** *Spade* 181 + 186 ile çatlat, düşür · *Burial* 190 çukurda tut, 191 mumlar vursun, 193 işaretle; 5 toprakla 196 · *Old Ways* 203 tuzun içinde 204 güvelerle dur, 206 ile yatır. BOS_001'e karşı özel söz (`skills/view_nine_words.gd`): Bekçi "You're late, my dear" der, Nine cevap verir; canı %62 ve %30'a inince ve öldüğünde yine konuşur.

---
## CHR_005 Clockmaker (`MDL_113`, kurulumlar `MDL_116`)
**Görünüş:** 1,85 m, çok ince, uzun kollu; kömür grisi iş ceketi, içi kırmızı astar, deri önlük (alet cepleri), alnında üç mercekli gözlük, göğsünde kapağı açık cep saati (ışığı buradan; **durmuş**, 11:59). Yüzü yarı gölgede, saçı toplu. Sırtında dar takım tezgâhı. Elleri yağ lekeli, titrer; iş yaparken titremez.
**Hareket:** her klipte çok ince bir *tık* ritmi (adımlar tam aralıklı). `blink`: ardında 0,3 sn görüntü. `wind` zemberek kurar, `rewind` hareketi geriye oynar, `rest` saatini açar, kulağına tutar, kapatır. `die`: düşerken yarı yolda bir an durur, sonra düşer.
**Kaynak: Minutes (Dakika)** ve **borç:** dakikası bitince yetenek yine çalışır, 30'a kadar borca girer; borç 5 sn içinde can olarak ödenir (dakika başına 0,5 can). Küre kırmızı kenarla gösterir.
**Farkı:** en kırılgan ve en çok seçenekli. Hata geri alınabilir (`SKL_241`, 247). `durus` ve `durgun_balon`dan etkilenmez: kulede tek vurabilen odur.
**Silah:** WPN_016 Hour and Minute (çift, çok hızlı), WPN_017 Pendulum Staff (gidip dönen, delen). **Başlangıç eşyası:** WPN_016, Pirinç Tılsım, 2 can 2 mana iksiri.

**Seconds** (Saniye, `saniye`)
| Kimlik | Ad | Tür | Sev. | Ne yapar | Sayı |
|---|---|---|---|---|---|
| SKL_220 | Tick | mermi | 1 | Delip geri dönen bir saniye ibresi atar. | 8 kaynak, 0.9 sn, 13+4.6 |
| SKL_221 | Slow Minute | yer alanı | 6 | İçinde her şey ağır akar. | 16 kaynak, 8 sn, 10+4, yavas 1 sn |
| SKL_222 | Steady Hands | pasif | 4 | Daha hızlı vurursun. | +-0.03 bekleme/puan |
| SKL_223 | Stopwatch | halka | 12 | Çevrendekileri bir an durdurur. | 20 kaynak, 9 sn, 30+11, sersem 1.2 sn |
| SKL_224 | Skip | ışınlanma | 6 | Bir saniyeyi atlar, ileride belirirsin. | 12 kaynak, 5 sn, 18+7 |
| SKL_225 | Extra Second | pasif | 8 | Yavaşlatma ve durdurma uzar. | +0.07 etki_sure/puan |
| SKL_226 | Borrowed Time | güçlenme | 18 | Çok hızlanırsın; sonunda bedelini ödersin. | 26 kaynak, 22 sn |
| SKL_227 | The Stopped Hour | halka | 24 | Her şey bir an durur. | 48 kaynak, 55 sn, 60+20, sersem 2.5 sn |

**Springs** (Zemberek, `zemberek`)
| Kimlik | Ad | Tür | Sev. | Ne yapar | Sayı |
|---|---|---|---|---|---|
| SKL_230 | Wind-up Turret | kule | 1 | Dişli atan kurmalı bir kule kurar. | 14 kaynak, 5 sn, 3+0.9 |
| SKL_231 | Spring Trap | kapan | 6 | Basanı fırlatan yaylı plaka. | 12 kaynak, 4 sn, 20+6, sersem 0.4 sn |
| SKL_232 | Oiled Gears | pasif | 4 | Kurduğun her şey daha sert vurur. | +0.1 cagri_hasar/puan |
| SKL_233 | Cog Scatter | yelpaze | 12 | Geri dönen dişliler saçar. | 15 kaynak, 3 sn, 14+5, kanama 2 sn |
| SKL_234 | Tin Sparrow | yoldaş | 12 | İşaretleyen iki teneke serçe. | 20 kaynak, 10 sn, 5+1.25, isaret 3 sn |
| SKL_235 | Spare Parts | pasif | 8 | Bir kule ve bir kapan daha. | +1 cagri_adet/puan |
| SKL_236 | Mainspring | kanal | 18 | Kurdukça güçlenen, bırakınca boşalan yay. | 24 kaynak, 8 sn, 33+9.5, sersem 0.6 sn |
| SKL_237 | The Great Escapement | kule | 24 | Dev bir çark kurar; her salınımda biçer. | 48 kaynak, 60 sn, 44+12.5, kanama 2 sn |

**Regret** (Keşke, `keske`)
| Kimlik | Ad | Tür | Sev. | Ne yapar | Sayı |
|---|---|---|---|---|---|
| SKL_240 | Echo | güçlenme | 1 | Bir gölgen vuruşlarını tekrar eder. | 14 kaynak, 14 sn |
| SKL_241 | Take It Back | ışınlanma | 6 | Üç saniye önceki yerine döner, canının bir kısmını geri alır. | 18 kaynak, 14 sn, 20+8 |
| SKL_242 | Old Letters | pasif | 4 | Azami dakikan artar. | +0.07 mana/puan |
| SKL_243 | Second Thoughts | işaret | 12 | İşaret bitince aldığı hasarın bir kısmı yeniden iner. | 12 kaynak, 8 sn, isaret 4 sn |
| SKL_244 | What If | yelpaze | 12 | Aynı atışın üç olasılığı. | 14 kaynak, 2.5 sn, 15+4.8 |
| SKL_245 | Hindsight | pasif | 8 | Darbeden kaçınma şansı. | +0.02 kacinma/puan |
| SKL_246 | Chime | zincir | 18 | Ses düşmandan düşmana sıçrar. | 20 kaynak, 4 sn, 33+10, sersem 0.25 sn |
| SKL_247 | One Minute Earlier | güçlenme | 24 | Can dolar, bekleyen yetenekler hazırlanır. | 50 kaynak, 100 sn |

**Savunma ve pay:** `azalt` + `kendine` / alan içinde durma: Tick 1,6 sn %34, Slow Minute içinde %35 az hasar (Nine'nin Flat of the Spade'i 3 sn %38). İki kez değen silah `pay` ile bölünür (WPN_016, 017: 0,6). Echo payı 0,25, Second Thoughts 0,22. Borç kürenin içinde on ikiden saat yönünde dolan kırmızı kenardır (tam tur 30 dakika).

**Kurulumlar:** *Seconds* 221 yavaş alan + 220 gidip gelen ibre iki kez vurur · *Springs* 230 kuleler, 231 kapanla içeri fırlat, 237 · *Regret* 240 yankı + 244 üçlü atış; 243 ile hasarı ikiye katla.

---
## Kişiler onlara ne der
On bir kişi ve Gece Memuru x beş kahraman = 60 söz: `NPC_nnn_HI_CHR_nnn` (taslak csv). Birkaçı:
- Husnu → Chicken Mage: *Welcome, Magister. I'll just move the eggs off the counter... Forgive me. You saw nothing.*
- Nermin → Granny: *You buried my mother. The kettle's already on.*
- The Night Clerk → Fridge Knight: *Perishable. Keep upright. Understood. We shall.*
- Yusuf → Clockmaker: *The furnace was built to turn your tower. So you and I are one machine.*
- Elif → Granny: *Don't dig one for me yet, Granny, all right? I've still got a delivery.*

## Kod sözleşmesi (T-F12 K1)
`hero.setup(CHR_...)`: seçilen sınıf kayıtta zaten `sinif` alanıdır; `main.gd`deki sabit `"CHR_001"` tek yerden okunur. Yetenek kitabı yalnız `sinif` eşleşen (alan yoksa CHR_001) yetenekleri gösterir. Model eşlemesi CHR `model` alanından. Kaynak davranışı `player/resource.gd` (yeni): `mana`, `soguk`, `dakika`, `toprak`. Yeni pasif statlar: `ates_yuzde, buz_yuzde, cagri_hasar, cagri_adet, tuzak_hasar, etki_sure, mana_dolum, kacinma` (+ T-F10'dan `blok, oldurme_can`); doğrulayıcının STAT kümesine eklenir.
