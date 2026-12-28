"""Tavuk Büyücüsü ve sürüsü: gıdaklama, ötüş, civciv, yumurta, kanat, küçük güneş, göç. Ötüş dört bölümdür: kuk-ku-ri-kuuu; sonu eğik iner (yaşlı ses)."""
from sentez import *
from sesler_dunya import ses

A, I, O, U = "a", "ı", "o", "u"


def buk(f=430, s=.11, harsh=.45, loud=1.0):
    """Tek gıdak: perde hızla düşer, gırtlak kapanır."""
    return loud * throat(s, [(0, f * 1.25), (.25, f * 1.4), (1, f * .72)], [(0, U), (.3, A), (1, U)], .3, harsh, .1, .55, .03, 2.0, env(s, (0, 0), (.08, 1), (.5, .7), (1, 0)))


def crow(f, sec, tract, rough=.45, sub=.1):
    """Kuk-ku-ri-kuuu."""
    k = sec / 1.35
    part = lambda s, a, b, c, m, l: throat(s * k, [(0, a * f), (.25, b * f), (1, c * f)], m, .3, rough, sub, tract, .02, 2.2, env(s * k, (0, 0), (.08, 1), (.7, .85), (1, 0))) * l
    return mix(sec + .1, (0, part(.16, .8, 1.0, .85, [(0, U), (1, A)], .8), 1), (.19 * k, part(.14, .9, 1.12, .95, [(0, U), (1, A)], .85), 1), (.36 * k, part(.26, 1.2, 1.62, 1.5, [(0, I), (.5, A), (1, I)], 1.0), 1),
               (.66 * k, part(.68, 1.45, 1.38, .82, [(0, A), (.5, O), (1, U)], 1.0), 1))


def peep(f=2900, s=.075, up=1.25):
    t = T(s)
    f_ = f * (1 + (up - 1) * np.sin(np.pi * np.minimum(t / s, 1)))
    ph = TAU * np.cumsum(f_) / SR
    return (np.sin(ph) + .28 * np.sin(2 * ph) + .08 * np.sin(3 * ph)) * env(s, (0, 0), (.2, 1), (.6, .8), (1, 0))


def flap(s=.12, low=1.0):
    return mix(s + .05, (0, band(white(s), 140 * low, 1100 * low, 1.2) * env(s, (0, 0), (.25, 1), (1, 0), bend=1.6), 1), (.02, cloth(s, 1.4, 1), .5), (0, band(white(s), 2500, 8000) * env(s, (0, 0), (.2, 1), (1, 0), bend=2) , .10))


@ses("SFX_156", "Tavuk gıdaklar (atış, hazırlık)", 4, -19)
def _():
    a = u(390, 470)
    return mix(.34, (0, buk(a, u(.08, .11)), .8), (u(.12, .15), buk(a * u(1.05, 1.25), u(.09, .13), .5), 1))


@ses("SFX_157", "Ötüş: güneşi çağırır", 1, -13)
def _():
    x = crow(560, 1.35, .56)
    return mix(2.0, (0, conv(x, echo_ir(1.2, 2600), .35, 1.0), 1), (0, flap(.2), .25))


@ses("SFX_158", "civciv", 5, -23)
def _():
    n, at, out = int(u(1, 3.9)), 0, []
    for k in range(n):
        out.append((at, peep(u(2600, 3400), u(.05, .09), u(1.1, 1.35)), u(.6, 1))); at += u(.08, .13)
    return mix(at + .12, *out)


@ses("SFX_159", "yumurta çatlar, civciv çıkar", 2, -19)
def _():
    return mix(.62, (0, cracks(.22, 26, 1800, 9000, burstlike(.5), 1.2), 1), (0, hit("tas", .28, .9, .2, .25), .5), (.1, hit("cam", .5, .4, .15, .12), .12), (.26, peep(2700, .07), .35), (.37, peep(3100, .09, 1.35), .4))


@ses("SFX_160", "yumurta patlar", 2, -15)
def _():
    splat = band(white(.22), 180, 1700, 1.2) * decay(.22, .05, .003) * (.5 + .5 * slow(.22, 60))
    return mix(.6, (0, thud(170, 70, .03, .2, 2.4, .4), .8), (0, cracks(.2, 40, 1400, 8500, burstlike(.3), 1.1), .9), (0, hit("tas", .35, 1.2, .2, .3), .6), (.015, splat, .9), (.08, grains(.45, 10, burstlike(.35), "tas", (.08, .18)), .35))


@ses("SFX_161", "kanat çırpar", 3, -20)
def _():
    return mix(.5, *[(k * u(.085, .11), flap(u(.08, .12)), 1 - k * .2) for k in range(3)])


