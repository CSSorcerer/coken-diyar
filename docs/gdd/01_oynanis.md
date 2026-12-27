# 01 Oynanış
## Döngü
Kasabada görev al → kapıdan çık → canavar öbeklerini kes → ganimet ve altın topla → seviye atla (nitelik + yetenek puanı) → kasabaya dön, sat/al/iyileş → daha derine in → boss → yeni bölge.

## Kontroller (Input Map eylem adı)
| Eylem | Klavye | Kumanda | Dokunmatik |
|---|---|---|---|
| hareket (move_*) | WASD | sol çubuk | sol yarı, yüzen çubuk |
| saldırı (attack) | Sol tık / J | X | sağ altta büyük düğme, basılı tutulur |
| atılma (dash) | Boşluk | A | saldırının yanında |
| yetenek 1-2 (skill_1/2) | 1 / 2 | B / Y | saldırının üstünde |
| iksirler (potion_hp/mp) | Q / E | LB / RB | sağ üstte iki düğme |
| etkileşim (interact) | F | A | hedefin üstüne dokun |
| envanter / karakter / yetenek | I / C / K | Select | üst köşe düğmeleri |

Saldırı bakılan yöndeki en yakın canavara nişan alır (telefonda tıkla-yürü yerine çubuk).

## Can ve mana
Can ve mana iki küre. Mana yavaş dolar, yeteneklerde harcanır. Can kendiliğinden dolmaz: iksir, şifacı veya seviye atlama.

## Hasar
`hasar = silah hasarı x (1 + nitelik + yetenek + eşya artışları)`; kritik yok (demo). Artışlar toplanır, sonra bir kez çarpılır.
Alınan hasardan savunma düşülür (en az %25'i geçer). Dokunulmazlık süresi `denge.json`.

## Atılma ve düşme
Atılma boşluğun üstünden geçer. Çöken bölgede düşersen canının bir kısmı gider, güvenli karoya dönersin.

## Ölüm
Kasabada dirilirsin; taşıdığın altının bir kısmı gider. Eşya ve tecrübe kalır. Bölgedeki canavarlar yerinde durur.
