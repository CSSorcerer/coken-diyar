"""Mezarcı Nine: toprağa giren kürek, düzüyle inen kürek, yarılan yer, inen taş, topraktaki eller, mum, güveler, çay, kendi sesi, cenaze alayı, tuz. Kendi kısık mırıltısıdır; söz söylemez."""
from sentez import *
from sesler_dunya import ses


@ses("SFX_211", "kürek toprağa girer, kesek dökülür", 3, -17)
def _():
    return mix(.8, (0, scrape(u(.12, .16), 700, 4200, 90), .7), (.06, thud(u(130, 160), 60, .03, .2, 2.4, .8), .9), (.08, hit("demir", .9, .4, .25, .3), .16), (.2, grains(.5, 26, burstlike(.5), "tas", (.04, .14), ring=.2), .45), (.18, band(white(.4), 200, 1800) * env(.4, (0, 0), (.2, 1), (1, 0), bend=1.6), .3))


@ses("SFX_212", "küreğin düzü: tok, çınlayan, biraz ayıp", 3, -14)
def _():
    f = u(.92, 1.1)
    return mix(.8, (0, thud(210 * f, 95 * f, .035, .2, 2.4, .5), .9), (0, hit("demir", .85 / f, 1.3, .7, 1.1), .6), (0, hit("tahta", 1.1, 1.0, .25, .4), .3), (.003, band(white(.04), 900, 4500) * decay(.04, .01, .0006), .4))


@ses("SFX_213", "yer yarılır: gümbürtü, kopan kök, kayan toprak", 2, -13)
def _():
    return mix(1.4, (0, thud(90, 34, .16, .8, 3.0, 1.0), 1), (.02, cracks(.5, 40, 300, 3800, burstlike(.5), 1.0), .6), (.04, creak(.4, u(120, 150), u(70, 90), "tahta"), .25), (.1, grains(1.1, 60, burstlike(.6), "tas", (.05, .3), ring=.25), .55), (0, band(white(1.1), 60, 500) * env(1.1, (0, 0), (.08, 1), (1, 0), bend=1.8), .5))


@ses("SFX_214", "mezar taşı iner ve oturur", 1, -12)
def _():
    return mix(1.5, (0, thud(120, 36, .12, .7, 3.0, .7), 1), (0, hit("tas", 2.4, 1.3, .5, .5), .6), (.02, grains(.7, 30, burstlike(.35), "tas", (.06, .3), ring=.4), .45), (.22, hit("tas", 1.8, .6, .4, .3), .3), (.1, bell(196, 1.2, 1.4, .3), .10))


@ses("SFX_215", "eller topraktan çıkar: hışırtı ve fısıltı", 2, -17)
def _():
    s = 1.3
    breath = sum(throat(s, [(0, u(110, 140)), (1, u(90, 110))], [(0, "o"), (.5, "a"), (1, "u")], .95, .1, tract=u(.9, 1.2)) * slow(s, 7, .2, 1) for _ in range(3))
    return mix(s, (0, breath, .3), (0, band(white(.6), 250, 2600) * env(.6, (0, 0), (.3, 1), (1, 0)), .4), (.05, grains(1.0, 40, burstlike(.7), "tas", (.03, .16), ring=.2), .5), (.1, thud(110, 60, .05, .25, 2.2, .9), .4))


@ses("SFX_216", "kibrit çakılır, mum yanar", 1, -18)
def _():
    return mix(1.3, (0, scrape(.13, 2200, 9000, 120), .5), (.1, band(white(.5), 500, 6000) * env(.5, (0, 0), (.08, 1), (.35, .35), (1, 0)), .55), (.2, fire(1.0, 12, .4) * env(1.0, (0, 0), (.2, 1), (1, 0)), .35), (.24, bell(880, .9, 1.4, .4), .08))