@ses("SFX_162", "şafak halkası: ışık kabarır", 1, -14)
def _():
    s = 1.1
    tone = sum(np.sin(TAU * f * T(s) + k) * env(s, (0, 0), (.12, 1), (1, 0), bend=1.6) / (k + 1.6) for k, f in enumerate((294, 440, 587, 880)))
    return mix(s, (0, whoosh(.5, 180, 1500, .8, .3), 1), (0, thud(110, 48, .07, .4, 2.6, .4), .8), (.05, fire(.9, 40, .9) * decay(.9, .3, .02), .7), (0, tone * (.6 + .4 * slow(s, 12)), .09))


@ses("SFX_163", "küçük güneş doğar", 1, -13)
def _():
    s = 2.4
    hum = sum(np.sin(TAU * f * (1 + .02 * T(s) / s) * T(s) + k * 2) / (k + 1.4) for k, f in enumerate((98, 147, 196, 294, 392, 588))) * env(s, (0, 0), (.4, 1), (.7, .8), (1, 0))
    return mix(s, (0, hum * (.75 + .25 * slow(s, 7)), .3), (0, fire(s, 30, 1.0) * env(s, (0, 0), (.4, 1), (1, 0)), .55), (.9, whoosh(.6, 150, 1100, .9, .4), .6), (.95, thud(80, 38, .1, .6, 2.4, .35), .7))


@ses("SFX_164", "Old Redcomb iner ve öter", 1, -12)
def _():
    x = crow(265, 1.7, 1.15, .6, .45)
    return mix(2.6, (.25, conv(x, echo_ir(1.6, 2000), .5, 1.0), 1), (0, flap(.3, .5), .9), (.22, flap(.28, .5), .7), (.02, thud(90, 40, .08, .5, 2.6, .5), .8), (0, fire(1.4, 24, 1.0) * decay(1.4, .5, .05), .35))


@ses("SFX_165", "gaga vurur", 4, -21)
def _():
    return mix(.16, (0, hit("kemik", .55, 1.4, .1, .4), 1), (0, band(white(.03), 1500, 7000) * decay(.03, .006, .0004), .6), (.02, hit("deri", .5, .7), .4))


@ses("SFX_166", "telekler savrulur", 3, -19)
def _():
    return mix(.34, *[(k * .018, whoosh(u(.13, .19), u(900, 1300), u(3400, 5200), .3, .3), .7) for k in range(3)], (0, flap(.1), .6))


@ses("SFX_167", "Tavuk yaralanır", 3, -15)
def _():
    f, s = u(560, 680), u(.24, .32)
    return mix(.5, (0, throat(s, [(0, f), (.2, f * 1.5), (1, f * .7)], [(0, A), (.6, A), (1, O)], .4, .7, .15, .55, .06, 2.6, env(s, (0, 0), (.06, 1), (.5, .7), (1, 0))), 1), (0, thud(170, 66, .04, .2, 2.6, .6), .6), (.03, flap(.14), .6))


@ses("SFX_168", "Tavuk'un son sözü", 1, -15)
def _():
    slowly = throat(1.1, [(0, 430), (.15, 520), (.5, 380), (1, 210)], [(0, A), (.4, O), (1, U)], .5, .5, .1, .62, .05, 1.8, env(1.1, (0, 0), (.06, 1), (.5, .5), (1, 0)))
    return mix(1.7, (0, buk(460, .12, .6), .8), (.2, slowly, 1), (.75, cloth(.7, .8, 2), .7), (.9, thud(110, 52, .05, .3, 2.4, .5), .6))


@ses("SFX_169", "büyük göç geçer", 1, -15)
def _():
    s, out = 3.0, []
    for k in range(26):
        f = u(330, 620); at = .1 + 2.4 * k / 26 + u(-.08, .08); near = np.exp(-((at - 1.4) / .8) ** 2)
        out.append((max(at, 0), throat(.2, [(0, f), (.3, f * 1.18), (1, f * .86)], [(0, A), (1, O)], .35, .4, 0, .62, .03, 1.8, env(.2, (0, 0), (.15, 1), (1, 0))), .25 + .75 * near))
    x = mix(s, *out)
    return mix(3.6, (0, conv(x, echo_ir(1.4, 2200), .7, .7), .8), (0, whoosh(3.0, 220, 900, .9, .48), .8), *[(k * .11, flap(.11, .8), .35 * np.exp(-((k * .11 - 1.4) / .8) ** 2)) for k in range(25)])


@ses("SFX_170", "toprağı eşeler, sonra utanır", 2, -22)
def _():
    return mix(1.5, (.0, scrape(.16, 700, 4200, 70), .8), (.05, grains(.25, 12, burstlike(.4), "toprak", (.1, .3)), .7), (.34, scrape(.18, 700, 4200, 70), .9), (.38, grains(.3, 14, burstlike(.4), "toprak", (.1, .3)), .8), (.95, buk(400, .1, .3), .5), (1.1, cloth(.3, 1.0, 2), .4))
