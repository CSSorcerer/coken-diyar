# 07 Tuzaklar
Veri: `data/traps/`. Tuzak oyuncuya da düşmana da zarar verir ve önceden belli olur.
| Kimlik | Ad | Ritim |
|---|---|---|
| TRP_001 | Dikenli Plaka | basınca 0.6 sn sonra çıkar |
| TRP_002 | Alev Çatlağı | 4 sn'de bir 1.5 sn yanar |
| TRP_003 | Salınan Çan | hat boyunca sallanır, savurur |
| TRP_004 | Aç Mezar | basınca toprak 0.75 sn kabarır, eller fırlar: hasar, kanama ve tutma. Atılan kurtulur. Taşında isim yoktur: loncanın sıradaki ulağı için kazılmıştır |
| TRP_005 | Ölü Mektup Kutusu | 5 sn'de bir kapağı tıkırdar, içi kızarır, ağzının önü turuncu yanar; 3 yanan mektup fırlatır. İlk değdiğini yakar, sütunda söner |
Bölge verisindeki `tuzaklar` listesinden, odadaki her `T` için tohumla biri seçilir. Hasar bölge gücüyle çarpılır; atılırken tuzak vurmaz; uyuyan canavar etkilenmez.
**Her tuzak çalışınca çevresi de parçalanır:** karolar çatlar, üstteki tavan, kemer ya da dallardan parça düşer; büyük parça gölgesiyle haber verir ve hasar verir (15).
Her çalışmada: kum dökülür, yeni bir çatlak açılır (tuzak başına en çok 4), yakındaki fener sallanır, mum söner, sütun yıpranır; 0.4 olasılıkla büyük taş düşer (tuzak başına en çok 3: üstte dökülecek taş kalmaz). Alev çatlağı çevresini kalıcı olarak yakar. Sayılar `denge.json: yikim.tuzak`.
Uyarı `traps.stirred` ile duyurulur. Kutu ağzını en uzun açık yola çevirir.
**Yeni tuzak kod istemez:** `traps.gd` kimliğe değil veriye bakar. `davranis`: `basinca` (gecikme, dinlen), `dongu` (aralik, aktif, uyari; `mermi_hizi` varsa atar), `salinim` (periyot), `ray` (hatta kurulur). `model` + `parca` (ikincisi oynar), `oynama` hareketi (`traps_show.gd`), `gorunus` ve `ses` beş katmanı (`traps_fx.gd`), `yaricap` yoksa karoya vurur, `etki`, `kaygan: [yarıçap, sn]`, `vurunca` (kahraman vurursa boşa patlar).
| TRP_010 Patlak Mantar | basınca 0,7 sn şişer, 2,2 m zehir; önce vurulursa boşa patlar. Yutup sindiremediği mektupları kusar |
| TRP_011 Kapan Kök | 0,5 sn, 1,6 sn tutar, atılma koparır. Ayağa değeni aradığı adres sanır; yanında son tuttuğu ulağın çizmesi durur |
| TRP_012 Sarkıt Rafı | 0,9 sn titrer, iner, dondurur; kırığı 4 sn kaygan. Sökülen gök buzunun asıldığı sehpa |
| TRP_013 Kaçak Vagon | 7 sn'de bir, 1,2 sn uyarı; hattın iki ucu arasında gidip gelir. Yükü, yukarı hiç çıkmamış mektuplardır. `traps.close(kimlik)` makası çevirir |
| TRP_014 Dönen Dalga | 6 sn'de bir, 1,1 sn uyarı; yerdeki su döner, yükselir ve 2 m içindekini dışarı savurur (`savurma`, `oynama: don`) |
| TRP_015 İade Presi | 3,5 sn'de bir, 0,8 sn uyarı; mühür iner, iade damgası (`isaret`) vurur (`oynama: vur`) |
