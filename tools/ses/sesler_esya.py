"""Eşya, ganimet, arayüz ve çevre sesleri."""
from sentez import *
from sesler_dunya import ses, heel


def coins(sec, count, when=None):
    return grains(sec, count, when or burstlike(.25), "sikke", (.85, 1.35), 1.1, .8, .9)


def paper(sec, stiff=1.0):
    """Kâğıt: buruşma kopmaları ve yaprak dalgası."""
    e = env(sec, (0, 0), (.12, 1), (.5, .5), (.7, .7), (1, 0))
    return mix(sec, (0, band(white(sec), 900, 7500 * stiff, 1) * slow(sec, 38, 0, 1) ** 2 * e, .7), (0, cracks(sec, int(70 * sec), 1200, 8500, None, 1.6) * e, .8), (0, band(white(sec), 200, 700, 1) * slow(sec, 18, 0, 1) ** 2 * e, .5))


def note(f, sec=1.2, soft=2.2):
    """Küçük el çanı; oyunun ezgi sesleri bununla çalar."""
    return bell(f, sec, soft, .15)


HZ = lambda m: 440 * 2 ** ((m - 69) / 12)
AIR = lambda s=1.2: echo_ir(s, 3800)


# --- Ganimet: her tür kendi maddesiyle düşer ---
@ses("SFX_084", "altın düşer", 4, -18)
def _():
    return mix(.8, (0, coins(.7, 9), .7), (.0, bounce(.7, "sikke", u(1.0, 1.2), .13, .7, .7), .6), (0, hit("deri", .8, .6), .3))


@ses("SFX_085", "iksir düşer", 3, -19)
def _():
    slosh = tv(white(.35), lambda t, f: np.exp(-(np.log(f / (700 + 500 * np.sin(TAU * 7 * t))) / .2) ** 2), 512) * env(.35, (0, 0), (.2, 1), (1, 0))
    return mix(.6, (0, bounce(.5, "cam", 1.3, .12, .66, .5), .8), (0, hit("tahta", .35, .6), .4), (.03, slosh, .35))


@ses("SFX_086", "tomar düşer", 3, -22)
def _():
    return mix(.5, (0, paper(.3), .7), (.02, hit("deri", .6, .7), .5), (.02, bounce(.35, "tahta", .4, .10, .6, .5), .35))


@ses("SFX_087", "çıkın düşer: bez içinde eşya", 4, -18)
def _():
    return mix(.6, (0, thud(150, 75, .035, .2), .8), (0, cloth(.35, .9, 2), .8), (0, hit("deri", 1.2), .5), (.02, hit("demir", u(.5, .8), .7, .4, .15), .35), (.07, hit("demir", .4, .5, .3, .12), .2), (.05, grains(.3, 5, burstlike(.3), "tas", (.12, .3)), .15))


@ses("SFX_088", "büyülü eşya parıltısı", 2, -21)
def _():
    a = R().permutation([74, 77, 81])
    return conv(mix(1.0, *[(.07 * n, note(HZ(m), .8), .4) for n, m in enumerate(a[:2])], (0, grains(.6, 12, even, "cam", (.45, .9), 1.5, 1.2), .08)), AIR(.8), .35)


@ses("SFX_089", "nadir eşya parıltısı", 2, -19)
def _():
    return conv(mix(1.5, *[(.085 * n, note(HZ(m), 1.2), .4) for n, m in enumerate((69, 74, 77, 81))], (.05, grains(1.0, 22, even, "cam", (.4, .9), 1.5, 1.4), .09), (0, band(white(.9), 3000, 9000, 1) * env(.9, (0, 0), (.4, 1), (1, 0), bend=1.5), .10)), AIR(), .4)


