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
Mezar ve kutu `map/traps_act1.gd` içindedir; uyarı `traps.stirred` ile duyurulur. Kutu ağzını en uzun açık yola çevirir.
Tam sürüm: TRP_010..017 (17); `traps.gd` kimliğe değil `davranis` alanına bakar.
