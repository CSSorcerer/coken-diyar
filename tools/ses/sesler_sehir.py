"""Batık Şehir'in sesleri (GDD 17): asılı dalga, su perdesi, dönen dalga, iade presi, tepedeki deniz. Su hep iki katlıdır: altta gövde, üstte köpük."""
from sentez import *
from sesler_dunya import ses


def foam(s, shape, low=1800, high=11000):
    return band(white(s), low, high) * slow(s, 30, .35, 1) * env(s, *shape)


@ses("SFX_195", "asılı dalga gerilir: damlalar sıklaşır, su inler", 2, -17)
def _():
    s = 1.25
    drops = grains(s, 24, even, "cam", (.15, .5))
    return mix(s, (0, throat(s, [(0, 62), (.6, 74), (1, 96)], [(0, "u"), (1, "o")], .5, .3, .1, 1.8, .03, 2.2, env(s, (0, 0), (.7, 1), (1, .9))), .6), (0, drops[:len(T(s))] * env(s, (0, .2), (1, 1)), .4), (0, foam(s, ((0, 0), (.8, .5), (1, 1))), .16))


@ses("SFX_196", "dalga iner: gövde yere vurur, köpük yayılır", 3, -11)
def _():
    s = u(1.45, 1.9)
    return mix(s, (0, thud(u(88, 125), u(28, 38), .14, u(.6, 1.0), 3.0, .9), 1.2), (0, band(white(s), 90, 900, 1.2) * env(s, (0, 1), (u(.1, .3), .8), (.5, u(.2, .45)), (1, 0)), .8), (.03, foam(s - .05, ((0, .9), (.25, 1), (.6, .35), (1, 0))), .5), (.25, grains(1.3, 30, burstlike(.4), "cam", (.12, .4)), .22))


@ses("SFX_197", "balık çırpınır: ıslak kuyruk taşta", 3, -20)
def _():
    n = 5
    return mix(.75, *[(k * u(.10, .13), band(white(.07), 250, 3600) * decay(.07, .02, .003), u(.5, 1)) for k in range(n)], *[(k * .12, thud(210, 120, .02, .07, 1.5, .3), .5) for k in range(n)], (.1, foam(.5, ((0, .6), (1, 0))), .12))


@ses("SFX_198", "mermi su perdesine saplanır: boğuk şlap", 3, -17)
def _():
    return mix(.6, (0, thud(170, 62, .03, .16, 2.0, .5), .9), (0, band(white(.3), 200, 1500, 1.1) * decay(.3, .07, .004), .6), (.04, foam(.5, ((0, .7), (.4, .3), (1, 0)), 2500), .25), (.08, throat(.2, [(0, 190), (1, 330)], [(0, "u"), (1, "u")], .3, .2, 0, 1.5, .02, 1.2), .25))


@ses("SFX_199", "perde donar: su cama döner", 2, -15)
def _():
    s = .95
    return mix(s, (0, cracks(s, 70, 900, 9500, even, 1.1) * env(s, (0, .3), (.4, 1), (1, .1)), .8), (.05, modes(.85, [u(980, 1080), 1730, 2590, 4100], [.5, .4, .3, .2], [.3, .22, .15, .1]), .3), (0, foam(.4, ((0, .8), (1, 0)), 900, 6000), .3))


@ses("SFX_200", "dönen dalga yükselir: burgaç", 2, -13)
def _():
    s = u(1.35, 1.7)
    t = T(s)
    turn, tight = u(1.6, 3.0), u(1.1, 2.3)
    spin = .55 + .45 * np.sin(TAU * (turn * t + tight * t * t) + u(0, 3))
    loud = env(s, (0, 0), (.55, .8), (.68, 1), (1, 0))
    return mix(s, (0, band(white(s), u(90, 150), u(950, 1900), 1.2) * spin * loud, .9), (0, foam(s, ((0, 0), (.65, 1), (1, 0))) * spin, .35), (s * .57, thud(u(84, 108), 38, .1, .55, 2.6, .8), .8))


@ses("SFX_201", "iade presi iner: demir kafa, mühür mürekkebi", 2, -12)
def _():
    return mix(1.0, (0, creak(.16, 90, 240, "demir", (18, 40)), .3), (.10, thud(130, 40, .06, .5, 3.0, .8), 1.1), (.10, hit("demir", 1.9, .9, ring=.6), .6), (.13, cloth(.2, 1.2, 5), .35), (.2, band(white(.4), 1500, 6000) * decay(.4, .12, .02), .16))


@ses("SFX_202", "tepedeki deniz inler: batık çan ve uzak gövde", 3, -24)
def _():
    s = u(2.7, 3.7)
    a = u(54, 78)
    bend = u(1.12, 1.6)
    hull = throat(s, [(0, a), (u(.25, .5), a * bend), (.7, a * 1.1), (1, a * .8)], [(0, "u"), (.5, "o"), (1, "u")], .4, .25, .1, 1.7, .03, 2.0, env(s, (0, 0), (.3, 1), (.7, .6), (1, 0)))
    bell = modes(2.6, [k * u(.92, 1.10) for k in (218, 437, 661, 1102)], [.6, .3, .2, .08], [1.1, .7, .5, .2])
    return mix(s, (0, hull, .7), (u(.2, 1.3), band(bell, 90, 900), .45), (0, band(white(s), 60, 260, 1.2) * env(s, (0, 0), (.5, .8), (1, 0)), .3))
