# 01 Oynanış
## Döngü
Kasabada görev al → kapıdan çık → canavar öbeklerini kes → ganimet ve altın topla → seviye atla (nitelik + yetenek puanı) → kasabaya dön, sat/al/iyileş → daha derine in → boss → yeni bölge.

## Kontroller (asıl: fare + klavye)
| Eylem | Fare / klavye | Kumanda | Dokunmatik (deneme) |
|---|---|---|---|
| yürü | sol tık yere, basılı tut: imleci izler; WASD de olur | sol çubuk | yüzen çubuk |
| saldır | sol tık canavara (menzile girip vurur), J | X / RT | büyük düğme |
| yerinde saldır | Shift + sol tık | - | - |
| yetenek 1-4 | sağ tık ya da 1; 2, 3, 4 (imlece doğru) | B / Y / L3 / LT | dört düğme |
| al, konuş, geçit, merdiven | sol tık: yanına yürür ve yapar; F | A (yakında bir şey varsa) | üstüne dokun |
| atılma | Boşluk (imlece doğru) | A (yakında bir şey yoksa) | düğme |
| iksirler | Q / E | LB / RB | iki düğme |
| çanta / karakter / yetenek / görev | I / C / K / L | yön tuşları ▶ ◀ ▲ ▼ | köşe düğmeleri |
| dönüş kapısı | T | R3 | köşe düğmesi |
| harita | Tab / M | Back | köşe düğmesi |
| köyde görev al / ver | düğme | X | düğme |
| ekranlarda | fare | yön ya da çubuk gezer, A seç, B kapat, X kuşan / tanımla | dokun |
| menü, ekranı kapat / tam ekran | Esc / F11 | Start | düğme |

Fareyle yürürken yol, boşluk ve sütunların etrafından dolaşır (`map/path_finder.gd`). Son kullanılan aygıta göre düzen değişir. J, kumanda ve dokunmatik en yakın canavara nişan alır.

## Can ve mana
Can ve mana iki küre. Mana yavaş dolar, yeteneklerde harcanır. Can kendiliğinden dolmaz: iksir, şifacı veya seviye atlama.

## Hasar
`hasar = silah hasarı x (1 + nitelik + yetenek + eşya artışları)`; kritik yok (demo). Artışlar toplanır, sonra bir kez çarpılır.
Hasarın bir türü vardır: fiziksel, ışık, ateş, buz, zehir. Önce o türün direnci (en çok %75), sonra savunma düşülür (büyülü türde yarısı; en az %25'i geçer). Durum etkileri: 04. Dokunulmazlık süresi `denge.json`.

## Atılma ve düşme
Atılma boşluğun üstünden geçer. Çöken bölgede düşersen canının bir kısmı gider, güvenli karoya dönersin.

## Ölüm
Kasabada dirilirsin; taşıdığın altının bir kısmı gider. Eşya ve tecrübe kalır. Bölgedeki canavarlar yerinde durur.
