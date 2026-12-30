"""Dünya sesleri: ayak, kumaş, fener, taş, yıkım, tuzak. Her tarif her çağrıda başka çeşit verir."""
from sentez import *

SES = {}


def ses(kimlik, ad, cesit, duzey=-17.0, **ek):
    def sar(f):
        SES[kimlik] = (ad, cesit, duzey, f, ek)
        return f
    return sar


# --- Kahramanın adımları: topuk, sonra burun; zemin araya kendi sesini koyar ---
def heel(weight=1.0):
    return peak(thud(150, 78, 0.022, 0.12, 2.6, 0.5)) * weight


@ses("SFX_013", "adım: taş", 5, -20)
def _():
    toe = u(0.055, 0.085)
    return mix(0.3, (0, heel(.5), 1), (0, hit("tas", 0.9, .8), .9), (0.003, hit("deri", 0.7), .7),
               (toe, hit("tas", .7, .5), .45), (toe - 0.01, scrape(0.07, 2200, 7000, 90), .22), (0.02, grains(0.16, 5, even, "tas", (.12, .3)), .25))


@ses("SFX_014", "adım: toprak", 5, -20)
def _():
    toe = u(0.06, 0.09)
    crunch = lambda s, g: band(cracks(s, 60, 500, 4200, burstlike(.3), 1.5), 250, 5000) * g
    return mix(0.32, (0, heel(.9), 1), (0, band(white(.09), 180, 1500, 1.2) * decay(.09, .022, .004), .5), (0.004, crunch(.11, 1.0), 1),
               (toe, crunch(.13, .8), 1), (toe, heel(.35), 1), (toe + .02, grains(.12, 4, even, "tas", (.1, .25)), .12))


@ses("SFX_015", "adım: ot ve yaprak", 4, -22)
def _():
    sec = .30
    rustle = band(white(sec), 1600, 7500, 1.1) * slow(sec, 45, .05, 1) * env(sec, (0, 0), (.1, 1), (.35, .35), (.5, .7), (1, 0))
    return mix(.34, (0, heel(.35), 1), (0, rustle, .5), (.01, cracks(.24, 14, 900, 6500, burstlike(.35)), .9), (u(.05, .12), hit("tahta", .22, .5), .3))


@ses("SFX_016", "adım: tahta", 4, -20)
def _():
    toe = u(.06, .09)
    return mix(.42, (0, heel(.6), 1), (0, hit("tahta", u(.9, 1.2), .8, ring=1.5), 1), (.002, hit("deri", .7), .5), (toe, hit("tahta", .8, .5), .45),
               (.05, creak(.26, 420, 640, "tahta", (30, 55)), u(.02, .10)))


@ses("SFX_017", "adım: moloz", 4, -20)
def _():
    sec = .36
    return mix(sec, (0, heel(.5), 1), (0, grains(.2, 26, burstlike(.28), "tas", (.14, .55)), .5), (.07, grains(.2, 14, burstlike(.4), "tugla", (.2, .5)), .4),
               (.0, band(white(.16), 700, 5000) * decay(.16, .04, .005), .12))


@ses("SFX_018", "ayak sürtmesi: duruş ve dönüş", 3, -23)
def _():
    s = u(.16, .24)
    return mix(.34, (0, scrape(s, 700, 5200, 80), .7), (.02, grains(s, 9, even, "tas", (.1, .25)), .25), (s * .7, heel(.4), .8))


@ses("SFX_019", "pelerin hışırtısı", 4, -26)
def _():
    s = u(.34, .5)
    return mix(s + .04, (0, cloth(s, u(.8, 1.2), u(2, 4)), 1), (u(.05, .15), hit("deri", .5, .4), .10))


@ses("SFX_020", "fener gıcırtısı", 4, -25)
def _():
    s = u(.30, .5)
    return mix(s + .3, (0, creak(s, u(1150, 1400), u(1500, 1900), "demir", (45, 80)), .6), (s * .5, creak(s * .6, 900, 1200, "demir", (30, 50)), .3),
               (s * .8, hit("demir", .35, .4, .4, .4), .16))


@ses("SFX_021", "atılma sonu yere basış", 3, -19)
def _():
    return mix(.42, (0, peak(thud(170, 70, .035, .2, 2.6, .5)), .9), (.0, hit("deri", 1.0), .5), (.02, scrape(.24, 600, 5500, 90, env(.24, (0, 1), (1, 0), bend=1.6)), .5),
               (.03, grains(.26, 12, burstlike(.3), "tas", (.12, .35)), .25), (.05, cloth(.3), .35))


