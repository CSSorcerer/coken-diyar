"""Zorluk (GDD 19): kapanan ve patlayan kırağı halkası, küflü adım, dolan ayna, geri dönen mermi, silkinen ibre, ikiye ayrılan nüsha, yeni denemenin damgası."""
from sentez import *
from sesler_dunya import ses


@ses("SFX_269", "kırağı halkası kapanır: buz gerilir, incelir", 2, -17)
def _():
    s = 1.25
    t = T(s)
    whine = np.sin(TAU * np.cumsum(np.linspace(520, 1450, len(t))) / SR) * slow(s, 9, .4, 1)
    return mix(s, (0, band(white(s), 2400, 9000) * env(s, (0, 0), (.9, 1), (1, .2), bend=1.8), .3), (0, whine * env(s, (0, 0), (.92, 1), (1, 0), bend=2.0), .09), (.1, cracks(1.1, 26, 1800, 8000, burstlike(1.1), .5), .4))


@ses("SFX_270", "kırağı halkası patlar: cam gibi dağılan buz", 2, -13)
def _():
    return mix(1.3, (0, thud(150, 52, .06, .3, 2.6, .8), .9), (0, hit("cam", 1.3, 1.4, .7, .9), .6), (.03, cracks(.4, 36, 1500, 8500, burstlike(.4), .8), .55), (.1, grains(1.0, 34, burstlike(.6), "cam", (.03, .14), ring=.5), .3), (0, band(white(.7), 1200, 7000) * env(.7, (0, 0), (.03, 1), (1, 0), bend=2.4), .3))


@ses("SFX_271", "küfe basılır: ıslak, sönük, kabarcıklı", 3, -20)
def _():
    pops = mix(.7, *[(u(0, .55), np.sin(TAU * np.cumsum(np.linspace(u(160, 260), u(380, 620), len(T(.05)))) / SR) * env(.05, (0, 0), (.25, 1), (1, 0)), u(.2, .6)) for _ in range(9)])
    return mix(.8, (0, band(white(.22), 180, 1700) * env(.22, (0, 0), (.12, 1), (1, 0), bend=1.7), .6), (0, thud(95, 60, .02, .12, 1.8, .8), .4), (.05, pops, .35))


@ses("SFX_272", "ayna dolar: camın kenarında gezen parmak", 1, -18)
def _():
    s = .7
    return mix(1.1, *[(0, np.sin(TAU * f * T(s)) * env(s, (0, 0), (.75, 1), (1, .1), bend=1.6), g) for f, g in ((1175, .16), (1768, .1), (2349, .06))], (.42, bell(1175, .7, 1.8, .3), .22))


@ses("SFX_273", "mermi göndericisine döner: çın ve vınlama", 3, -14)
def _():
    f = u(.94, 1.08)
    s = .4
    zip_ = band(white(s), 900, 5200) * env(s, (0, 0), (.1, 1), (1, 0), bend=1.8)
    return mix(.8, (0, hit("cam", .9 * f, 1.2, .6, 1.2), .7), (0, hit("demir", .7 / f, 1.0, .5, .7), .35), (.03, zip_, .4), (0, bell(1568 * f, .5, 1.5, .3), .16))


@ses("SFX_274", "ibre silkinir: iki ters tik", 2, -18)
def _():
    f = u(.95, 1.06)
    return mix(.5, (0, hit("demir", .42 * f, .9, .35, .8), .6), (.11, hit("demir", .36 * f, 1.1, .4, .9), .8), (.11, scrape(.12, 1800, 6500, 140), .3), (.12, bell(932 * f, .3, 1.3, .2), .08))


@ses("SFX_275", "iki nüsha ayrılır: karbon kâğıdı kopar, ses ikiye bölünür", 2, -16)
def _():
    s, f = .8, u(150, 175)
    a = throat(s, [(0, f), (1, f * .8)], [(0, "u"), (.5, "o"), (1, "u")], .8, .2, tract=1.1)
    b = throat(s, [(0, f * 1.02), (1, f * 1.22)], [(0, "u"), (.5, "o"), (1, "u")], .8, .2, tract=.9)
    return mix(1.0, (0, scrape(.34, 1400, 8000, 60), .6), (.05, a, .35), (.13, b, .35), (.3, band(white(.3), 600, 5000) * env(.3, (0, 0), (.1, 1), (1, 0)), .2))


@ses("SFX_276", "yeni deneme damgası: tok basış, ip gerilir, zil uzakta", 1, -13)
def _():
    return mix(1.8, (0, thud(170, 58, .05, .28, 2.8, .9), 1), (0, hit("tahta", .8, 1.4, .5, .4), .6), (.02, hit("deri", 1.1, 1.0), .4), (.26, creak(.35, 210, 320, "tahta"), .22), (.5, bell(294, 1.3, 1.6, .4), .16), (.52, bell(441, 1.1, 1.6, .3), .07))
