"""Ek bossların sesleri (GDD 17 "Ek bosslar").
Ayıklama Makinesi: pirinç dişli, kâğıt, tek çan, damga; harf çarkıyla konuşur. Adressiz Ev: gıcırdayan tahta, kiremit, kapı zili, ocak, posta kutusu; bacasıyla konuşur.
Uyarı ile darbe ayrımı: uyarı (`hamle_*`) yükselir, tıkırdar, orta-tiz ve ucu açıktır; darbe tek vuruştur, kalındır, söner."""
from sentez import *
from sesler_dunya import ses


def ratchet(sec, r0, r1, make, g0=.4, g1=1.0):
    """Mandal: hızı r0'dan r1'e giden tıkırtı; `make(p)` 0..1 anındaki tek tıkı verir."""
    parts, at = [], .005
    while at < sec - .02:
        p = at / sec
        parts.append((at, make(p), (g0 + (g1 - g0) * p) * u(.8, 1.1)))
        at += u(.92, 1.08) / (r0 + (r1 - r0) * p)
    return mix(sec, *parts)


def tooth(f, size=1.0):
    """Pirinç diş: küçük, sıcak çınlama ve kuru değme."""
    return mix(.10, (0, modes(.10, [f, f * 2.32, f * 3.9, f * 5.7], [1, .55, .3, .15], [.018 * size, .013, .009, .006], .00012), .8), (0, band(white(.012), 1200, 8000) * decay(.012, .003, .0002), .5))


def brass(sec, f, ring=.5):
    """Pirinç gövde: uyumsuz, sıcak ve uzun."""
    r = [1, 1.52, 2.27, 2.98, 4.11, 5.4]
    return modes(sec, [f * k * u(.985, 1.015) for k in r], [.42, .6, .55, .42, .3, .18], [ring * .8, ring * .8, ring * .55, ring * .4, ring * .25, ring * .15], .0001)


def page(sec=.12, hi=8000):
    return band(white(sec), 1100, hi, 1.2) * decay(sec, sec * .28, .002)


_n = {}


def turn(ad, k):
    """Çeşidin sırası (0, 1, .. k-1): çeşitler rastgele değil, bilerek başkadır."""
    _n[ad] = _n.get(ad, -1) + 1
    return _n[ad] % k


def ding(f, sec=1.6):
    """Makinenin tek çanı: masa çanından büyük, kilise çanından küçük; aynı çan her yerde."""
    return bell(f, sec, 1.1, .8)


def boom(sec, f, tau, dirt=.4):
    return thud(f * 2.6, f, tau, sec, 2.6, dirt)


def rise_noise(sec, f0, f1, width=.45, bend=1.6):
    """Dibi kalkan soluk: tepe frekansı f0'dan f1'e yürür, gücü sona doğru artar."""
    return tv(white(sec), lambda t, f: np.exp(-(np.log(f / (f0 * (f1 / f0) ** np.clip(t / sec, 0, 1))) / width) ** 2), 1024) * env(sec, (0, 0), (.88, 1), (1, 0), bend=bend)


# ================= The Sorting Engine =================
def wheel_voice(sec, f0, mouth, count):
    """Harf çarkı: her hece bir harf bulur (tık), kamış ötmeye başlar, sonra söner. Cümle hep aşağı düşer: üzgündür."""
    say = np.zeros(len(T(sec)))
    parts = []
    for n in range(count):
        a, d = n / count * sec * .86, sec / count * u(.78, .95)
        e = env(d, (0, 0), (.12, 1), (.7, .75), (1, 0))
        v = throat(d, [(0, f0 * (1 - .07 * n)), (1, f0 * (.95 - .07 * n))], [(0, mouth[n % len(mouth)]), (1, mouth[(n + 1) % len(mouth)])], .12, .06, 0, 1.15, .006, 2.2, e)
        t = T(d)
        w = f0 * (1 - .07 * n) * (1 - .05 * t / d) * (1 + .004 * np.sin(TAU * 5 * t))
        reed = sum(np.sin(TAU * h * np.cumsum(w * k) / SR) / h ** .55 for k in (1, 1.007) for h in range(1, 19))  # İki kamış, biraz akortsuz
        at = np.interp(t / d, [0, 1], [VOWEL[mouth[n % len(mouth)]][1], VOWEL[mouth[(n + 1) % len(mouth)]][1]])
        reed = peak(tv(reed, lambda tt, f: np.exp(-(np.log(f / np.interp(tt, t, at)) / .30) ** 2) + .5 * np.exp(-(np.log(f / 2500) / .2) ** 2) + .25 * np.exp(-(np.log(f / 480) / .3) ** 2), 1024)) * e
        parts.append((a, .14 * v + .9 * reed, u(.8, 1)))
        parts.append((max(a - .05, 0), ratchet(.09, 45, 60, lambda p: tooth(u(1500, 1900))), .28))
    say = mix(sec, *parts)
    say = say * (.72 + .28 * np.sign(np.sin(TAU * 29 * T(sec))) * .8)  # Çarkın dişleri sesi böler.
    box = conv(say, modes(.4, [505, 890, 1480, 2150], [.4, .4, .35, .2], [.06, .05, .04, .03]), 1.0, 0)
    return mix(sec + .35, (0, say, .8), (0, box, .4))