@ses("SFX_003", "atılma", 3, -18)
def _():
    s = u(.30, .36)
    return mix(.46, (0, heel(.8), .8), (0, whoosh(s, 260, u(1100, 1500), .55, .35), 1), (.02, cloth(s + .06, 1.3, 5), 1.1), (.0, grains(.15, 7, burstlike(.3), "tas", (.12, .3)), .2),
               (s * .6, hit("demir", .3, .4, .25, .25), .06))


# --- Çöken zemin ---
@ses("SFX_004", "karo uyarı", 3, -17)
def _():
    s = u(.75, .95)
    up = env(s, (0, .25), (.8, 1), (1, 0))
    return mix(s + .1, (0, band(white(s), 45, 260, 1.4) * slow(s, 24, .2, 1) * up, 1.6), (0, cracks(s, 34, 300, 4800, lambda n: np.sqrt(even(n)), 1.0) * up, 1.8),
               (0, grains(s, 22, lambda n: np.sqrt(even(n)), "tas", (.2, .7)), .30), (0, hit("tas", 2.4, .7, ring=1.4), .7), (.1, scrape(s - .15, 220, 1600, 45), .7))


@ses("SFX_005", "karo düşüş", 4, -15)
def _():
    s = 1.15
    return mix(s, (0, hit("tas", 3.0, 1.0, ring=1.6), .9), (0, thud(120, 46, .10, .6, 2.6, .5), .8), (.01, cracks(.3, 40, 250, 5000, burstlike(.25), 1.0), 1.3),
               (.05, scrape(.5, 160, 1300, 40, env(.5, (0, 1), (1, 0), bend=1.3)), .9), (.05, grains(1.0, 30, burstlike(.3), "tas", (.25, 1.1)), .42),
               (.25, whoosh(.8, 700, 180, .7, .1), .25))


@ses("SFX_062", "karo yerine oturur", 3, -20)
def _():
    return mix(.7, (0, scrape(.28, 200, 1500, 45), .8), (.24, hit("tas", 2.6, .7, ring=1.5), 1), (.24, thud(130, 60, .05, .3), .7), (.27, grains(.35, 8, burstlike(.3), "tas", (.15, .4)), .2))


# --- Yıkım ---
@ses("SFX_059", "sütun çatlar", 3, -15)
def _():
    s = u(.7, .9)
    return mix(s, (0, hit("tas", 1.5, 1.4, ring=1.3), 1.1), (0, cracks(.05, 14, 700, 11000, burstlike(.3), .9), 1.6), (.03, cracks(s - .05, 46, 350, 7000, burstlike(.3), 1.0), 1.5),
               (.05, thud(100, 52, .08, .5), .6), (.1, grains(s - .15, 18, burstlike(.4), "tas", (.2, .7)), .35), (.12, creak(s - .2, 150, 260, "tahta", (18, 34)), .22))


@ses("SFX_060", "sütun devrilir: inilti ve rüzgâr", 3, -17)
def _():
    s = u(1.1, 1.3)
    return mix(s + .1, (0, creak(s * .8, u(95, 120), u(170, 220), "tahta", (14, 40)), .8), (0, band(white(s), 40, 240, 1.4) * env(s, (0, .2), (.8, 1), (1, 0)), 1.1),
               (.2, whoosh(s - .2, 150, 620, .7, .85), 1.0), (0, grains(s, 26, even, "tas", (.2, .8)), .32), (0, scrape(s * .8, 180, 1100, 30), .5))


@ses("SFX_061", "taş düşüş ıslığı", 3, -21)
def _():
    s = u(.42, .5)

    def g(t, f):
        p = np.clip(t / s, 0, 1)
        c = 1500 - 850 * p ** 1.5
        return np.exp(-(np.log(f / c) / .16) ** 2) * .8 + np.exp(-(np.log(f / (c * .42)) / .5) ** 2)
    return tv(white(s), g, 512) * env(s, (0, .05), (.92, 1), (1, 0), bend=1.7) * (1 + .3 * np.sin(TAU * 23 * T(s)))


@ses("SFX_063", "küçük taş çarpar", 5, -19)
def _():
    return mix(.6, (0, bounce(.55, "tas", u(.45, .9), u(.09, .16)), 1), (0, thud(180, 90, .02, .12), .4), (.01, grains(.3, 6, burstlike(.3), "tas", (.12, .3)), .25))


@ses("SFX_064", "iri taş çarpar", 4, -13)
def _():
    s = 1.3
    return mix(s, (0, thud(125, 38, .14, .9, 3.0, .7), 1.1), (0, hit("tas", 3.6, 1.2, ring=1.6), 1), (0, cracks(.1, 34, 400, 9000, burstlike(.3), .9), 1.5),
               (.02, band(white(.5), 150, 2600, 1) * decay(.5, .10, .003), .55), (.05, grains(1.1, 38, burstlike(.22), "tas", (.25, 1.2)), .5), (.10, bounce(.9, "tas", 1.7, .2, .7, .5), .4))


