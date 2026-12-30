"""Buz Madeni canavarlarının sesleri (GDD 17): donan ve çözülen vardiya, içilen yağ, bitmeyen şarkı, at, buz duası, Ustabaşı ve paydos düdüğü."""
from sentez import *
from sesler_dunya import ses


@ses("SFX_171", "vardiyacı buz tutar: ses de donar", 2, -17)
def _():
    s = u(.6, .7)
    climb = cracks(s, 46, 1200, 9000, even, 1.2) * env(s, (0, .6), (.7, 1), (1, .3))
    return mix(s, (0, climb, .8), (.02, modes(s - .05, [u(1500, 1700), 2630, 3980, 5400], [.5, .4, .3, .2], [.2, .16, .1, .07]) * env(s - .05, (0, 0), (.6, 1), (1, .4)), .35), (s - .2, thud(180, 90, .03, .18, 2.0, .4), .6))


@ses("SFX_172", "buz kırılır, içinden adam çıkar", 2, -14)
def _():
    return mix(.8, (0, cracks(.45, 60, 500, 8000, burstlike(.3), 1.2), 1.0), (.02, thud(150, 60, .05, .3, 2.6, .7), .8), (.05, grains(.65, 18, burstlike(.3), "cam", (.3, .9)), .5), (.12, band(white(.4), 300, 1800, 1.1) * env(.4, (0, 0), (.3, .8), (1, 0)), .3))


@ses("SFX_173", "vardiyacı: öksürür, kendi kendine sayar", 3, -21)
def _():
    s = u(.45, .6)
    a = u(98, 118)
    return mix(s + .1, (0, throat(s, [(0, a), (.3, a * 1.12), (1, a * .82)], [(0, "u"), (.4, "ı"), (1, "m")], .55, .55, .3, 1.15, .03, 1.6, env(s, (0, 0), (.12, 1), (.4, .5), (.6, .8), (1, 0))), .9), (.04, band(white(s - .05), 500, 2400) * slow(s - .05, 26, 0, 1) * .5, .3))


@ses("SFX_174", "fener yutulur: yağ boğazdan iner, alev tıslar", 2, -17)
def _():
    gulps = [(.08 + n * .27, throat(.22, [(0, 130 - n * 12), (.5, 210), (1, 84)], [(0, "u"), (1, "o")], .3, .3, .2, 1.4, .02, 1.3), .8) for n in range(3)]
    return mix(1.1, *gulps, (0, band(white(1.0), 2600, 9000, 1.2) * env(1.0, (0, .8), (.5, .5), (1, 0)), .3), (.86, thud(110, 52, .05, .24, 2.4, .4), .6))


@ses("SFX_175", "Kanarya öter: hep aynı yerde kesilen şarkı", 2, -17)
def _():
    s = 1.45
    out = [(0, creak(.3, 700, 1300, "demir", (20, 40)), .15)]
    for n in range(9):  # Yükselen titrek ıslık; son nota gelmez.
        f = 1500 * 2 ** ((0, 2, 4, 7, 4, 9, 7, 11, 11)[n] / 12) * u(.99, 1.01)
        d = .13
        t = T(d)
        note = np.sin(TAU * f * t + 2.2 * np.sin(TAU * 34 * t)) * env(d, (0, 0), (.15, 1), (.7, .7), (1, 0))
        out.append((.05 + n * .15, note, .4 + .05 * n))
        out.append((.05 + n * .15, band(white(d), 3000, 9000) * env(d, (0, 0), (.2, .5), (1, 0)), .12))
    return mix(s, *out)


@ses("SFX_176", "kafes sarsılır: tel, kapı, tüy", 2, -19)
def _():
    s = .5
    return mix(s, (0, grains(.35, 12, burstlike(.3), "demir", (.2, .6)), .8), (0, modes(.45, [u(880, 960), 1490, 2310, 3350], [.6, .5, .35, .2], [.14, .1, .08, .05]), .5), (.08, cloth(.35, 1.5, 7), .4))


