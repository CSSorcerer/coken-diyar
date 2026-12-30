"""Canlıların sesi: kahraman, canavarlar, Mezar Bekçisi; silah ve yetenek vuruşları."""
from sentez import *
from sesler_dunya import ses, heel


def soil(sec, count=30, sz=(.3, 1.0)):
    return mix(sec, (0, grains(sec, count, burstlike(.25), "toprak", sz), .8), (0, cracks(sec, count, 250, 2600, burstlike(.3), 1.4), .8), (0, grains(sec, count // 4, burstlike(.3), "tas", (.12, .35)), .2))


# --- Vuruş ve kahraman ---
@ses("SFX_001", "vuruş", 4, -17)
def _():
    return mix(.32, (0, thud(190, 80, .03, .18, 2.8, .6), .9), (0, hit("deri", 1.2, 1.2), .8), (0, band(white(.04), 900, 6000) * decay(.04, .008, .0004), .6), (.01, cracks(.16, 9, 500, 4000, burstlike(.3)), .5))


@ses("SFX_002", "kahraman yaralanır", 4, -15)
def _():
    s = u(.26, .36)
    f = u(118, 138)
    grunt = throat(s, [(0, f * 1.25), (.3, f), (1, f * .72)], [(0, "a"), (.5, "ı"), (1, "m")], .45, .35, 0, 1.0, .03, 1.5, env(s, (0, 0), (.10, 1), (.45, .6), (1, 0)))
    return mix(.52, (0, thud(170, 66, .045, .25, 2.8, .6), .9), (0, hit("deri", 1.5, 1.2), .7), (.0, cloth(.3, 1.2, 3), .5), (.035, grunt, .75), (.02, hit("demir", .35, .6, .3, .2), .10))


@ses("SFX_022", "Fener Asası atışı", 4, -18)
def _():
    s = .42
    glow = sum(np.sin(TAU * f * (1 - .12 * T(s) / s) * T(s) + k) * decay(s, .10 / (k + 1) ** .5, .004) / (k + 1.5) for k, f in enumerate((587, 880, 1318)))
    return mix(s, (0, whoosh(.2, 500, u(2300, 2900), .5, .3), 1), (0, band(white(.10), 150, 900, 1) * decay(.10, .03, .003), .8), (0, glow * (.3 + .7 * slow(s, 45)), .05), (.0, hit("demir", .4, .5, .3, .25), .16),
               (.03, fire(.3, 60, .5) * decay(.3, .08, .005), .6))


@ses("SFX_023", "ışık taşa çarpar", 4, -18)
def _():
    return mix(.5, (0, hit("tas", 1.0, 1.4), 1), (0, band(white(.05), 1200, 9000) * decay(.05, .012, .0004), .6), (.01, cracks(.3, 16, 1500, 9000, burstlike(.25)), .7), (.02, grains(.4, 9, burstlike(.3), "tas", (.15, .4)), .4),
               (.0, fire(.35, 60, .7) * decay(.35, .09, .003), .5))


@ses("SFX_024", "ışık tahtaya çarpar", 3, -18)
def _():
    return mix(.5, (0, hit("tahta", .9, 1.3, ring=1.3), 1), (.0, cracks(.12, 12, 600, 7000, burstlike(.25)), 1.0), (.03, bounce(.4, "tahta", .4, .09, .7, .6), .3), (0, fire(.35, 60, .7) * decay(.35, .09, .003), .5))


@ses("SFX_025", "Tümsek'e vuruş: ıslak toprak", 4, -17)
def _():
    return mix(.42, (0, thud(160, 70, .035, .2, 2.6, .8), .9), (0, band(white(.08), 200, 1900, 1.2) * decay(.08, .02, .001), .9), (.008, soil(.34, 26, (.3, .8)), .7), (0, hit("comlek", .8, .7), .25))


@ses("SFX_026", "Gözcü'ye vuruş: gergin zar", 4, -17)
def _():
    s = .36
    wob = np.sin(TAU * np.cumsum(u(260, 340) - 150 * T(s) / s + 90 * np.sin(TAU * 26 * T(s)) * decay(s, .08)) / SR) * decay(s, .028, .002)
    wet = tv(white(s), lambda t, f: np.exp(-(np.log(f / (650 + 1500 * np.exp(-t / .03))) / .3) ** 2), 256) * decay(s, .045, .001)
    return mix(s, (0, wob, .4), (0, wet, 1.2), (0, hit("deri", 1.0, 1.0), .6), (.02, cracks(.15, 9, 500, 3000), .5))


@ses("SFX_027", "Toslayan'a vuruş: boynuz ve kemik", 4, -16)
def _():
    return mix(.42, (0, hit("kemik", u(.8, 1.1), 1.2, ring=1.4), 1), (0, hit("kemik", 1.8, .7), .6), (0, thud(150, 72, .03, .2), .8), (.004, cracks(.10, 8, 900, 7000, burstlike(.25), .9), .8), (.0, hit("deri", 1.4), .5))


@ses("SFX_028", "Bekçi'ye vuruş: paslı demir ve taş", 4, -16)
def _():
    return mix(.6, (0, hit("demir", u(1.1, 1.5), 1.1, .55, .22), .9), (0, hit("tas", 1.6, 1.0), .8), (0, thud(140, 60, .04, .25), .7), (.02, grains(.35, 7, burstlike(.3), "tas", (.15, .45)), .3), (.05, hit("demir", .5, .6, .4, .3), .12))


# --- Tümsek (ENM_001): toprağın altından gelen, ağzı çamurlu homurtu ---
def mound(sec, a, b, mouth, loud=None, rough=.6):
    return throat(sec, [(0, a), (.4, (a + b) / 2 * 1.1), (1, b)], mouth, .35, rough, .5, 1.25, .06, 2.2, loud)


@ses("SFX_029", "Tümsek boşta", 4, -23)
def _():
    s = u(.5, .8)
    a = u(62, 80)
    return mix(s + .1, (0, mound(s, a, a * .8, [(0, "m"), (.5, "u"), (1, "m")]), 1), (.05, soil(s - .05, 14, (.2, .5)), .35))


@ses("SFX_030", "Tümsek fark eder", 3, -18)
def _():
    s = u(.45, .55)
    a = u(74, 88)
    return mix(s + .1, (0, soil(.3, 24), .7), (.03, mound(s, a * .8, a * 1.6, [(0, "m"), (.4, "o"), (1, "a")], env(s, (0, 0), (.5, 1), (1, 0))), 1))


@ses("SFX_031", "Tümsek saldırır", 3, -18)
def _():
    s = u(.34, .42)
    a = u(105, 125)
    return mix(s + .1, (0, mound(s, a, a * .65, [(0, "o"), (.3, "a"), (1, "o")], env(s, (0, 0), (.12, 1), (1, 0))), 1), (.02, whoosh(.24, 200, 800), .5), (.1, soil(.25, 12), .4))


@ses("SFX_032", "Tümsek yaralanır", 3, -19)
def _():
    s = u(.22, .3)
    a = u(130, 155)
    return mix(s + .1, (0, mound(s, a, a * .7, [(0, "a"), (1, "u")], env(s, (0, 0), (.08, 1), (1, 0), bend=1.4)), 1), (.0, soil(.2, 14, (.2, .5)), .4))


@ses("SFX_033", "Tümsek dağılır", 4, -16)
def _():
    s = 1.0
    a = u(100, 120)
    return mix(s, (0, mound(.55, a, a * .42, [(0, "a"), (.4, "o"), (1, "m")], env(.55, (0, 0), (.08, 1), (1, 0)), .8), .8), (0, thud(130, 55, .06, .3), .7), (.06, soil(.9, 60, (.3, 1.2)), 1.0),
               (.10, band(white(.7), 200, 2200, 1) * decay(.7, .16, .01), .4), (.15, hit("tas", 1.1, .7), .35))


@ses("SFX_034", "Tümsek adımı", 3, -25)
def _():
    return mix(.32, (0, thud(125, 62, .035, .2, 2.4, .8), .9), (.01, soil(.28, 14, (.2, .6)), .6), (.05, scrape(.2, 250, 1800, 40), .35))


# --- Gözcü (ENM_002): ıslak, tıkırdayan, ıslıklı ---
def watcher(sec, a, b, mouth, loud=None, br=.55, last=None):
    x = throat(sec, [(0, a), (.5, b), (1, last or (a + b) / 2)], mouth, br, .5, 0, .62, .05, 1.8, loud)
    return x * (1 - .55 * (np.sin(TAU * u(24, 34) * T(sec) + 2 * np.sin(TAU * 3 * T(sec))) > .2)) + 0


@ses("SFX_035", "Gözcü boşta", 4, -24)
def _():
    s = u(.45, .7)
    clicks = mix(s, *[(k, hit("kemik", u(.45, .6), .6), u(.3, 1)) for k in np.cumsum(R().uniform(.03, .07, int(s / .06)))])
    return mix(s + .1, (0, watcher(s, u(170, 210), u(230, 280), [(0, "ı"), (1, "e")]), .6), (0, clicks, .5))


@ses("SFX_036", "Gözcü fark eder", 3, -19)
def _():
    s = u(.4, .5)
    a = u(230, 270)
    return mix(s + .05, (0, watcher(s, a, a * 1.9, [(0, "ı"), (.6, "e"), (1, "a")], env(s, (0, 0), (.6, 1), (1, 0)), .4), 1), (0, hit("kemik", .6, .8), .4))


@ses("SFX_037", "Gözcü atışı: göz şişer ve tükürür", 4, -17)
def _():
    pre = .13
    suck = whoosh(pre, 2600, 700, .4, .9)
    spit = tv(white(.22), lambda t, f: np.exp(-(np.log(f / (420 + 1900 * np.exp(-t / .035))) / .35) ** 2), 256) * decay(.22, .045, .001)
    return mix(.55, (0, suck, .4), (pre, spit, 1.3), (pre, thud(260, 95, .03, .18, 2.2, .3), .8), (pre + .01, fire(.3, 70, .8) * decay(.3, .09, .004), .5), (pre + .02, watcher(.2, 330, 180, [(0, "e"), (1, "u")]), .35))


@ses("SFX_038", "Gözcü mermisi çarpar", 4, -19)
def _():
    return mix(.5, (0, band(white(.06), 300, 3500, 1) * decay(.06, .014, .0006), 1), (0, thud(200, 90, .025, .15), .6), (.01, fire(.42, 80, .7) * decay(.42, .11, .003), .8), (.02, band(white(.35), 3000, 9500, 1) * decay(.35, .10, .01), .15))


@ses("SFX_039", "Gözcü yaralanır", 3, -19)
def _():
    s = u(.2, .28)
    a = u(420, 500)
    return mix(s + .05, (0, watcher(s, a, a * .7, [(0, "e"), (1, "ı")], env(s, (0, 0), (.08, 1), (1, 0)), .35), 1), (.0, hit("kemik", .7), .3))


@ses("SFX_040", "Gözcü ölür: göz söner", 4, -16)
def _():
    a = u(400, 470)
    burst = tv(white(.3), lambda t, f: np.exp(-(np.log(f / (300 + 1600 * np.exp(-t / .04))) / .45) ** 2), 256) * decay(.3, .06, .001)
    return mix(1.0, (0, watcher(.6, a * 1.2, a * .62, [(0, "e"), (.4, "a"), (1, "u")], env(.6, (0, 0), (.06, 1), (1, 0)), .4, a * .3), .8), (.0, burst, 1), (.05, bounce(.8, "kemik", .9, .14, .72, .65), .45),
               (.08, grains(.7, 12, burstlike(.3), "kemik", (.5, 1.1)), .35), (.25, band(white(.6), 2500, 9000, 1) * decay(.6, .18, .05), .12))


@ses("SFX_041", "Gözcü adımı", 3, -27)
def _():
    return mix(.22, (0, hit("kemik", u(.7, .9), .7), .7), (0, thud(190, 100, .015, .1), .5), (u(.03, .05), hit("kemik", .6, .5), .4), (.01, scrape(.12, 900, 5000, 60), .15))


# --- Toslayan (ENM_003): ağır, burundan soluyan, boynuzlu ---
def brute(sec, a, b, mouth, loud=None, rough=.5, breath=.35):
    return throat(sec, [(0, a), (.35, (a + b) / 2 * 1.15), (1, b)], mouth, breath, rough, .4, 1.45, .035, 2.4, loud)


def snort(sec=.3):
    return tv(white(sec), lambda t, f: np.exp(-(np.log(f / 620) / .4) ** 2) + .5 * np.exp(-(np.log(f / 1900) / .3) ** 2), 512) * env(sec, (0, 0), (.12, 1), (.4, .6), (1, 0)) * (1 + .5 * np.sin(TAU * 31 * T(sec)))


@ses("SFX_042", "Toslayan boşta", 4, -23)
def _():
    s = u(.55, .8)
    return mix(s + .3, (0, snort(.35), .6), (.18, brute(s, u(58, 68), u(48, 56), [(0, "m"), (.5, "o"), (1, "m")], None, .6, .5), 1))


@ses("SFX_043", "Toslayan fark eder", 3, -17, telefon=6.5)
def _():
    s = u(.6, .75)
    a = u(80, 95)
    return mix(s + .1, (0, snort(.2), .5), (.08, brute(s, a * .7, a * 1.35, [(0, "u"), (.5, "o"), (1, "a")], env(s, (0, 0), (.4, 1), (1, 0))), 1))


@ses("SFX_044", "Toslayan hücuma hazırlanır: eşinir, solur", 3, -17)
def _():
    paw = lambda: mix(.26, (0, scrape(.18, 300, 2800, 50, env(.18, (0, 0), (.3, 1), (1, 0))), .9), (.02, grains(.2, 9, burstlike(.3), "tas", (.15, .45)), .4), (.0, thud(130, 70, .03, .2), .5))
    return mix(1.0, (0, snort(.32), .9), (.10, paw(), 1), (.46, paw(), 1.1), (.52, snort(.42), 1.1), (.5, brute(.48, 58, 92, [(0, "m"), (1, "o")], env(.48, (0, 0), (.9, 1), (1, 0))), .7))


@ses("SFX_045", "Toslayan hücum eder", 3, -14)
def _():
    s = .8
    hoofs = [(n * .095 + u(-.008, .008), mix(.2, (0, thud(145, 60, .035, .2, 2.8, .6), 1), (0, hit("tas", 1.1, .7), .35)), .9) for n in range(7)]
    a = u(98, 112)
    return mix(s, *hoofs, (.02, brute(.7, a, a * 1.15, [(0, "o"), (.3, "a"), (1, "a")], env(.7, (0, 0), (.1, 1), (.8, .8), (1, 0)), .7), .8), (0, grains(s, 18, even, "tas", (.15, .5)), .25))


@ses("SFX_046", "Toslayan duvara tosladı", 3, -13)
def _():
    return mix(1.0, (0, thud(125, 44, .10, .6, 3, .7), 1.1), (0, hit("tas", 2.8, 1.2, ring=1.5), .9), (0, hit("kemik", 1.6, 1.2, ring=1.4), .8), (0, cracks(.08, 22, 500, 9000, burstlike(.3), .9), 1.2),
               (.04, grains(.9, 26, burstlike(.25), "tas", (.2, .9)), .5), (.14, brute(.5, 90, 58, [(0, "a"), (1, "m")]), .45))


@ses("SFX_047", "Toslayan yaralanır", 3, -18)
def _():
    s = u(.28, .36)
    a = u(105, 125)
    return mix(s + .1, (0, brute(s, a, a * .7, [(0, "a"), (1, "u")], env(s, (0, 0), (.08, 1), (1, 0))), 1), (s * .6, snort(.2), .35))


@ses("SFX_048", "Toslayan devrilir", 3, -14)
def _():
    a = u(95, 108)
    return mix(1.35, (0, brute(.85, a * 1.2, a * .45, [(0, "a"), (.5, "o"), (1, "m")], env(.85, (0, 0), (.06, 1), (.5, .7), (1, 0)), .8), .9), (.42, thud(105, 42, .10, .6, 2.8, .7), 1.1),
               (.42, hit("kemik", 1.5, .9), .6), (.45, grains(.8, 20, burstlike(.25), "tas", (.2, .7)), .4), (.5, grains(.6, 8, burstlike(.3), "kemik", (.8, 1.4)), .35), (.75, snort(.5) * env(.5, (0, 1), (1, 0)), .3))


@ses("SFX_049", "Toslayan adımı", 3, -23)
def _():
    return mix(.3, (0, thud(118, 58, .04, .25, 2.6, .8), .7), (0, hit("kemik", 1.7, .8), .6), (0, hit("tas", 1.3, .8), .7), (.03, grains(.2, 6, burstlike(.3), "tas", (.12, .35)), .2))


# --- Mezar Bekçisi (BOS_001): lahit gibi göğüs, zincir, taş, kürek ---
def warden(sec, f0, mouth, loud=None, rough=.55, breath=.3):
    low = throat(sec, f0, mouth, breath, rough, .55, 1.9, .03, 2.8, loud)
    high = throat(sec, [(a, b * 1.51) for a, b in f0], mouth, .5, .7, 0, 1.5, .05, 2.0, loud)
    stone = scrape(sec, 160, 1400, 30, np.abs(loud) if loud is not None else None)
    return low + .30 * high + .22 * stone


def chain(sec, count=9):
    return grains(sec, count, even, "demir", (.28, .5), 1.0, .16, .8)


HALL = lambda: echo_ir(1.5, 2400)


@ses("SFX_011", "Bekçi kükrer", 2, -12)
def _():
    s = u(1.7, 1.95)
    f = u(66, 72)
    r = warden(s, [(0, f * .8), (.2, f * 1.5), (.55, f * 1.35), (1, f * .55)], [(0, "u"), (.18, "a"), (.6, "a"), (.85, "o"), (1, "m")], env(s, (0, 0), (.10, .8), (.3, 1), (.65, .85), (1, 0)))
    return conv(mix(s + .2, (0, r, 1), (0, thud(85, 40, .2, 1.2), .5), (.1, grains(s, 30, even, "tas", (.2, .8)), .22), (.05, chain(s, 12), .10)), HALL(), .4)


@ses("SFX_050", "Bekçi adımı", 4, -18)
def _():
    return mix(.8, (0, thud(98, 40, .10, .6, 3, .6), 1.1), (0, hit("tas", 2.8, .8, ring=1.4), .6), (.02, grains(.5, 12, burstlike(.25), "tas", (.2, .6)), .3), (.06, chain(.5, 6), .20), (.1, cloth(.4, .8), .25))


@ses("SFX_051", "Bekçi küreği kaldırır", 3, -17, telefon=6)
def _():
    s = u(.8, .92)
    v = warden(s, [(0, 52), (.7, 84), (1, 88)], [(0, "m"), (.5, "u"), (1, "o")], env(s, (0, 0), (.75, 1), (1, 0)), .5, .5)
    return mix(s + .1, (0, scrape(.3, 700, 5200, 120), .5), (.02, creak(.4, 420, 700, "demir", (40, 80)), .25), (.05, v, .8), (.15, chain(.6, 8), .22), (.3, whoosh(.55, 140, 480, .6, .7), .7))


@ses("SFX_052", "Bekçi küreği iner", 3, -11)
def _():
    return conv(mix(1.6, (0, thud(115, 34, .19, 1.2, 3.2, .8), 1.25), (0, hit("demir", 2.2, 1.3, 1.4, .30), .55), (0, hit("tas", 3.6, 1.3, ring=1.6), .9), (0, cracks(.12, 40, 350, 9000, burstlike(.3), .85), 1.5),
                    (.02, band(white(.6), 120, 2400, 1) * decay(.6, .12, .003), .6), (.05, grains(1.4, 44, burstlike(.22), "tas", (.25, 1.3)), .5)), HALL(), .3)


@ses("SFX_053", "Bekçi öfkelenir: yeni evre", 2, -11)
def _():
    s = 2.3
    f = u(58, 63)
    r = warden(s, [(0, f), (.12, f * 1.9), (.5, f * 1.7), (.8, f * 1.2), (1, f * .5)], [(0, "o"), (.12, "a"), (.35, "e"), (.6, "a"), (1, "u")], env(s, (0, 0), (.05, 1), (.7, .9), (1, 0)), .8, .4)
    return conv(mix(s + .3, (0, r, 1.1), (0, hit("demir", 2.6, 1.2, 2.0, .5), .35), (0, thud(90, 34, .3, 1.6), .8), (.1, grains(s, 46, even, "tas", (.25, 1.0)), .3), (.1, chain(s, 18), .16)), HALL(), .45)


@ses("SFX_054", "Bekçi yaralanır", 3, -17)
def _():
    s = u(.4, .52)
    f = u(80, 92)
    return mix(s + .1, (0, warden(s, [(0, f), (1, f * .65)], [(0, "a"), (1, "u")], env(s, (0, 0), (.1, 1), (1, 0))), 1), (.02, chain(.3, 5), .2))


@ses("SFX_055", "Bekçi yıkılır", 1, -12)
def _():
    r = warden(2.0, [(0, 105), (.15, 128), (.5, 82), (1, 30)], [(0, "a"), (.4, "o"), (.8, "u"), (1, "m")], env(2.0, (0, 0), (.04, 1), (.5, .75), (1, 0)), .85, .4)
    fall = mix(2.2, (0, thud(95, 32, .28, 1.6, 3.2, .8), 1.3), (0, hit("tas", 4.2, 1.1, ring=1.6), .8), (.02, grains(2.0, 60, burstlike(.25), "tas", (.25, 1.3)), .6), (.05, chain(1.2, 14), .3))
    shovel = bounce(1.3, "demir", 1.6, .33, .72, .6) * .5
    return conv(mix(4.4, (0, r, 1), (.9, thud(110, 45, .12, .8), .7), (1.55, fall, 1.1), (2.1, shovel, .4), (.0, bell(98, 4.0, 2.0, .3), .22)), HALL(), .45)


@ses("SFX_056", "Bekçi ölüleri çağırır", 2, -15)
def _():
    s = u(1.35, 1.75)
    rise = u(1.0, 1.16)
    chant = sum(warden(s, [(0, f), (.5, f * rise), (1, f * .94)], [(0, "u"), (u(.3, .5), "o"), (u(.6, .8), "a"), (1, "u")], env(s, (0, 0), (.3, 1), (.8, .8), (1, 0)), .3, .4) * g for f, g in ((58, 1), (87, .5)))
    return conv(mix(s + .4, (0, chant, .8), (.4, soil(1.3, 60, (.4, 1.3)), .7), (.2, band(white(1.4), 45, 200, 1.3) * env(1.4, (0, 0), (.6, 1), (1, 0)), .9)), HALL(), .4)


@ses("SFX_057", "Bekçi solur", 3, -23)
def _():
    s = u(1.0, 1.3)
    air = tv(white(s), lambda t, f: np.exp(-(np.log(f / (420 + 260 * np.sin(np.pi * np.clip(t / s, 0, 1)))) / .4) ** 2) + .25 * np.exp(-(np.log(f / 2100) / .3) ** 2), 1024) * env(s, (0, 0), (.4, 1), (1, 0))
    return mix(s + .1, (0, air, 1), (.1, warden(s - .1, [(0, 44), (1, 38)], [(0, "u"), (1, "m")], None, .7, .5), .35), (.3, chain(.6, 4), .10))


@ses("SFX_058", "canavar boşluğa düşer", 3, -19)
def _():
    s = 1.3
    a = u(190, 240)
    cry = throat(s, [(0, a), (.2, a * 1.25), (1, a * .55)], [(0, "a"), (1, "u")], .4, .5, .3, 1.05, .05, 1.8, env(s, (0, 0), (.06, 1), (.5, .3), (1, 0)))
    return conv(tv(cry, lambda t, f: 1 / (1 + (f / (6000 * np.exp(-t / .5) + 500)) ** 2), 512), echo_ir(1.1, 1600), .5) + 0


@ses("SFX_010", "düşman ölümü", 3, -16)
def _():
    return mix(.8, (0, thud(140, 60, .05, .3), .9), (0, soil(.7, 40), .9), (.05, grains(.6, 14, burstlike(.25), "kemik", (.5, 1.1)), .45), (.02, band(white(.4), 200, 2500, 1) * decay(.4, .09, .005), .5))


# --- Yetenekler: yükleme, salınım, çarpma, sönme ---
@ses("SFX_079", "yetenek yüklenir", 3, -20)
def _():
    s = .34
    rise = sum(np.sin(TAU * np.cumsum(f * (1 + .5 * (T(s) / s) ** 2)) / SR) / k for k, f in ((1, 220), (2, 331), (3, 442)))
    return mix(s + .12, (0, whoosh(s, 300, 1900, .4, .85), 1), (0, rise * env(s, (0, 0), (.9, 1), (1, 0), bend=2), .16), (.03, cracks(s - .05, 14, 2000, 9000, lambda n: np.sqrt(even(n))), .6), (0, cloth(.3, 1.2), .3))


@ses("SFX_080", "Işık Patlaması salınır", 3, -13)
def _():
    s = 1.2
    ring = [(.0, bell(f * u(.995, 1.005), .9, 2.0, .1), g * u(.5, 1.7)) for f, g in ((440, .16), (659, .10), (880, .07))]
    fall, wide = u(.05, .10), u(4800, 8200)
    boom = tv(white(s), lambda t, f: bp(f, 50, 200 + wide * np.exp(-t / fall), 1.1), 512) * decay(s, u(.14, .23), .002)
    return mix(s, (0, boom, 1.5), (0, thud(150, 42, .13, .9, 3, .4), 1.0), *ring, (.05, fire(.9, 50) * env(.9, (0, 1), (1, 0), bend=2), .6), (.04, grains(.9, 20, burstlike(.25), "tas", (.15, .7)), .3))


@ses("SFX_081", "koli fırlatılır", 3, -18)
def _():
    return mix(.5, (0, cloth(.25, 1.2, 3), .6), (.03, whoosh(.4, 220, 900, .6, .4), 1), (.01, hit("tahta", .8, .6), .35), (.05, creak(.2, 500, 800, "tahta", (50, 90)), .12))


@ses("SFX_082", "koli patlar: tahta, çivi, mektup", 4, -13)
def _():
    paper = band(white(.8), 1800, 8500, 1) * slow(.8, 40, 0, 1) ** 2 * env(.8, (0, 0), (.2, 1), (1, 0))
    return mix(1.15, (0, thud(135, 48, .09, .6, 3, .5), 1.0), (0, hit("tahta", 1.7, 1.4, ring=1.4), 1), (0, hit("tahta", 1.0, 1.3), .7), (0, cracks(.12, 34, 500, 9000, burstlike(.25), .9), 1.6),
               (.03, grains(.9, 22, burstlike(.25), "tahta", (.3, .9)), .55), (.06, grains(.8, 7, burstlike(.35), "demir", (.14, .22), 1, .12), .25), (.10, paper, .22), (.0, fire(.6, 60) * decay(.6, .14), .5))


@ses("SFX_083", "Fren İzi başlar: taban taşa sürter, kıvılcım", 3, -15)
def _():
    s = u(.75, .9)
    squeal = tv(white(s), lambda t, f: np.exp(-(np.log(f / (1250 - 420 * np.clip(t / s, 0, 1))) / .05) ** 2) + .5 * np.exp(-(np.log(f / (2500 - 800 * np.clip(t / s, 0, 1))) / .05) ** 2), 1024)
    return mix(s + .1, (0, scrape(s, 500, 6500, 140, env(s, (0, 0), (.06, 1), (1, 0), bend=1.3)), 1), (0, peak(squeal) * env(s, (0, 0), (.1, 1), (1, 0), bend=1.6), .22), (.02, cracks(s, 40, 2000, 11000, burstlike(.4)), .8),
               (.05, fire(s - .05, 40) * env(s - .05, (0, 0), (.2, 1), (1, 0)), .8))