@ses("SFX_008", "efsane düşüş", 1, -14)
def _():
    # Ana ezginin ilk dört sesi: la fa sol fa → re.
    seq = [(0, 69), (.22, 65), (.34, 67), (.50, 69), (.72, 74)]
    return conv(mix(3.2, (0, thud(98, 40, .25, 1.4), .7), (0, bell(HZ(50), 3.0, 2.2, .4), .35), *[(t, note(HZ(m), 1.8), .36) for t, m in seq], *[(.72, note(HZ(m), 2.2), .2) for m in (62, 65, 81)],
                    (.1, grains(1.8, 40, even, "cam", (.4, .9), 1.5, 1.5), .08)), AIR(1.6), .5)


@ses("SFX_007", "toplama", 3, -21)
def _():
    return mix(.36, (0, cloth(.2, 1.1, 2), .8), (.04, hit("deri", .8, .8), .6), (.05, hit("tahta", .35, .5), .25))


@ses("SFX_090", "altın keseye girer; alışveriş", 4, -18)
def _():
    return mix(.6, (0, coins(.4, 12, burstlike(.35)), .8), (.04, hit("deri", .9, .8), .5), (.05, cloth(.22), .4))


@ses("SFX_091", "tomar alınır", 2, -22)
def _():
    return mix(.42, (0, paper(.32, .9), 1), (.18, hit("deri", .7, .6), .4))


@ses("SFX_092", "maden kuşanılır", 3, -18)
def _():
    return mix(.7, (0, scrape(.16, 1500, 8000, 160), .4), (.02, hit("demir", .8, 1.0, .5, .2), .8), (.12, hit("demir", .5, .9, .5, .18), .5), (.13, hit("deri", 1.0), .5), (.16, creak(.2, 500, 700, "tahta", (40, 70)), .10), (.05, cloth(.3), .3))


@ses("SFX_093", "deri ve kumaş kuşanılır", 3, -20)
def _():
    return mix(.6, (0, cloth(.4, 1.0, 3), 1), (.10, creak(.28, 380, 600, "tahta", (35, 65)), .22), (.30, hit("deri", 1.0, .9), .6), (.31, hit("demir", .25, .7, .2, .12), .25))


@ses("SFX_094", "takı takılır", 2, -21)
def _():
    return conv(mix(.8, (0, hit("sikke", .8, .7, .5, 1.0), .5), (.05, grains(.25, 8, burstlike(.3), "sikke", (.5, .8), 1.2, .5), .4), (.10, note(HZ(81), .7), .25), (0, cloth(.2), .2)), AIR(.6), .2)


@ses("SFX_095", "sandık açılır", 2, -17)
def _():
    return mix(1.1, (0, hit("demir", .5, 1.0, .3, .14), .7), (.07, hit("demir", .7, .7, .4, .14), .5), (.12, creak(.65, u(210, 250), u(330, 400), "tahta", (20, 48)), .9), (.15, creak(.55, 900, 1300, "demir", (28, 60)), .25), (.78, hit("tahta", 1.5, .8, ring=1.4), .7), (.78, thud(130, 70, .04, .25), .5))


@ses("SFX_096", "sandık kapanır", 2, -16)
def _():
    return mix(.8, (0, creak(.24, 300, 210, "tahta", (40, 26)), .5), (.22, hit("tahta", 1.9, 1.1, ring=1.6), 1), (.22, thud(125, 62, .05, .3), .8), (.27, hit("demir", .6, .9, .3, .14), .5), (.24, grains(.3, 5, burstlike(.3), "sikke", (.8, 1.1), 1, .4), .15))


@ses("SFX_097", "iksir içilir", 3, -18)
def _():
    gulp = lambda f: tv(white(.13), lambda t, q: np.exp(-(np.log(q / (f * (1 + 2.0 * t / .13))) / .16) ** 2), 512) * env(.13, (0, 0), (.4, 1), (1, 0))
    pop = np.sin(TAU * np.cumsum(420 + 5200 * T(.03)) / SR) * decay(.03, .010, .001)
    return mix(1.0, (0, pop, .5), (.004, hit("cam", .8, .5), .15), (.13, gulp(330), 1), (.31, gulp(300), 1.1), (.49, gulp(360), .9), (.68, hit("cam", 1.2, .5), .25), (.70, band(white(.25), 600, 3200, 1) * env(.25, (0, 0), (.3, 1), (1, 0)), .22))


