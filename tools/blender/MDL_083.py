"""MDL_083 Shiftman / Vardiyacı (ENM_020, beli kopuk hâli ENM_026): donma anı ona sağından çarptı, her şeyi o anda kaldı: atkısı uçarken, çayı kupadan sıçrarken,
kaskındaki alev yatmışken. Göğsünde adı kazınmış 23 numaralı plaka, cebinde pulu yapıştırılmış ama yollanmamış mektup ("To Mina, top of the hill"). Sol çizmesi
hâlâ koparıp getirdiği zemin buzunun içinde: işine dönmek için kendini yerden sökmüş.
Klipler: idle run attack hit die + freeze (sallarken heykel olur) thaw (buzu kırıp kalkar) crawl (belden aşağısı yok, döngü). Atlas MDL_084 ile ortak: assets/textures/vardiya_*."""
import sys, pathlib
sys.path.insert(0, str(pathlib.Path(__file__).parent))
from ocak import *

def shiftman():
    COAT = kiragi(paint("s_ceket", "0e0b10", "3c2c26", "85644a", scale=2.2, stroke=(2, 2, .5), bump=.7, edge=.8, stain="2a2a58", crack=.2), .30)
    PANTS = kiragi(paint("s_pantolon", "0f1118", "303648", "616b84", scale=2.4, stroke=(2, 2, .4), bump=.6, edge=.7), .28)
    BOOT = kiragi(paint("s_cizme", "0b090c", "2f2422", "6f5644", scale=2.6, edge=.9, crack=.4), .5); SKIN = kiragi(paint("s_deri", "33485c", "7f9aa8", "c8dce2", scale=2.6, edge=.6), .6)
    HAT = kiragi(paint("s_kask", "1a130c", "5e4526", "a8824c", scale=2.4, edge=1.0, crack=.4, stain="4a2a20"), .28); SCARF = kiragi(paint("s_atki", "3c2a10", "8c6a2c", "d2ac5c", scale=2.8, stroke=(3, 3, .5), edge=.8), .35)
    WOOD = paint("s_sap", "20150e", "6b4c30", "ad8658", scale=3, stroke=(2, 2, .4), edge=.9); IRON = kiragi(paint("s_demir", "14161c", "4a505c", "aeb6c0", scale=2.6, edge=1.0, stain="8a4a22"), .5)
    ICE = buz("s_buz"); DARK = paint("s_kara", "040408", "0a0a12", "14141e", edge=.1); BRASS = paint("s_pirinc", "3a2410", "9a6c2e", "f0c878", scale=3, edge=.9); PAPER = paint("s_kagit", "7a6c52", "c8b88e", "f2e6c2", scale=2, edge=.7, bump=.2); TEA = paint("s_cay", "3a1c0c", "8a5426", "e6c08a", scale=3, edge=1.0, bump=.3)
    EYE, FLAME = light("goz", "3dff9a"), light("alev", DONUK)
    damga(BRASS, PLAKA, (-.105, -.275, .885), (-.25, -1, .3), (0, 0, 1), .185, .185, .1); damga(PAPER, OCAK_ZARF, (.125, -.29, .93), (.2, -1, .3), (0, 0, 1), .20, .15, .12, don=.18)
    b = Beden("MDL_083", {"kok": (None, (0, 0, 0)), "govde": ("kok", (0, .05, .56)), "gogus": ("govde", (0, .06, .74)), "kafa": ("gogus", (0, -.10, 1.05)), "goz": ("kafa", (0, -.25, 1.09)), "atki": ("gogus", (.12, .02, 1.05)), "atki2": ("atki", (.42, .07, 1.10)),
        "kol_sol": ("gogus", (.23, -.02, .98)), "on_sol": ("kol_sol", (.34, -.05, .74)), "el_sol": ("on_sol", (.35, -.30, .68)), "kol_sag": ("gogus", (-.23, -.02, .98)), "on_sag": ("kol_sag", (-.36, -.04, .76)), "el_sag": ("on_sag", (-.38, -.28, .80)),
        "but_sol": ("govde", (.11, .05, .54)), "diz_sol": ("but_sol", (.13, .0, .30)), "but_sag": ("govde", (-.11, .05, .54)), "diz_sag": ("but_sag", (-.13, .0, .30)), "etek": ("govde", (0, .05, .60)), "buz": ("gogus", (0, .06, .80)), "buz_yer": ("kok", (0, .05, -.10)), "kopuk": ("govde", (0, .05, .52))})
    # Beli bükük gövde, yakası kalkık kalın ceket
    b.koy(put(tube([(V((0, .05, .50)), .165), (V((0, .06, .62)), .185), (V((0, .08, .80)), .225), (V((0, .02, .97)), .215), (V((0, -.06, 1.06)), .13)], COAT, 9, .012), scale=(1.12, 1, 1)), chain(["govde", "gogus"], .1))
    for i, (w, l) in enumerate(((-2.4, .23), (-.9, .24), (.55, .30), (2.0, .27))): # Etek dört parça; rüzgârın itip dondurduğu yana kalkık
        rows = [[V((math.sin(w + a) * r * 1.12 + (1 - z) * 0 + sx, .05 - math.cos(w + a) * r, z)) for a in (-.72, 0, .72)] for r, z, sx in ((.185, .62, 0), (.235, .62 - l * .55, .02), (.27, .62 - l, .07))]; b.koy(yaprak(rows, COAT, .010), "etek")
    b.koy(tube([(V((math.cos(a) * .205, .05 + math.sin(a) * .19, .60 + .01 * math.sin(a * 3))), .024) for a in [math.tau * k / 9 for k in range(10)]], BOOT, 4), "govde"); b.koy(put(block((.07, .03, .06), BRASS, 0, 0, 0), (0, -.16, .60)), "govde")
    # Baş: kaskın altındaki koyulukta iki yeşil nokta; bıyığı yana donmuş
    b.koy(put(orb(.135, SKIN, 1, .006, scale=(.95, .95, 1.12)), (0, -.17, 1.09)), "kafa"); b.koy(put(orb(.108, DARK, 1, 0, scale=(1.05, .55, .55)), (0, -.245, 1.115)), "kafa")
    for s in (-1, 1): b.isi(put(orb(.031, EYE, 1, 0, scale=(1.15, .6, .8)), (s * .05, -.305, 1.112)), "goz")
    b.koy(put(orb(.045, SKIN, 1, 0, scale=(.8, 1, 1)), (0, -.305, 1.065)), "kafa")
    for x, l in ((-.055, .10), (.0, .15), (.05, .22)): b.koy(diken((x, -.285, 1.015), (x + l, -.30, .955 - l * .12), .03, ICE, 4), "kafa") # Sağdan sola yatık buz bıyık
    b.koy(put(lathe([(.225, 0), (.235, .018), (.165, .045), (.155, .12), (.095, .185), (.03, .205)], HAT, 11, .004), (0, -.15, 1.135), (-.16, .06, 0)), "kafa")
    b.koy(put(block((.035, .27, .03), HAT, 0, 0, 0), (0, -.13, 1.335), (-.16, 0, 0)), "kafa")
    b.koy(tr(lathe([(.05, 0), (.055, .05), (.035, .06)], BRASS, 7, 0), yonel((0, -.285, 1.235), (0, -1, .25))), "kafa"); b.isi(diken((.0, -.345, 1.24), (.13, -.35, 1.275), .034, FLAME, 4, .35), "kafa") # Yatmış, donmuş alev
    # Atkı: uçarken donmuş; saçakları buz
    b.koy(tube([(V((math.cos(a) * .15, -.06 + math.sin(a) * .15, 1.035 + .02 * math.sin(a))), .052) for a in [math.tau * k / 7 for k in range(8)]], SCARF, 5), "gogus")
    w = [(.10, .03, 1.03, .07), (.27, .08, 1.10, .085), (.45, .05, 1.07, .095), (.64, .12, 1.15, .11)]
    b.koy(yaprak([[V((x, y, z + s * h)) + V((0, s * .02, 0)) for s in (-1, 0, 1)] for x, y, z, h in w], SCARF, .010), chain(["atki", "atki2"], .06))
    for z in (-.09, -.03, .04, .09): b.koy(diken((.63, .12, 1.15 + z), (.63 + R(.08, .15), .13, 1.15 + z * 1.1 - .01), .022, ICE, 3), "atki2")
    # Kollar. Sol elde kupa: çay havada; sağ elde kazma
    for n, s, el, wr in (("sol", 1, (.34, -.05, .74), (.35, -.30, .68)), ("sag", -1, (-.36, -.04, .76), (-.38, -.28, .80))):
        b.koy(tube([(V((s * .17, .01, 1.0)), .09), (V((s * .26, -.02, .94)), .095), (V(el), .078), (V(el).lerp(V(wr), .75), .072)], COAT, 6, .006), chain(["gogus", "kol_" + n, "on_" + n], .06)); b.koy(put(orb(.066, SKIN, 1, .005), V(wr)), "el_" + n)
    b.koy(put(lathe([(.045, 0), (.055, .09)], IRON, 7, 0), (.37, -.345, .67), (0, .35, 0)), "el_sol")
    b.koy(tube([(V((.40, -.345, .75)), .034), (V((.47, -.36, .86)), .030), (V((.58, -.37, .90)), .022), (V((.66, -.36, .84)), .026)], TEA, 5), "el_sol"); b.koy(put(orb(.024, TEA, 0, 0), (.72, -.36, .92)), "el_sol"); b.koy(diken((.52, -.365, .88), (.62, -.37, .98), .018, TEA, 3), "el_sol")
    b.koy(tube([(V((-.40, -.36, .30)), .024), (V((-.385, -.28, .80)), .022), (V((-.365, -.18, 1.38)), .026)], WOOD, 5), "el_sag")
    P = V((-.365, -.18, 1.36)); b.koy(tube([(P + V((-.33, -.05, -.10)), .006), (P + V((-.18, -.02, -.005)), .032), (P, .048), (P + V((.18, .02, .0)), .032), (P + V((.31, .05, -.08)), .012)], IRON, 5), "el_sag")
    for x in (.1, .2): b.koy(diken(P + V((x, .0, -.02)), P + V((x + .11, .01, -.10)), .022, ICE, 3), "el_sag")
    # Göğüs: plaka ve cebinden çıkan mektup
    b.koy(tr(lathe([(.092, 0), (.088, .014)], BRASS, 11, 0), yonel((-.105, -.25, .885), (-.25, -1, .3))), "gogus"); b.koy(levha([(.04, -.285, .875), (.215, -.255, .845), (.235, -.24, .985), (.06, -.265, 1.01)], PAPER, (0, -.007, .002), (0, .007, 0)), "gogus"); b.koy(put(block((.17, .03, .09), COAT, 0, 0, 0), (.125, -.265, .83), (.12, .15, .15)), "gogus")
    for y, z, l in ((.05, .97, .20), (.10, .86, .27), (.02, .78, .17)): b.koy(diken((.21, y, z), V((.21, y, z)) + RUZGAR * l + V((0, 0, -.03)), .042, ICE, 4), "gogus") # Sol yanından yana uzayan buz
    # Bacaklar; sol çizme söktüğü zemin buzuyla
    for n, s in (("sol", 1), ("sag", -1)):
        b.koy(tube([(V((s * .10, .05, .56)), .105), (V((s * .13, .0, .30)), .085), (V((s * .13, .02, .13)), .07)], PANTS, 6), chain(["but_" + n, "diz_" + n], .06)); b.koy(tube([(V((s * .13, .02, .20)), .088), (V((s * .13, .015, .03)), .085)], BOOT, 6), "diz_" + n); b.koy(put(block((.15, .26, .10), BOOT, 0, 0, .025, taper=.25), (s * .13, -.05, .05)), "diz_" + n)
    for a in range(6): t = a * math.tau / 6 + .3; p = V((.13 + math.cos(t) * .12, -.04 + math.sin(t) * .15, .0)); b.koy(diken(p, p + V((math.cos(t) * .06 + .05, math.sin(t) * .06, R(.10, .19))), .075, ICE, 4), "diz_sol")
    # Heykel buzu (dinlenirken gövdenin ve yerin içinde saklı) ve kopuk bel
    for p, q, r in (((-.10, .05, .74), (.42, .16, 1.10), .16), ((.02, .02, .70), (.36, -.30, .78), .13), ((0, .05, .80), (.10, .42, 1.20), .15), ((-.05, .02, .80), (-.36, -.22, .92), .11)): b.koy(diken(p, q, r, ICE, 5, .45), "buz")
    for k in range(7): t = k * math.tau / 7; b.koy(diken((math.cos(t) * .16, .03 + math.sin(t) * .16, -.05), (math.cos(t) * R(.28, .40) + .06, .03 + math.sin(t) * .34, R(.22, .48)), .13, ICE, 4), "buz_yer")
    for k in range(6): t = k * math.tau / 6; b.koy(diken((math.cos(t) * .10, .05 + math.sin(t) * .09, .53), (math.cos(t) * .15, .05 + math.sin(t) * .13, .53 - R(.10, .22)), .09, ICE, 4), "kopuk")
    SAK = {"buz.s": .02, "buz_yer.s": .02, "kopuk.s": .02}
    def idle(t):
        """Soğuktan titrer, ağırlığını değiştirir; ortada kupayı ağzına götürür, çay akmaz, indirir."""
        s = wave(t, 2); sh = .012 * wave(t, 22) * (.4 + .6 * max(0, wave(t))); d = key(t, (.45, 0), (.56, 1), (.70, 1), (.82, 0)); w = wave(t)
        return ekle(SAK, {"govde.p": (.015 * w, 0, -.01 + .01 * s), "gogus": (.06 + .03 * s, .03 * w, sh), "kafa": (-.10 + .05 * s - .22 * d, sh, .22 * wave(t, 1, .1) * (1 - d) + .1 * d), "atki": (sh * 2, .03 * s, 0), "kol_sol": (-.10 * s - .55 * d, 0, 0), "on_sol": (-.95 * d, 0, .35 * d), "el_sol": (-.25 * d, 0, 0), "kol_sag": (.03 * s, 0, 0), "on_sag": (.03 * wave(t, 2, -.1), 0, 0), "etek": (0, .02 * w, 0), "but_sol": (0, -.02 * w, 0), "but_sag": (0, -.02 * w, 0), "goz.s": (1, 1, key(t, (.30, 1), (.33, .1), (.36, 1)))})
    def run(t):
        """Sol çizmesindeki buz ağır: o bacak sürünür, gövde her adımda sağına yıkılır."""
        s, c = wave(t), wave(t, 1, .25); lift = max(0, wave(t, 1, .27)); lift2 = max(0, wave(t, 1, .77))
        return ekle(SAK, {"govde.p": (-.03 * c, 0, .035 * abs(s) - .02), "govde": (.10, .09 * c, .08 * s), "gogus": (.20 + .04 * wave(t, 2), -.07 * c, -.14 * s), "kafa": (-.22 - .04 * wave(t, 2, -.1), 0, .06 * s), "atki": (0, .06 * wave(t, 2), .05 * s), "etek": (.05 + .05 * wave(t, 2, .2), .05 * s, 0), "but_sol": (-.38 * s, 0, 0), "diz_sol": (.15 + .25 * lift, 0, 0), "but_sag": (.60 * s, 0, 0), "diz_sag": (.10 + .75 * lift2, 0, 0), "kol_sol": (.35 * s - .1, 0, 0), "on_sol": (-.12, 0, 0), "kol_sag": (-.25 * s, 0, 0), "on_sag": (-.2 - .10 * wave(t, 2), 0, 0)})
    def sal(u, d):
        return {"govde": (-.12 * u + .22 * d, 0, .30 * u - .25 * d), "govde.p": (0, .06 * u - .16 * d, -.03 * u - .07 * d), "gogus": (-.32 * u + .55 * d, 0, .30 * u - .30 * d), "kafa": (.18 * u - .35 * d, 0, -.35 * u + .30 * d), "kol_sag": (-2.15 * u - .75 * d, .10 * u, 0), "on_sag": (-.55 * u - .10 * d, 0, 0), "el_sag": (1.75 * u + 1.45 * d, 0, 0), "kol_sol": (.55 * u + .35 * d, -.35 * u - .3 * d, 0), "on_sol": (-.2 * u, 0, 0), "but_sol": (-.35 * d + .12 * u, 0, 0), "diz_sol": (.35 * d, 0, 0), "but_sag": (.20 * u + .25 * d, 0, 0), "diz_sag": (.15 * d, 0, 0), "etek": (.15 * d, 0, 0), "atki": (0, -.10 * u + .16 * d, 0), "goz.s": 1 + .2 * u}
    def attack(t):
        """Kazma başının üstüne kalkar (tanıdık iş), bir an durur, bütün beliyle iner; saplanır, söker."""
        u = key(t, (0, 0), (.42, 1), (.58, 1.05), (.70, 0)); d = key(t, (.58, 0), (.70, 1), (.84, .9), (1, 0)); j = yay((t - .7) * 3, 2, 4) if t > .7 else 0; p = ekle(SAK, sal(u, d)); p["gogus"] = (p["gogus"][0] + .06 * j, p["gogus"][1], p["gogus"][2]); return p
    def hit(t):
        v = key(t, (0, .5), (.2, 1), (1, 0)); return ekle(SAK, {"govde.p": (0, .11 * v, 0), "govde": (-.12 * v, .10 * v, .1 * v), "gogus": (-.32 * v, .10 * v, .25 * v), "kafa": (-.25 * v, .2 * v, .3 * v), "kol_sol": (-.6 * v, -.7 * v, 0), "kol_sag": (-.3 * v, .45 * v, 0), "but_sag": (.3 * v, 0, 0), "but_sol": (-.2 * v, 0, 0), "atki": (0, .2 * v, 0), "goz.s": (1.2, 1, 1 - .8 * v)})
    STAT = ekle(sal(.62, .0), {"kafa": (-.10, 0, .10), "kol_sol": (-.9, -.45, 0), "govde.p": (0, 0, -.05)})
    def freeze(t):
        """Darbeyi alır, yine de kazmayı kaldırırken yerden başlayan buz onu yakalar; son kare heykeldir."""
        a = key(t, (0, 0), (.55, 1)); g = key(t, (.15, .02), (.62, 1.06), (.75, 1)); y = key(t, (.05, .02), (.45, 1.05), (.6, 1)); sh = .03 * wave(t, 12) * (1 - key(t, (.3, 0), (.62, 1)))
        p = arasi({"govde.p": (0, .08, 0), "gogus": (-.2, .1, .1)}, STAT, a); return ekle(p, {"govde": (0, sh, 0), "buz.s": g, "buz_yer.s": y, "kopuk.s": .02, "goz.s": (1, 1, max(.02, 1 - key(t, (.4, 0), (.7, 1))))})
    def thaw(t):
        """Heykelin gözü yanar, buz titrer, kabuk dışa patlayıp çekilir; adam yarım kalan soluğu verir gibi öne yıkılıp doğrulur."""
        e = key(t, (0, .02), (.25, 1.3), (.5, 1)); sh = key(t, (.12, 0), (.45, 1), (.52, 0)) * wave(t, 17) * .035; g = key(t, (.42, 1), (.5, 1.22), (.62, .02)); a = key(t, (.46, 0), (.70, 1)); f = key(t, (.48, 0), (.66, 1), (1, 0))
        p = arasi(STAT, {}, a); return ekle(p, {"govde": (.10 * f, sh, 0), "govde.p": (0, -.06 * f, -.07 * f), "gogus": (.45 * f, 0, sh), "kafa": (.35 * f - .1 * sh, 0, 0), "kol_sag": (.25 * f, 0, 0), "but_sol": (-.2 * f, 0, 0), "diz_sol": (.3 * f, 0, 0), "buz.s": g, "buz_yer.s": g, "kopuk.s": .02, "goz.s": (1, 1, e)})
    def die(t):
        """Buz bedeni sarar, dizleri kırılır, parçalar yana kayar: kask öne yuvarlanır, plaka yukarıda kalır, göz söner."""
        c = key(t, (0, 0), (.25, 1)); f = key(t, (.30, 0), (.62, 1)); j = yay((t - .62) * 2.6, 2, 5) if t > .62 else 0; r = key(t, (.55, 0), (.9, 1))
        return {"govde.p": (.02 * f, .08 * c - .02 * f, -.40 * f + .02 * abs(j)), "govde": (-.10 * c + .10 * f, .12 * f, 0), "gogus": (-.25 * c + .95 * f, .20 * f, .15 * f), "gogus.p": (0, -.04 * f, -.05 * f), "kafa": (.45 * f, .6 * r, .5 * r), "kafa.p": (.10 * r, -.20 * r, -.18 * r), "kol_sag": (-.6 * c - .3 * f, .5 * f, 0), "el_sag": (.5 * f, 1.0 * f, 0), "kol_sol": (-.5 * c, -.8 * f, 0), "atki": (0, .5 * f, .3 * f), "etek": (.1 * f, 0, 0), "etek.s": (1 + .35 * f, 1 + .35 * f, 1 - .4 * f), "but_sol": (-1.35 * f, -.4 * f, 0), "diz_sol": (1.7 * f, 0, 0), "but_sag": (-1.15 * f, .55 * f, 0), "diz_sag": (1.9 * f, 0, 0), "buz.s": max(.02, .8 * c * (1 - r)), "buz_yer.s": max(.02, .9 * c * (1 - .55 * r)), "kopuk.s": .02, "goz.s": max(.02, 1 - 1.5 * t)}
    def crawl(t):
        """Asansörden yarısı çıkan: belinin altı kopuk buz. Bir kol uzanıp çeker, öteki kazmayı kanca gibi saplar; baş hep yukarı, sana bakar."""
        s, c = wave(t), wave(t, 1, .25); L, Rr_ = s, -s; hop = wave(t, 2, .1)
        return {"buz.s": .02, "buz_yer.s": .02, "kopuk.s": (1.1, 1.1, 1.25), "etek.s": (.9, .9, .62), "etek": (.35, .08 * s, 0), "but_sol.s": .02, "but_sag.s": .02, "govde.p": (.04 * c, .10 - .05 * hop, -.33 + .02 * hop), "govde": (.62 + .05 * hop, .10 * s, .16 * s), "gogus": (.38 - .06 * hop, .07 * s, .12 * s), "kafa": (-.72 + .05 * hop, 0, -.22 * s), "atki": (-.3, .08 * hop, 0), "kol_sol": (-1.15 - .60 * L, -.25, 0), "on_sol": (-.10 + .35 * max(0, -L), 0, 0), "el_sol": (.2, 0, 0), "kol_sag": (-1.15 - .55 * Rr_, .20, 0), "on_sag": (-.25 - .25 * max(0, Rr_), 0, 0), "el_sag": (.95 + .35 * Rr_, 0, 0), "goz.s": 1.1}
    for n, sec, f in (("idle", 3.6, idle), ("run", .8, run), ("attack", .7, attack), ("hit", .27, hit), ("die", 1.0, die), ("freeze", .7, freeze), ("thaw", 1.0, thaw), ("crawl", 1.0, crawl)): b.klip(n, sec, f)
    return b.kapat()

def uret():
    from MDL_084 import eater
    reset(83); pisir("vardiya", [shiftman(), eater()])
if __name__ == "__main__": uret()