@ses("SFX_320", "Makine konuşur: harf çarkı döner, kamış üzgün öter", 3, -16, telefon=6)
def _():
    s = u(1.05, 1.3)
    return mix(s + .5, (0, wheel_voice(s, u(172, 196), ("eaıo", "aeıa", "ıaeo")[turn("soz", 3)], int(u(3, 5.9))), 1), (s * .9, page(.2, 5000), .15), (s * .93, tooth(1250, 2), .25))


@ses("SFX_321", "Makine yaralanır: diş atlar, pirinç inler", 3, -18)
def _():
    s = u(.42, .52)
    f = u(300, 360)
    t = T(s)
    moan = sum(np.sin(TAU * np.cumsum(f * k * (1.12 - .35 * t / s)) / SR) / k for k in (1, 2, 3, 5)) * (.6 + .4 * np.sign(np.sin(TAU * 34 * t)))
    return mix(s + .3, (0, tooth(u(800, 1000), 2.5), .8), (.02, moan * env(s, (0, 0), (.08, 1), (1, 0), bend=1.4), .28), (.04, ratchet(.3, 38, 14, lambda p: tooth(u(1300, 2300)), 1, .3), .6), (.05, grains(.4, 6, burstlike(.3), "sikke", (.6, 1.1)), .15))


@ses("SFX_322", "Makineye vuruş: ceviz dolap, pirinç kapak, içeride mektuplar", 4, -17)
def _():
    return mix(.6, (0, hit("tahta", u(.8, 1.4), 1.3), .45), (0, brass(.5, (400, 520, 640, 760)[turn("govde", 4)], .07), .6), (.0, thud(190, 95, .025, .15, 2, .3), .4), (.0, page(.2), .45), (.06, ratchet(.12, 40, 25, lambda p: tooth(u(1700, 2600)), .8, .2), .3))


@ses("SFX_323", "Makine kayar: palet, makara", 3, -20)
def _():
    s = u(.42, .5)
    return mix(s, (0, ratchet(s, u(20, 24), u(16, 19), lambda p: mix(.1, (0, tooth(u(600, 850), 1.6), 1), (0, hit("tahta", .7, .6), .4)), .9, .5), .8), (0, scrape(s, 300, 1500, 50), .35), (.02, thud(120, 60, .03, .2, 2, .4), .4))


@ses("SFX_324", "Uyarı, yelpaze: tırmık mektupları tarar, hızlanır, fırlatır", 2, -15)
def _():
    comb = ratchet(.68, 14, 46, lambda p: mix(.12, (0, page(.07 + .03 * p, 5000 + 3000 * p), 1), (0, tooth(900 + 900 * p), .35)), .35, 1)
    out = [(.68 + n * .02, whoosh(.24, 900 + n * 160, 3000, .7, .3), .4) for n in range(7)]
    return mix(1.15, (0, comb, .9), (0, rise_noise(.7, 700, 2400), .5), *out, (.68, page(.35), .5))


