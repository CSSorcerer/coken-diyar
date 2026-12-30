"""Saatçi: tık, fırlayan ve dönen ibre, kurulan ve boşalan yay, duran ve geri akan zaman, dişli, büyük maşa, teneke serçe, dişinin arasından nefesi, tek temiz nota.
Hepsinin altında aynı saat vardır: tık 1,9 kHz, tak 1,3 kHz. Kendi sesi yoktur; konuşmaz, nefesini tutar."""
from sentez import *
from sesler_dunya import ses


def tik(f=1900, k=1.0):
    """Maşanın tek dişi: kuru vuruş, çok kısa pirinç çınlaması."""
    s = .09
    return mix(s, (0, band(white(.012), 1800, 9000) * decay(.012, .002, .0002), .9 * k), (0, np.sin(TAU * f * T(s)) * decay(s, .009, .0003), .8), (0, np.sin(TAU * f * 2.71 * T(s)) * decay(s, .005, .0002), .35), (.001, np.sin(TAU * f * .31 * T(s)) * decay(s, .014, .0005), .4))


def geri(x):
    return x[::-1].copy()


@ses("SFX_257", "saatin tıkı: kuru, yakın, iki sesli", 3, -17)
def _():
    f = u(1780, 2020)
    return mix(.4, (0, tik(f), 1), (.004, thud(420, 260, .01, .06, 2, .3), .25), (.17, tik(f * .69, .8), .75))


@ses("SFX_258", "ibre fırlar: ince çelik vızıltısı", 3, -16)
def _():
    s, f = .55, u(2300, 2700)
    spin = .55 + .45 * np.sin(TAU * np.cumsum(np.linspace(46, 30, len(T(s)))) / SR)
    ring = sum(np.sin(TAU * f * r * T(s) + r) * a for r, a in ((1, .6), (1.506, .35), (2.31, .2)))
    return mix(s, (0, whoosh(.3, 900, 5200, .4, .25), .9), (.02, (ring * spin * env(s, (0, 0), (.06, 1), (1, 0), bend=2.0))[:len(T(s - .02))], .22), (0, hit("demir", .3, .7, .2, .9), .3), (0, tik(1900), .5))


@ses("SFX_259", "ibre ele döner, kabzaya oturur", 2, -18)
def _():
    return mix(.42, (0, whoosh(.16, 4200, 1300, .4, .75), .6), (.13, hit("deri", .8, .8, .15), .7), (.135, hit("demir", .32, .8, .3, 1.0), .5), (.2, tik(1400), .35))


@ses("SFX_260", "zemberek kurulur: cırcır ve gerilen yay", 3, -17)
def _():
    n, parts = 7, []
    for k in range(n):
        parts.append((.055 * k + u(0, .008), tik(1500 + 130 * k, 1.1), .55 + .06 * k))
    s = .62
    strain = sum(np.sin(TAU * np.cumsum(np.linspace(a, a * 1.55, len(T(s)))) / SR) * g for a, g in ((190, .5), (287, .3), (411, .2))) * env(s, (0, 0), (.6, .7), (.75, 1), (1, 0))
    return mix(s, *parts, (0, strain, .16), (0, scrape(.42, 1400, 5200, 46), .22))


@ses("SFX_261", "yay boşalır: uzun, çınlayan bir kırbaç", 2, -12)
def _():
    s = 1.5
    f = u(150, 172)
    t = T(s)
    boing = sum(np.sin(TAU * np.cumsum(f * r * (1 + .5 * np.exp(-t * 9)) + 9 * r * np.sin(TAU * 13 * t) * np.exp(-t * 4)) / SR) * a for r, a in ((1, .7), (2.76, .45), (5.4, .25), (8.93, .12))) * decay(s, .34, .001)
    return mix(s, (0, thud(170, 52, .05, .4, 2.6, .9), 1), (0, whoosh(.32, 5200, 700, .5, .2), .9), (.005, boing, .5), (.02, grains(.7, 14, burstlike(.3), "demir", (.05, .16), ring=.9), .35))



