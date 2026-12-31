"""Ek bossların müziği (GDD 09, 17): python3 tools/ses/muzik_ekboss.py [MUS_030 ...]
İkisi de oyunun yarım kalan ezgisini taşır (son notası yok) ve 112 vuruş, 64 vuruşluktur: MUS_008 üstüne çalınır.
030/031 Ayıklama Makinesi: kamış orgu, dişli, bant, vuruş başına damga. 032/033 Adressiz Ev: tel, baca ıslığı, döşeme, kapı zili."""
from muzik import *
from muzik_son import BROKEN
from sesler_ekboss import tooth, doorbell, tile


def harmonium(m, sec, bright=1.0, attack=.05, release=.18):
    """Kamış orgu: iki kamış biraz akortsuz; körük basıncı nefes gibi oynar."""
    sec += release
    t = T(sec)
    out = np.zeros(len(t))
    press = .85 + .15 * slow(sec, 2.5)
    for off, g in ((-.05, 1), (.06, .8)):
        ph = TAU * np.cumsum(hz(m + off) * (1 + .0012 * slow(sec, 4, -1, 1))) / SR + u(0, 6)
        for h in range(1, int(min(6500 / hz(m), 20)) + 1):
            out += g * np.sin(h * ph + h * .7) / h ** (1.05 / bright) * (1.25 if h % 2 else .8)
    out = shape(out, lambda f: .5 + .9 * np.exp(-(np.log(f / 620) / .4) ** 2) + .5 * np.exp(-(np.log(f / 1900) / .3) ** 2))
    return (out * press * .5 + .02 * band(white(sec)[:len(t)], 900, 5000, 1)) * rise(len(t), attack, release)


def stamp(size=1.0):
    return drive(thud(150 / size, 50 / size, .06, .45, 2.6, .6) + .6 * hit("tahta", 1.8 * size, 1.1, .45) + .35 * band(white(.45), 500, 3200) * s.decay(.45, .03, .001), 1.2)


def root(chord):
    return chord[0] - 12 if chord[0] > 45 else chord[0]


@song("MUS_030", "Ayıklama Makinesi: kamış orgu ve dişli, ezgi son mektubu bulamaz")
def _():
    tr = Track(112)
    for beat, length, note in BROKEN:
        tr.add(beat, harmonium(note, length * tr.beat * .88, 1.0), .15, -.12, .6)
        tr.add(beat, harmonium(note - 12, length * tr.beat * .88, .8), .08, .2, .5)
        if length >= 3:  # Uzun notada harf çarkı harfini arar.
            for k in range(6):
                tr.add(beat + 1 + k / 6, tooth(1500 + 90 * k), .06, .5, .5)
    for bar, chord in enumerate(CHORDS[:-1]):
        for k, note in enumerate(chord):
            tr.add(bar * 4, harmonium(note + (12 if note < 50 else 0), 3.6 * tr.beat, .7, .25, .5), .030, (k - 1) * .5, .6)
        for k in range(16):  # Bant: on altılıkta kesilmeden yürür, dördüncü diş ağırdır.
            tr.add(bar * 4 + k * .25, tooth(1050 if k % 4 == 0 else (1700 if k % 2 else 1350), 1.4), .085 * (1.5 if k % 4 == 0 else .8), .45 if k % 2 else -.45, .3)
        for b in np.arange(0, 4, .5):
            tr.add(bar * 4 + b, strings(root(chord) + (12 if b % 1 else 0), .10, .008, .10, 1.4, 3, 0), .19 * (1.2 if b % 2 == 0 else .85), -.2, .25)
        for b, g in ((0, 1), (1.5, .55), (2, .85), (3.5, .6)):
            tr.add(bar * 4 + b, drum(1.05, .5), .24 * g, 0, .3)
        tr.add(bar * 4 + 3, stamp(), .30, .15, .4)  # Her ölçünün sonunda damga.
        if bar % 4 == 3:  # Satır sonu: tek çan.
            tr.add(bar * 4 + 2, bell(hz(81), 1.8, 1.6, .5), .07, .55, .9)
    tr.add(60, stamp(1.3), .5, 0, .9)  # Son ölçü: damga boşluğa iner, ezginin sesi gelmez; bant boş yürür.
    for k in range(16):
        tr.add(60 + k * .25, tooth(1050 if k % 4 == 0 else (1700 if k % 2 else 1350), 1.4), .11 * (1.5 if k % 4 == 0 else .9), .45 if k % 2 else -.45, .4)
    for note in (50, 57):  # Körüğün son soluğu; notası yok, yalnız beşlisi.
        tr.add(60, harmonium(note, 4 * tr.beat, .6, .4, .3), .06, 0, .7)
    return tr.master(2.2, 3000, -20)