@ses("SFX_065", "döküntü: moloz akar", 5, -21)
def _():
    s = u(.8, 1.3)
    return mix(s, (0, grains(s, 40, burstlike(.3), "tas", (.16, .7)), .6), (0, grains(s, 18, burstlike(.35), "tugla", (.25, .8)), .35), (0, band(white(s), 900, 5200, 1) * env(s, (0, 0), (.1, 1), (1, 0), bend=2), .06))


@ses("SFX_066", "üstten kum ve toz sızar", 4, -27)
def _():
    s = u(.8, 1.2)
    sand = band(white(s), 2200, 9000, 1.2) * slow(s, 26, .25, 1) * env(s, (0, 0), (.2, 1), (.6, .7), (1, 0))
    return mix(s, (0, sand, .4), (0, cracks(s, 70, 1500, 9000, None, 1.7), .8), (.1, grains(s - .1, 7, even, "tas", (.1, .3)), .22))


@ses("SFX_067", "fener kırılır: cam, demir, yağ", 3, -16)
def _():
    return mix(1.2, (0, hit("demir", 1.1, 1.0, .9, .28), .7), (.0, hit("cam", 1.0, 1.4), .7), (.004, cracks(.05, 20, 2500, 13000, burstlike(.3), .9), 1.1),
               (.02, grains(.7, 26, burstlike(.28), "cam", (.35, 1.0), 1.5, .8), .5), (.12, bounce(.8, "demir", .6, .17, .66, .5) * .5, .35),
               (.10, fire(.8, 30) * env(.8, (0, 0), (.12, 1), (1, 0), bend=1.6), .5))


@ses("SFX_068", "vazo kırılır", 3, -17)
def _():
    return mix(.8, (0, hit("comlek", 1.8, 1.0, ring=2.2), 1), (0, cracks(.04, 16, 900, 9000, burstlike(.3), .9), 1.2), (.015, grains(.6, 30, burstlike(.22), "comlek", (.3, 1.1)), .6),
               (.05, bounce(.6, "comlek", .8, .11, .7, .6), .3))


@ses("SFX_069", "mum söner", 3, -28)
def _():
    s = u(.38, .5)
    return mix(s, (0, band(white(.06), 250, 1500, 1) * decay(.06, .015, .004), 1), (.03, band(white(s - .05), 2500, 9500, 1.2) * decay(s - .05, .10, .015), .35), (.02, cracks(.25, 6, 1500, 7000), .35))


@ses("SFX_070", "mezar taşı kırılır", 4, -16)
def _():
    return mix(1.0, (0, hit("tas", 1.9, 1.2, ring=1.5), 1.1), (0, cracks(.06, 20, 500, 9000, burstlike(.3), .9), 1.4), (.0, thud(140, 62, .05, .3), .7),
               (.06, hit("tas", 1.4, .8), .6), (.05, grains(.85, 26, burstlike(.25), "tas", (.2, .9)), .5), (u(.18, .26), hit("tas", 2.2, .8, ring=1.4), .55), (u(.2, .28), thud(120, 60, .04, .3), .4))


@ses("SFX_071", "ağaç kökünden sökülür", 3, -16)
def _():
    s = 1.3
    return mix(s, (0, creak(.8, u(170, 210), u(300, 380), "tahta", (22, 60)), .9), (.05, cracks(.9, 40, 350, 5200, even, 1.0), 1.7), (.45, hit("tahta", 1.6, 1.3, ring=1.3), .9),
               (.45, cracks(.08, 16, 500, 8000, burstlike(.3), .9), 1.4), (.55, band(white(.7), 1400, 7000, 1) * slow(.7, 30, .05, 1) * env(.7, (0, 0), (.2, 1), (1, 0)), .25),
               (.5, grains(.7, 18, burstlike(.3), "toprak", (.4, 1)), .4))


# --- Tuzaklar ---
@ses("SFX_009", "tuzak", 3, -17)
def _():
    return mix(.6, (0, hit("demir", 1.2, .9, .5, .12), .9), (.0, hit("tas", 1.4, .8), .6), (.03, creak(.22, 700, 1100, "demir", (70, 130)), .3), (.09, hit("demir", .8, 1.1, .4, .14), .7))


@ses("SFX_072", "plaka çöker", 3, -19)
def _():
    return mix(.6, (0, scrape(.13, 250, 2000, 60), .8), (.10, hit("tas", 2.0, .8), .9), (.11, hit("demir", .6, .8, .3, .12), .55), (.13, creak(.35, 900, 1500, "demir", (55, 110)), .35), (.12, grains(.3, 9, even, "tas", (.1, .3)), .2))


