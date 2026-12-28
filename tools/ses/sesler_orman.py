"""Orman perdesinin sesleri (GDD 17): mantar, çan, kök, güvercin, kütük, Ödünç Ses, Parşömen Ana. Hepsi kâğıt, spor ve tahtadan."""
from sentez import *
from sesler_dunya import ses


def kagit(sec, count=20, loud=None):
    """Kâğıt hışırtısı: ince yırtık taneleri ve kumaş gibi bir gövde."""
    return mix(sec, (0, band(white(sec), 1800, 9000, 1.2) * slow(sec, 38, .0, 1) * (loud if loud is not None else env(sec, (0, 0), (.2, 1), (1, 0))), .6), (0, cracks(sec, count, 1500, 9000, burstlike(.4), 1.4), .5))


@ses("SFX_136", "mantar puf: spor çıkar", 3, -19)
def _():
    s = u(.34, .46)
    return mix(s, (0, band(white(s), 180, 1400, 1.1) * decay(s, .09, .012), 1), (0, thud(210, 90, .02, .14, 2.2, .5), .6), (.03, band(white(s - .03), 2600, 8000) * env(s - .03, (0, 0), (.15, .6), (1, 0)), .25))


@ses("SFX_137", "küçük mantar: ince, meraklı ses", 2, -22)
def _():
    s = u(.22, .3)
    a = u(410, 480)
    return mix(s + .06, (0, throat(s, [(0, a), (.45, a * 1.5), (1, a * 1.1)], [(0, "u"), (.5, "ı"), (1, "u")], .55, .15, 0, .5, .02, 1.2), .8), (0, band(white(.05), 300, 1500) * decay(.05, .015, .002), .5))


@ses("SFX_138", "yutulan çanın son, gerçek sesi", 1, -14)
def _():
    return mix(2.3, (0, bell(196, 2.2, .9, 1.1), 1), (0, thud(120, 46, .08, .5, 2.6, .6), .7), (.05, grains(.8, 12, burstlike(.3), "demir", (.3, .7)), .2), (.12, kagit(1.2, 26), .22))


@ses("SFX_139", "kök yerden fışkırır", 2, -16)
def _():
    s = .72
    return mix(s, (0, thud(140, 48, .06, .4, 2.8, .8), 1), (0, cracks(.35, 34, 260, 3600, burstlike(.2), 1.2), 1.0), (.02, creak(.42, 160, 320, "tahta", (24, 48)), .4), (.05, grains(.55, 16, burstlike(.3), "toprak", (.3, 1.0)), .6))


@ses("SFX_140", "yitik güvercin: boğuk kur", 2, -22)
def _():
    s = u(.5, .62)
    a = u(255, 290)
    purr = .55 + .45 * np.sin(TAU * 27 * T(s))
    return mix(s + .1, (0, throat(s, [(0, a), (.3, a * 1.25), (1, a * .85)], [(0, "u"), (.5, "o"), (1, "u")], .3, .3, 0, .7, .02, 1.1) * purr, .9), (.05, cloth(.3, 1.4, 5), .3))


@ses("SFX_141", "kütük yuvarlanır: tahta ve çember", 2, -15)
def _():
    s = .95
    turn = [(n * .118 + u(-.01, .01), mix(.24, (0, thud(118, 56, .035, .2, 2.6, .7), 1), (0, hit("tahta", 1.7, .8, ring=1.2), .7), (0, hit("demir", 1.0, .5, .12, .3), .16)), .5 + .06 * n) for n in range(7)]
    return mix(s, *turn, (0, scrape(s, 200, 2200, 34, env(s, (0, .2), (.7, 1), (1, 0))), .35))


@ses("SFX_142", "Ödünç Ses çağırır: tanıdık, ama ağzı yok", 2, -16)
def _():
    s = 1.2
    a = u(205, 235)
    pts = [(0, a), (.25, a * 1.3), (.5, a * 1.12), (1, a * .8)]
    say = lambda k, n: throat(s, [(x, y * k) for x, y in pts], [(0, "e"), (.35, "a"), (.6, "ı"), (1, "m")], n, .1, 0, .85, .012, 1.0, env(s, (0, 0), (.2, 1), (.6, .8), (1, 0)))
    return mix(s + .35, (0, say(1, .35), .6), (.09, say(1.005, .8), .35), (.18, say(.75, .9), .28), (0, band(white(s), 500, 2600) * env(s, (0, 0), (.8, .5), (1, 0)), .12))


@ses("SFX_143", "spor bulutu patlar", 1, -13)
def _():
    return mix(1.0, (0, thud(130, 40, .12, .7, 3, .7), 1.1), (0, band(white(.5), 90, 900, 1) * decay(.5, .12, .004), .9), (.02, fire(.8, 50, 1.0) * decay(.8, .25, .01), .7), (.05, cracks(.5, 22, 800, 8000, burstlike(.3)), .5))


@ses("SFX_144", "Parşömen Ana okur: binlerce sayfanın sesi", 2, -14)
def _():
    s = 1.5
    a = u(92, 104)
    loud = env(s, (0, 0), (.3, 1), (.8, .8), (1, 0))
    low = throat(s, [(0, a), (.4, a * 1.18), (.7, a * .95), (1, a * .8)], [(0, "u"), (.3, "o"), (.6, "a"), (1, "u")], .45, .35, .3, 1.7, .02, 1.8, loud)
    high = throat(s, [(0, a * 3), (.5, a * 3.4), (1, a * 2.6)], [(0, "ı"), (.5, "e"), (1, "ı")], .9, .1, 0, 1.0, .02, 1.0, loud)
    return mix(s + .1, (0, low, .8), (.05, high, .26), (0, kagit(s, 60, loud), .5))


@ses("SFX_145", "sayfalar savrulur", 2, -17)
def _():
    s = u(.45, .55)
    return mix(s, (0, kagit(s, 34), 1), (0, whoosh(s * .8, 700, 3200, .6, .35), .6), (u(.03, .08), cloth(.3, 1.6, 6), .5))


@ses("SFX_146", "bütün sayfalar aynı anda yere iner", 1, -15)
def _():
    return mix(1.0, (0, thud(150, 60, .05, .3, 2.2, .5), .8), (0, kagit(.5, 70, env(.5, (0, 1), (.2, .6), (1, 0))), 1), (.06, grains(.4, 14, burstlike(.25), "deri", (.4, .9)), .5), (.34, hit("deri", 2.2, .8), .7), (.34, thud(110, 60, .05, .3), .6))


@ses("SFX_147", "Parşömen Ana inler: evre değişir", 1, -13)
def _():
    s = 1.9
    loud = env(s, (0, 0), (.15, 1), (.55, .75), (1, 0))
    return mix(s + .1, (0, throat(s, [(0, 120), (.3, 150), (1, 62)], [(0, "a"), (.4, "o"), (1, "u")], .4, .5, .4, 1.9, .03, 2.2, loud), 1), (.03, throat(s, [(0, 243), (.3, 306), (1, 130)], [(0, "e"), (.4, "a"), (1, "o")], .7, .3, 0, 1.4, .04, 1.4, loud), .35), (0, kagit(s, 90, loud), .6), (.1, creak(1.2, 70, 150, "tahta", (14, 30)), .3))