@song("MUS_031", "Ayıklama Makinesi 3. evre katmanı: iki bant ters yönde, çanlar")
def _():
    tr = Track(112)
    for bar, chord in enumerate(CHORDS[:-1]):
        up = [chord[0], chord[1], chord[2], chord[0] + 12]
        for k in range(16):  # Komşu şeritler ters yürür: biri çıkarken öbürü iner.
            tr.add(bar * 4 + k * .25, harmonium(up[k % 4] + 12, .07, 1.2, .006, .05), .085 * (1.3 if k % 4 == 0 else .8), .6, .3)
            tr.add(bar * 4 + k * .25, lute(up[3 - k % 4] + 12, .45, .25), .085 * (1.3 if k % 4 == 0 else .8), -.6, .3)
        for b in (0, 1, 2, 3):
            tr.add(bar * 4 + b, stamp(.8), .20 * (1.2 if b % 2 == 0 else .9), .1, .35)
        for b in (.75, 1.75, 2.75, 3.25, 3.5, 3.75):
            tr.add(bar * 4 + b, hit("demir", .7, 1.0, .2, .3), .045, -.3, .4)
    for beat, length, note in BROKEN:
        tr.add(beat, choir(note + 12, length * tr.beat * .9, "ı", .06, .4, 5), .10, .1, .9)
        if length >= 2:
            tr.add(beat, bell(hz(note), 1.8, 1.5, .5), .09, -.35, .8)
    for k in range(16):  # Son ölçü: iki bant boş döner, aynı iki notada.
        tr.add(60 + k * .25, harmonium((62, 69)[k % 2], .07, 1.2, .006, .05), .10, .6, .4)
        tr.add(60 + k * .25, lute((69, 62)[k % 2], .45, .25), .10, -.6, .4)
    return tr.master(2.0, 3200, -22)


def whistle(m, sec):
    """Baca ıslığı: kamıştan geniş, çok soluklu; perdeye alttan kayar."""
    sec += .25
    t = T(sec)
    f = hz(m) * (1 - .05 * np.exp(-t / .07)) * (1 + .007 * np.sin(TAU * 4.6 * t) * np.clip(t - .2, 0, 1))
    ph = TAU * np.cumsum(f) / SR
    air = shape(white(sec)[:len(t)], lambda q: np.exp(-(np.log(q / hz(m)) / .05) ** 2) + .5 * np.exp(-(np.log(q / hz(m) / 2) / .05) ** 2) + .3 * np.exp(-(np.log(q / hz(m) / 3) / .05) ** 2))
    return (np.sin(ph) + .35 * np.sin(2 * ph) + .2 * np.sin(3 * ph) + 2.6 * air) * rise(len(t), .09, .25)


def floor(size=1.0):
    """Döşemeye vuran ayak: tahta davul."""
    return drive(thud(135 / size, 58 / size, .06, .5, 2.4, .6) + .9 * hit("tahta", 1.7 * size, .9, .5), 1.2)