@ses("SFX_217", "güveler kanat açar", 2, -20)
def _():
    s = 1.2
    t = T(s)
    beat = .5 + .5 * np.sin(TAU * np.cumsum(27 + 6 * slow(s, 3)) / SR)
    many = band(white(s), 900, 6500) * beat * slow(s, 6, .4, 1) * env(s, (0, 0), (.25, 1), (1, 0))
    return mix(s, (0, many, .8), (.05, band(white(s - .05), 300, 1500) * beat[:len(T(s - .05))] * env(s - .05, (0, 0), (.3, 1), (1, 0)), .4), (.12, bell(1318, 1.0, 1.6, .2), .06), (.3, bell(1760, .8, 1.6, .2), .04))


@ses("SFX_218", "çay dökülür, kaşık bardağa vurur", 1, -19)
def _():
    pour = band(white(.7), 500, 3800) * slow(.7, 18, .4, 1) * env(.7, (0, 0), (.15, 1), (.85, .8), (1, 0))
    drops = mix(.8, *[(u(0, .65), np.sin(TAU * np.cumsum(np.linspace(u(500, 700), u(900, 1300), len(T(.04)))) / SR) * env(.04, (0, 0), (.2, 1), (1, 0)), u(.2, .7)) for _ in range(18)])
    return mix(1.7, (0, pour, .4), (0, drops, .3), (.85, hit("cam", .55, 1.0, .5, 1.1), .5), (1.0, hit("cam", .52, .8, .5, 1.1), .4), (1.17, hit("cam", .57, 1.1, .5, 1.1), .5))


@ses("SFX_219", "Nine yaralanır: kısık bir 'hıh'", 3, -15)
def _():
    s, f = u(.28, .36), u(215, 250)
    return mix(.5, (0, throat(s, [(0, f), (.25, f * 1.12), (1, f * .72)], [(0, "a"), (.4, "e"), (1, "o")], .45, .35, tract=.86, jitter=.05, harsh=1.3), 1), (0, hit("deri", 1.0, .8), .3), (.02, cloth(.25, .8, 3), .25))


@ses("SFX_220", "Nine azarlar: cık cık, sonra uzun bir 'aaa'", 1, -14)
def _():
    click = lambda: mix(.08, (0, band(white(.02), 1200, 6500) * decay(.02, .004, .0003), 1), (.001, np.sin(TAU * u(1300, 1600) * T(.05)) * decay(.05, .008), .5))
    f = 235
    v = throat(.95, [(0, f), (.14, f * 1.3), (.3, f * 1.02), (.45, f * 1.38), (.62, f * 1.05), (.75, f * 1.25), (1, f * .8)], [(0, "a"), (.2, "e"), (.4, "a"), (.6, "o"), (.8, "e"), (1, "a")], .3, .35, tract=.86, jitter=.045, harsh=1.5) * (.35 + .65 * np.abs(np.sin(TAU * 2.6 * T(.95))) ** .5)
    return mix(1.7, (0, click(), .9), (.17, click(), 1), (.36, v, .85))


@ses("SFX_221", "alay: alçak mırıltı ve el çanı", 1, -15)
def _():
    s = 2.6
    hum = sum(throat(s, [(0, k), (.5, k * 1.01), (1, k * .99)], [(0, "u"), (.5, "o"), (1, "u")], .25, .08, tract=1.1, jitter=.01, harsh=1.0) for k in (98, 147, 196, 233))
    return mix(3.0, (0, hum * env(s, (0, 0), (.2, 1), (.7, .8), (1, 0)), .4), (.1, bell(440, 2.4, 1.2, .8), .4), (1.1, bell(440, 1.8, 1.2, .6), .25))


@ses("SFX_222", "tuz serpilir", 1, -21)
def _():
    s = .9
    return mix(s + .1, (0, band(white(s), 3200, 12000) * env(s, (0, 0), (.12, 1), (.7, .7), (1, 0)) * slow(s, 16, .4, 1), .7), (0, grains(s, 70, burstlike(.8), "cam", (.02, .07), ring=.15), .4), (0, whoosh(.5, 400, 1600, .7, .4), .2))
