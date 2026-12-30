"""4. perdenin canavarları (GDD 17): boşalan su, inen damga, ağzını kapayan fener, midyeli kabuk, yanan mektuplar, cam olan cüruf, kurulan yay, çınlayan ibre, içi boş kumaş.
Hepsi kısa ve küçüktür; ton ve katmanla çoğaltılır (data/ses_olaylari.json)."""
from sentez import *
from sesler_dunya import ses


@ses("SFX_223", "memur: suyun içinden boğuk nefes, kabarcık", 2, -20)
def _():
    s = u(.75, .95)
    return mix(s + .1, (0, band(white(s), 160, 900, 1.4) * slow(s, u(9, 13), .15, 1) * env(s, (0, 0), (.2, 1), (.7, .6), (1, 0)), .8), *[(u(.05, s - .2), thud(u(300, 520), u(700, 980), .03, .09, 1.2, .1), u(.2, .5)) for _ in range(7)])


@ses("SFX_224", "damga iner: tahta sap, ıslak kâğıt", 2, -15)
def _():
    return mix(.42, (0, hit("tahta", u(.8, 1.0), 1.6, .12, .3), 1), (.004, thud(150, 62, .04, .2, 2.4, .6), .9), (.012, band(white(.14), 600, 3800) * decay(.14, .03), .5), (.05, cloth(.2, 1.4, 8), .35))


@ses("SFX_225", "sahte fener: taş ağız açılır, dişler kapanır", 2, -15)
def _():
    return mix(.8, (0, scrape(.32, 180, 1400, 70), .5), (.05, creak(.3, 260, 520, "demir", (30, 60)), .3), (.36, hit("tas", u(.9, 1.1), 1.7, .2, .3), 1), (.365, thud(120, 46, .06, .3, 2.6, .6), .8), (.4, grains(.3, 14, burstlike(1.0), "tas", (.05, .15)), .3))


@ses("SFX_226", "midye kabuğu darbeyi tutar", 3, -17)
def _():
    return mix(.4, (0, hit("tas", u(.6, .8), 1.8, .1, .25), 1), (.002, hit("tahta", u(.5, .7), 1.4, .08, .25), .5), (.01, grains(.22, 9, burstlike(1.2), "tas", (.03, .09)), .35))


@ses("SFX_227", "kabuk kırılır: yük yarılır, midyeler saçılır", 1, -13)
def _():
    return mix(1.4, (0, thud(110, 38, .09, .5, 2.8, .8), .9), (0, cracks(.35, 16, 500, 3600), .8), (.02, hit("tahta", 1.6, 1.8, .25, .5), .8), (.08, grains(1.0, 46, burstlike(1.1), "tas", (.05, .22)), .6), (.12, creak(.4, 300, 140, "tahta", (24, 12)), .3))


@ses("SFX_228", "sandık yere çalınır", 1, -13)
def _():
    return mix(1.1, (0, thud(96, 34, .11, .6, 2.8, .8), 1), (.004, hit("tahta", 1.9, 1.7, .3, .5), .9), (.03, hit("demir", .8, 1.0, .2, .4), .3), (.05, band(white(.7), 300, 2600, 1.2) * env(.7, (0, 0), (.05, 1), (1, 0)), .4), (.1, grains(.6, 18, burstlike(1.2), "tas", (.05, .16)), .35))


@ses("SFX_229", "kâtip okur: kâğıt hışırtısı, kor nefesi", 2, -20)
def _():
    s = u(.8, 1.0)
    return mix(s + .1, (0, fire(s, 20, .7) * env(s, (0, 0), (.25, 1), (.7, .7), (1, 0)), .8), (0, cloth(s * .8, 1.7, 14), .4), (.05, band(white(s), 900, 2600, 1.3) * slow(s, u(13, 17), .0, 1) * env(s, (0, 0), (.2, 1), (1, 0)), .35))


@ses("SFX_230", "beş mektup birden tutuşup uçar", 1, -15)
def _():
    return mix(.9, (0, whoosh(.5, 220, 2400, .9, .25), 1), *[(k * .035, cloth(.12, 1.6, 9), .4) for k in range(5)], (.05, fire(.7, 34, 1.0) * env(.7, (0, 0), (.1, 1), (1, 0)), .8), (0, thud(150, 62, .05, .2, 2.2, .5), .4))


@ses("SFX_231", "cüruf: koyu fokurtu, altında kor", 2, -18, telefon=6.5)
def _():
    s = u(.85, 1.05)
    return mix(s + .1, *[(u(0, s - .25), thud(u(70, 110), u(150, 220), .06, .2, 1.8, .4), u(.4, .9)) for _ in range(6)], (0, fire(s, 12, 1.0) * env(s, (0, 0), (.2, 1), (1, 0)), .5), (0, band(white(s), 60, 260, 1.4) * slow(s, 5, .3, 1) * env(s, (0, 0), (.2, 1), (1, 0)), .6))


@ses("SFX_232", "cüruf ayrılır ve cam olur: gerilme, çatlama", 1, -15)
def _():
    return mix(1.3, (0, creak(.6, 420, 1500, "demir", (40, 90)), .5), (0, band(white(.7), 200, 1600) * env(.7, (0, 0), (.7, 1), (1, 0)), .3), (.6, cracks(.3, 14, 1500, 7000), .9), (.62, hit("cam", .8, 1.6, .3, .8), .9), (.66, grains(.5, 20, burstlike(1.1), "cam", (.04, .14)), .5))


@ses("SFX_233", "tık: pirinç diş oturur", 2, -20)
def _():
    return mix(.16, (0, hit("demir", u(.22, .27), 1.6, .05, .25), 1), (.001, hit("tahta", .3, 1.4, .04, .2), .7), (.0, thud(320, 160, .012, .06, 2.0, .4), .5))


@ses("SFX_234", "yay boşalır: gittikçe pesleşen vızıltı, son tık", 1, -16)
def _():
    t, out, gap, k = 0.0, [], .018, 0
    while t < 1.15:
        out.append((t, hit("demir", .25 + t * .35, 1.3, .06, .3), .7 - .3 * t)); t += gap; gap *= 1.075; k += 1
    return mix(1.75, *out, (0, creak(1.1, 900, 190, "demir", (80, 14)), .3), (1.55, hit("demir", .3, 1.5, .1, .4), .8))


@ses("SFX_235", "ibre çınlar: çelik çeliğe", 2, -15)
def _():
    f = u(1900, 2200)
    return mix(.95, (0, hit("demir", u(.4, .5), 1.9, .12, .8), .8), (.0, bell(f, .9, .5, 1.4), .5), (.0, bell(f * 1.507, .6, .5, 1.2), .3), (.0, whoosh(.16, 1200, 6000, .8, .3), .35))


@ses("SFX_236", "boş üniforma: kumaş savrulur, düğme şıkırdar", 2, -19)
def _():
    return mix(.7, (0, cloth(.45, .9, 6), 1), (.05, whoosh(.35, 160, 900, .9, .4), .5), *[(u(.1, .5), hit("demir", u(.12, .2), .8, .06, .3), u(.12, .3)) for _ in range(4)])
