# TAM SÜRÜM YOLU (kullanıcı, 2026-12-27: yaklaşık 6 ay; önce görüntü, detay ve hız)
Her aşamaya başlarken DEMO.md biçiminde kartlara böl (Oku / Yap / Bitti). Her görsel kartta 08, 11 ve 15 geçerlidir.
Kullanıcı planı onayladı (2026-12-27). T-F02 örneği beğenilmeden T-F03'e geçme.

## Aşama 1: Görüntü, detay, hız
| Kart | İş |
|---|---|
| T-F01 | Ölçüm: çizim çağrısı, üçgen, bellek ve kare süresini otomatik ölçen sınama; kendiliğinden kalite seçimi |
| T-F02 | **Örnek sahne:** tek küçük mezarlık köşesi bitmiş kalitede (dokulu kırık taş, arka plan katmanları, ışık huzmesi, sis, Kurye, bir canavar). KARAR NOKTASI: kullanıcı beğenmeden yayma |
| T-F03 | Kurye ve canavarlar: yeni model, doku, iskelet animasyonu |
| T-F04 | Mezarlık, zindan, kasaba ve boss arenası aynı kalitede |
| T-F05 | Yıkım sistemi: kırılan karo, tavan, kemer, sütun; gölgeli düşen parça; tuzak ve boss bağlantısı |
| T-F06 | Olay katmanları: vuruş, ölüm, yetenek, atılma, ganimet, yürüme (15) |
| T-F07 | Arayüz sanatı: çerçeve, küreler, eşya ve yetenek simgeleri |
| T-F08 | Ses: her olaya gerçek ve çeşitli sesler |

## Aşama 2: Temel oynanışı derinleştir
| Kart | İş |
|---|---|
| T-F09 | 1. bölümün eksikleri: güç şartı, ölünce bölgenin kalması, kahraman seçme ekranı, süslere çarpma |
| T-F10 | Eşya derinliği: eşya seviyesi, çok daha fazla eşya ve ek, yuva, taş, rün |
| T-F11 | Kurye'nin yetenek ağacını büyüt; yeni canavar davranışları |

## Aşama 3: Yeni bölümler ve kahramanlar
| Kart | İş |
|---|---|
| T-F12 | 2. bölüm: Mantar Ormanı, boss, Tavuk Büyücüsü |
| T-F13 | 3. bölüm: Buz Madeni, boss, Buzdolabı Şövalyesi |
| T-F14 | 4. bölüm, son boss, Mezarcı Nine ve Saatçi |

## Aşama 4: Bitiriş
| Kart | İş |
|---|---|
| T-F15 | Kâbus ve Cehennem, hikâye, daha çok set ve benzersiz eşya |
| T-F16 | Denge, zayıf bilgisayarda deneme, hata temizliği |

---
# T-F12..T-F16 iş bölümü
Tasarım hazır: 16 (hikâye), 17 (bölümler), 18 (kahramanlar), 19 (zorluk). Taslak veri `data_taslak/`, odalar `data/rooms/ROM_015..060`.

## Taslak nasıl taşınır
- `python3 tools/taslak_tasi.py <kimlikler> [--metin ÖNEK...]`: dosyayı `data/`ya, kaydı active'e, metin satırlarını `metin.csv`ye geçirir. Model GLB'si hazır olmadan MDL taşınmaz; haritanın `gorunum`u `data/gorunum.json`a eklenmeden MAP taşınmaz (test yakalar).
- `python3 tools/taslak_denetle.py` + `python3 tools/validate_ids.py` ikisi de temiz kalır. Sayılar taslaktan başlar; değiştiren `python3 tools/denge_tam.py` çalıştırıp farkı yazar.
- Alan adı motorda farklı çıkarsa **veri motora uydurulur**, motor değil.

