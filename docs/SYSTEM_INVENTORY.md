# SİSTEM LİSTESİ

Her sistemin dosyaları, durumu, bağlantıları ve bilinen hataları.

- **Son doğrulama:** 2026-12-30, sürüm 0.21.2, kod okunarak.
- Bir sisteme dokunmadan önce onun bölümünü oku, işin bitince güncelle.
- Kısaltma: `S/` = `game/scripts/`.

**Durum adları**
- **Çalışıyor:** kodda var ve kullanılıyor. Hatasız demek değildir.
- **Yarım:** bir bölümü var.
- **Yok:** kodda bulunamadı.

## Bilinen hatalar

H1-H6 kullanıcının isteğiyle 0.21.3'te düzeltildi. Sınamaları: H1-H5 `tests/bolum_hata.gd`, H6 `tests/bayat_oyun.gd` ve `tools/web/dene.mjs`. Baştan sona testin (2027-01-01) bulguları aşağıda, T ile başlar.

| No | Eski hata | Yer | Şimdi |
|---|---|---|---|
| H1 | Tamamlanmış rün sözlü eşyaya yeni yuva açılınca söz kalıcı bozulur, adı ekranda kalır | `S/items/sockets.gd open`, `S/ui/bench_screen.gd` | Uyanmış söz yeni yuvayı engeller; fazladan yuvası olan eski eşyanın sözü geri gelir |
| H2 | Kaçınılan ya da bloklanan darbe zehir, donma gibi etkisini yine bırakır | `S/enemies/harm.gd strike_hero` | `health.damage` darbe değdi mi söyler; değmediyse etki yok (tuzakta da) |
| H3 | Vampir canavar, kaçınılan darbeden de iyileşir | `S/enemies/harm.gd strike_hero` | H2 ile aynı |
| H4 | Dokunulmaz boss süreli hasardan can kaybeder; ondan can emilebilir | `S/enemies/harm.gd tick`, `S/combat/blows.gd` | Dokunulmazken etkinin süresi akar, can gitmez, can ve mana emilmez |
| H5 | Saatçi'nin "basılı tut" yeteneği (SKL_236) sağ tıkla erken bırakılamaz | `S/player/mouse_control.gd`, `S/skills/kinds/saatci.gd` | Sağ tuş da izlenir; kısa tık zayıf vurur |
| H6 | Web: sayfa açıkken yeni sürüm yayınlanır ve kahraman paketi inmemişse açılış beklemede kalır | `S/core/boot.gd _hero_here`, `S/core/packs.gd` | Yenileme düğmesi çıkar; yeni dosya daha kısaysa da (416) hemen anlaşılır |