@ses("SFX_325", "Uyarı, pres: kol mandal mandal kalkar, yay gerilir", 2, -15)
def _():
    s = .88
    t = T(s)
    spring = np.sin(TAU * np.cumsum(260 + 420 * (t / s) ** 1.4) / SR + 1.5 * np.sin(TAU * 41 * t)) * env(s, (0, 0), (.9, 1), (1, 0), bend=1.3)
    return mix(s + .1, (0, ratchet(s, u(9, 11), 26, lambda p: mix(.14, (0, tooth(620 + 620 * p, 2.2), 1), (0, hit("demir", .5, .9, .1, .2), .35)), .55, 1), 1), (0, spring, .16), (.05, creak(s - .1, 380, 620, "demir", (22, 48)), .22))


@ses("SFX_326", "Damga presi iner: ağır pirinç, ıslak mürekkep, sıçrayan kâğıt", 2, -10)
def _():
    return mix(1.3, (0, thud(150, 40, .10, .7, 3, .7), 1.1), (0, hit("tahta", 2.4, 1.2), .7), (0, brass(1.1, u(205, 235), .22), .6), (.012, band(white(.16), 350, 1900) * decay(.16, .035, .001), .7), (.07, page(.4, 6000), .35), (.1, grains(.7, 9, burstlike(.3), "sikke", (.5, 1.1)), .12))


@ses("SFX_327", "Uyarı, ayıklama: mercek döner, gözler sırayla açılır, çan sesleri yürür", 2, -15)
def _():
    s = 1.32
    notes = [587, 698, 880, 1109, 1175, 1397, 1760]  # Ezginin sesleri: yedi şerit, yedi göz.
    if turn("goz", 2):  # Öbür çeşitte mercek salonu ters yönden tarar.
        notes = [1760, 1397, 1175, 880, 1109, 1397, 1760]
    eyes = [(.06 + n * .165, mix(.45, (0, tooth(f * 1.5, 1.4), .6), (0, modes(.45, [f, f * 2.01, f * 3.9], [1, .4, .2], [.13, .07, .04], .0001), .5), (0, hit("tahta", .5, 1), .35)), .65 + .05 * n) for n, f in enumerate(notes)]
    return mix(s + .3, *eyes, (0, creak(s * .8, 520, 760, "demir", (30, 60)), .14), (0, rise_noise(s, 500, 1700, .5), .25), (0, ratchet(s, 16, 30, lambda p: tooth(2300), .3, .6), .25))


@ses("SFX_328", "Baskı bir şeride iner: boydan boya merdane, ezilen kâğıt", 3, -12)
def _():
    k = (.82, 1.0, 1.24)[turn("serit", 3)]
    return mix(1.0, (0, thud(170 * k, 55 * k, .06, .4, 2.8, .7), 1), (0, hit("tahta", 1.8 / k, 1.1), .6), (.02, ratchet(.35 / k, 60 * k, 30, lambda p: hit("tahta", .6, .9, .08), 1, .2), .45), (.01, band(white(.5), 500, 4500) * decay(.5, .10, .002), .5), (0, brass(.7, 330 * k, .12), .3))


@ses("SFX_329", "Uyarı, bant: makaralar kalkar, kayış gerilir", 2, -16)
def _():
    s = 1.05
    t = T(s)
    k = u(.94, 1.06)
    hum = np.zeros(len(t))
    for r, g in ((1, .6), (1.5, .4), (2.01, .4), (3.02, .25), (5.1, .12)):
        hum += g * np.sin(TAU * np.cumsum((130 + 230 * (t / s) ** 1.3) * r * k) / SR)
    return mix(s + .15, (0, drive(hum, 1.5) * env(s, (0, .0), (.1, .4), (.9, 1), (1, 0)), .38), (0, ratchet(s, 8, 40, lambda p: mix(.1, (0, tooth(700 + 500 * p, 1.4), 1), (0, hit("tahta", .5, .8, .08), .5)), .5, 1), .8), (.1, scrape(s - .1, 900, 3600, 90, env(s - .1, (0, 0), (.85, 1), (1, 0))), .25))