## Ortak sözleşmeler
| Konu | Sözleşme |
|---|---|
| Takım parça adları | `zemin_0..15, sutun, sutun_kirik, fener, mumlar, moloz_0..4, kule_0..2` her takımda; diğerleri `data_taslak/models/MDL_*.json: parcalar`. Kırık takımı MDL_037 ile aynı adlar |
| Atlas | takım 2048 renk + 1024 kabartma, canavar 1024 + 512, kişiler ve çağrılar ortak 1024; `boya` ayarları mevcut benzerinden |
| Canavar klipleri | `idle run attack hit die` + dosyadaki özel klipler. `hide`: kılıkta durur (tek kare döngü), `rise`: çıkar 0,35 sn, `ready/charge/stunned`, `cast`, `freeze/thaw/crawl` |
| Boss klipleri | dosyadaki liste. Darbe anı klibin %70'i = `uyari` süresinin sonu. `stage`: evre geçişi 1,6 sn (dokunulmaz) |
| Olay adları | canavar olayı `swarm.did(ad, yer, veri)`: `kalk, dal, cik, iyilestir, cekme, bol, savustur, seker, fener_sondur, uyandir`. Ses ve görüntü yalnız buna bağlanır |
| Bölge mekaniği | `game/scripts/map/mechanics/mechanics.gd` listeyi okur, tür başına bir dosya (`spores.gd`...). Arayüz: `setup(main, cfg, rng)`, `tick(delta)`, `clear()`, `affects(pos) -> Dictionary` |
| Tuzak | `traps.gd` TRP kimliğine değil `davranis` alanına bakar: `basinca, dongu, salinim, ray`; `model` ve `parca` veriden |
| Görev | `quests.gd` `tur` alanı (17); olaylar `on_kill, on_pick, on_use, on_reach, on_clear` |
| Kişi | NPC `model` + `parca`; `harita` boşsa köy; Elif `duraklar`dan |
| Söz | `say_lines.gd`: ilk konuşma `HI_CHR`, sonra `ACT_n`, sonra sırayla `IDLE_1..3`; başlık kutusu tek kutu, çizim çağrısı artmaz |
| Kimlik | bu dosyadaki aralıklar; yeni SFX/MUS ve ITM/SET/AFX aralığını koordinatör verir |

