"""Son Posta Müdürü'nün sesleri (GDD 17): kısık memur sesi, damga, kâğıt gibi katlanan adam, kopan kollar, geriye işleyen tik, kırılan cam, tek vuruş."""
from sentez import *
from sesler_dunya import ses


def voice(s, a, mouth, loud, breath=.45):
    say = throat(s, [(0, a), (.3, a * 1.12), (.7, a * .96), (1, a * .78)], mouth, breath, .35, .2, 1.25, .02, 1.5, loud)
    return mix(s + .25, (0, say, 1), (.02, conv(say, modes(.35, [240, 410, 690], [.5, .35, .2], [.10, .08, .05]), .8, 0), .22))


@ses("SFX_237", "Müdür konuşur: kısık, kâğıt hışırtılı", 3, -17)
def _():
    s = u(.75, .95)
    loud = env(s, (0, 0), (.1, 1), (.4, .55), (.55, .95), (1, 0))
    return mix(s + .3, (0, voice(s, u(104, 118), [(0, "a"), (.35, "e"), (.65, "ı"), (1, "u")], loud), 1), (.05, cloth(s, 1.4, 4), .10))


@ses("SFX_238", "Müdür yaralanır: soluğunu tutar", 3, -19)
def _():
    s = u(.28, .36)
    return mix(s + .15, (0, voice(s, u(122, 140), [(0, "ı"), (1, "a")], env(s, (0, 0), (.1, 1), (1, 0)), .6), 1), (.03, grains(.25, 5, burstlike(.3), "tahta", (.2, .4)), .15))


@ses("SFX_239", "deste açılır, dokuz zarf fırlar", 2, -16)
def _():
    parts = [(.02 + n * .028, whoosh(.22, 900 + n * 120, 2600, .7, .3), .35) for n in range(9)]
    return mix(.75, *parts, (0, cloth(.5, 2.2, 14), .6), (.1, band(white(.4), 1800, 7000) * decay(.4, .08, .004), .3))


@ses("SFX_240", "damga iner: ıslak mürekkep, tahta sap, çatlayan cam", 2, -11)
def _():
    return mix(1.0, (0, thud(130, 42, .08, .5, 2.8, .6), 1.1), (0, hit("tahta", 2.0, 1.0), .6), (.015, band(white(.12), 300, 1600) * decay(.12, .03, .002), .5), (.03, cracks(.45, 34, 1200, 9000, burstlike(.25), 1.2), .6), (.1, grains(.7, 12, burstlike(.3), "cam", (.3, .8)), .35))


@ses("SFX_241", "Müdür katlanır: mektup gibi, bir anda", 2, -17)
def _():
    fold = [(n * .055, band(white(.09), 1200 + n * 500, 8000) * decay(.09, .02, .002), .6 - n * .06) for n in range(5)]
    return mix(.8, *fold, (.24, whoosh(.4, 2400, 500, .6, .3), .5), (.42, thud(170, 80, .04, .2, 2, .3), .5), (.42, cloth(.3, 1.6, 6), .4))


@ses("SFX_242", "kadranın kolu yatağından kopar", 1, -13)
def _():
    return mix(1.9, (0, creak(.9, 90, 210, "demir", (14, 34)), .7), (.55, hit("demir", 3.0, 1.2, ring=1.3), .8), (.55, thud(100, 38, .1, .7, 2.8, .6), .9), (.6, modes(1.3, [196, 293, 521, 887, 1330], [.6, .5, .35, .25, .15], [.7, .5, .35, .25, .16]), .35), (.6, cracks(.6, 30, 900, 8000, burstlike(.25), 1.2), .4))


@ses("SFX_243", "kol döner: demir uğultu, geçen rüzgâr", 2, -18)
def _():
    s = u(1.15, 1.5)
    k = u(.86, 1.16)
    hum = sum(np.sin(TAU * f * k * T(s) + 2 * np.sin(TAU * u(1.1, 2.1) * T(s))) * g for f, g in ((72, .5), (108, .35), (217, .15)))
    return mix(s, (0, whoosh(s, u(150, 230), u(560, 1000), .8, u(.38, .6)), .9), (0, hum * env(s, (0, 0), (.45, 1), (1, 0)), .35), (.3, grains(.7, 10, even, "demir", (.2, .5)), .15))