@ses("SFX_262", "zaman durur: çan içe çekilir, ses sağırlaşır", 1, -13)
def _():
    pull = geri(bell(392, 1.1, 1.0, .6)) * env(1.1, (0, 0), (.4, .25), (1, 1))
    hum = sum(np.sin(TAU * k * T(1.6)) * g for k, g in ((49, .8), (73.6, .4), (98.3, .3))) * env(1.6, (0, 0), (.05, 1), (.5, .5), (1, 0))
    return mix(2.2, (0, pull, .8), (0, geri(band(white(.6), 300, 5000) * decay(.6, .14, .001)), .4), (.6, geri(band(white(.5), 600, 7000) * decay(.5, .1, .001)), .35), (1.1, tik(1500, 1.4), 1), (1.1, thud(120, 38, .09, .5, 2.8, .4), .9), (1.12, band(hum, 30, 260), .5))


@ses("SFX_263", "zaman geri sarar: ters tıklar, ters nefes", 2, -15)
def _():
    top, gap = u(1550, 2300), u(.074, .096)
    parts = [(.02 + gap * k, geri(tik(top - 90 * k, 1.0)), .5 + .06 * k) for k in range(8)]
    s = .85
    sweep = geri(whoosh(s, u(380, 700), u(3000, 5600), .6, u(.14, .3)))
    wob = sum(np.sin(TAU * np.cumsum(np.linspace(a * 1.8, a, len(T(s)))) / SR) * .4 for a in (330, 494, 659)) * env(s, (0, 0), (.85, 1), (1, 0))
    return mix(1.1, (0, sweep, .6), (0, wob, .16), *parts, (.8, tik(1300, 1.3), .9), (.8, bell(784, .3, 1.4, .3), .2))


@ses("SFX_264", "dişli çarpar ve seker", 3, -16)
def _():
    f = u(.24, .34)
    return mix(.6, (0, hit("demir", f, 1.1, .4, 1.1), .9), (.0, tik(u(1500, 2100), 1.2), .5), (.09, bounce(.45, "demir", f * .8, .09, .6, .5), .35))


@ses("SFX_265", "büyük maşa: tok bir TAK, ardında dev çarkın kayışı", 2, -12)
def _():
    return mix(1.6, (0, thud(150, 44, .09, .7, 2.8, .8), 1), (0, hit("demir", 2.2, 1.3, 1.2, .9), .6), (.0, hit("tahta", 1.8, 1.1, .4, .4), .5), (.03, bell(131, 1.4, .8, .5), .3), (.16, scrape(.35, 260, 2400, 34), .3), (.46, hit("demir", 1.2, .7, .5, .6), .3))


@ses("SFX_266", "teneke serçe: iki cik, bir gıcırtı", 3, -19)
def _():
    def cik(f, d):
        t = T(d)
        w = np.sin(TAU * np.cumsum(f * (1 + .28 * np.sin(np.pi * t / d)) + 180 * np.sin(TAU * 62 * t)) / SR)
        return (w + .3 * np.sign(w)) * env(d, (0, 0), (.15, 1), (.6, .8), (1, 0))
    f = u(3300, 3900)
    return mix(.6, (0, cik(f, .07), .7), (.11, cik(f * 1.18, .09), .8), (.0, tik(2300), .3), (.2, creak(.22, u(620, 760), u(820, 960), "demir"), .22), (.24, tik(2100), .25))


@ses("SFX_267", "Saatçi yaralanır: dişlerinin arasından kısa bir nefes", 3, -16)
def _():
    s, f = u(.24, .32), u(138, 160)
    return mix(.5, (0, throat(s, [(0, f * 1.1), (.3, f * 1.2), (1, f * .8)], [(0, "e"), (.5, "a"), (1, "u")], .7, .25, tract=1.0, jitter=.04, harsh=1.1), 1), (0, band(white(s), 2600, 8000) * env(s, (0, .3), (.2, 1), (1, 0)), .3), (0, hit("deri", .9, .8), .3), (.05, tik(1700), .25), (.13, tik(1200), .2))


@ses("SFX_268", "tek temiz nota: masa çanı", 2, -16)
def _():
    return mix(2.0, (0, bell(1046.5, 1.9, 1.3, .8), .8), (0, bell(2093, 1.0, 1.6, .3), .18), (0, tik(1900), .35))
