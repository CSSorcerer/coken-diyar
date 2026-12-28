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
Can ve mana iki küre. Mana yavaş dolar, yeteneklerde harcanır. Can kendiliğinden dolmaz: iksir, şifacı, seviye atlama ya da bunu veren eşya.

## Hasar
`hasar = silah hasarı x (1 + nitelik + yetenek + eşya artışları)`; artışlar toplanır, sonra bir kez çarpılır.
Hasarın beş türü vardır: fiziksel, ışık, ateş, buz, zehir. Direncin tek adı `direnc`tir (canavar verisinde sözlük, eşyada `direnc_<tür>` ve `direnc_hepsi`); eksi değer zaaftır, kimse %75'ten çok korunmaz.
Silah darbesinin sırası (`combat/blows.gd`, sayılar `denge.json: savas`): silah hasarı → özel güç çarpanı → kritik (yalnız eşyadan; taban x1,5, şans en çok %60) → fiziksel direnç → öğe hasarları, her biri kendi direncinden → can / mana çalma.
- **Öğe hasarı** düz sayıdır, nitelikle çarpılmaz ve durum etkisini (04) taşır. **Ateş:** 3 sn yanık, hasarın %40'ı; art arda vuruş 3 yığın yapar. **Buz:** 2,5 sn %25 yavaş, beşinci darbe dondurur. **Işık:** 3 sn her darbeden %15 fazla alır. **Zehir:** anında vurmaz, 5 sn'de tamamını işler, 5 yığın.
- **Yetenekler** kritik ve çalmadan yararlanmaz. Onlara `yetenek_hasar`, `yetenek_bekleme` (taban %40) ve eşyadaki **kendi türlerinin** öğe hasarı işler: her puan %2, en çok %50.
Alınan hasar (`player/health.gd`): kalkan tutar mı (şans, en çok %50; düşme ve süreli hasar tutulmaz) → türün direnci → savunma düşülür (büyülü türde yarısı; en az %25'i geçer) → mana kalkanı. Diken (`yansitma`), değen canavara zırhtan önceki darbenin payını geri verir. Dokunulmazlık süresi `denge.json`.

## Atılma ve düşme
Atılma boşluğun üstünden geçer. Çöken bölgede düşersen canının bir kısmı gider, güvenli karoya dönersin.

## Ölüm
Kasabada uyanırsın. Eşya ve tecrübe kalır. Bölge bıraktığın gibi durur: canavarlar, yıkıntı, yerdeki ganimet, açtığın harita. Taşıdığın altının bir kısmı düştüğün yerde seni bekler. Geçitle geri yürürsün; geçidi olmayan arenaya geçit ekranındaki "Where you fell" ile dönülür (`core/fall.gd`). Oyun kapanınca bölge yeniden kurulur.