@ses("SFX_330", "Bant uyanır: kayış şaklar, zincir akar, mektuplar kayar", 1, -15)
def _():
    s = 2.0
    e = env(s, (0, 1), (.5, .8), (1, 0))
    return mix(s, (0, hit("deri", 1.4, 1.6), .8), (0, thud(150, 70, .04, .3, 2.4, .5), .6), (.05, ratchet(s - .1, 24, 26, lambda p: mix(.12, (0, tooth(u(700, 900), 1.6), .8), (0, hit("tahta", u(.6, .9), .7, .1), .6)), 1, .3), .7), (.05, scrape(s - .1, 700, 4200, 25, e[:len(T(s - .1))]), .5))


@ses("SFX_331", "Bant durur: dönen her şey ağırlaşır, son diş geçmez", 1, -15)
def _():
    s = 1.7
    t = T(s)
    fall = 300 * np.exp(-t / .75)
    hum = sum(g * np.sin(TAU * np.cumsum(fall * r) / SR) for r, g in ((1, .5), (2.01, .5), (3.02, .35), (5.03, .2)))
    parts, at, gap = [], .02, .045
    while at < s - .15:
        parts.append((at, mix(.14, (0, tooth(u(620, 760), 2), 1), (0, hit("tahta", .8, .7, .1), .5)), 1 - .35 * at / s))
        at += gap
        gap *= 1.17
    return mix(s + .4, (0, hum * env(s, (0, 1), (1, 0)), .3), *parts, (s - .1, hit("demir", .9, 1.0, .4, .3), .7), (s - .1, thud(140, 60, .04, .25, 2.2, .4), .6))


@ses("SFX_332", "Makinenin çanı: bir kez çalar, kâğıtlar ayaklanır", 1, -14)
def _():
    return mix(2.6, (0, ding(440, 2.5), .8), (0, tooth(1900, 1.5), .5), (.12, ratchet(.8, 12, 30, lambda p: page(u(.06, .12), 7000), .4, 1), .4), (.2, cloth(.8, 1.8, 7), .25))


@ses("SFX_333", "Uyarı, yutma: hazne kapağı kalkar, salonun havası çekilir", 1, -14)
def _():
    s = 3.1
    lid = mix(1.1, (0, hit("demir", 1.0, 1.0, .5, .4), .6), (.03, creak(1.0, 260, 430, "demir", (18, 44)), .7))
    t = T(s)
    pull = tv(white(s), lambda tt, f: np.exp(-(np.log(f / np.interp(tt, [0, 1.2, 2.7, 3.1], [300, 900, 1250, 500])) / .4) ** 2) + .25 * np.exp(-(np.log(f / 2600) / .5) ** 2), 1024) * np.interp(t, [0, .2, 1.2, 2.6, 3.1], [0, .25, 1, .85, 0]) * (.7 + .3 * np.sin(TAU * 11 * t))
    flap = mix(s, *[(u(.9, 2.7), page(u(.06, .14)), u(.2, .6)) for _ in range(22)])
    return mix(s, (0, lid, 1), (0, pull, .9), (0, flap, .45))


@ses("SFX_334", "Makine sıkışır: dişliler birbirini yer, kapak açık titrer", 1, -13)
def _():
    s = 2.3
    bite = mix(.7, (0, hit("demir", 1.2, 1.3, .5, .4), .8), (0, brass(.6, 280, .16), .6), (.02, creak(.6, 420, 240, "demir", (60, 95)), .8))
    parts, at = [], .62
    while at < 2.1:  # Zorlar, geçemez: çift vuruş, hep aynı dişte.
        parts += [(at, tooth(780, 2.4), .8), (at + .06, tooth(560, 2.6), .6)]
        at += u(.17, .23)
    return mix(s, (0, bite, 1), *parts, (.6, creak(1.6, 300, 420, "demir", (12, 26)), .3), (.5, band(white(1.7), 1500, 6000) * decay(1.7, .7, .05), .10))


@ses("SFX_335", "Sıkışma biter: diş kurtulur, buhar kaçar, kapak çarpar", 1, -14)
def _():
    return mix(1.6, (0, tooth(1100, 3), 1), (.03, ratchet(.5, 14, 48, lambda p: tooth(800 + 700 * p, 1.5), .6, 1), .8), (.1, band(white(.8), 1400, 7500) * env(.8, (0, 0), (.1, 1), (1, 0), bend=1.8), .4), (.62, hit("demir", 1.6, 1.0, .8, .35), .7), (.62, thud(160, 60, .05, .35, 2.6, .5), .9), (.62, brass(.8, 240, .15), .4))


