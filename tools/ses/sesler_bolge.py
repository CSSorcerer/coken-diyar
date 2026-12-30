"""Bölge mekaniği ve 2.-3. perde tuzaklarının sesleri (GDD 17): spor, şapka, buz, ray, tipi, ayaz. Her tarif her çağrıda başka çeşit verir."""
from sentez import *
from sesler_dunya import SES, ses


def breath(sec, lo, hi, *pts):
    """Solungaçtan geçen hava: dar bantlı, titrek soluk."""
    return band(white(sec), lo, hi, 1.4) * env(sec, *pts) * slow(sec, 22, .55, 1.0)


@ses("SFX_121", "kese şişer: solungaç", 2, -21)
def _():
    d = 1.05
    skin = creak(d, 150, 260, "tahta", (16, 44)) * env(d, (0, .1), (.7, .8), (1, .2))
    return mix(d, (0, breath(d, 420, 1900, (0, 0), (.75, 1), (.95, .5), (1, 0)), 1), (0, skin, .3), (.1, grains(.8, 9, even, "deri", (.1, .25)), .25))


@ses("SFX_122", "puf: kese kusar", 3, -17)
def _():
    d = 1.3
    pop = thud(u(120, 150), 62, .05, .3, 2.0, .6)
    gas = band(white(d), 260, u(2200, 3200), 1.1) * env(d, (0, 0), (.02, 1), (.2, .45), (1, 0), bend=1.5) * slow(d, 17, .6, 1)
    return mix(d, (0, pop, 1), (.005, gas, .95), (.02, cloth(.3, 1.3), .3), (.15, grains(.9, 16, even, "deri", (.05, .16)), .3))


@ses("SFX_123", "spor patlar: boğuk gümleme", 2, -14)
def _():
    d = 1.7
    return mix(d, (0, thud(95, 38, .16, .9, 3.0, .5), 1), (0, fire(1.1, 40, 1.2) * env(1.1, (0, 1), (.25, .6), (1, 0), bend=1.4), .8), (.0, whoosh(.5, 300, 1500, .7, .2), .5), (.12, grains(1.2, 24, even, "deri", (.08, .3)), .3))


@ses("SFX_124", "şapka fırlatır: derin bom", 3, -15)
def _():
    d = 1.1
    f = u(66, 78)
    t = T(.7)
    skin = np.sin(TAU * np.cumsum(f * (1 + .9 * np.exp(-t / .045))) / SR) * decay(.7, .17)  # Gerilmiş zar gibi inen perde.
    return mix(d, (0, drive(skin, 2.2), .28), (0, thud(u(130, 170), u(55, 75), u(.05, .08), .4, 2.4, .9), 1), (0, thud(u(200, 260), 110, .025, .2, 2, .5), .5), (u(.02, .06), whoosh(u(.4, .6), 250, u(1100, 1900), .6, .3), .7), (.1, grains(.8, 10, even, "cam", (.05, .12), ring=.5), .12))


@ses("SFX_125", "mektup fısıldar", 2, -23)
def _():
    d = u(1.5, 1.9)
    parts, at = [], .05
    while at < d - .3:  # Heceler: anlaşılmaz ama dil gibi.
        n = u(.09, .2)
        c = u(900, 2600)
        s_ = band(white(n), c * .75, c * 1.5, 1.6) * env(n, (0, 0), (.25, 1), (1, 0))
        parts.append((at, s_, u(.5, 1)))
        if u(0, 1) < .4:
            parts.append((at + n * .8, band(white(.07), 4200, 7600, 1.2) * env(.07, (0, 0), (.4, 1), (1, 0)), .35))
        at += n + u(.01, .09)
    return conv(mix(d, *parts), echo_ir(.8, 3000), .5)


@ses("SFX_126", "kök fırlar ve kapanır", 2, -16)
def _():
    d = .95
    return mix(d, (0, thud(130, 60, .05, .3, 2.2, .9), .8), (0, cracks(.5, 26, 300, 2600), .7), (.02, creak(.6, 120, 300, "tahta", (30, 80)) * env(.6, (0, 1), (1, 0)), .6), (.16, hit("tahta", 1.4, .8), .7), (.05, grains(.7, 18, even, "toprak", (.2, .6)), .5))


@ses("SFX_127", "buz çatlar", 3, -17)
def _():
    d = 1.1
    t = T(d)
    f = u(1500, 2600)
    zing = np.sin(TAU * np.cumsum(f * (.35 + .65 * np.exp(-t / .06))) / SR) * decay(d, .07)  # Buzda koşan çatlağın inen ıslığı.
    return mix(d, (0, cracks(.35, 22, 900, 7000), .9), (0, zing, .35), (.02, hit("cam", 2.6, .8, ring=.6), .4), (.12, cracks(.7, 9, 500, 4000), .4), (0, thud(210, 90, .03, .2), .35))


