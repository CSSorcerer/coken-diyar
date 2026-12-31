# 03 Canavarlar ve bosslar
Veri: `data/enemies/`, `data/bosses/`. Koyu gövde, parlayan yeşil göz; tehlike turuncu.
| Kimlik | Ad | Davranış |
|---|---|---|
| ENM_001 | Tümsek | öbek halinde yaklaşır, yakından vurur |
| ENM_002 | Gözcü | mesafe korur, yavaş mermi atar |
| ENM_003 | Toslayan | hazırlanır (turuncu çizgi), düz hücum eder |
| ENM_004 | Geri Dönen | teslim edemeden gömülen ulak: mezarda bekler, dibinden çıkar, kanatır; yaralanınca bir kez gömülüp yeniden çıkar |
| ENM_005 | Yasçı | loncanın cenaze çancısı: uzak durur, çanı arkadaşlarını coşturur ve uyuyanı uyandırır; üçüncü çalışta mezardan birini kaldırır. Çalarken ağır darbe alırsa susar |
| ENM_006 | Mektup Güveleri | mektup deposunun güveleri: uçar (boşluğa düşmez), zehirler, fenere çekilip onu boğar; ateşe zayıf |
| BOS_001 | Mezar Bekçisi | kürek darbesi karo kırar · Tümsek çağırır · son evrede arena daralır |

| ENM_010..016 | 2. perde | pusu, destek, dalgıç, ışığa gelen nişancı, seken kütük, çağıran ses, yavru: `enemies/act2.gd`, `act2_far.gd`, `act2_log.gd`; görüntüsü `act2_view.gd` |
| BOS_002 | Parşömen Ana | `beyin: hamle`: `enemies/boss_moves.gd` + `enemies/moves/<tür>.gd` |

**Hamle motoru:** tür dosyası üç işlev verir: `begin` (uyarı), `strike` (an), `run` (sürer mi). Uyarı `s.signs`, darbe `s.omens`; hamle kesilince ikisi de silinir. Sıradan canavar da aynı motoru kullanır (`hamleler`, `susma_can`). Yeni tür: dosya + `KINDS` satırı.
**Bulut:** `s.Clouds.add(s, yer, yarıçap, süre, {"etki": ...})` (sayılar `denge.json: bulut`); ateş hasarı fitili yakar, zincirleme patlar. **Şapka:** bölge mekaniği `s.springs`e yer yazarsa kütük ondan da seker. **Arena:** `did("arena", yer, {tur, yerine/birakir, yerler})`.
Görmek için: `bash tools/vitrin.sh MAP_012 perde2:<sahne>`, boss `MAP_014 perde2:ana:<hamle>`. Oyun içi dövüş: `tests/boss2_oyun.gd`.

Perde 2-4 canavarları (ENM_010..037) ve bossları (BOS_002..004), ek bosslar (BOS_005, BOS_006) ve ENM_045 Kaçak Sandalye: 17. Yeşil göz "yolda kalmış" demektir (16).

## Kurallar
- Sonsuz dalga YOK. Canavarlar bölgeye tohumla öbek öbek yerleştirilir (3-8 tane); öldürülen geri gelmez, yeni girişte harita ve öbekler yenilenir.
- Uyanma: oyuncu görüş yarıçapına girince veya öbekten biri vurulunca. Uzaklaşınca yerine döner.
- **Şampiyon:** daha güçlü, parlak çerçeveli. **Benzersiz:** adlı, 2 özellikli; yanındakiler onun adını taşır ve biraz dayanıklıdır. Şampiyon 1 özellik taşır. İkisi de iyi ganimet verir.
- **Özellikler:** hızlı, zırhlı, ateşli (ölünce ateş saçar), çağıran, ışınlanan (belireceği yer önceden kararır), coşturan, kan emen, taş derili (fiziksele dirençli), bölünen. Sayılar `denge.json: ozellik`.
- Can, hasar ve tecrübe bölge seviyesine göre artar.
- Aynı anda uyanık canavar hedefi 40-60. Hareket: yönelme + itişme; canavar başına fizik gövdesi yok.
- Çöken bölgede canavar da boşluğa düşer (tam tecrübe verir). Boss düşmez.

## Öbek aklı (`enemies/mind.gd`, sayılar `denge.json: akil`)
| Kural | Ne olur, oyuncu ne yapar |
|---|---|
| Sıra | Tümsek öbeğinden aynı anda en çok 3'ü atılır, ötekiler halka kurup kaçış yolunu tutar; vuran geri çekilir. Alan darbesi halkayı bozar |
| Kaçış | 3 ve üstü öbekten tek kalan, en yakın öbeğe koşar, onu uyandırıp geri getirir. Kaçarken vurulmalı |
| Uyanma zinciri | uyanan öbeğin sesi 7.5 m'deki öbeği yaklaşık 1 sn sonra uyandırır; zincir bir halkada biter |
| Gözcü | sütun arkasından ateş etmez, görüş arar; her atıştan sonra kayar; ikinci atışı koşulan yeredir; öbek yaylım ateşi açar; canı azalınca bir kez siper alıp toparlanır |
| Toslayan | yönü kilitlidir: sütuna çarparsa 2 sn sersemler (o sırada %50 fazla hasar alır), kıyıda çekilen kahraman onu boşluğa düşürür, tuzağa girer, yolundaki arkadaşını savurur; arada kalıcı delik varken hücum etmez, arkadaşını deliğe atmaz |
| Fener | ışığı sevmeyen Tümsek, uyanınca bazen yakındaki feneri devirir |
| Tuzak | bir tuzağın çalıştığını gören öbek o karoya basmaz; kendi ayağıyla boşluğa da girmez. Çöken karo yine düşürür |

- Yeni davranış: veride `davranis` alanı, kod `enemies/act1.gd` gibi bölüm dosyasında. Olaylar `swarm.did(ad, yer, veri)` ile duyurulur.
- Ses adları veridedir: `ses: {"uyan": [SFX, perde]}`. Ölüm biçimi `olum`: `tur`, `parca`, `iz`.
- Direnç `direnc` (eksi: zaaf), etkiye dayanıklılık `etki_direnc`, vuruşun türü ve etkisi `vurus`.
