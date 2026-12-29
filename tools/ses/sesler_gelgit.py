"""Gelgit Konağı ve 4. perdenin görev sesleri (GDD 16, 17): gemi çanı, kapanan ocak ağzı, durdurulan regülatör, ters dönen kâğıt, uzakta açılan kapı, mırlayan kedi."""
from sentez import *
from sesler_dunya import ses


@ses("SFX_251", "gemi çanı: tuzlanmış pirinç, ipli tokmak iki kez değer", 2, -15)
def _():
    f = u(596, 612)
    return mix(3.0, (0, bell(f, 3.0, .7, 1.2), 1), (u(.15, .19), bell(f * 1.001, 2.2, 1.2, .6), .34), (0, hit("pirinc" if "pirinc" in MATS else "demir", .5, .9, .2, .3), .16), (.05, band(white(1.2), 2500, 7000) * decay(1.2, .3, .01), .02))


@ses("SFX_252", "ocak kapağı kapanır: menteşe, demir, ateşin son nefesi", 2, -13)
def _():
    return mix(1.6, (0, creak(.42, 210, 330, "demir", (22, 48)), .4), (0, fire(.5, 30, 1.0) * env(.5, (0, 1), (.7, .8), (1, .1)), .5), (.40, hit("demir", 2.1, 1.0, 1.0, .55), .8), (.40, thud(118, 46, .06, .4, 2.6, .7), .9), (.47, whoosh(.6, 900, 110, .8, .15), .5), (.62, hit("demir", .8, .6, .3, .4), .22))


@ses("SFX_253", "regülatör durur: iki tık, sıkışan zarf, boşalan zemberek, kulenin nefesi", 2, -14)
def _():
    tick = lambda g: (mix(.2, (0, hit("tahta" if "tahta" in MATS else "kemik", .8, .9, .12, .4), 1), (.004, hit("demir", .35, .7, .1, .25), .4)), g)
    a, b = tick(.6), tick(.5)
    spring = sum(np.sin(TAU * np.cumsum(f * (1 - .55 * T(.9) / .9)) / SR) * np.exp(-T(.9) / .22) * g for f, g in ((640, .5), (1010, .3), (1530, .18)))
    return mix(2.6, (0, *a), (.45, *b), (.86, cloth(.16, 1.5, 9), .5), (.95, hit("demir", 1.2, .7, .5, .4), .35), (1.0, spring, .22), (1.15, band(white(1.4), 70, 700, 1.1) * env(1.4, (0, 0), (.35, 1), (1, 0)), .7), (1.15, throat(1.4, [(0, 70), (.4, 92), (1, 60)], [(0, "u"), (.5, "o"), (1, "u")], .7, .2, .1, 1.9, .03, 1.8), .35))


@ses("SFX_254", "kâğıt ters döner: kenarı kalkar, havada açılır, yatar", 3, -21)
def _():
    s = u(.5, .62)
    return mix(s + .15, (0, cloth(.12, 1.9, 6), .35), (.08, band(white(s - .1), 900, 7500, 1.1) * slow(s - .1, 26, .15, 1) * env(s - .1, (0, 0), (.4, 1), (1, 0)), .7), (s - .02, band(white(.09), 500, 4200) * decay(.09, .018, .001), .55))


@ses("SFX_255", "uzakta bir zil, sonra açılan kapı; kimse çıkmaz", 1, -16)
def _():
    rattle = mix(1.1, *[(k * .055, bell(1240, .35, .5, .7), .5 * (1 - k / 26)) for k in range(14)])
    door = mix(2.2, (0, hit("demir", .6, .7, .2, .3), .5), (.12, creak(1.5, 150, 260, "demir", (9, 26)), .8), (1.75, thud(110, 60, .05, .3, 2, .6), .5))
    return mix(4.6, (0, far(rattle, 2600, 1.2, .7)[:int(2.4 * SR)], .5), (1.0, far(door, 1500, 1.6, .8)[:int(3.5 * SR)], .9))


@ses("SFX_256", "kedi yer ve mırlar: küçük lokmalar, boğazda titreşim", 1, -22)
def _():
    s = 3.4
    t = T(s)
    breath = .55 + .45 * np.sin(TAU * .62 * t - 1.2)
    pulse = np.clip(np.sin(TAU * (25.5 + 1.5 * np.sin(TAU * .62 * t)) * t), 0, 1) ** 3
    purr = band(white(s), 90, 900, 1.2) * pulse * breath * env(s, (0, 0), (.25, 1), (.85, .9), (1, 0))
    bites = [(.05 + k * .24 + u(0, .05), band(white(.06), 700, 4200) * decay(.06, .014, .002), u(.12, .26)) for k in range(5)]
    return mix(s, (0, purr, 1.0), (0, np.sin(TAU * 51 * t) * pulse * breath * env(s, (0, 0), (.3, 1), (1, 0)), .25), *bites)