@ses("SFX_101", "kalp atışı: can azaldı", 2, -20, telefon=6)
def _():
    beat = lambda f, g: thud(f, f * .62, .045, .25, 3.2, .12) * g
    return band(mix(.55, (0, beat(92, 1), 1), (u(.17, .19), beat(80, .75), 1)), 45, 900, 1)


@ses("SFX_102", "kahraman ölür", 1, -14)
def _():
    g = throat(.9, [(0, 150), (.2, 128), (1, 72)], [(0, "a"), (.5, "ı"), (1, "m")], .6, .4, 0, 1.0, .04, 1.5, env(.9, (0, 0), (.06, 1), (.4, .5), (1, 0)))
    return conv(mix(3.0, (0, g, .7), (.35, thud(120, 52, .08, .5), .9), (.35, cloth(.6, .9), .7), (.45, hit("deri", 1.6), .5), (.75, bounce(.9, "demir", .8, .2, .68, .5) * .5, .35), (.8, hit("cam", 1.0, .6), .2),
                    (.5, bell(HZ(38), 3.0, 3.0, .1), .5)), echo_ir(1.8, 1800), .5)


@ses("SFX_103", "kahraman uyanır", 1, -19)
def _():
    s = 2.0
    gasp = tv(white(.5), lambda t, f: np.exp(-(np.log(f / (700 + 1400 * t)) / .35) ** 2) + .4 * np.exp(-(np.log(f / 3200) / .3) ** 2), 512) * env(.5, (0, 0), (.75, 1), (1, 0))
    return conv(mix(s, (0, gasp, .6), (.35, cloth(.6), .7), (.7, heel(.7), .7), (.55, note(HZ(62), 1.4), .25), (.75, note(HZ(69), 1.4), .25), (.9, fire(.9, 26, .5) * env(.9, (0, 0), (.2, 1), (1, 0)), .35)), AIR(), .3)


@ses("SFX_006", "seviye atlama", 1, -14)
def _():
    seq = [(0, 62), (.14, 65), (.28, 69), (.42, 74)]
    lift = whoosh(1.0, 300, 3000, .6, .42)
    return conv(mix(3.0, (0, lift, .5), *[(t, note(HZ(m), 1.6), .42) for t, m in seq], *[(.56, note(HZ(m), 2.4), .26) for m in (62, 69, 77, 81)], (.56, thud(98, 49, .18, 1.0), .6), (.56, bell(HZ(50), 2.6, 2.2, .3), .3)), AIR(1.5), .45)


@ses("SFX_104", "görev alınır: kalem ve mühür", 1, -18)
def _():
    pen = band(cracks(.7, 90, 1800, 8000, None, 1.8), 1500, 8000) * slow(.7, 9, .1, 1)
    return conv(mix(1.9, (0, paper(.35), .6), (.25, pen, .9), (.98, thud(150, 80, .04, .25), .8), (.98, hit("tahta", 1.0, .9), .6), (1.05, note(HZ(62), 1.2), .25), (1.2, note(HZ(69), 1.2), .25)), AIR(.9), .2)


@ses("SFX_105", "görev biter: mühür kırılır, ezgi yükselir", 1, -16)
def _():
    seq = [(.28, 69), (.44, 65), (.56, 67), (.72, 69), (.92, 74)]
    return conv(mix(3.0, (0, cracks(.06, 10, 900, 7000, burstlike(.3)), 1), (.05, paper(.35), .5), *[(t, note(HZ(m), 1.5), .36) for t, m in seq], (.92, note(HZ(66), 2.0), .22), (.92, note(HZ(62), 2.0), .22), (.95, coins(.6, 9), .25)), AIR(1.3), .35)