@ses("SFX_073", "dikenler fırlar", 3, -15)
def _():
    blades = [(.012 * n + u(0, .006), hit("demir", u(.45, .7), 1.4, .7, .30), .42) for n in range(4)]
    return mix(.9, (0, whoosh(.12, 900, 4200, .5, .6), .8), *blades, (.03, hit("tas", 1.8, 1.1), .7), (.03, thud(150, 70, .04, .25), .6), (.04, scrape(.10, 2500, 9000, 200), .35),
               (.05, grains(.5, 14, burstlike(.25), "tas", (.15, .5)), .3))


@ses("SFX_074", "alev tutuşur", 2, -16, bas=-34)
def _():
    s = 1.0
    puff = tv(white(s), lambda t, f: bp(f, 60, 240 + 2600 * np.exp(-((t - .10) / .10) ** 2), 1.2), 512) * env(s, (0, 0), (.09, 1), (.3, .5), (1, 0), bend=1.4)
    return mix(s, (0, cracks(.06, 9, 2000, 10000), .6), (.02, puff, 1.6), (.03, thud(95, 50, .09, .5), .5), (.1, fire(.9, 34) * env(.9, (0, 0), (.1, 1), (1, 0)), .7))


@ses("SFX_075", "alev yanar", 3, -21)
def _():
    s = u(1.1, 1.3)
    return fire(s, 30) * env(s, (0, 0), (.12, 1), (.8, .9), (1, 0))


@ses("SFX_076", "alev söner", 2, -22)
def _():
    s = .9
    fade = tv(white(s), lambda t, f: bp(f, 50 + 900 * np.clip(t / s, 0, 1), 500 + 5000 * np.exp(-t / .2), 1), 512) * env(s, (0, 1), (.25, .5), (1, 0), bend=1.5)
    return mix(s, (0, fade, 1), (.1, cracks(.7, 12, 900, 6000, burstlike(.4)), .6))


@ses("SFX_077", "sarkaç çan sallanır", 3, -22)
def _():
    s = u(.75, .9)
    return mix(s + .1, (0, whoosh(s, 130, 520, .6, .5), 1), (.05, creak(s * .8, u(300, 360), u(420, 520), "demir", (24, 46)), .35), (s * .35, bell(u(205, 212), .8, 3, 0)[:int(.5 * SR)], .05))


@ses("SFX_078", "sarkaç çan vurur", 2, -13)
def _():
    return mix(2.2, (0, bell(u(196, 220), u(2.2, 3.0), u(.8, 1.7)), 1.1), (0, thud(u(120, 165), 60, .05, .3), u(.5, 1.0)), (0, hit("deri", u(1.1, 1.8)), .5), (.02, grains(.4, 8, burstlike(.3), "tas", (.15, .4)), .15)) * env(2.2, (0, 1), (.7, .6), (1, 0))


# --- Geçitler ---
@ses("SFX_098", "geçit açılır", 1, -17)
def _():
    s = 2.0
    hum = sum(np.sin(TAU * f * T(s) + .6 * np.sin(TAU * (.7 + k * .23) * T(s))) / (k + 1) for k, f in enumerate((73.4, 110, 146.8, 220.6)))
    air = tv(white(s), lambda t, f: np.exp(-(np.log(f / (300 + 1500 * np.sin(np.pi * np.clip(t / s, 0, 1)) ** 2)) / .35) ** 2), 1024)
    return conv(mix(s, (0, hum * env(s, (0, 0), (.45, 1), (1, 0)), .22), (0, air * env(s, (0, 0), (.4, 1), (1, 0), bend=1.4), .8), (.05, grains(1.2, 16, even, "cam", (.5, 1.2), 1.6, 1.5), .10),
                    (.75, thud(90, 40, .16, .9), .7)), echo_ir(1.0), .35)


@ses("SFX_099", "geçit taşı uyanır", 1, -18)
def _():
    s = 1.8
    tones = [(.12 * n, bell(f, 1.3, 2.4, .1), .25) for n, f in enumerate((293.7, 349.2, 440))]
    return conv(mix(s, (0, scrape(.5, 160, 1200, 40), .5), (.4, hit("tas", 2.6, .8, ring=1.5), .6), *tones, (.1, band(white(1.4), 120, 700, 1) * env(1.4, (0, 0), (.4, 1), (1, 0)), .5)), echo_ir(.9), .3)


@ses("SFX_100", "merdivenden iniş", 1, -18)
def _():
    steps = []
    for n in range(6):
        steps.append((n * .27 + u(-.015, .015), mix(.3, (0, heel(.7), 1), (0, hit("tas", 1.1, .8), .9), (.07, hit("tas", .7, .5), .35)), 1 - n * .13))
    return conv(mix(2.0, *steps, (.1, cloth(.5), .3), (.9, cloth(.6), .2)), echo_ir(1.3, 2200), .5) * 1.0