@ses("SFX_244", "zaman durur: bütün sesler çekilir, tik geriye işler", 1, -13)
def _():
    s = 2.2
    tik = lambda: modes(.09, [2700, 4100, 5900], [1, .5, .25], [.014, .009, .006], .0002)
    suck = band(white(1.1), 200, 5000, 1.1) * env(1.1, (0, 0), (.85, 1), (1, 0), bend=2)
    parts = [(1.02 + n * .28, tik()[::-1], .55 - n * .1) for n in range(4)]
    return mix(s, (0, suck, .5), (.2, bell(196, .85, 1.0, .6)[::-1], .5), (1.0, thud(70, 30, .15, .8, 2.4, .2), .8), *parts)


@ses("SFX_245", "zaman akar: asılı mektuplar birden iner", 1, -12, bas=-34)
def _():
    parts = [(.05 + u(0, .35), mix(.3, (0, thud(u(120, 180), 60, .03, .16, 2.2, .4), .7), (0, cracks(.2, 10, 1500, 9000, burstlike(.2), 1.2), .4)), u(.4, .8)) for _ in range(16)]
    return mix(1.4, (0, whoosh(.4, 400, 2600, .8, .7), .6), *parts, (.2, band(white(1.0), 120, 900) * decay(1.0, .25, .01), .3))


@ses("SFX_246", "geri sarar: kurulan yay, tersinden adımlar", 1, -15, bas=-34)
def _():
    s = 1.4
    winds = [(.04 + 1.15 * (n / 22) ** .8, hit("demir", .5, 1.1, .06, .4)[::-1], .4) for n in range(22)]
    t = T(s)
    return mix(s, *winds, (0, np.sin(TAU * np.cumsum(180 + 520 * (t / s) ** 2) / SR) * env(s, (0, 0), (.8, .6), (1, 0)), .18), (.0, band(white(s), 700, 3600) * env(s, (0, 0), (.85, 1), (1, 0), bend=2), .3))


@ses("SFX_247", "bir saat dilimi düşer: mine kırılır, pirinç kopar", 3, -15)
def _():
    return mix(1.3, (0, cracks(.6, 44, 700, 8000, burstlike(.3), 1.2), .9), (.03, hit("cam", 1.6, 1.0), .5), (.05, thud(110, 44, .08, .5, 2.6, .5), .8), (.2, grains(1.0, 16, burstlike(.4), "cam", (.3, .9)), .5), (.12, hit("demir", 1.8, .8, ring=.9), .3))


@ses("SFX_248", "kadran kırılır: cam göbekten kıyıya yarılır", 1, -10)
def _():
    return mix(2.8, (0, hit("cam", 3.0, 1.3), .7), (0, thud(90, 28, .2, 1.4, 3, .7), 1.1), (.05, cracks(2.0, 170, 500, 9000, burstlike(.4), 1.2), 1.0), (.5, grains(2.1, 48, burstlike(.5), "cam", (.4, 1.4)), .6), (.3, modes(2.2, [147, 220, 349, 587], [.5, .4, .3, .2], [.9, .7, .5, .3]), .3))


@ses("SFX_249", "diz çöker: düşen yelkovan, eteğin hışırtısı, uzun soluk", 1, -14)
def _():
    s = 2.6
    sigh = throat(1.3, [(0, 128), (.4, 118), (1, 84)], [(0, "a"), (.6, "ı"), (1, "u")], .8, .15, 0, 1.2, .02, 1.2, env(1.3, (0, 0), (.2, 1), (1, 0)))
    return mix(s, (0, cloth(.7, 1.1, 5), .5), (.35, thud(120, 60, .06, .35, 2.2, .4), .7), (1.0, bounce(1.1, "demir", 1.6, .22, .62, .6), .6), (.9, sigh, .5))


@ses("SFX_250", "Büyük Saat vurur: yıllar sonra ilk kez", 1, -9, telefon=6)
def _():
    s = 5.5
    return far(mix(s, (0, bell(65.4, 5.4, 1.4, 1.0), 1.0), (0, bell(130.8, 4.0, 1.0, .5), .4), (0, thud(70, 30, .2, 1.2, 2.6, .3), .7), (.05, modes(4.5, [98, 155, 233, 392], [.4, .3, .2, .1], [2.0, 1.5, 1.0, .6]), .4)), 3000, 3.0, .45)
