# 01 Oynanış
## Döngü
Karakter seç → prosedürel harita → sürüyü kes → tecrübe → seviye (3 karttan 1) → ganimet → boss → sonuç → Ruh Parası ile kalıcı güç → yeni tur.
**10 saniyelik döngü:** sürüyü peşine tak → çatlayan karolara çek → atılmayla kaç → sürü düşsün → ganimeti topla.

## Kontroller (Input Map eylem adı)
| Eylem | Klavye | Kumanda | Dokunmatik |
|---|---|---|---|
| hareket (move_*) | WASD | sol çubuk | ekranın sol yarısı, yüzen çubuk |
| atılma (dash) | Boşluk | A | sağ alt büyük düğme |
| yetenek (skill) | Sağ tık | X | yanındaki düğme |
| envanter (inventory) / durdur (pause) | I / Esc | Y / Start | üst köşe |
Silahlar kendiliğinden, en yakın düşmana ateş eder. Yetenek en yakın kalabalığa gider; fare varsa imlece.

## Atılma
Mesafe, süre ve bekleme CHR dosyasında. Atılırken hasar almaz ve boşluğun üstünden geçer; bitişte altında karo yoksa düşer.

## Hasar
`hasar = taban x (1 + toplam hasar artışı)`; kritik yok (demo). Stat artışları toplanır, sonra bir kez çarpılır.
`bekleme` negatif artışla kısalır, en az tabanın %40'ı.
Oyuncu hasar alınca `denge.json`daki süre kadar dokunulmaz, ekran kısa sarsılır.

## Tur akışı (demo, 12 dk) — `data/waves/WAV_001.json`
0 dk Tümsek · 1 dk sıklaşır · 3 dk Gözcü · 6 dk Toslayan, çökme hızlanır · 10 dk boss (merkez oda).
Boss ölünce veya 12. dakikada tur biter: 12 dk'da boss hâlâ yaşıyorsa merkez dışındaki karolar geri gelmez, boss ölene kadar sürer.
Ölünce tur biter, kazanılan Ruh Parası kalır.