@ses("SFX_336", "Uyarı, halka: yay sonuna dek kurulur, bütün gözler titrer", 1, -15)
def _():
    s = 1.15
    t = T(s)
    whir = np.sin(TAU * np.cumsum(420 + 900 * (t / s) ** 2) / SR) * (.6 + .4 * np.sin(TAU * np.cumsum(14 + 34 * t / s) / SR)) * env(s, (0, 0), (.92, 1), (1, 0), bend=1.6)
    lids = ratchet(s, 18, 62, lambda p: mix(.08, (0, tooth(u(1100, 1500) * (1 + .5 * p)), 1), (0, hit("tahta", .35, 1, .06), .5)), .2, 1)
    return mix(s + .1, (0, whir, .22), (0, lids, .9), (0, rise_noise(s, 450, 2100, .4, 2), .5))


@ses("SFX_337", "Şerit çöker: merdaneler kopar, döşeme boşluğa gider", 1, -11)
def _():
    return mix(3.0, (0, cracks(.7, 50, 500, 6000, burstlike(.35), 1.2), .9), (.08, hit("tahta", 3.0, 1.2), .8), (.15, thud(120, 34, .16, 1.1, 3, .8), 1.1), (.2, grains(2.2, 36, burstlike(.4), "tahta", (.6, 1.8)), .7), (.35, grains(2.2, 20, burstlike(.45), "demir", (.3, .9), ring=.4), .35), (.3, ratchet(1.2, 40, 9, lambda p: tooth(u(500, 1100), 2), 1, .2), .4), (.9, band(white(2.0), 150, 1100) * decay(2.0, .5, .1), .35))


@ses("SFX_338", "Bir göz kapanır: küçük pirinç kapak, içi boş ceviz", 5, -20)
def _():
    k = u(.78, 1.28)
    return mix(.24, (0, hit("tahta", .55 / k, 1.6, .2), .55), (0, page(.05), .8), (.004, brass(.2, u(700, 820) * k, .028), .8), (.004, tooth(u(1250, 1450) * k, 1.0), .5), (u(.03, .05), tooth(u(1500, 2100) * k, .8), .25))


@ses("SFX_339", "Son mektup göze konur: kâğıt kayar, çan ezginin eksik sesini fısıldar", 1, -15)
def _():
    return mix(3.6, (0, scrape(.7, 1100, 5200, 40), .45), (.62, hit("tahta", .7, .5), .5), (.64, page(.2, 4500), .25), (1.0, bell(587, 2.5, 2.6, .15), .5), (1.0, bell(293.7, 2.5, 2.6, 0), .25))


# ================= No Fixed Address =================
def plank(sec, f0, f1, rate=(16, 40)):
    return creak(sec, f0, f1, "tahta", rate)


def chimney(sec, f, loud):
    """Baca: rüzgâr bir borunun içinden geçer; borunun kendi sesleri çınlar."""
    return tv(white(sec), lambda t, q: sum(np.exp(-(np.log(q / (f * k)) / .07) ** 2) * g for k, g in ((1, 1), (2, .9), (3, .7), (5, .4), (7, .2))) + .05 * bp(q, 200, 2500), 2048) * loud


def tile(size=1.0):
    return mix(.3, (0, hit("comlek", size, 1.0), .8), (0, hit("tugla", size * .8, .9), .4))


def doorbell(sec=1.5, f=988, strokes=9, gap=.075):
    """Yaylı kapı zili: teli çekilince titrer, vuruşlar seyrekleşir."""
    parts, at, g = [], 0, 1.0
    for _ in range(strokes):
        parts.append((at, modes(1.0, [f, f * 1.19, f * 2.41, f * 2.62, f * 4.3], [.7, .5, .8, .5, .4], [.28, .26, .2, .14, .08], .00003), g * u(.7, 1)))
        parts.append((at, tooth(f * 2.1), .25 * g))
        at += gap * u(.9, 1.1)
        gap *= 1.09
        g *= .84
    return mix(sec, *parts)