# --- Arayüz: her ekran bir eşyadır; bip yoktur ---
@ses("SFX_012", "menü tık", 4, -23)
def _():
    return mix(.12, (0, hit("tahta", u(.5, .8), .9, ring=.45), 1), (0, hit("tahta", u(.3, .4), .8, ring=.35), .5), (0, hit("deri", .5, .9), .9), (0, band(white(.02), 900, 5000) * decay(.02, .004, .0003), .5))


@ses("SFX_106", "ekran açılır: parşömen", 3, -22)
def _():
    return mix(.5, (0, paper(.4), 1), (.02, hit("deri", .8, .6), .4))


@ses("SFX_107", "ekran kapanır: parşömen katlanır", 3, -23)
def _():
    return mix(.4, (0, paper(.24, .8), .8), (.18, hit("deri", 1.0, .8), .7))


@ses("SFX_108", "çanta açılır: toka ve deri", 2, -21)
def _():
    return mix(.55, (0, hit("demir", .25, .9, .2, .12), .5), (.05, hit("demir", .3, .6, .2, .1), .3), (.08, creak(.3, 330, 520, "tahta", (35, 60)), .25), (.08, cloth(.38, .9, 2), .9))


@ses("SFX_109", "üstüne gelme", 3, -31)
def _():
    return mix(.08, (0, band(white(.05), 1500, 6000, 1) * decay(.05, .011, .002), .6), (0, hit("tahta", .24, .4), .4))


@ses("SFX_110", "olmaz: tok tahta", 2, -20)
def _():
    return mix(.36, (0, hit("tahta", 1.3, .5), .9), (0, thud(150, 95, .03, .15), .7), (.11, hit("tahta", 1.45, .5), .8), (.11, thud(135, 85, .03, .15), .6))


# --- Çevre: her biri dünyada olan bir şeyin sesidir ---
@ses("SFX_111", "uzak çan: kayıp köy", 2, -24, telefon=6)
def _():
    n = int(u(2, 4))
    return far(mix(2.4 * n + 3, *[(k * 2.3 + u(-.05, .05), bell(146.8, 5.0, 2.4, .5), u(.7, 1)) for k in range(n)]), 1500, 2.6, .9)


@ses("SFX_112", "damla: derindeki su", 5, -25)
def _():
    f = u(900, 1700)
    s = .09
    plink = np.sin(TAU * np.cumsum(f * (1 + .55 * T(s) / s)) / SR) * decay(s, .018, .0015)
    return conv(mix(.3, (0, hit("tas", .3, .7), .25), (.012, plink, 1), (u(.05, .11), speed(plink, 1.35), .35)), echo_ir(1.7, 3000), .55)


@ses("SFX_113", "baykuş", 3, -25)
def _():
    f = u(330, 380)

    def hoo(sec, k=1.0):
        t = T(sec)
        p = f * k * (1 + .05 * np.sin(np.pi * t / sec) + .006 * np.sin(TAU * 13 * t))
        ph = TAU * np.cumsum(p) / SR
        return (np.sin(ph) + .22 * np.sin(2 * ph) + .06 * np.sin(3 * ph) + band(white(sec), 300, 900, 1) * .25) * env(sec, (0, 0), (.25, 1), (.7, .8), (1, 0))
    return far(mix(2.4, (0, hoo(.22), .8), (.38, hoo(.12), .6), (.58, hoo(.55, .97), 1), (1.35, hoo(.4, .93), .6)), 2200, 1.6, .5)


