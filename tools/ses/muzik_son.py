"""Son bölümün müziği (GDD 09, 17): python3 tools/ses/muzik_son.py [MUS_013 ...]
Oyun boyunca duyulan ezgi burada hep son notasından önce kesilir: saat on ikiye bir kala durmuştur. Yalnız MUS_017'de, koli verilirken, ilk kez
**tamamlanır** ve majöre döner. 013/014/015 (112 vuruş) MUS_008 ile üst üste çalınır; 016 diz çökmüş Müdür'ün beklemesidir."""
import sys
from muzik import *
import muzik as m

BROKEN = MELODY[:-1]  # Son nota eksik.


def tick(high=True, power=1.0):
    return s.modes(.12, [2900 if high else 2250, 4300, 6100], [1, .5, .25], [.012, .008, .005], .0002) * power + .5 * thud(320, 180, .012, .12, 1.5, .1)


def clock(tr, gain=.10, beats=64, hush=()):
    for b in range(beats):
        if b not in hush:
            tr.add(b, tick(b % 2 == 0), gain, .55 if b % 2 else -.55, .5)


@song("MUS_013", "son boss: tik tak üstünde hep yarım kalan ezgi")
def _():
    tr = Track(112)
    bed(tr, .05, .09, .3)
    clock(tr, .11, hush=(61, 62, 63))
    for beat, length, note in BROKEN:
        tr.add(beat, strings(note - 12, length * tr.beat * .92, .06, .35, 1.2, 4), .16, -.15, .5)
        tr.add(beat, choir(note, length * tr.beat * .95, "o", .10, .4, 4), .09, .2, .8)
    for bar, chord in enumerate(CHORDS[:-1]):
        boss_beat(tr, chord, bar)
    tr.add(60, drum(1.7, .2), .5, 0, .9)  # Son ölçü: tek vuruş, sonra saat bile susar.
    return tr.master(2.4, 2900, -20)


@song("MUS_014", "son boss 3. evre katmanı: geriye çalan çanlar")
def _():
    tr = Track(112)
    for beat, length, note in BROKEN:
        if length >= 2:  # Çan tersinden: önce yankısı gelir, vuruşu en son.
            back = bell(hz(note), 1.9, 1.6, .4)[::-1]
            tr.add(beat + length - 1.9 / tr.beat, back, .11, -.45, .8)
            tr.add(beat, choir(note + 12, length * tr.beat * .9, "e", .3, .5, 4), .05, .35, 1.0)
    for bar, chord in enumerate(CHORDS[:-1]):
        for b in np.arange(0, 4, .5):
            tr.add(bar * 4 + b, strings(chord[(int(b * 2) + bar) % 3] + 24, .09, .006, .10, 1.5, 2, 0), .07 * (1.3 if b % 1 == 0 else .8), .5, .5)
        tr.add(bar * 4 + 2, strings(chord[0] - 11 if chord[0] > 45 else chord[0] + 1, 1.8 * tr.beat, .5, .3, 1.4, 3, .2), .05, -.2, .5)  # Yarım ses yukarısı: saat akortsuz.
    return tr.master(3.0, 2700, -22)


@song("MUS_015", "son boss 4. evre katmanı: iki kol birden")
def _():
    tr = Track(112)
    for bar, chord in enumerate(CHORDS[:-1]):
        for k in range(16):  # Yelkovan on altılıkta, akrep üçlemede yürür.
            tr.add(bar * 4 + k * .25, lute(chord[(0, 1, 2, 1)[k % 4]] + 12, .5, .3), .10 * (1.3 if k % 4 == 0 else .8), .45, .3)
        for k in range(6):
            tr.add(bar * 4 + k * 2 / 3, strings(chord[0] + (0 if chord[0] > 45 else 12), .12, .006, .12, 1.7, 4, 0), .14, -.4, .3)
        for b, g in ((0, 1), (.5, .5), (1, .8), (1.75, .6), (2, 1), (2.5, .5), (3, .8), (3.5, .7), (3.75, .8)):
            tr.add(bar * 4 + b, drum(1.25, .7), .27 * g, .1, .35)
        for note in (chord[0] + (0 if chord[0] > 45 else 12), chord[2] + (0 if chord[2] > 50 else 12)):
            tr.add(bar * 4, drive(strings(note, 3.4 * tr.beat, .05, .5, 1.6, 4, .4), 1.4), .06, -.1, .6)
    for beat, length, note in BROKEN:
        tr.add(beat, choir(note + 12, length * tr.beat * .92, "a", .06, .4, 5), .10, 0, .8)
    return tr.master(2.0, 3200, -21)