def plates(sec, count, c=.35):
    return grains(sec, count, burstlike(c), "comlek", (.35, .8), 1.2, 2.2)


@ses("SFX_340", "Ev konuşur: baca uğuldar, döşeme kelimeyi gıcırdatır", 3, -14, telefon=5)
def _():
    s = u(1.3, 1.65)
    e = env(s, (0, 0), (.12, 1), (.35, .5), (.55, .95), (.75, .55), (1, 0))
    k = turn("ev", 3)
    f = (56, 62, 69)[k]
    v = throat(s, [(0, f), (.4, f * (1.12, .9, 1.25)[k]), (1, f * .74)], [(0, "uoa"[k]), (.35, "oau"[k]), (.65, "aoo"[k]), (1, "uuı"[k])], .3, .3, .25, 1.35, .02, 2.0, e)
    return mix(s + .4, (0, v, 1), (0, chimney(s, f * 4, e), 1.4), (.05, plank(s * .9, 170, 330, (14, 34)), .32))


@ses("SFX_341", "Ev sersemler: kepenkler çarpar, sofra şangırdar, zil kendi kendine sallanır", 1, -13)
def _():
    s = 2.5
    flaps = [(.05 + n * u(.26, .32), hit("tahta", (.8, 1.3, .65, 1.05, 1.5, .9, .7)[n], 1.5), .6 - .06 * n) for n in range(7)]
    return mix(s, *flaps, (.02, plates(1.8, 20, .4), .7), (.5, doorbell(1.6, 830, 5, .24), .22), (.1, plank(2.0, 150, 290, (8, 18)), .5))


@ses("SFX_342", "Eve vuruş: kaplama tahtası, içeride tabak, camda tıngırtı", 4, -17)
def _():
    return mix(.6, (0, hit("tahta", u(1.2, 1.7), 1.2), 1), (0, thud(170, 80, .03, .16, 2, .3), .5), (.02, cracks(.15, 8, 900, 5000, burstlike(.3)), .4), (.04, plates(.4, 4, .3), .4), (.03, grains(.4, 3, burstlike(.3), "cam", (.4, .7)), .12))


@ses("SFX_343", "Evin adımı: kazık toprağa oturur, kat gıcırdar", 3, -18, telefon=7)
def _():
    return mix(.8, (0, thud(u(105, 125), 48, .05, .35, 2.6, .8), 1), (.01, hit("tahta", 1.9, .7), .5), (.06, plank(.55, u(180, 230), u(260, 340), (20, 38)), .35), (.12, tile(.6), .10), (.03, grains(.3, 8, burstlike(.3), "toprak", (.5, 1)), .2))


@ses("SFX_344", "Uyarı, temel vuruşu: kazık topraktan sökülür, ev geriye yaslanır", 2, -14)
def _():
    s = .9
    return mix(s + .12, (0, band(white(.25), 250, 1600) * decay(.25, .06, .02), .16), (0, plank(s, u(230, 270), u(620, 720), (22, 60)) * env(s, (0, .3), (.9, 1), (1, 0)), 1), (.05, rise_noise(s - .05, 260, 900, .4), .45), (.2, ratchet(.65, 9, 24, lambda p: hit("tahta", .5 - .15 * p, 1), .3, 1), .45), (.3, plates(.55, 5, .6), .25))


@ses("SFX_345", "Kazık iner: dört duvar birden yere vurur", 2, -10)
def _():
    return mix(1.6, (0, thud(125, 33, .13, .9, 3, .9), 1.2), (0, hit("tahta", 3.0, 1.2), .9), (.01, cracks(.3, 26, 500, 4500, burstlike(.25), 1.2), .6), (.05, grains(1.0, 20, burstlike(.3), "toprak", (.6, 1.6)), .5), (.08, plates(1.0, 9, .3), .3), (.12, tile(1.0), .25))


@ses("SFX_346", "Uyarı, ocak nefesi: ev soluğunu içine çeker, korlar canlanır", 1, -14)
def _():
    s = 1.0
    draw = rise_noise(s, 320, 1500, .38, 1.4)
    e = env(s, (0, .1), (.9, 1), (1, 0))
    return mix(s + .08, (0, draw, 1), (0, chimney(s, 225, e), 1.6), (0, ratchet(s, 10, 45, lambda p: cracks(.05, 3, 1200, 7000), .3, 1), 1.2), (0, plank(.6, 240, 480, (18, 44)), .25))