@ses("SFX_114", "uzak ulak borusu", 2, -25)
def _():
    def horn(m, sec):
        t = T(sec)
        f = HZ(m) * (1 - .03 * np.exp(-t / .05)) * (1 + .004 * np.sin(TAU * 5 * t) * np.clip(t - .3, 0, 1))
        ph = TAU * np.cumsum(f) / SR
        blow = env(sec, (0, 0), (.12, 1), (.8, .85), (1, 0))
        return sum(np.sin(k * ph) * np.exp(-k * (.75 - .38 * blow)) for k in range(1, 9)) * blow + band(white(sec), 300, 1500, 1) * .03 * blow
    seq = [(0, 57, .5), (.55, 62, .9), (1.6, 57, .35), (2.0, 65, 1.4)] if u(0, 1) > .5 else [(0, 62, .7), (.8, 57, 1.5)]
    return far(mix(4.0, *[(a, horn(m, s), .8) for a, m, s in seq]), 1300, 2.4, .8)


@ses("SFX_115", "direkteki fener rüzgârda sallanır", 4, -26)
def _():
    s = u(.9, 1.3)
    return conv(mix(s + .3, (0, creak(s * .45, u(520, 640), u(760, 900), "demir", (22, 44)), .7), (s * .5, creak(s * .45, u(420, 520), u(620, 720), "demir", (18, 38)), .5), (s * .45, hit("demir", .5, .4, .4, .25), .12)), echo_ir(.6, 2600), .25)


@ses("SFX_116", "rüzgâr yıkıntıda uğuldar", 3, -26)
def _():
    s = u(2.4, 3.8)
    a = u(230, 520)
    path = a * (1 + u(.4, 1.1) * slow(s, u(.6, 2.2)) + .06 * slow(s, 5))
    c = lambda t: np.interp(t, T(s), path)
    return tv(white(s), lambda t, f: np.exp(-(np.log(f / c(t)) / .10) ** 2) + .35 * np.exp(-(np.log(f / (c(t) * 2.02)) / .08) ** 2) + .35 * bp(f, 120, 900, 1), 2048) * env(s, (0, 0), (u(.25, .7), 1), (1, 0), bend=u(1.1, 1.9))


@ses("SFX_117", "köy: uzak örs ve çekiç", 3, -27)
def _():
    n = int(u(3, 6))
    return far(mix(n * .42 + .8, *[(k * .42 + u(-.02, .02), hit("demir", .62, 1.0, 1.0, .8), u(.6, 1)) for k in range(n)], *[(k * .42 + .13, hit("demir", .55, .6, .5, .5), .3) for k in range(n)]), 3600, .9, .4)


@ses("SFX_118", "köpek havlar: köy uyumadı", 3, -26)
def _():
    n = int(u(2, 4))

    def bark():
        s = u(.13, .18)
        a = u(330, 380)
        return throat(s, [(0, a * .8), (.3, a * 1.3), (1, a * .7)], [(0, "u"), (.35, "a"), (1, "o")], .35, .3, .3, .85, .04, 2.0, env(s, (0, 0), (.15, 1), (.5, .7), (1, 0)))
    t, parts = 0.0, []
    for _k in range(n):
        parts.append((t, bark(), u(.7, 1)))
        t += u(.24, .5)
    return far(mix(t + .3, *parts), 2400, 1.0, .4)


@ses("SFX_119", "ocak çıtırdar", 4, -25)
def _():
    s = u(.6, 1.0)
    return mix(s, (0, fire(s, 22) * env(s, (0, 0), (.2, 1), (1, 0)), .6), (u(.1, .4), cracks(.15, 9, 700, 6000, burstlike(.3), .9), 1.2), (.1, hit("tahta", .5, .6), .15))


@ses("SFX_120", "karga: leşin yerini bilir", 3, -25)
def _():
    n = int(u(2, 4))
    caw = lambda: throat(.3, [(0, 420), (.2, 510), (1, 380)], [(0, "a"), (.6, "a"), (1, "ı")], .35, .75, .35, .62, .05, 2.6, env(.3, (0, 0), (.1, 1), (.7, .8), (1, 0)))
    return far(mix(n * .45 + .2, *[(k * .45 + u(-.03, .03), caw(), u(.6, 1)) for k in range(n)]), 3000, 1.2, .4)