@song("MUS_016", "bekleyiş: ezginin son cümlesi, son notası yok")
def _():
    tr = Track(56, 32)  # 112nin yarısı: öbür katmanlarla aynı uzunluk.
    clock(tr, .07, 32)
    for bar, chord in enumerate([(50, 53, 57), (43, 46, 50), (45, 49, 52), (45, 49, 52)] * 2):
        for k, note in enumerate(chord):
            tr.add(bar * 4, strings(note + 12, 4 * tr.beat, 1.4, 1.8, .6, 3), .035, (k - 1) * .5, .8)
    for start, wind in ((0, False), (16, True)):
        for beat, length, note in [(0, 3, 74), (3, 1, 72), (4, 2, 70), (6, 2, 67), (8, 2, 64), (10, 2, 61)]:
            tr.add(start + beat, flute(note, length * tr.beat * .9, .5) if wind else lute(note, 2.6, .8), .055 if wind else .16, -.2, .9)
    return tr.master(3.6, 2300, -24)


@song("MUS_017", "son: ezgi ilk kez tamamlanır", False)
def _():
    tr = Track(76, 108, .05)
    for b in range(0, 16):  # Önce yalnız saat; sonra bir çocuğun telinde ezgi.
        tr.add(b, tick(b % 2 == 0), .06, .5 if b % 2 else -.5, .6)
    for beat, length, note in [n for n in MELODY if n[0] < 32]:
        tr.add(beat + 4, lute(note, 2.8, .7), .17, -.1, .6)
        if beat >= 16:
            tr.add(beat + 4, flute(note, length * tr.beat * .92, .4), .045, .3, .8)
    for bar in range(8):
        for k, note in enumerate(CHORDS[bar]):
            tr.add(4 + bar * 4, strings(note + 12 if note < 50 else note, 4 * tr.beat, 1.2, 1.8, .7, 3), .022 + .004 * bar, (k - 1) * .5, .7)
    warm = [(46, 50, 53), (41, 45, 48), (43, 46, 50), (45, 49, 52), (50, 53, 57), (43, 46, 50), (45, 49, 52), (50, 54, 57), (43, 47, 50), (45, 49, 52), (50, 54, 57)]
    tune = [(0, 2, 65), (2, 2, 69), (4, 3, 67), (7, 1, 64), (8, 2, 70), (10, 2, 67), (12, 4, 69), (16, 3, 74), (19, 1, 72), (20, 2, 70), (22, 2, 67), (24, 2, 64), (26, 2, 61), (28, 4, 62),
            (32, 2, 67), (34, 2, 71), (36, 2, 73), (38, 2, 76), (40, 12, 74)]  # 28: eksik nota ilk kez gelir; 32: ardından gün ağarır (majör).
    at = 38
    for bar, chord in enumerate(warm):
        long = 12 if bar == len(warm) - 1 else 4
        for k, note in enumerate(chord):
            tr.add(at + bar * 4, strings(note + 12 if note < 50 else note, long * tr.beat, .6, 2.2, .85, 4), .040 + .002 * bar, (k - 1) * .55, .6)
        tr.add(at + bar * 4, strings(chord[0] - 12 if chord[0] > 45 else chord[0], long * tr.beat, .4, 1.6, .8, 3, .3), .09, .05, .3)
        for k in range(8):
            tr.add(at + bar * 4 + k * .5, lute(chord[(0, 2, 1, 2)[k % 4]] + 12, 1.8, .6), .07, .4, .4)
        if bar >= 4:
            tr.add(at + bar * 4, drum(1.3, .2), .22, 0, .6)
    for beat, length, note in tune:
        tr.add(at + beat, strings(note, length * tr.beat * .96, .14, 1.0, 1.1, 5, 1.2), .15, -.15, .6)
        tr.add(at + beat, choir(note, length * tr.beat * .95, "a", .2, .9, 5), .03 + (.07 if beat >= 16 else 0), .25, .9)
        if beat >= 28:
            tr.add(at + beat, bell(hz(note), 2.6, 2.6, .2), .06, .4, .9)
    for k in range(3):  # Saat üç kez vurur ve durmaz.
        tr.add(at + 40 + k * 4, bell(hz(38), 6.0, 2.8, .4), .16, 0, 1.0)
    for b in range(at + 40, 106):
        tr.add(b, tick(b % 2 == 0), .05, .5 if b % 2 else -.5, .6)
    for beat, note in ((54, 78), (56, 81), (58, 86)):
        tr.add(at + beat, lute(note, 3.0, .8), .10, -.2, .9)
    return tr.master(3.2, 3300, -19)


if __name__ == "__main__":
    uret(sys.argv[1:] or [f"MUS_{n:03d}" for n in range(13, 18)])