@song("MUS_032", "Adressiz Ev: tel ve baca ıslığı, ezgi eşikte kalır")
def _():
    tr = Track(112)
    bed(tr, .035, .08, .4)
    for beat, length, note in BROKEN:
        tr.add(beat, whistle(note, length * tr.beat * .85), .085, -.2, .8)
        tr.add(beat, lute(note, 1.6, .3), .22, .15, .5)
        tr.add(beat, strings(note - 12, length * tr.beat * .9, .07, .35, 1.1, 3), .10, .3, .5)
    for bar, chord in enumerate(CHORDS[:-1]):
        for k, step in enumerate((0, 2, 1, 2, 0, 2, 1, 2)):  # Sofra türküsünün eşliği.
            tr.add(bar * 4 + k * .5, lute(chord[step] + (0 if k % 4 == 0 else 12), 1.1, .45), .13 if k % 4 == 0 else .08, .45 - .15 * step, .35)
        for b, g, z in ((0, 1, 1.15), (1, .5, .8), (1.5, .6, .9), (2, .9, 1.1), (3, .5, .8), (3.5, .7, .9)):  # Dört kazık yürür.
            tr.add(bar * 4 + b, floor(z), .30 * g, -.3 if b % 2 else .1, .35)
        for b in (.5, 2.5):
            tr.add(bar * 4 + b, tile(.45), .06, .5, .4)
        if bar % 4 == 1:
            tr.add(bar * 4 + 2, s.creak(1.3, 210, 380, "tahta", (14, 30)), .055, -.55, .7)
    tr.add(60, floor(1.4), .5, 0, .9)
    tr.add(61, doorbell(1.7, 880, 7, .08), .07, .3, .9)  # Son ölçü: zil çalar, kimse açmaz.
    for k in range(8):
        tr.add(60 + k * .5, lute((50, 57, 62, 57)[k % 4], 1.1, .45), .13, .3, .4)
    for b, z in ((1.5, .9), (2, 1.1), (3, .8), (3.5, .9)):
        tr.add(60 + b, floor(z), .16, -.2, .4)
    return tr.master(2.0, 2900, -20)


@song("MUS_033", "Adressiz Ev 3. evre katmanı: taşınma günü, dörtnala kazıklar")
def _():
    tr = Track(112)
    for bar, chord in enumerate(CHORDS[:-1]):
        for k in range(12):  # Üçlemeyle dörtnala.
            tr.add(bar * 4 + k / 3, floor(.8 if k % 3 else 1.2), (.24 if k % 3 == 0 else .10), .25 if k % 2 else -.25, .3)
            if k % 3:
                tr.add(bar * 4 + k / 3, strings(chord[(k % 3 + bar) % 3] + 12, .10, .006, .09, 1.6, 3, 0), .15, -.45, .35)
        for note in (root(chord) + 12, chord[2] + (0 if chord[2] > 50 else 12)):
            tr.add(bar * 4, drive(strings(note, 3.3 * tr.beat, .05, .45, 1.5, 4, .4), 1.4), .055, .1, .5)
        for b in (1, 3):
            tr.add(bar * 4 + b, grumble(), .10, .55, .4)
    for beat, length, note in BROKEN:
        for k in range(int(length)):  # Kemençe: ezginin her vuruşu tekrarlanır, telaşlıdır.
            tr.add(beat + k, strings(note + 12, .42 * tr.beat, .012, .12, 1.4, 2, .8), .10, .4, .5)
            tr.add(beat + k + .5, strings(note + 12, .3 * tr.beat, .012, .12, 1.4, 2, .8), .06, .4, .5)
        if length >= 3:
            tr.add(beat, doorbell(1.4, hz(note + 12), 5, .09), .055, -.5, .8)
    for k in range(12):  # Son ölçü: kazıklar durmaz, kemençe susar.
        tr.add(60 + k / 3, floor(.8 if k % 3 else 1.2), .15 if k % 3 == 0 else .08, .25 if k % 2 else -.25, .4)
    return tr.master(1.9, 3200, -22)


def grumble():
    """Raflar zangırdar: tabak ve teneke."""
    return s.grains(.3, 5, s.burstlike(.25), "comlek", (.3, .7), 1.2, 1.5)


if __name__ == "__main__":
    ids = sys.argv[1:] or [f"MUS_{n:03d}" for n in range(30, 34)]
    path = ROOT / "data/id_registry.json"
    reg = json.loads(path.read_text(encoding="utf-8"))
    order = list(reg)
    for k in ids:  # Yeni kimlik kendi türünün yanına girer (uret.py gibi).
        if k not in reg:
            order.insert(max(n for n, v in enumerate(order) if v[:4] == "MUS_" and v < k) + 1, k)
            reg[k] = {"ad": SONG[k][0], "status": "active"}
    path.write_text(json.dumps({k: reg[k] for k in order}, ensure_ascii=False, indent=1), encoding="utf-8")
    uret(ids)
