# 05 Eşya, ganimet, ekonomi
Veri: `data/items/` (taban), `data/affixes/` (ek), oranlar `data/denge.json: ganimet`.
**Yuvalar:** silah, yan el, başlık, zırh, eldiven, kemer, ayakkabı, 2 yüzük, muska.
| Nadirlik | Renk | Özellik |
|---|---|---|
| sıradan | beyaz | yalnız taban |
| büyülü | mavi | 1-2 ek |
| nadir | sarı | 3-4 ek |
| set | yeşil | parça bonusları |
| benzersiz | altın | sabit adlı özellikler |

- **Envanter:** 10 kare geniş, aşağı doğru sınırsız ızgara (K-26); bir bakışta 4 satır görünür, kaydırılır. Eşyalar 1x1 ile 2x3 arası yer kaplar. **Sandık:** kasabada, aynı kural, 8 satır görünür. Süzgeç: hepsi, silah, zırh, takı, taş ve rün.
- Kaydırma: tekerlek, çubuk, parmak, kolun sağ çubuğu, Page Up / Down. Telefonda dikey kayan parmak çantayı kaydırır, yana çeken ya da önce biraz bekleyen parmak eşyayı taşır.
- Mavi ve üstü **tanımlanmamış** düşer; Tanıma Tomarı veya kasabadaki bilge açar.
- **Altın:** yerden kendiliğinden toplanır. Satıcıdan iksir, tomar, eşya alınır; eşya satılır.
- **İksir kemeri:** 4 yuva (can, mana).
- Eşyaya yerde dokununca alınır; adı nadirlik renginde yazar. Envanterde dokun: karşılaştır, kuşan, bırak.
- Saklama: `{"item":"ITM_003","nadirlik":"nadir","ekler":[["AFX_002",0.05]],"tanimli":true}`. Atılan değer kayıtlıdır.
- Benzersiz eşya düşünce ışık sütunu ve SFX_008.
- Benzersiz ve set eşyaların özellikleri sabittir (`data/items`: `sabit`, `set`); set güçleri `data/sets/SET_*.json`. Boss her zaman bir benzersiz bırakır.
- Fare: üstüne gelince bilgi ve karşılaştırma, sağ tık kuşan / tanımla / çıkar, sürükle taşı, çantanın dışına bırakınca yere at.

## Eşya derinliği (T-F10)
**Seviye:** eşya seviyesi = bölgenin `esya_seviyesi` (yoksa `guc` x 6) + rütbe (şampiyon 1, benzersiz 2, boss 3). Taban ve ek yalnız `seviye`si buna yetiyorsa çıkar; yakın olan daha sık.
**Şart:** `gerekli_seviye` ve `gerekli_guc`; ekler ve taşlar da seviye ister (çıktıkları seviyenin %75'i). Puan sıfırlanınca şartı tutmayan eşya durur ama güç vermez. İlk 22 eşya şartsızdır: eski kayıtta kuşanılan hiçbir şey düşmez.
**Tabanlar:** 24 aile x 3 kalite (normal, üstün, seçkin) = 72. Üstünler 12. seviyeden, seçkinler 24. seviyeden sonra çıkar; 1. bölümde seçkin düşmez. Ailenin huyu `ozellik`tedir (kürek yavaş ve sert, mum çubuğu hızlı, sırık uzun). Her eşyanın bir satır hikâyesi vardır: `ITM_xxx_LORE`.
**Ekler:** 90 ek; 32. seviyeden sonrakiler Kâbus (32-42) ve Cehennem (45-49) içindir. 31. seviyenin üstünde, daha iyisi çıkabilen her basamak için eski ekin sıklığı `ek_eskime` (0,65) ile çarpılır; Normal değişmez. Ölçü: `tools/ek_olcum.gd`. `tur`: ön / son; `grup`: aynı gruptan iki ek gelmez; `yuvalar`: hangi eşyada çıkar. Büyülüde en çok 1 ön + 1 son, nadirde 2 + 2.
**Yuva, taş, rün:** yuva düşerken ya da tezgâhta açılır (paralı, tabanın sınırına kadar). 6 taş x 3 kademe, 12 rün; silahta, kalkanda ve zırhta ayrı güç verir. Takılan çıkmaz. Üç aynı taş ya da rün bir üstü olur. **Rün sözü** (`data/run_sozleri.json`, 8 tane): yalnız sıradan eşyada, yuvaların hepsi doğru sırayla doluysa uyanır.
**Özel güç** (`etki`, 15 tür, `combat/powers.gd`): 25 benzersizin 15'inde, 3 setin son parçasında ve rün sözlerinde. Final Notice'in altı gücü `combat/powers_final.gd`dedir: `son_ihtar`, `imza_bekler`, `adressiz`, `uc_kapi`, `geri_doner`, `son_sefer`. Eşyada isteğe bağlı `zorluk` ve `siklik` alanı olabilir. Yeni tür eklenirse `validate_ids.py: GUC` ve `UI_POWER_*` de eklenir.
**Satıcı:** stok kahramanın seviyesine göredir, sahadan her dönüşte yenilenir. **Tezgâh:** yuva, takma, birleştirme. **Kapalı çıkın (kumar):** yuvası belli, içi belirsiz, tanımsız eşya.
**Çanta:** "Sort" düğmesi toplar. Bilgi kutusu kuşanılana göre farkı yeşil / kırmızı yazar (`item_text.gd: compare`).
**İkon ipucu:** her eşyada `simge: {tur, renk, malzeme}`.
Dayanıklılık (eşyanın eskimesi) yoktur ve istenmez. Oranları denemek için: `python3 tools/denge_sim.py ganimet`.

Örnek kayıt: `{"item":"ITM_009","nadirlik":"siradan","ekler":[],"tanimli":true,"seviye":6,"yuvalar":["ITM_104",""],"soz":"UI_RW_NIGHTMAIL","ad":[3,7]}` (`soz`: uyanan söz, `ad`: nadirin iki sözcüğü; ikisi de isteğe bağlı).