@ses("SFX_347", "Kapıdan ocak boşalır: alev dili, kül", 1, -12)
def _():
    s = 1.7
    e = env(s, (0, 0), (.05, 1), (.6, .8), (1, 0))
    return mix(s, (0, thud(140, 55, .08, .4, 2.6, .9), .7), (0, fire(s, 60, 1.6) * e, 1), (0, band(white(s), 350, 2600, 1.1) * slow(s, 18, .45, 1) * e, .5))


@ses("SFX_348", "Kapı açılır: sürgü, uzun menteşe", 2, -16)
def _():
    s = u(.9, 1.1)
    return mix(s + .2, (0, tooth(u(850, 1000), 2.4), .8), (.05, hit("demir", .6, .8, .25, .3), .35), (.08, creak(s, u(330, 400), u(560, 700), "demir", (16, 40)), .55), (.08, plank(s, 170, 260, (12, 26)), .4))


@ses("SFX_349", "Kapı çarpar: çerçeve titrer, posta kutusu tıkırdar", 2, -13)
def _():
    return mix(1.0, (0, hit("tahta", u(1.7, 2.1), 1.3), 1), (0, thud(180, 65, .05, .3, 2.6, .6), .8), (.01, tooth(900, 2.4), .4), (.12, bounce(.7, "demir", .45, .09, .8, .7), .3), (.05, grains(.5, 4, burstlike(.3), "cam", (.4, .7)), .15))


@ses("SFX_350", "Uyarı, kiremit yağmuru: çatı silkelenir, kiremitler yerinden oynar", 2, -15)
def _():
    s = 1.0
    return mix(s + .15, (0, ratchet(s, 13, 48, lambda p: tile(u(.4, .75)), .25, 1), .8), (0, plank(s, 260, 420, (24, 50)), .4), (0, scrape(s, 900, 4200, 40, env(s, (0, 0), (.9, 1), (1, 0))), .3))


@ses("SFX_351", "Kiremit yere düşer: kırılır, parçaları seker", 4, -14)
def _():
    k = u(.85, 1.2)
    return mix(.8, (0, hit("comlek", 1.2 * k, 1.3), .9), (0, thud(210 * k, 90, .03, .18, 2.4, .5), .7), (.005, cracks(.18, 16, 900, 7000, burstlike(.25), 1.2), .6), (.05, grains(.6, 10, burstlike(.3), "comlek", (.2, .6)), .5))


@ses("SFX_352", "Uyarı, davet: sokak susar, ayaz iner, zilin teli ağır ağır gerilir", 1, -17)
def _():
    s = 2.4
    t = T(s)
    e = env(s, (0, 0), (.25, .5), (.95, 1), (1, 0))
    hum = sum(np.sin(TAU * f * t + 1.2 * np.sin(TAU * u(.4, .9) * t)) * g for f, g in ((293.7, .5), (440, .4), (587.3, .3), (349.2, .3)))  # Uzaktan sıcak bir sofra akoru
    wire = ratchet(s, 5, 17, lambda p: tooth(1500 + 900 * p, .8), .2, 1)
    cold = rise_noise(s, 1500, 5200, .35, 1.2)
    return mix(s, (0, hum * e, .16), (0, wire, .45), (0, cold, .35), (.2, plank(1.9, 210, 330, (8, 20)), .2))


@ses("SFX_353", "Pencere yanar: fitil tutuşur, cam ısınır, tek sıcak nota", 3, -17)
def _():
    n = turn("pencere", 3)
    f = (587.3, 698.5, 880.0)[n]  # Üç pencere, bir akor: hangi sırayla yanarsa yansın uyuşur.
    return mix(1.2, (0, band(white(.22), 900, 6000) * env(.22, (0, 0), (.15, 1), (1, 0), bend=1.6), .6), (.03, fire(.6, 24, .8) * decay(.6, .18, .01), .6), (.07, modes(1.1, [f, f * 1.5, f * 2.0, f * 3.01, f * 4.2], [.6, .5, .55, .35, .2], [.28, .24, .2, .12, .07], .0001), .32), (.06, hit("cam", .6, .5), .10))