### Baştan sona test (2027-01-01, 0.25.1 üstünde)
| No | Önem | Hata | Yer | Durum |
|---|---|---|---|---|
| T1 | Yüksek | 0.25.1'de çantası ya da sandığı 8 satırı geçen oyuncu kendi yedeğini geri yükleyemiyordu | `S/core/save_transfer.gd _bag` | 0.25.2'de düzeldi |
| T2 | Yüksek, seyrek | Kayıt diske yazılamazken kahraman ya da zorluk değişince eski kahramanın sınıfı ve ilerlemesi bozuluyordu | `S/core/roster.gd read` | 0.25.2'de düzeldi |
| T3 | Orta | "Delete hero"ya çift tık kahramanı siliyordu | `S/ui/hero_select.gd _delete` | 0.25.2'de düzeldi: onay 0,6 sn sonra sayılır |
| T4 | Orta, çok seyrek | Alanı eksik kayıt uyarısız silinip ortak sandığı da boşaltıyordu | `S/core/main.gd`, `roster.gd keep_partial` | 0.25.2'de düzeldi: dosya saklanır, söylenir |
| T5 | Orta | Oyun iki pencerede açıkken biri ötekinin kaydını uyarısız eziyordu | `S/core/roster.gd _put` | 0.25.9'da düzeldi: son açılan pencere kazanır, eskisi kaydedip durur ve söyler (K-29) |
| T6 | Düşük | Yarım yazılan ayar dosyası bütün ayarları sıfırlıyor, aralık dışı değer sürekli betik hatası veriyordu | `S/core/settings.gd` | 0.25.2'de düzeldi |
| T7 | Düşük | "Set aside" satırında 7-8 ad okunmayacak kadar küçülüyordu | `S/ui/care_screen.gd _names` | 0.25.2'de düzeldi |
| T8 | Yüksek | SKL_204 Moth Prayer ve SKL_157 Standing Order öğrenilince kullanılmadan, bedelsiz sürekli işliyordu | `S/skills/skill_book.gd raise` | 0.25.3'te düzeldi; Nine ve Şövalye bu kadar zayıflar |
| T9 | Yüksek | SKL_191 mumu 5 m'den uzağa boşa ateş ediyordu (kâğıt 7,5 m) | `S/skills/engine.gd shoot` | 0.25.3'te düzeldi |
| T10 | Yüksek | Menzil artışı 8 yetenekte yalnız kâğıttaki yarıçapı büyütüyordu | `skill_book.gd _throw`, `engine.gd`, `engine_live.gd` | 0.25.3'te düzeldi |
| T11 | Yüksek | SKL_155 blok, çanta ya da seviye değişene dek işlemiyordu | `skill_book.gd grew`, `S/combat/war.gd` | 0.25.3'te düzeldi |
| T12 | Orta | SKL_243 ikinci hasarı uzayan damgayı beklemiyordu; SKL_191 ve benzerinde topraksız kullanım, toprakla kurulanı zayıflatıyordu | `kinds/saatci.gd`, `engine.gd damage` | 0.25.3'te düzeldi |
| T13 | Orta | SKL_052'nin yolu ve ışınların toplam hasarı kare hızına bağlıydı | `engine_live.gd` | 0.25.3'te düzeldi |
| T14 | Orta, yazı | Kâğıtta yığılma, sersemliğin bu darbeyi büyütmesi, etki süresinin tavanı, SKL_040 altınının bölge payı, SKL_041'in fitili, zarar azaltma ve iz süreleri yoktu ya da yanlıştı; "+-3%", %3,5 yerine "4%" | `S/skills/skill_text.gd` | 0.25.3'te düzeldi: güç değişmedi, yazı gerçeği söyler |
| T15 | Düşük, yazı | Mermiler yazılan menzilden ~%30 uzağa gider; SKL_034 yanığı ışınla yarım işler; SKL_042, 110, 234'ün yazılan araları gerçekten biraz kısadır | `engine.gd shoot`, `skill_text.gd`, `status.gd` | 0.25.8'de düzeldi: menzil ve aralar kâğıtta; SKL_034 her ışık yeteneğinde yazılan payı yakar (K-28). Pay yeteneğin yazılan hasarındandır: damgalı ya da sersem hedefin ek zararı (SKL_031'in kendi sersemliği de) yanığa katılmaz |
| T16 | Orta | Bilgisayarda uzun karşılaştırma (7+ satır) çanta kâğıdında düğmelerin altına giriyordu | `S/ui/ui_list.gd versus` | 0.25.3'te düzeldi: sığmayan kayar |
| T17 | Yüksek, kayıp | Öldürme görevinin hedefi bölgede kalmadıysa, ölüp dönünce bölge sıfırlanıyor, yerde bekleyen altın gidiyor ve boss iyileşiyordu (en sık QST_002 sürerken boss arenasında) | `S/town/reach.gd rebuilds`, `S/quests/quests.gd starved` | 0.25.4'te düzeldi |
| T18 | Orta | Eşsiz ödüllü görev "Magic item" yazıyordu (QST_024, 030); biten işte kişi bitmemiş gibi konuşuyordu | `S/ui/quest_screen.gd` | 0.25.4'te düzeldi |
| T19 | Düşük | Görev nesnesi tuzağın üstüne konabiliyor; çan, kaçınan ya da bloklayan kahramanı da savuruyordu; QST_001 "in the graveyard" diyor ama her bölgede sayıyordu | `keepsake_spots.gd`, `traps.gd _swing`, metin | 0.25.4'te düzeldi |
| T20 | Yüksek, yalnız web | `esya` dokusu 1. pakete taşınmıştı: paket inene kadar köyün geçit taşı ve yerdeki ganimet dokusuzdu (0.25.0'dan beri, gerçek tarayıcıda görüldü) | `tools/paketler.py`, `data/paketler.json` | 0.25.4'te düzeldi; `bolum_paket.gd` her ana modelin dokusuna bakar |
| T21 | Yüksek | Lost Property'ye hiç girilemiyordu: çekmecesi 0.23.4'ten beri hiçbir haritada konmuyordu | `S/map/mechanics/tales_drawer.gd _place` | 0.25.5'te düzeldi; `giris_oyun.gd` ve artık derlemede de koşan `sonrasi_oyun.gd` bakar |
| T22 | Orta | Boss ölünce kapanış yazısı açılmadan (9-10 sn) oyun kapanırsa yazı bir daha çıkmıyordu | `S/core/road.gd _cue` | 0.25.5'te düzeldi: `journey.heard`da `BEKLER_` ile bekler |
| T23 | Düşük | MAP_016'da hikâye karosu canavarın üstüne kapanınca canavar ölüyordu; MAP_004'te giriş tuzağın içine düşebiliyordu | `tales_parts.gd seat`, `S/map/traps.gd build` | 0.25.5'te düzeldi |
| T24 | Orta | Düşük karede su perdesi mermiyi kaçırıyor, hücum ve atılma sütunun köşesinden geçiyordu (bilinen şüphe: ortasından geçiş hiç yok, köşeden en çok 1,1 m); silah hızı kareye göre ~%13 değişiyordu | `curtain.gd`, `boss_moves.gd sweep`, `S/weapons/arsenal.gd` | 0.25.5'te düzeldi; `bolum_kare.gd` |
| T25 | Düşük | Sürüklerken sağ tık betik hatası veriyordu; iki donuk perdenin biri çözülünce öbürünün yolu hafifliyordu; boss can çubuğu kareye bağlıydı | `inventory_screen.gd`, `curtain.gd`, `hud.gd` | 0.25.5'te düzeldi |
| T26 | Orta | Bölünen canavar tecrübe ve ganimeti çoğaltıyordu (ENM_034 2 yerine 6 tecrübe) | `S/enemies/traits.gd` `estate, inherit, portion`, `act4_ash.gd _halves`, `loot.gd yield_of` | 0.25.14'te düzeldi (K-31): tecrübe parçalara bölünür, ganimet son parçadan bir kez düşer; `bolum_karar.gd` |
| T27 | Düşük | Her kahraman ya da zorluk değişiminde bellek geri dönmüyordu (kısa ölçümde ~1,7 MB, savaşlı uzun ölçümde ~0,75 MB ve ~37 nesne) | birbirini tutan RefCounted'lar: `powers.gd`, `skill_book.gd`, `resource.gd`, `view_<sınıf>.gd`, `act3_view.gd`, `tales.gd` | 0.25.11'te düzeldi: sahne kapanırken bağ kesilir; `bellek_oyun.gd` |
| T28 | Orta | Aynı set yüzüğünden iki tane iki parça sayılıyordu (yan el olmadan 4 parça gücü) | `S/items/inventory.gd worn_pieces` | 0.25.6'da düzeldi |
| T29 | Orta | SET_005 ile ITM_124 birlikteyken zayıf güç geçiyordu; zincir, vurulan ölünce bir fazla sıçrıyordu | `inventory.gd _weight`, `S/combat/powers.gd _chain` | 0.25.6'da düzeldi |
| T30 | Orta | Takılan (ve geri çıkmayan) taş, seviyesi yüksekse eşyayı habersiz güçsüz bırakıyordu | `bench_screen.gd`, `item_text.gd` | 0.25.6'da düzeldi: taş şartını yazar, eşyayı giyilmez yapacaksa takılmaz |
| T31 | Orta | Parcel damage eki, koli yeteneği olmayan dört sınıfa da düşüyordu | AFX_030, AFX_098 `kahraman`, `loot.gd` | 0.25.6'da düzeldi: yeni düşen eşyada; eskiler değişmez |
| T32 | Orta | Kart: Saatçi'nin hasarı fazla (11, gerçek 6,6), can ve mana bazen 1 eksik, altın zırhı sayılmıyordu; "%2,5" "3%" yazıyordu; kıyas güç vermeyen eşyayı sayıyordu; patlama güçleri bonusla çarpıldığını söylemiyordu | `main.gd`, `character_screen.gd`, `item_text.gd`, metin | 0.25.6'da düzeldi |
| T33 | Orta | SET_002 ve SET_003'ün silahı yalnız Kurye'nin, öbür parçaları herkese düşüyordu: dört sınıf seti tamamlayamazdı | `data/items` ITM_131-136 `kahraman` | 0.25.14'te düzeldi (K-32): altı parça yalnız Kurye'ye düşer; eldeki eski parçalar çalışır |
| T34 | Düşük, görüntü | İri benzersiz canavarın adı gövdesinin ortasında, Ödünç Ses'in sözü adının üstündeydi; duraklatma menüsünde köylü adı başlığın arkasından, kat ekranlarında daire şeridi yarım görünüyordu; büyük yazıda iki satırlı yetenek adı metne biniyordu; tezgâhta rünün sayısı kesiliyordu; MAP_030 ağzında moloz boşlukta duruyordu; iade sonunda kapıda kahramanın adı yerine sınıfı yazıyordu | `danger_view.gd head`, `act2_view.gd`, `menu.gd`, `office_strip.gd`, `skill_screen.gd`, `bench_screen.gd`, `arena_groups.gd`, `ending_screen.gd` | 0.25.6'da düzeldi |
| T35 | Orta, görüntü | Donan canavar bembeyaz, yüzsüz bir siluete dönüyordu (rengi darbe eşiğini aşıyordu); büyük yazıda Cold, Warmth gibi kaynak adı küredeki sayının üstüne biniyordu | `swarm_view.gd FX_TINTS`, `hud.gd` | 0.25.7'de düzeldi |
| T36 | Orta, görüntü | Toprakta bekleyen adlı canavarın adı havada yazıp pusuyu ele veriyordu | `danger_view.gd` | 0.25.7'de düzeldi |
| T37 | Düşük, görüntü | Dar telefonda söz kâğıdı kenar düğmelerinin adına, büyük yazıda tomar adı çantanın dikişine, karakter kâğıdında kat satırı Health/Mana'ya biniyordu; yeni bölgede hemen açılan büyük haritanın üstüne bölge adı yazılıyordu | `speech.gd`, `inventory_screen.gd`, `character_screen.gd`, `banner.gd` | 0.25.7'de düzeldi |
| T38 | Düşük, görüntü | Satıcı rafında çok özellikli eşyanın satırı 13 piksele inip "…" ile kesilir; oyun kolu yardım satırı pencere kenarına değer; büyük haritada yakın iki yer adı birbirine değer. Aynı türden: tezgâhta taşın verdiği ve telefonda uzun eşya adı da kesiliyordu | `town_screen.gd`, `ui_list.gd`, `bench_screen.gd`, `ui_text.gd`, `menu_focus.gd`, `automap.gd` | 0.25.10'de düzeldi |
| T39 | Düşük, görüntü | Farede çantada, yanında karşılaştırma varken çok uzun eşya adı "Equipped" sütununa binebilir (rastgele eşyayla ara sıra, `canta_cok`); satıcıda parası yetmeyen satırın yazısı gri zeminde soluk | `ui_list.gd describe`, `town_screen.gd _line` | 0.25.13'te düzeldi: uzun ad küçülür, yetmezse iki satır olur; parası yetmeyen satırın kâğıdı ve yazısı solmaz, yalnız resimleri solar ve fiyatı kızarır |
| T40 | Düşük, görüntü | 1560x720 dokunmatikte, büyük harita açıkken okunan "Please wait." tabelası "Wren" adına biniyordu | `S/ui/automap.gd _caption` | 0.25.14'te düzeldi: adlar okunan söze yer bırakır; `ekran_duzen.gd` `harita_19_tabela` |

Ölü kod (silinmedi): `S/combat/ailments.gd`; işlevler `last_master.gd angle_of`, `item_text.gd short`, `quests.gd on_pick, on_use`, `skill_text.gd next_lines`; dinlenmeyen sinyaller `game_finished, arrived, pulsed, gained`. Kaçınılan darbe 0.25.13'ten beri "Dodged" yazar ve duyulur (`war.gd _dodged`).

Motor çökmesi (yol4, signal 11): 80 erken çıkış, 2400 yarışan yükleme ve 480 bölge geçişinde üretilemedi. Kuram: `S/core/ahead.gd`nin sürdürdüğü dosyayı ana iş parçacığının `load()` ile beklemesi. Yeni bulgu için bak "Ender motor çökmesi" (0.25.12).

Yazılar (2375 satır, betikle): boş, çift, Türkçe ya da eksik anahtar yok; sözlük denetiminde yazım hatası çıkmadı; adı eksik içerik yok. Hiç kullanılmayan 11 anahtar duruyor: `UI_COLLAPSE, UI_SCROLLS, UI_DESC_KOLI, UI_WAYPOINT_FIELD, UI_WAYPOINT_TOWN, UI_PORTAL_BACK, UI_NEW_HERO_SURE, UI_BACK, UI_COLD_GAUGE, UI_RES_SOIL, UI_DIFF_RESIST`. Hikâye sözlerinin anlamı tek tek okunmadı.

Denge: 53 yetenek duvarın arkasına, 45'i gömülü canavara vurur; kullanıcı şimdilik böyle kalsın dedi (K-34). Duran hedefin 1,5 kat kanaması (K-33) ve zorlukta azalan öğe hasarının kâğıtta yazmaması (K-35) 0.25.14'te düzeldi.

Süreli hasarın kareye yuvarlanması (30 kare/sn'de 3 saniyelik etki ~%6, 60'ta ~%3 az yakıyordu) 0.26.1'de düzeldi: artan süre sonraki vuruşa taşınır (`S/skills/status.gd tick`; `bolum_kare.gd`).

Zevk ve tasarım (dokunulmadı): duraklatma menüsünde satıcının adı başlığın arkasından görünür. Kahraman adındaki rakamlar 0.25.14'ten beri kalır.

**Sınama notu:** `yol4_oyun.gd` (`test_konak4_yuruyusu`) rastlantıyla düşüyordu; hem sınamada (0.23.0) hem oyunda (0.23.2) hata vardı. Oyundaki ikisi: kendiliğinden gelen söz, okunan hikâye sözünü siliyordu; çıkışın dibindeki hikâyede yalnız çıkış düğmesi çıkıyordu. Tohum her koşuda değişir ve düşen satırda yazar, `-- <tohum>` aynı haritaları kurar.

**Ender motor çökmesi:** yol4 yaklaşık 200 koşuda bir kez signal 11 ile çöktü (tohum 233, tekrarlamadı). Öncesinde `The caller thread can't call propagate_notification()` yazdı. Tahmin: `S/core/ahead.gd`nin arka plan yüklemesi. **0.25.12: olası sebep kaldırıldı, düzeldiği doğrulanamadı, kayıt açık.** Bulgular: (1) O satır sebep değil sonuçtur: motor çökerken ağaca haber verir; ana iplik dışındaki bir iş parçacığına elle signal 11 gönderilince aynı satır yazılır, yani çökme ana iplikte değildi. (2) Ekransız çizicinin (sınamalar) ağ kimlikleri iş parçacığına güvenli değil: iki iplik aynı anda `ArrayMesh` kurunca kimlikler bozulur, bir koşuda süreç çöktü; tek iplikte ve opengl3'te hata yok. Oyunun GLB'leri arkada yüklenirken de aynı bozulma yazıldı (dört koşuda çökmeden). `ahead.gd` tam bunu yapıyordu; artık ekransızda ana iplikte, sırayla yükler (`tests/bolum_onhazirlik.gd`). Gerçek oyunda arka plan yüklemesi sürer. Yeniden görülürse bu açıklama eksiktir. `load()` ile bekleme kuramı için kanıt bulunmadı.

**Ender motor çökmesi, sebep bulundu (0.25.13):** 0.25.12 üstünde `pencere_oyun.gd`nin açtığı pencere çöktü ve bu kez yığın izi alındı: çöken, ses karıştırma ipliği. Motor (4.7.2) çalan sesin gücü ya da yanı değişince ayar bloğunu iki ana kare sonra siler; ses ipliği bloğu okurken işlemciden düşerse silinmiş belleği okur. Kareleri çok hızlı ve işlemcisi dolu sınamalarda görülür; oyunda kare uzun olduğu için çok daha seyrek beklenir (ölçülmedi). Kanıt: hata ayıklayıcıyla ses ipliği o noktada durdurulup ana iplik koşturulunca aynı hata satırı ve adresleri aynı yığın iziyle çöktü; kilit alınıp bırakılınca 12 durdurmada blok hiç değişmedi, çökme yok. Çare: `S/core/audio.gd _wait_mixer` her karede ses kilidini bir kez alıp bırakır (webde iplik yok, yapılmaz). Maliyet: 24 ses birden çalarken ve işlemci doluyken kare başına ortalama 0,29 ms. Sınama: `bolum_kusur.gd`. **0.25.12'de kaldırılan sebep de gerçekti ama ayrıydı:** ekransızda arkada model yüklerken ana iplik ağ kurunca 24 ağır koşunun 3'ü çöktü, şimdiki yöntemle 24'te 0; opengl3'te arkada yükleme 12 koşuda hata vermedi. **Bilinmeyen:** yol4'ün ilk çökmesinin (tohum 233) yığın izi yok, hangisi olduğu söylenemez.

**Kesilebilen sözler:** 0.25.14'te düzeldi: `LETTER_20` ve `traces.gd`nin iz sözleri okunan sözün bitmesini bekler. Bölgeden çıkılırsa bekleyen söz düşer.

**Sınama notu:** `maymun_oyun.gd` 8. tohumda "ekrandan çıkılamıyor" der: parmak dosya seçmeye basınca motorun kendi `FileDialog` penceresi açılır (`S/ui/care_screen.gd _ask_path`), ekransız sınamanın tuşu ona ulaşmaz. Windows ve web bu pencereyi kullanmaz. Derlemedeki 7. tohum 240 dokunuşla koşar.

**Sınama notu:** `dunya_oyun.gd`nin `SIGN_01` hatası sınamadaydı: `DUNYA` seçilmeden koşulunca ilk denemenin haklı tabelasını yanlış sayıyordu. Artık seçilmezse `1` sayılır; altı biçimi de geçer.

**Düzeltildi (0.25.12):** MAP_004'ün bazı haritalarında çekmece dolabı ile kedinin düğmeleri üst üste düşüyordu (`S/map/mechanics/tales_drawer.gd _place`). Sınama: `hikaye3_oyun.gd`.

**Düzeltildi (0.24.0):** Ice Mine makası haritaların ~%2'sinde çıkışın 1,35 m dibine düşüyordu ve kullanılamıyordu (`S/town/reach.gd find`); artık yakın olanın düğmesi çıkar. Sınama: `yol3_oyun.gd`.

**Sınama notu:** `boss4_oyun.gd` 0.23.0 ana dalında "okunan sayfa: 5" diye düşüyordu (2026-12-31); 0.25.1'de burada ve derlemede geçiyor.

## 1. Açılış ve sahneler: çalışıyor
- **Dosyalar:** `S/core/boot.gd`, `main.gd`, `warm.gd`, `packs.gd`, `tools/web/kabuk.html`.
- **Bağlı olduğu:** paketler, kayıt, modeller, bütün sistemler.
- **Koru:** kare kare açılış, yarım indirmenin sürmesi, kahraman kaydı koruması.
- **Borç:** `_ready` sırası elle dizili. Ön ısıtma yalnız ilk açılışta çalışır. Düşük kalitenin küçültülmüş görüntüsü menüde (yavaş aygıtta kasabada da) arkada ısınır, orada kısa duraklama yapar; oyun ortasında kalite inerse yine toplu derleme olur.
- **Sınama:** `eski_oyun.gd`, `degis_oyun.gd`, `bellek_oyun.gd`, `bayat_oyun.gd`, `tools/web/dene.mjs`.

## 2. Hareket ve kontrol: çalışıyor
- **Dosyalar:** `S/player/player.gd`, `mouse_control.gd`, `S/core/input_setup.gd`, `S/ui/touch_controls.gd`, `pad.gd`.
- **Bağlı olduğu:** karolar, zemin, nitelikler, etkiler.
- **Koru:** boşluk aşan atılma, her kare hızında duvarda duran atılma (yol en çok `carpisma.json: adim` kadar parçalarla denetlenir, K-23), duvarda kayma, sahte fare koruması, parmakların odak kaybında bırakılması, tuş değiştirme.
- **Borç:** Tuşlar birkaç dosyada okunur.
- **Sınama:** `dokunus_oyun.gd`, `maymun_oyun.gd`.

## 3. Kamera: çalışıyor
- **Dosyalar:** `S/player/follow_camera.gd`, `game/shaders/boya.gdshaderinc` (önü kapatanı seyreltme).
- **Bağlı olduğu:** oyuncu, menü sahnesi.
- **Koru:** sabit açı, kapatılabilen sarsıntı.
- **Yok:** yakınlaşma ve döndürme.

## 4. Bölge, karo ve tuzaklar: çalışıyor
- **Dosyalar:** `S/map/`, `S/map/mechanics/`, `data/maps`, `data/rooms`.
- **Bağlı olduğu:** veri, model paketleri. Hareket, canavar ve yetenek ona bağlı.
- **Koru:** tek parça sağlam zemin, yolu tıkayan süsün kaldırılması, tohumla üretim.
- **Koru:** saklanan yol ağı her aramada karo durumuyla karşılaştırılır (`path_finder.gd _net`), bayatlamaz; sınaması `bolum_hiz.gd`.
- **Koru (0.25.13):** kurulu bölgeye sonradan konan süs `solids.gd grow` ile yalnız kendi çevresini sınar, elle konan engeli silmez. Bölgenin mekanik ve hikâye betiklerini `S/core/ahead.gd _learn` oyuncu kasabadayken açar.
- **Geçiş perdesi (0.25.14):** yeni kurulan bölgeye ve ilk kez varılan konağa `S/core/passage.gd` üstünden geçilir (`town.gd travel, pass_to`). Oyun durur, ekran kararır, `ahead.gd jobs` atlasları, ağları, canavar pozlarını ve betikleri karelere bölerek yükler, sonra `load_map` tek seferde kurar, ilk beş kare de karanlıkta çizilir. **Koru:** hikâye betiğine yeni model takımı eklenince `ahead.gd TALE_KITS`e numarası yazılır (`bolum_onhazirlik.gd` bakar); `models.gd let_go` yalnız kapalı perdenin arkasında çağrılır; ekransız sınamada geçiş hemen olur (`Passage.on`). `load_map`i doğrudan çağıran sınama ve araçlar perdesizdir. Sınama: `perde_oyun.gd`.
- **Sınama:** birim sınamaları harita betiklerinin hepsine ulaşır; `yol3_oyun.gd`, `yol4_oyun.gd`.

## 5. Savaş ve hasar: çalışıyor
- **Dosyalar:** `S/weapons/`, `S/combat/`, `S/enemies/harm.gd`, `S/player/health.gd`, `S/skills/status.gd`, `data/denge.json`.
- **Bağlı olduğu:** eşya, nitelik, zorluk. Ganimet, efekt, ses ve görev ona bağlı.
- **Koru:** karede tek ağır darbe, üst sınırlar, zincir güçlerin sıraya alınması.
- **Borç:** `S/combat/ailments.gd` hiçbir yerde kullanılmıyor. Direnç sınırı üç yerde yazılı.

## 6. Canavarlar ve bosslar: çalışıyor
- **Dosyalar:** `S/enemies/`, `S/enemies/moves/`, `data/enemies`, `data/bosses`.
- **Bağlı olduğu:** karo, etki, zorluk. Savaş, ganimet, görev, ses ve oyun sonu ona bağlı.
- **Koru:** saldırı sırası, önceden gösterilen darbeler, özellik çakışma tablosu, çağrılanın ganimet vermemesi.
- **Koru:** Toslayan (ENM_003) arada kalıcı delik varken hücum etmez, yerinde duran kahramanın önünde kıyıda frenler, arkadaşını deliğe savurmaz; kıyıda çekilen kahraman onu yine düşürür (`bolum_bosluk.gd`). 2-4. perdenin hücumcuları ölçülmedi.
- **Hız:** ekran dışında uyuyan canavar 4 karede bir yürür ve canlandırılmaz, uyanması her karede sınanır (`denge.json: akil.uyku_aralik, uyku_adim_sn`).
- **Borç:** yol bulma yok. Durum anahtarları düz yazı. `s.packs`ta gizli sayılar. BOS_001 ayrı beyin kullanır.
- **Ek bosslar (BOS_005, BOS_006, K-25):** kuralları `S/enemies/sorting_engine.gd`, `stray_house.gd` (`boss_moves.gd OWN`), görüntüleri `*_view.gd`, ölümleri `S/fx/deaths_engine.gd`, `deaths_house.gd`, yerleri `S/map/mechanics/sorting_floor.gd`, `lost_street.gd`, dairedeki salon `S/endgame/office_hall.gd`, liste `data/perdeler.json ek_bosslar`. **Koru:** güvenli yerin yürüyerek yetişilir olması, ana yolu kapatmamaları.
- **Sınama:** `boss2_oyun.gd`, `boss3_oyun.gd`, `boss4_oyun.gd`, `boss5_oyun.gd`, `boss6_oyun.gd`; `tests/bolum_ekboss.gd`, `bolum_makine.gd`, `bolum_ev.gd`.

## 7. Envanter ve eşya: çalışıyor
- **Dosyalar:** `S/items/`, `S/ui/inventory_screen.gd`, `bag_grid.gd`, `lazy_leaf.gd`, `town_screen.gd`, `bench_screen.gd`, `data/items`, `data/run_sozleri.json`.
- **Bağlı olduğu:** kahraman, denge. Nitelik, savaş, kayıt, görev ve arayüz ona bağlı.
- **Koru:** kuşanma geri alması, sınıf sınırı.
- **Sınırsız çanta (0.25.1, K-26):** yer bulma `inventory.gd seat` (satır başına bit maskesi); çok eşya `add_all` ile tek seferde konur. `bag_grid.gd` çanta, satıcı ve sandık ızgarasıdır; süzgeç yalnız görünüşü değiştirir. `lazy_leaf.gd` yalnız görünen satırları kurar: bir satırın düğmesi her zaman var sayılmaz. Hız ölçümü `tools/canta_olcum.gd`. **Sınama:** `tests/bolum_canta.gd`, `dokunus_oyun.gd _deep`.
- **Kilit ve geri alma (0.22.2):** `S/items/item_lock.gd` (eşyada isteğe bağlı `kilit` anahtarı; satılmaz, atılmaz, tezgâhta harcanmaz), `S/items/buyback.gd` (son sekiz satış, satıldığı fiyata; kayda yazılmaz).
- **Borç:** Eşya sözlüğü birkaç yerde elle kuruluyor.

## 8. Ganimet: çalışıyor
- **Dosyalar:** `S/items/loot.gd`, `ground_loot.gd`, `S/fx/loot_fx.gd`, `denge.json: ganimet`.
- **Bağlı olduğu:** canavar ölümü, zorluk, şans.
- **Final Notice (ITM_240-245):** güçler `S/combat/powers_final.gd`, görüntü `S/fx/final_fx.gd`, sınama `tests/bolum_final.gd`, resim `tools/vitrin_final.sh`, düşme payı `tools/ganimet_final.gd`. Koru: `swarm.decoy` doluyken kahramana darbe ulaşmaz; ödünç artışlar `late.lend` ile yazılır.
- **Koru:** ilk boss ödülü, çöken karodaki eşyanın kurtarılması.
- **Uyarı (0.22.2):** değerli eşya yerde kaldıysa ve bölge silinecekse `S/ui/leave_screen.gd` bir kez sorar (`denge.json: geride`, karar `S/town/reach.gd abandons`). Ekransız sınamada kapalıdır, `kilit_oyun.gd` açar.
- **Borç:** yerdeki eşya kayda girmez. Ekler 49. seviyeye kadar çıkar (`_fresh` eskileri seyreltir).
- **Kapanışta soru (0.25.14):** pencerenin çarpısı (`save_notice.gd`) ve menünün Quit düğmesi `leave_screen.gd hold_quit`ten geçer; soru açıkken ikinci kapatış geçer. Webde soruyu tarayıcı sorar (`kabuk.html` `beforeunload`, bayrak `diyarYerde`); telefon tarayıcısı sormayabilir, çöken ya da öldürülen oyun hiç soramaz.

## 9. Gelişim ve nitelikler: çalışıyor
- **Dosyalar:** `S/core/hero.gd`, `S/player/stats.gd`, `S/core/difficulty.gd`.
- **Bağlı olduğu:** eşya, yetenek. Savaş, kuşanma koşulu ve kayıt ona bağlı.
- **Koru:** eşya çıkarıp takarak can doldurmayı engelleyen kural.
- **Borç:** yanlış yazılan nitelik adı sessizce sıfır sayılır. Sıfırlamanın ilki ücretsiz, sonrası altınla (`skill_book.gd reset_price`).

## 10. Yetenekler: çalışıyor
- **Dosyalar:** `S/skills/`, `S/skills/kinds/`, `S/ui/skill_screen.gd`, `data/skills` (126 etkin, 9 kaldırılmış).
- **Bağlı olduğu:** kahraman, nitelik, canavar, zemin. Alt çubuk, dokunma, kayıt ve eşya güçleri ona bağlı.
- **Koru:** sayıların veride olması, biten yeteneğin etkisini geri alması, açıklamadaki gerçek sayılar.
- **Borç:** 3. ve 4. yuvanın tuşu görüntü betiğinde. Bilinmeyen davranış manayı harcar, bir şey yapmaz. Kahraman verisindeki `yetenekler` alanı okunmuyor.
- **Sınama:** `yetenek_oyun.gd`, `tests/bolum_yetenek*.gd`.

## 11. Kayıt: çalışıyor
- **Dosyalar:** `S/core/save.gd`, `roster.gd`, `migrations.gd`, `attempts.gd`, `journey.gd`.
- **Bağlı olduğu:** kahraman, eşya, yetenek, görev, yolculuk.
- **Koru:** yedekli yazma, dönüşümler, `bind` ve `hold`.
- **Tek pencere (0.25.9, K-29):** bilgisayarda `S/core/one_window.gd` (127.0.0.1 kapısı, `boot.gd` kayıttan önce alır), webde `kabuk.html` `tekPencere` (Web Locks, motor başlamadan alınır). Duran pencerede `Roster.closed` açıktır, `store` yazmaz. Kilit kurulamazsa (bütün kapılar dolu, Web Locks bilmeyen tarayıcı, eski sürümün açık penceresi) 0.25.2'nin ezileni saklaması sürer. Webde motor her yazışta bütün dosyaları depoya koyar: kaybeden sekmenin motoru bu yüzden tamamen durur.
- **Güvenlik (0.23.0):** `Roster.fault` son yazmanın sonucu, `Roster.keep` ve `kept` saklanan dosyalar. Uyarı `S/ui/save_notice.gd`; dosyaya alma ve yükleme `S/core/save_transfer.gd`, `S/ui/care_screen.gd`, `kabuk.html` `diyarDosya`; tanınmayan eşya `S/items/parked.gd` (`kenar`, `sandik_kenar`).
- **Koru:** kayda yeni alan eklenince `save_transfer.gd` denetimi de bilmeli; yanlış denetim sağlam kaydı geri çevirir.
- **Geç hata, web (0.26.1, K-38):** `kabuk.html` bütün depo işlemlerini izler (`diyarDepo`: dolu depo, kopan bağlantı, 30 sn'de bitmeyen yazma); kopan bağlantıyı yeniden açar. `save_notice.gd late` oyuncuya söyler, 20 sn'de bir yeniden yazdırır; sayfa kapanırken tarayıcı sorar.
- **Borç:** Tanınmayan yetenek ve görev atlanır. Kenardaki eşya ekranda görünmez.
- **Sınama:** `pencere_oyun.gd` (`-- devir`, `-- dolu`, `-- donmus`), `tools/web/pencere.mjs` (elle, derlenmiş weble), `eski_oyun.gd`, `uyari_oyun.gd`, `tasima_oyun.gd`, `tests/kayitlar/`, `bolum_kayit`, `bolum_kenar`, `bolum_uyari`, `bolum_tasima`, `tools/web/dosya.mjs`, `tools/web/depo.mjs` (elle, Playwright ister).

## 12. Kasaba, görevler ve hikâye: çalışıyor
- **Dosyalar:** `S/town/`, `S/quests/`, `S/core/road.gd`, `last_post.gd`, `S/endgame/letters_close.gd`, `data/quests`, `data/npcs`.
- **Bağlı olduğu:** canavar, bölge, yazılar, kayıt.
- **Koru:** denemeye göre değişen dünya.
- **Görev ödülü (0.25.13, K-30):** verilen ve yazılan ödül `quests.gd reward_of`tan okunur. Nesnesinde `kalir_yanik` yazan görevin (QST_007) bulunanları bölge yeniden kurulunca da durur (`keepsakes.gd _relight`); hangi taşların yandığı değil, kaçının yandığı kayıtlıdır. Sınama: `mum_oyun.gd`.
- **Not:** bu bölüm analizde ayrı bir başlık olarak incelenmedi, bağlantılarıyla görüldü. `quests.gd on_pick` ve `on_use` hiç çağrılmıyor.
- **Çevre hikâyeleri (GDD 16):** barındıran `S/map/mechanics/tales.gd` (`SETS`: düzen -> dosya). 1. perde `tales_road` (1, 2), `tales_yard` (3, 4, 6), `tales_crypt` (5); 2. perde `tales_forest` (11-13), `tales_grove` (14, 17, 18), `tales_chapel` (15, 16), `tales_hollow` (19, 20), `tales_ring` (21), `S/town/life_boots.gd` (10); 3. perde `tales_mine` (24, 26-29), `tales_vein` (30, 31); 4. perde `tales_wave` (34), `tales_desk` (44), `tales_brass` (38-43). Her yerde: pul `S/wreck/stamps.gd`, `S/fx/found.gd` (45, 46; `denge.json: yikim.pul`). `S/map/cut.gd` pişmiş ağdan oynayan parçayı ayırır.
- **Koru (hikâye):** oyunu değiştirmez, yolu kesmez; meleğin suretleri `journey.letters`e girmez; sonradan konan engel `solids.place` ile konur (`solids.add` geçidi sınamaz); QST_018 sofrası sürerken görevin nesnesidir.
- **Sınama:** `son_oyun.gd`, `dunya_oyun.gd`, `hikaye1_oyun.gd`, `hikaye2_oyun.gd`, `hikaye3_oyun.gd`.

## 13. Oyun sonu: çalışıyor
- **Dosyalar:** `S/endgame/dead_office.gd`, `office_floor.gd`, `office_notes.gd`, `office_screen.gd`, `data/maps/MAP_020.json`.
- **Bağlı olduğu:** bölge kurma, ganimet, görev, kayıt.
- **Koru:** ölünce yalnız o katın kolisi gider; alınmamış koli kayıtta durur (0.21.2).
- **Sınama:** `sonrasi_oyun.gd`.

## 14. Arayüz ve menüler: çalışıyor
- **Dosyalar:** `S/ui/` (44 betik), `S/core/settings.gd`, `assets/arayuz/`, `localization/metin.csv`.
- **Bağlı olduğu:** neredeyse bütün sistemleri okur.
- **Koru:** telefonda önce seçme, iki basışla silme, 2.058 yazının tam ve Türkçesiz olması (tek dil, K-22).
- **Borç:** ekranları yöneten tek yer yok, 18 dosya oyunu durdurup başlatıyor. Bekleme ekranında klavye çerçevesi çizilmez.
- **Odak ve kaydırma (0.22.2):** çerçeve `menu_focus.gd`, komşular `focus_map.gd`, klavye `menu_keys.gd`, kaydırma `menu_scroll.gd`; kol `pad.gd`. İlk basış yalnız çerçeveyi gösterir. Yardım satırı (0.25.10) koyu şerittedir; `help_box` alt ve üst kenarda düğme ve yazıya değmeyen yeri seçer, yoksa yazıyı küçültür.
- **Sığmayan yazı (0.25.10):** raf satırı özellikleri sığmıyorsa birkaç satıra açılır, sayfa kayar (`town_screen.gd _deep`). Büyük haritada adların yerini `automap.gd place_names` seçer.
- **Emeği geçenler (0.22.2):** `credits_screen.gd`; lisanslar motorun kendi işlevlerinden ve `assets/arayuz/*_OFL.txt`ten okunur.
- **Okunurluk (0.23.3):** `legible.gd` (boy katsayısı, renkler, yer işareti), `grow.gd` (elle konan yazıyı komşusuna değmeden büyütür), `rank_mark.gd` (nadirlik baklavaları), `reading_screen.gd` (Ayarlar > Readability). Yeri dar yazı normal boyunda kalır.
- **Sınama:** `durus_oyun.gd`, `klavye_oyun.gd`, `kilit_oyun.gd`, `tests/ekran_duzen.gd` (`yazi=0..2 renk=1` olur).

## 15. Efekt ve yıkım: çalışıyor
- **Dosyalar:** `S/fx/`, `S/wreck/`, `game/shaders/`.
- **Bağlı olduğu:** savaş, yetenek ve bölge olayları.
- **Koru:** parça ve çizim bütçesi, açılışta ısıtma.
- **Not:** analizde ayrı incelenmedi.
- **Sınama:** `olay_oyun.gd`.

## 15b. Grafik ayarları ve ayak izi: çalışıyor
- **Dosyalar:** `data/grafik.json`, `S/core/graphics.gd` (hazır ayar, seçim), `S/fx/graphics_view.gd` (uygular), `S/ui/graphics_screen.gd`, `S/fx/footprints.gd`, `game/shaders/hacim, yansima, son_kat, iz`.
- **Bağlı olduğu:** `settings.gd` (`grafik` alanı), `atmosphere.gd` (ay, fenerler), `sprites.gd` ve `steps.gd` (iz), `grass.gd`, `ruin.gd`.
- **Koru:** Low'da hiçbir ek düğüm kurulmaz. Gölgeli ışığın payı tek yerden okunur (`Graphics.moon_share`, `graphics_view.gd share`): gölgeli ışık ayrı geçişte daha parlak çıkar. İz yalnız `sprites.walking` açıkken ayara uyar; hikâyenin izleri hep görünür. Yeni bölge görünümü `iz` ve `su` satırı almazsa "" satırı geçer.
- **Borç:** yansıma ekranın dışındakini göremez. Kül Ocağı'nda ulağın izini `steps.gd`, canavarınkini `ash.gd` basar; ikisi de kabartmalıdır (0.26.1).
- **Sınama:** `bolum_grafik.gd`, `grafik_oyun.gd` (gölgelendirici için opengl3 ile de koşulur), resim: `GRAFIK="ao=3,hacim=2" KALITE=3 bash tools/vitrin.sh MAP_009 iz /tmp/a.png`.

## 16. Ses ve müzik: çalışıyor
- **Dosyalar:** `S/core/audio.gd`, `music.gd`, `ambience.gd`, `web_sound.gd`, `default_bus_layout.tres`.
- **Bağlı olduğu:** savaş, yetenek, bölge olayları.
- **Koru:** ses yolu dosyası, ilk dokunuşta sesin açılması.
- **Ölçüm:** canlı sayfada `?ses=1`, 22 ölçümün 22'si doğru (bulut tarayıcısı). Gerçek telefonda ölçülmedi.

## 16b. Hata günlüğü ve rapor: çalışıyor
- **Dosyalar:** `S/core/report.gd` (ilk autoload `Report`), `S/ui/report_screen.gd`, `kabuk.html` `diyarBildirim` ve `diyarKopya`.
- **Koru:** rapor hiçbir yere gönderilmez; `scrub` kişisel izi siler; hata dinlerken yazdırılmaz.
- **Borç:** yayın sürümünde hata satırı eksik kalabilir (tahmin, ölçülmedi).
- **Sınama:** `tests/bolum_rapor.gd`.

## 17. Derleme, yayın ve araçlar: çalışıyor
- **Dosyalar:** `.github/workflows/derle.yml`, `tools/`, `export_presets.cfg`.
- **Koru:** sabit motor sürümü, boyut sınırları, kimlik denetimi.
- **Denge ölçümü:** `tools/denge_tur.sh` (beş kahraman x üç zorluk, tohumlu, paylar yan yana) ve `tools/denge_tablo.py`; sonuçlar `gdd/19`da.
- **Otomatik yürüyüşler:** `run.gd` yol3, yol4, dokunus ve maymun'u; `tests/yuruyus.sh` boss2, boss4, son, dunya, eski, degis, bellek, durus, uyari, tasima, hikaye1-3, olum, sonrasi, giris, pencere, perde, grafik, boss3, boss5 ve boss6'yı ayrı süreçte koşar. Ötekiler elle.
- **Kimlik kilidi:** `python3 tools/validate_ids.py --lock`, her yayında yenilenir (planlılar girmez). Python kitaplıkları: `tools/requirements.txt`.
- **Borç:** `tools/kaynak_denetle.py` (kaynak listesi tam mı) derlemede koşmuyor.

## Olmayan ya da yarım sistemler

| Sistem | Durum | Kaynak |
|---|---|---|
| Hata günlüğü (`Log`) | Yok, planda var | gdd/11, gdd/13 |
| Olay yolu (`Events`) | Yok, planda var | gdd/11 |
| Bulut kaydı (dosyaya alma 0.23.0'da var) | Yok, planda bulunamadı | kod ve belge araması |
| Başarımlar, oynanış istatistiği | Yok, planda bulunamadı | kod ve belge araması |
| Tarifle üretim, oyuncu takası | Yok, planda bulunamadı | kod ve belge araması |
| Erişilebilirlik | Çalışıyor (0.23.3): sarsıntı, tuş, yazı boyu, renk körlüğü işaretleri. Spor bulutu ve kıpırdayan tuzak parçaları kendi rengiyle kalır | `S/core/settings.gd`, `S/ui/legible.gd` |
| Çok oyunculu | Bilerek dışarıda | gdd/00 |
| Eşya yıpranması | Bilerek dışarıda | gdd/05 |

## Sayılar

5 kahraman · 126 etkin yetenek · 221 eşya · 29 düşman dosyası · 60 oda · 2.199 yazı · 1.049 kimlik (1.006 etkin, 43 kaldırılmış) · 452 birim sınaması · 22 betikte tam yürüyüş.
