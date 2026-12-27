# 07 Tuzaklar
Veri: `data/traps/`. Tuzak oyuncuya da düşmana da zarar verir ve önceden belli olur.
| Kimlik | Ad | Ritim |
|---|---|---|
| TRP_001 | Dikenli Plaka | basınca 0.6 sn sonra çıkar |
| TRP_002 | Alev Çatlağı | 4 sn'de bir 1.5 sn yanar |
| TRP_003 | Salınan Çan | hat boyunca sallanır, savurur |
Bölge verisindeki `tuzaklar` listesinden, odadaki her `T` için tohumla biri seçilir. Hasar bölge gücüyle çarpılır; atılırken tuzak vurmaz; uyuyan canavar etkilenmez.
**Her tuzak çalışınca çevresi de parçalanır:** karolar çatlar, üstteki tavan, kemer ya da dallardan parça düşer; büyük parça gölgesiyle haber verir ve hasar verir (15).
Her çalışmada: kum dökülür, yeni bir çatlak açılır (tuzak başına en çok 4), yakındaki fener sallanır, mum söner, sütun yıpranır; 0.4 olasılıkla büyük taş düşer (tuzak başına en çok 3: üstte dökülecek taş kalmaz). Alev çatlağı çevresini kalıcı olarak yakar. Sayılar `denge.json: yikim.tuzak`.
Tam sürüm: TRP_010..017 (17); `traps.gd` kimliğe değil `davranis` alanına bakar.
