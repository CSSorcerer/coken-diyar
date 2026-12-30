"""Kül Ocağı ve Saat Kulesi (GDD 17): bant zinciri, yanan mektup, öksüren baca, inen kül, ağırlaşan ve duran kule, takırdayan çark, püsküren buhar. Makine hep aynı makinedir: demiri ağır, vuruşu saniyede bir."""
from sentez import *
from sesler_dunya import ses


@ses("SFX_203", "bant yürür: makara gıcırdar, zincir baklaları geçer", 2, -25)
def _():
    links = [(.06 + k * .15 + u(0, .02), hit("demir", u(.5, .7), .8, .14, .25), u(.25, .5)) for k in range(9)]
    return mix(1.5, *links, (0, creak(.5, u(300, 360), u(420, 520), "demir", (16, 26)), .16), (.7, creak(.6, u(380, 460), 300, "demir", (14, 24)), .12), (0, band(white(1.4), 90, 520) * slow(1.4, 7, .5, 1) * env(1.4, (0, 0), (.1, 1), (.85, 1), (1, 0)), .45))


@ses("SFX_204", "mektup ocağa düşer: kâğıt kıvrılır, parlar, biter", 3, -20)
def _():
    s = u(.75, .95)
    return mix(s + .2, (0, cloth(.18, 1.6, 9), .5), (.08, whoosh(.4, 180, 1500, .9, .3), .8), (.12, fire(s, 34, .9) * env(s, (0, 0), (.12, 1), (.5, .4), (1, 0)), .9), (.10, thud(130, 58, .05, .25, 2.2, .5), .35))


@ses("SFX_205", "baca öksürür: tıkanan hava, dökülen is", 1, -16)
def _():
    cough = [(t, mix(.6, (0, thud(f, 34, .10, .5, 2.8, .8), 1), (.01, band(white(.45), 120, 900, 1.2) * env(.45, (0, 0), (.08, 1), (.3, .5), (1, 0)), .7)), a) for t, f, a in ((0, 82, .9), (.42, 70, .7), (.70, 96, 1.0))]
    return mix(2.6, *cough, (1.0, grains(1.4, 60, burstlike(1.0), "tas", (.04, .14)), .28), (1.0, band(white(1.5), 400, 3000, 1.2) * env(1.5, (0, 0), (.15, 1), (1, 0)), .22))


@ses("SFX_206", "kül iner: boğuk hışırtı, bütün sesleri örter", 1, -27)
def _():
    s = 5.6
    shape_ = env(s, (0, 0), (.18, 1), (.75, .9), (1, 0))
    return mix(s, (0, band(white(s), 260, 1500, 1.3) * slow(s, 1.3, .55, 1) * shape_, 1), (0, band(white(s), 2600, 6500, 1.2) * slow(s, 3.1, .1, 1) * shape_, .22), (.4, grains(s - .8, 70, even, "deri", (.05, .16)), .12))


@ses("SFX_207", "kule ağırlaşır: çarklar birer birer yavaşlar", 1, -20)
def _():
    t, out, gap = 0.0, [], .07
    while t < 1.0:
        out.append((t, hit("demir", .5 + t * .9, 1.0, .25, .45), .35 + .5 * t))
        t += gap
        gap *= 1.32
    return mix(1.5, *out, (0, creak(1.1, 210, 74, "demir", (30, 9)), .3), (0, band(white(1.2), 60, 260, 1.4) * env(1.2, (0, .2), (.8, 1), (1, 0)), .6))


@ses("SFX_208", "zaman durur: tek tik, sonra sağırlık", 1, -15, telefon=6)
def _():
    s = 2.2
    t = T(s)
    deaf = np.sin(TAU * 58 * t) * env(s, (0, 0), (.06, 1), (.55, .5), (1, 0), bend=1.2) + .05 * np.sin(TAU * 3120 * t + .4 * np.sin(TAU * 5 * t)) * env(s, (0, 0), (.1, 1), (1, 0))
    return mix(s + .2, (0, hit("demir", 1.5, 1.8, .10, .2), 1.0), (.012, hit("tahta", .7, 1.6, .16, .3), .9), (.02, thud(92, 34, .10, .5, 2.6, .8), .7), (.03, deaf, .10), (.05, band(white(1.9), 90, 420, 1.3) * env(1.9, (0, .2), (.08, 1), (.4, .5), (1, 0)), .5))


@ses("SFX_209", "çark takırdar: diş dişe geçer", 3, -23)
def _():
    teeth = [(k * .26 + u(0, .012), mix(.3, (0, hit("demir", u(.45, .6), 1.2, .24, .35), 1), (0, thud(120, 60, .03, .14, 2.0, .5), .7), (.018, hit("demir", u(.8, 1.0), .6, .1, .2), .4)), u(.7, 1)) for k in range(4)]
    return mix(1.35, *teeth, (0, band(white(1.2), 70, 300, 1.3) * env(1.2, (0, 0), (.1, 1), (.8, 1), (1, 0)), .3))


@ses("SFX_210", "buhar püskürür: vana atar, ızgara titrer", 2, -16)
def _():
    s = u(1.6, 2.1); hz = u(700, 1300)
    return mix(s + .1, (0, hit("demir", .5, 1.4, .2, .35), .5), (0, thud(140, 50, .05, .25, 2.4, .6), .6), (.02, band(white(s), hz, 8 * hz, 1.2) * env(s, (0, 0), (.03, 1), (u(.4, .7), u(.5, .8)), (1, 0), bend=1.3) * slow(s, u(12, 26), .6, 1), .9), (.02, band(white(s), 160, 700) * env(s, (0, 0), (.05, 1), (.7, .6), (1, 0)), .5), (.1, grains(s - .3, 16, burstlike(1.2), "demir", (.05, .16), ring=.4), .2))