## T-F12: 2. bölüm (önce K1-K3, sonrası paralel)
| İş | Yapılan | Sahip olduğu dosyalar | Bekler |
|---|---|---|---|
| K1 Yol | perde yapısı: konaklar (`town.gd` plan dosyası alır), geçit listesi veriden (`travel_screen.gd` kaydırmalı, perde sekmeli), perde açılış/kapanış ekranı, seviye sınırı 30, `damage_power` (guc^0,66), `main.gd`deki sabit CHR_001'in kaldırılması | `town/*`, `ui/travel_screen.gd`, `ui/act_screen.gd` (yeni), `core/main.gd` | - |
| K2 Mekanik | mekanik çatısı + `spor_bulutu, ziplatan_sapka, parlak_mantar`; `traps.gd` veri güdümlü; TRP_010, 011; MDL_072 | `map/mechanics/*`, `map/traps.gd`, `MDL_072.py` | - |
| K3 Canavar beyni | `pusu, dalgic, destek, nisan + isik_m, hucum + sekme, cekme, ganimetsiz, model_klip, olum.bulut` (T-F11'deki `act1.gd` gibi `act2.gd`) | `enemies/mind.gd` ve `act1.gd` yanına `enemies/act2.gd` | T-F11 |
| S1 Takım | MDL_070, 071 ve görünümler (sürüyor: orman işçisi) | `MDL_070/071.py`, `gorunum.json` orman bölümü | - |
| S2 Döşeme | `duzen: orman, kovuk` öbekleri (16: 11-21), kenar ve derinlik | `map/groups_forest.gd` (yeni), `rim.gd` listeleri | S1 |
| S3 Canavar A | MDL_073, 074, 075 + veri + `swarm_anim` klipleri | kendi MDL dosyaları, ENM_010, 011, 012, 016 | K3 |
| S4 Canavar B | MDL_076, 077, 078 | kendi MDL dosyaları, ENM_013, 014, 015 | K3 |
| S5 Boss 2 | MDL_079, `boss_moves.gd` (hamle motoru: 17), arena MAP_014, evre yıkımı | `enemies/boss_moves.gd`, `enemies/moves/*.gd`, BOS_002 | K3 |
| S6 Kişiler | MDL_103 (sekiz kişi), MDL_104 konak takımı, MAP_011 düzeni, sözler, `say_lines.gd` | `town/say_lines.gd`, `konaklar`, NPC_005, 006, 011 | K1 |
| S7 Görev | görev türleri, nesneler, mektup günlüğü; QST_010-014, 025 | `quests/*`, `ui/quest_screen.gd`, `ui/letters_screen.gd` | K1 |
| S8 Kahraman altyapısı + Tavuk | `player/resource.gd`, sınıfa göre yetenek kitabı ve ağaç ekranı, kahraman seçimi; motora `alan, yoldas, aura` türleri; MDL_110, 114; CHR_002, WPN_010, 011, SKL_100-127 | `player/resource.gd`, `player/hero_rig.gd`, `skills/kinds/*` (alan, yoldaş, aura) | T-F11, K1 |
| S9 Ses | orman ortam sesi, 6 canavar, boss, tuzak; müzik (aynı ana melodi, tahta üflemeli) | `tools/ses`, `data/audio` | S3-S5 |
| B Birleştirme | haritaları aç (MAP_011-014, 002), ölçüm, vitrin turu, 200 tohum | testler | hepsi |

## T-F13: 3. bölüm (T-F12 K kartları bitince hepsi paralel)
| İş | Yapılan | Dosyalar |
|---|---|---|
| S1 Takım | MDL_080, 081, görünümler (sürüyor: maden işçisi) | kendi dosyaları |
| S2 Mekanik | `kaygan_buz` (oyuncu ivmesi: `player.gd` tek çağrı), buz görünümlü çökme, `ray`, `karanlik`, `ruzgar`, `durgun_balon`, `soguk`; TRP_012, 013, MDL_082 | `map/mechanics/ice.gd, rails.gd, dark.gd, wind.gd, still.gd, chill.gd` |
| S3 Canavar A | MDL_083, 084, 085; `yeniden_kalk, fener_ye, cagir_uyandir, koni` | ENM_020, 021, 022, 026 |
| S4 Canavar B | MDL_086, 087, 088; `sicra, tavan, ray_hizi, yelpaze` | ENM_023, 024, 025 |
| S5 Boss 3 | MDL_089, MAP_018; `koni, vagon, sarkit_yagmuru, hamle`; ada kırılması | BOS_003, `enemies/moves/` yeni dosyalar |
| S6 Konak ve görev | MAP_015, NPC_007, 008, QST_015-019 (çorba: `tasi`) | kendi verisi |
| S7 Döşeme | `duzen: maden` öbekleri (16: 22-32) | `map/groups_mine.gd` |
| S8 Buzdolabı | MDL_111, 117; CHR_003, WPN_012, 013, SKL_140-167; kaynak `soguk` | `skills/kinds/` yeni dosyalar |
| S9 Ses · B Birleştirme | T-F12'deki gibi | |

## T-F14: 4. bölüm ve son
| İş | Yapılan | Dosyalar |
|---|---|---|
| S1a / S1b Takımlar | MDL_090 şehir / MDL_091 pirinç ve kül; MDL_092 ortak kırıklar S1b'de | kendi dosyaları |
| S2 Mekanik | `asili_dalga, su_perdesi, bant, kul_yagmuru, durus, cark`; TRP_014-017, MDL_093 | `map/mechanics/` yeni dosyalar |
| S3 Canavar A | MDL_094-097; `kalkan`, sahte ganimet, yelpaze + yakma | ENM_030-033 |
| S4 Canavar B | MDL_098-101; `olunce_bol, iz_birak, tik, duellocu, hamle` | ENM_034-037 |
| S5 Son boss | MDL_102, MAP_021, `ibre_supur, zaman_dur, geri_sar`, kadran çöküşü (saat yönü), diz çökme ve **teslim** etkileşimi, Hell seçimi | BOS_004, `ui/ending_screen.gd` |
| S6 Konak ve görev | MAP_019, NPC_009, 010, 012, QST_020-024 | kendi verisi |
| S7 Döşeme | `duzen: sehir, ocak, kule` (16: 33-44) | `map/groups_city.gd, groups_brass.gd` |
| S8a Nine | MDL_112, 115; CHR_004, WPN_014, 015, SKL_180-207; `toprak` | `skills/kinds/` |
| S8b Saatçi | MDL_113, 116; CHR_005, WPN_016, 017, SKL_220-247; `dakika` borcu, geri sarma tamponu (3 sn, 10 Hz) | `skills/kinds/` |
| S9 Ses · B Birleştirme | son boss müziği: ana melodi sonunda ilk kez **tamamlanır** | |

## T-F15: zorluk, son, oyun sonu
| İş | Yapılan |
|---|---|
| D1 Zorluk | `core/difficulty.gd`, kayıt göçü + `tests/kayitlar`, seçim ekranı, direnç cezası (19) |
| D2 Özellikler | 7 yeni canavar özelliği, görünüşleri, haksız çiftlerin engeli |
| D3 Eşya | 17'deki 12 benzersiz + 6 set + kahraman silahlarının ITM kayıtları (`silah: WPN_nnn, sinif`), yeni eşyaların sözleri (`_LORE`) |
| D4 Oyun sonu | MAP_020 katlar ve şerhler, QST_026, MAP_022 gizli bölge, mektup koleksiyonu |
| D5 Hikâye ekranları | iki son, zorluk başına kâğıtlar, ana menü arka planı, dünya değişiklikleri (19) |

## T-F16: denge ve temizlik
- Her perdeyi beş kahramanla botla oynat (`tests/bot.gd`): bölge süresi, ölüm, iksir, düşen eşya; sonucu 17 ve 19 tablolarıyla karşılaştır. İlk bakılacak: BOS_001 süresi (hesapta ~44 sn, hedef 90-150).
- Ölçüm: her harita düşük kalitede ≤ 150 çizim, ≤ 150 bin üçgen. **Riskli yerler:** aynı bölgede 5 canavar türü (tür başına 1-2 çizim), konakta 4-5 kişi, MAP_020'de karışık takım (tek görünüm kullan).
- İndirme boyutu: takımlar perdeye göre sonradan yüklenebilir mi (ayrı pck) incele; kullanıcı yavaş internetle telefondan açıyor.