@ses("SFX_128", "buz kırılır, su açılır", 2, -14)
def _():
    d = 1.7
    water = band(white(1.4), 180, 2600, 1.0) * env(1.4, (0, 0), (.12, 1), (.4, .5), (1, 0), bend=1.3) * slow(1.4, 26, .3, 1)
    return mix(d, (0, thud(120, 50, .08, .5, 2.6, .5), .9), (0, cracks(.4, 40, 700, 6500), .8), (.02, grains(1.0, 22, even, "cam", (.5, 1.8), ring=.5), .6), (.16, water, .75), (.5, grains(.9, 8, even, "cam", (.3, .8), ring=.4), .25))


@ses("SFX_129", "buzda kayma gıcırtısı", 3, -22)
def _():
    d = u(.55, .75)
    lo, top = u(900, 2600), u(.12, .6)
    parts = [(0, scrape(d, lo, lo * u(2.2, 3.6), u(60, 200)) * env(d, (0, 0), (top, 1), (1, 0)), .8), (u(0, .1), creak(d * u(.5, .9), lo * .5, lo * u(.6, .9), "demir", (50, u(80, 140))), u(.2, .5))]
    return mix(d + .2, *parts, (u(.05, .4), cracks(.15, 5, 900, 5000), u(.1, .4)))


@ses("SFX_130", "ray titrer: uzaktan gelen uğultu", 1, -18)
def _():
    d = 1.5
    hum = band(white(d), 60, 260, 1.6) * env(d, (0, .1), (1, 1), bend=1.4) * slow(d, 9, .5, 1)
    ring_ = sum(np.sin(TAU * f * T(d) + u(0, 6)) * a for f, a in ((412, .5), (1093, .3), (1987, .18))) * env(d, (0, 0), (1, 1), bend=2) * slow(d, 31, .2, 1)
    return mix(d, (0, drive(hum * 3, 1.5), .9), (0, ring_, .16), (.1, grains(1.3, 22, even, "demir", (.15, .4), ring=.4), .35))


@ses("SFX_131", "vagon geçer", 3, -17)
def _():
    d = .5
    return mix(d, (0, drive(band(white(d), 70, 420, 1.3) * 2.5, 1.6) * env(d, (0, .4), (.3, 1), (1, .3)), .8), (u(.02, .06), hit("demir", 1.9, .9, ring=.35), .7), (u(.2, .26), hit("demir", 1.7, .8, ring=.3), .55), (0, scrape(d, 1500, 4200, 70), .25), (.05, grains(.4, 5, even, "tahta", (.4, .8)), .3))


@ses("SFX_132", "tipi: üç perde uğultu", 1, -17)
def _():
    d = 3.4
    out = np.zeros(len(T(d)))
    for lo, a in ((180, 1.0), (430, .6), (900, .3)):
        w = slow(d, 1.6, .75, 1.35)
        t = T(d)
        ph = TAU * np.cumsum(lo * w) / SR
        body = band(white(d), 30, 90, 1.0)
        out += np.sin(ph + body / np.abs(body).max() * 1.6) * band(np.abs(white(d)), .5, 14, 1) * a * .4
    snow = band(white(d), 900, 6500, .9) * slow(d, 5, .25, 1)
    return mix(d, (0, peak(out) * env(d, (0, 0), (.3, 1), (.75, .8), (1, 0)), .6), (0, snow * env(d, (0, 0), (.35, 1), (.7, .7), (1, 0)), .5))


@ses("SFX_133", "durgun an: uzayan tek nota", 1, -22, telefon=6)
def _():
    d = 3.2
    t = T(d)
    n = sum(np.sin(TAU * f * t * (1 + .0006 * np.sin(TAU * .4 * t + k))) * a for k, (f, a) in enumerate(((293.7, 1), (294.6, .8), (587.9, .3), (881.6, .14), (1763, .05))))
    return conv(n * env(d, (0, 0), (.25, 1), (.6, .7), (1, 0), bend=1.2), echo_ir(1.6, 2000), .5)


@ses("SFX_134", "diş takırdar", 1, -25, bas=-34)
def _():
    d = 1.1
    parts, at = [], .02
    while at < .8:
        parts.append((at, hit("kemik", .28, .9, ring=.5), u(.4, 1)))
        at += u(.045, .085)
    return mix(d, *parts, (0, breath(d, 700, 2600, (0, 0), (.3, .6), (1, 0)), .4))


@ses("SFX_135", "derin nefes: ısınır", 1, -24)
def _():
    d = 1.9
    return mix(d, (0, breath(.7, 500, 2400, (0, 0), (.7, 1), (1, 0)), .7), (.75, breath(1.1, 240, 1300, (0, 0), (.15, 1), (1, 0)), 1), (.7, throat(.9, [(0, 128), (1, 92)], [(0, "a"), (1, "o")], .9, .1), .1))
