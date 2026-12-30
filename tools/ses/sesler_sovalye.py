"""Buzdolabı Şövalyesi: ağır kapak, sürgü, uğultu, tutan ve kırılan buz, maşa ile satır, sallanan raflar, konserve, kavanoz, sofra. Konuşmaz; sesi eşyalarının sesidir."""
from sentez import *
from sesler_dunya import ses


def clang(f=1.0, sec=.5, loud=1.0):
    """Emaye üstüne demir: tok gövde, kısa boğuk çınlama."""
    return mix(sec, (0, thud(150 * f, 62 * f, .05, min(sec, .3), 2.4, .5), .9), (0, hit("demir", 1.3 / f, .8, sec, .35), .55), (.004, band(white(.05), 900, 4200) * decay(.05, .012, .0006), .35)) * loud


@ses("SFX_183", "kapak çarpar: emaye, demir, içerideki raflar", 2, -14)
def _():
    return mix(1.0, (0, thud(u(88, 100), 40, .09, .5, 2.8, .6), 1), (.004, clang(.8, .6), .8), (.05, grains(.45, 9, burstlike(.3), "cam", (.12, .3), ring=.4), .22), (.07, grains(.4, 7, burstlike(.3), "demir", (.1, .25), ring=.4), .25), (.02, whoosh(.3, 120, 700, .8, .2), .35))


@ses("SFX_184", "sürgü açılır, içeriden soğuk iner", 2, -18)
def _():
    s = u(.75, .9)
    return mix(1.1, (0, hit("demir", .5, 1.2, .12, .3), .7), (.05, hit("demir", .8, .8, .18, .3), .5), (.07, creak(.28, u(210, 250), u(330, 380)), .22), (.1, band(white(s), 700, 6500) * env(s, (0, 0), (.25, 1), (.6, .55), (1, 0), bend=1.4) * slow(s, 14, .6, 1), .55), (.12, band(white(s), 120, 420) * env(s, (0, 0), (.3, 1), (1, 0)), .5))


@ses("SFX_185", "uğultu: çalışır, titrer, kesilir; bir an sessizlik", 1, -30, telefon=7)
def _():
    s = 2.6
    t = T(s)
    hum = sum(np.sin(TAU * f * t + k) / (k + 1.2) for k, f in enumerate((50.3, 100.6, 150.2, 201, 302)))
    return mix(3.0, (0, hum * env(s, (0, 0), (.06, 1), (.94, 1), (1, 0)) * slow(s, 9, .85, 1), .7), (0, band(white(s), 200, 900) * env(s, (0, 0), (.1, 1), (.94, 1), (1, 0)), .06), (s - .06, hit("demir", 1.1, .5, .25, .3), .25), (s + .06, hit("demir", .8, .4, .2, .3), .14))


@ses("SFX_186", "buz tutar: çıtırdayarak yayılır", 3, -18)
def _():
    s = u(.6, .75)
    return mix(s + .2, (0, cracks(s, 60, 2400, 11000, None, 1.2), .9), (0, grains(s, 16, burstlike(.6), "cam", (.05, .16), ring=.6), .3), (0, whoosh(s, 900, 4200, .5, .3), .3), (.02, scrape(s * .7, 1800, 7000, 90), .15))


@ses("SFX_187", "buz kırılır: tok çatlak, dökülen kıymık", 3, -14)
def _():
    return mix(1.0, (0, thud(190, 80, .03, .2, 2.6, .5), .7), (0, cracks(.16, 34, 1500, 9500, burstlike(.35), 1.0), 1), (0, hit("cam", 1.2, 1.3, .5, .35), .45), (.03, grains(.8, 26, burstlike(.4), "cam", (.06, .3), ring=.5), .5), (.1, grains(.7, 12, burstlike(.5), "tas", (.05, .14)), .2))


@ses("SFX_188", "maşa ya da satır savrulur", 3, -21)
def _():
    s = u(.32, .4)
    return mix(.6, (0, whoosh(s, u(170, 210), u(900, 1200), .8, .55), 1), (.02, scrape(.1, 900, 3800, 60), .12), (s * .5, hit("demir", 1.4, .4, .3, .25), .10))


@ses("SFX_189", "demir ete iner", 3, -17)
def _():
    return mix(.42, (0, thud(u(150, 180), 60, .035, .2, 2.6, .6), 1), (0, hit("deri", 1.1, 1.1), .6), (.002, hit("demir", u(.8, 1.1), 1.0, .22, .3), .4), (.012, band(white(.05), 700, 3000) * decay(.05, .016, .001), .4))


@ses("SFX_190", "tangırtı: bütün raflar sallanır", 1, -14)
def _():
    parts = [(k * .075 + u(0, .02), clang(u(.9, 1.3), .4), .8 - .05 * k) for k in range(7)]
    return mix(1.4, *parts, (0, grains(.9, 34, burstlike(.9), "cam", (.1, .35), ring=.5), .4), (.03, grains(.9, 26, burstlike(.9), "demir", (.08, .3), ring=.5), .4), (.75, bounce(.6, "demir", .3, .12), .3))


@ses("SFX_191", "konserve çarpar ve seker", 3, -18)
def _():
    return mix(.6, (0, hit("demir", u(.45, .6), 1.4, .3, .4), .9), (0, thud(260, 120, .02, .12, 2.2, .4), .7), (.01, band(white(.04), 1200, 5000) * decay(.04, .01, .0008), .4), (.12, bounce(.4, "demir", .32, .11, .6), .3))


@ses("SFX_192", "kavanoz kırılır, içindeki fokurdar", 1, -16)
def _():
    s = 1.3
    bubbles = mix(s, *[(u(.15, 1.1), np.sin(TAU * np.cumsum(np.linspace(u(140, 220), u(320, 520), len(T(.07)))) / SR) * env(.07, (0, 0), (.3, 1), (1, 0)), u(.3, .8)) for _ in range(16)])
    return mix(s, (0, cracks(.1, 24, 1600, 9000, burstlike(.3), 1.0), .8), (0, hit("cam", .9, 1.3, .35, .4), .5), (.02, grains(.4, 14, burstlike(.35), "cam", (.08, .25), ring=.5), .4), (.02, band(white(.25), 150, 1300) * decay(.25, .07, .004), .7), (0, bubbles, .35), (.1, band(white(1.1), 1800, 6500) * env(1.1, (0, 0), (.2, 1), (1, 0)), .07))


@ses("SFX_193", "kapak kalkar, tabak buğulanır: eve gelinmiş", 1, -18)
def _():
    s = 1.6
    chord = sum(np.sin(TAU * f * T(s)) * env(s, (0, 0), (.1 + .06 * k, 1), (1, 0), bend=1.8) / (k + 1.5) for k, f in enumerate((262, 330, 392, 523)))
    return mix(s, (0, hit("demir", .5, .7, .7, 1.0), .35), (.02, scrape(.14, 1200, 5000, 40), .14), (.12, bell(1046, 1.2, .8), .12), (.1, chord, .16), (.15, band(white(1.0), 1500, 5200) * env(1.0, (0, 0), (.3, 1), (1, 0)), .08), (.5, hit("cam", .5, .5, .3, .6), .12))


@ses("SFX_194", "zırh yara alır: göçen emaye, titreyen kapak", 4, -15)
def _():
    return mix(.75, (0, clang(u(.85, 1.15), .5), 1), (.03, creak(.22, u(150, 190), u(110, 140)), .28), (.07, grains(.35, 6, burstlike(.4), "cam", (.08, .22), ring=.4), .2), (.05, band(white(.25), 600, 4000) * decay(.25, .07, .02), .18))