@ses("SFX_354", "Kapı zili çalar, ayaz iner: ışığın dışında her şey donar", 1, -11)
def _():
    s = 2.4
    frost = mix(1.6, (0, band(white(1.4), 1800, 9000) * env(1.4, (0, 0), (.04, 1), (1, 0), bend=2.6), .6), (.02, cracks(1.0, 60, 1500, 9000, burstlike(.35), 1.2), .8), (0, hit("cam", 1.7, 1.2), .4))
    return mix(s, (0, doorbell(1.9, 988, 11, .07), .7), (.06, frost, 1.0), (.05, thud(130, 45, .09, .5, 2.6, .5), .8))


@ses("SFX_355", "Uyarı, çağrı: sofra devrilir, sandalyeler ayaklanır", 1, -14)
def _():
    s = 1.35
    legs = ratchet(1.0, 9, 30, lambda p: hit("tahta", u(.3, .5), 1.2), .4, 1)
    return mix(s, (0, scrape(.4, 500, 2600, 45), .5), (.12, plates(1.0, 16, .35), .9), (.15, hit("tahta", 1.0, 1), .5), (.3, legs, .75), (.2, grains(.7, 5, burstlike(.4), "sikke", (.6, 1.0)), .12))


@ses("SFX_356", "Uyarı, taşınma: ev dört ayağını sırayla vurur, hızlanır", 1, -13, telefon=7)
def _():
    parts = []
    for n, at in enumerate((.0, .34, .62, .84)):  # Vuruşlar kısa ve kuru; asıl darbeden incedir.
        parts += [(at, thud(170 + 22 * n, 85 + 10 * n, .022, .16, 2.4, .7), .34 + .05 * n), (at, hit("tahta", 1.1 - .12 * n, 1.2), .7 + .1 * n), (at + .02, tile(.5), .2)]
    return mix(1.2, *parts, (.1, plank(1.0, 250, 560, (26, 60)) * env(1.0, (0, .2), (.95, 1), (1, 0)), .8), (.2, rise_noise(.9, 400, 1500, .4), .5))


@ses("SFX_357", "Ev çite toslar: tahta yarılır, camlar iner, zil bir kez öter", 1, -9)
def _():
    return mix(2.4, (0, thud(140, 36, .14, .9, 3, .9), 1.2), (0, hit("tahta", 2.6, 1.4), .9), (0, cracks(.6, 60, 500, 7000, burstlike(.25), 1.2), .9), (.06, grains(1.4, 26, burstlike(.35), "tahta", (.4, 1.3)), .6), (.1, grains(1.4, 26, burstlike(.35), "cam", (.4, 1.1)), .4), (.2, plates(1.5, 14, .35), .4), (.12, doorbell(1.3, 930, 3, .16), .2))


@ses("SFX_358", "Sokak çöker: kaldırım yarılır, taşlar boşluğa yuvarlanır", 1, -10)
def _():
    return mix(3.4, (0, cracks(.9, 60, 300, 5000, burstlike(.4), 1.2), .8), (.1, thud(100, 30, .22, 1.5, 3, .9), 1.2), (.15, hit("tas", 3.0, 1.2), .7), (.2, grains(2.6, 60, burstlike(.38), "tas", (.6, 2.4)), .9), (.4, grains(2.4, 16, burstlike(.4), "tahta", (.8, 1.8)), .5), (.6, band(white(2.6), 120, 900) * decay(2.6, .7, .15), .5))


@ses("SFX_359", "Kaçak Sandalye: dört ayak tıkırdar, sırtlık gıcırdar", 4, -17)
def _():
    k = u(.88, 1.15)
    steps = [(n * u(.055, .075), hit("tahta", u(.38, .5) / k, 1.2), u(.6, 1)) for n in range(int(u(4, 6)))]
    return mix(.62, *steps, (.05, plank(.42, 420 * k, u(560, 760) * k, (30, 62)), .5), (.02, scrape(.25, 700, 2600, 60), .2))