@ses("SFX_177", "Ocak Atı: soluk verir, kısık kişner", 2, -18)
def _():
    s = u(.75, .85)
    a = u(300, 340)
    shake = .6 + .4 * np.sin(TAU * 15 * T(s))
    return mix(s + .1, (0, throat(s, [(0, a), (.25, a * 1.7), (.6, a * 1.3), (1, a * .7)], [(0, "ı"), (.4, "e"), (1, "u")], .5, .4, 0, .8, .03, 1.5, env(s, (0, 0), (.1, 1), (.7, .6), (1, 0))) * shake, .7), (.0, band(white(s), 250, 2200, 1.1) * slow(s, 24, .2, 1) * env(s, (0, .7), (.3, .3), (.8, .8), (1, 0)), .4))


@ses("SFX_178", "Sarkıt dua eder: camın kenarında dönen parmak", 1, -23)
def _():
    s = 1.7
    t = T(s)
    loud = env(s, (0, 0), (.35, 1), (.7, .8), (1, 0))
    wave = sum(np.sin(TAU * f * t + .8 * np.sin(TAU * r * t)) * g for f, r, g in ((622, 3.1, .5), (933, 2.3, .3), (1247, 4.0, .18), (311, 1.7, .3)))
    return mix(s, (0, wave * loud, .6), (0, band(white(s), 3000, 9000) * loud * .4, .1), (1.0, cracks(.4, 6, 2000, 9000), .2))


@ses("SFX_179", "Ustabaşı: asansör kafesinden gelen buyruk", 2, -14, telefon=6)
def _():
    s = u(1.0, 1.15)
    a = u(66, 74)
    loud = env(s, (0, 0), (.1, 1), (.45, .7), (.6, 1), (1, 0))
    say = throat(s, [(0, a), (.3, a * 1.2), (.6, a * .95), (1, a * .72)], [(0, "o"), (.3, "a"), (.6, "ı"), (1, "o")], .45, .7, .5, 1.9, .03, 2.4, loud)
    return mix(s + .3, (0, say, 1), (.03, conv(say, modes(.4, [190, 317, 540, 905], [.6, .5, .3, .2], [.12, .1, .06, .04]), .8, 0), .3), (.1, creak(s, 60, 120, "demir", (10, 22)), .3), (.0, grains(s, 8, even, "demir", (.4, .9)), .2))


@ses("SFX_180", "balyoz buza iner", 2, -11)
def _():
    return mix(1.2, (0, thud(120, 34, .12, .8, 3.0, .8), 1.2), (.0, hit("demir", 2.6, 1.0, ring=.7), .5), (.02, cracks(.6, 60, 300, 7000, burstlike(.25), 1.2), .9), (.06, grains(.9, 22, burstlike(.3), "cam", (.4, 1.2)), .45), (.1, band(white(1.0), 60, 400) * decay(1.0, .3, .01), .4))


@ses("SFX_181", "göl kırılır: buz bir uçtan öbürüne yarılır", 1, -12)
def _():
    s = 2.4
    t = T(s)
    sing = np.sin(TAU * (900 * np.exp(-t * 2.2) + 90) * t) * decay(s, .5, .004)  # Göl buzunun gergin, inen "piyuv" sesi.
    return mix(s, (0, sing, .5), (.25, np.roll(sing, 400), .3), (0, thud(90, 30, .3, 1.4, 3, .7), 1), (.1, cracks(1.8, 120, 200, 6000, burstlike(.45), 1.2), .9), (.5, band(white(1.7), 120, 900, 1.1) * env(1.7, (0, 0), (.3, .7), (1, 0)), .4))


@ses("SFX_182", "paydos düdüğü: yukarıdan, yıllar sonra", 1, -13)
def _():
    s = 3.2
    t = T(s)
    loud = env(s, (0, 0), (.08, .7), (.2, 1), (.75, .95), (1, 0))
    pitch = 1 - .05 * np.exp(-t * 5) - .03 * np.clip(t - 2.5, 0, 1)
    phase = np.cumsum(pitch) / SR
    tone = sum(np.sin(TAU * f * phase + .15 * np.sin(TAU * 5.2 * t)) * g for f, g in ((349, .6), (440, .5), (523, .42), (698, .2), (1047, .1)))
    steam = band(white(s), 900, 6000, 1.2) * loud
    return far(mix(s, (0, tone * loud, .8), (0, steam, .22)), 2600, 2.4, .55)
