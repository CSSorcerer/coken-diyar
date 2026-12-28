"""MDL_089 The Foreman Below / Aşağıdaki Ustabaşı (BOS_003): emri alan, buz bloğunu söktüren, düdüğü çalmayan ustabaşı; yirmi üç kişiyi indiren asansörle bir olmuş.
Gövdesi o asansör kafesidir ("CAGE 1 / MAX 8 MEN"); içinde lambası yanar (zayıf yeri, kehribar: hâlâ yaşayan tek şeyi vicdanıdır), lambanın arkasında askıda yirmi üç
isim plakası, dibinde "vardiya bitince yollarım" diye topladığı mektuplar. Önünde vardiya tahtası: DOWN 23, UP 0, "whistle: not yet". Başının arkasında kuyunun
makarası bir hale gibi döner. Omzundan inen zincirin ucunda düdük yoktur: boş halka. Bileğindeki saat beşe bir kala durmuş. Sakalı sarkıttır; paltosu donma anının
rüzgârıyla yana kalkık kalmıştır. Sağ kolu buz kırma balyozu: yüzünde kırdığı bloktan parçalar.
Klipler ve darbe anı (%70 = uyarı sonu): idle run slam(.95) breath(.9, lamba maviye döner) whistle(1.0; boş halkaya üfler, makara döner) charge(.8: ayağını üç kez vurur, omzunu
indirir) rush(hücum koşusu, döngü) stunned hurt stage(1.6: avucuyla lambayı kapatır) die(balyozu bırakır, lambasını kendi söndürür, kafes boş kalır).
Kemik `lamba` kehribar alev, `mavi` buz alevi (dinlenirken küçük ve saklı). Atlas tek başına: assets/textures/ustabasi_*."""
import sys, pathlib
sys.path.insert(0, str(pathlib.Path(__file__).parent))
from ocak import *
from orman import isikli, nur

W, D_, ZA, ZB = .66, .50, 1.02, 2.38 # Kafesin yarı eni, yarı derinliği, tabanı, tavanı
LAMP = V((0, -.10, 1.62))

def foreman():
    IRON = kiragi(paint("u_demir", "0c0d14", "343848", "9098b0", scale=1.4, crack=.3, edge=1.0, stain="a0501c", bump=.6), .5); RUST = paint("u_pas", "1c0f0c", "6a3820", "b47444", scale=1.6, crack=.5, edge=1.0, bump=.7); WOOD = kiragi(paint("u_direk", "160e0c", "543a28", "9a7450", scale=1.3, stroke=(3, 3, .35), crack=.7, bump=1.0, edge=.95), .4)
    COAT = kiragi(paint("u_palto", "070a1e", "1e2a5c", "5468a8", scale=1.3, stroke=(2, 2, .4), bump=.7, edge=.9, stain="3a2240"), .75); SKIN = kiragi(paint("u_yuz", "24486c", "6c9cba", "cfeaf6", scale=1.6, crack=.35, edge=.8), .4); GLOVE = kiragi(paint("u_eldiven", "140a06", "5a3216", "b07838", scale=1.6, crack=.35, edge=1.0), .35)
    HAT = kiragi(paint("u_kask", "08070a", "2a1c18", "7a5a42", scale=1.6, crack=.3, edge=1.0), .45); BRASS = paint("u_pirinc", "2a1a0c", "946628", "f0c878", scale=2, edge=1.0); DARK = paint("u_kara", "020204", "06060c", "101018", edge=.1); PAPER = isikli(paint("u_kagit", "7a6c52", "c8b88e", "f2e6c2", scale=1.6, edge=.7, bump=.2)); BOARD = paint("u_tahta", "0c0a0a", "2a2422", "5e5048", scale=1.6, edge=.9)
    INW = isikli(paint("u_ic", "0c0a10", "2e2420", "6a5038", scale=1.6, stroke=(3, 3, .4), edge=.6, crack=.4)); TAG = isikli(paint("u_plaka", "3a2410", "a47430", "f4d088", scale=3, edge=.6)); BLOCK = buz("u_buz", scale=1.3, damar=.5); BEARD = buz("u_sakal", "3a6a90", "a0d0e4", "ffffff", scale=2, crack=.15, damar=.2); ROPE = paint("u_halat", "14120f", "4a4238", "8c8068", scale=4, edge=.6)
    EYE, FIRE, CORE, COLD, PALE_ = light("goz", "3dff9a"), light("alev", "ff9a2e"), light("oz", "ffe2a0"), light("mavi", "4ab4ff"), light("mavioz", "dff4ff")
    damga(BOARD, KART, (0, -D_ - .075, 1.27), (0, -1, 0), (0, 0, 1), .50, .50, .1); damga(BOARD, KAPASITE, (0, -D_ - .12, 2.33), (0, -1, 0), (0, 0, 1), .56, .56, .12); damga(RUST, KUMPANYA, (0, D_ + .04, 1.75), (0, 1, 0), (0, 0, 1), .85, .85, .12, guc=.9)
    damga(BRASS, USTABASI, (0, -.86, 3.03), (0, -1, .25), (0, 0, 1), .34, .34, .3); damga(BRASS, KOL_SAATI, (1.13, -.74, 1.62), (.6, -.8, .3), (0, 0, 1), .17, .17, .12)
    bones = {"kok": (None, (0, 0, 0)), "govde": ("kok", (0, .04, 1.05)), "gogus": ("govde", (0, .04, 1.30)), "kafa": ("gogus", (0, -.18, 2.62)), "goz": ("kafa", (0, -.62, 2.80)), "sakal": ("kafa", (0, -.55, 2.58)), "cark": ("gogus", (0, .52, 2.92)), "lamba": ("gogus", tuple(LAMP)), "mavi": ("gogus", tuple(LAMP)), "fener": ("gogus", (0, -.10, 2.30)), "kapi": ("gogus", (W - .04, -D_, 1.75)), "plaka": ("gogus", (0, .30, 2.10)),
        "kol_sol": ("gogus", (.86, .04, 2.42)), "on_sol": ("kol_sol", (1.22, .02, 1.94)), "el_sol": ("on_sol", (1.12, -.62, 1.62)), "kol_sag": ("gogus", (-.86, .04, 2.42)), "on_sag": ("kol_sag", (-1.24, .06, 1.92)), "el_sag": ("on_sag", (-1.16, -.52, 1.50)), "cekic": ("el_sag", (-1.16, -.52, 1.50)),
        "but_sol": ("govde", (.36, .04, 1.02)), "diz_sol": ("but_sol", (.42, -.06, .58)), "ayak_sol": ("diz_sol", (.42, .04, .16)), "but_sag": ("govde", (-.36, .04, 1.02)), "diz_sag": ("but_sag", (-.42, -.06, .58)), "ayak_sag": ("diz_sag", (-.42, .04, .16)),
        "etek_sol": ("govde", (.55, .30, 1.10)), "etek_sag": ("govde", (-.55, .30, 1.10)), "etek_ark": ("govde", (0, .55, 1.10)), "zincir": ("gogus", (.50, -.56, 2.36)), "zincir2": ("zincir", (.30, -.68, 1.98)), "omuz": ("gogus", (.80, .05, 2.46))}
    b = Beden("MDL_089", bones); K = lambda o, h="gogus": b.koy(o, h)
    # ---- Kafes: köşe dikmeleri, taban, tavan, yan parmaklık, arkası pas levha
    for x in (-1, 1):
        for y in (-1, 1): K(cubuk((x * W, y * D_, ZA), (x * W, y * D_, ZB), .10, .10, IRON, (0, 1, 0)))
        for z, h in ((ZA + .02, .14), (ZB - .02, .14)): K(cubuk((x * W, -D_, z), (x * W, D_, z), .12, h, IRON)); K(cubuk((-W - .05, x * D_, z), (W + .05, x * D_, z), .12, h, IRON))
        for k in range(4): y = -D_ + .2 + k * .2; K(cubuk((x * W, y, ZA + .08), (x * W, y, ZB - .08), .035, .035, RUST, (0, 1, 0)))
        K(cubuk((x * (W + .01), -D_, 1.72), (x * (W + .01), D_, 1.72), .05, .07, IRON)); K(cubuk((x * (W + .03), -D_, 1.10), (x * (W + .03), D_, 1.66), .04, .06, IRON)); K(cubuk((x * (W + .03), D_, 1.78), (x * (W + .03), -D_, 2.30), .04, .06, IRON))
    K(put(block((W * 2, D_ * 2, .08), WOOD, 0, 0, 0), (0, 0, ZA + .03))); K(put(block((W * 2 + .16, D_ * 2 + .16, .10), IRON, .0, 1, .02), (0, 0, ZB + .09))); K(put(block((W * 2 - .06, .04, 1.28), RUST, .01, 1, 0), (0, D_ - .02, 1.70)))
    ic = [put(block((W * 2 - .12, .03, 1.20), INW, 0, 3, 0), (0, D_ - .075, 1.70)), put(block((W * 2 - .1, D_ * 2 - .1, .03), INW, 0, 3, 0), (0, 0, ZA + .10))]
    # Yirmi üç plaka: üç sıra askı; sonuncusunun yanındaki çengel boş (yirmi dördüncü kendisi)
    n = 0
    for r in range(3):
        z = 2.18 - r * .26; ic.append(cubuk((-.52, D_ - .11, z + .06), (.52, D_ - .11, z + .06), .02, .03, INW))
        for k in range(8):
            n += 1
            if n > 23: continue
            x = -.47 + k * .134; o = ikiyuz([(x + math.cos(a) * .052, D_ - .135, z - .02 + math.sin(a) * .058) for a in [math.tau * q / 7 + R(-.1, .1) for q in range(7)]], TAG); ic.append(o)
    nur(ic, LAMP, 1.5, KEHRI, 1.7)
    for o in ic: K(o, "plaka" if len(o.data.vertices) == 14 else "gogus")
    # Toplanıp yollanmamış mektuplar: lambanın dibinde
    mk = []
    for k in range(9): a = R(0, 6); mk.append(tr(block((.26, .17, .012), PAPER, 0, 0, 0), Matrix.Translation((R(-.42, .42), R(-.38, -.10), ZA + .13 + k * .014)) @ Euler((R(-.12, .12), R(-.12, .12), a)).to_matrix().to_4x4()))
    nur(mk, LAMP, 1.3, KEHRI, .9); [K(o) for o in mk]; damga(PAPER, OCAK_ZARF, (0, -.24, ZA + .22), (0, 0, 1), (0, 1, 0), .27, .20, .3, tekrar=1)
    # Lamba: iri maden feneri, tavandan asılı; kehribar alev ve buz alevi aynı yerde
    for prof, m, s in (([(.17, 1.36), (.20, 1.40), (.20, 1.46), (.14, 1.48)], BRASS, 9), ([(.21, 1.86), (.19, 1.92), (.10, 2.00), (.05, 2.04)], BRASS, 9)): K(put(lathe(prof, m, s, 0), (0, LAMP.y, 0)), "fener")
    for k in range(4): a = math.tau * k / 4 + .78; K(tube([(LAMP + V((math.cos(a) * .185, math.sin(a) * .185, z)), .014) for z in (-.17, .25)], BRASS, 3), "fener")
    K(tube([(V((0, LAMP.y, 2.03)), .02), (V((0, LAMP.y, 2.34)), .02)], IRON, 4), "fener")
    def alev(dis, ic_, bone, k): # Yatık alev: dıştan içe iki kat
        P = lambda z, x=0.0, y=0.0: LAMP + V((x, y, z)); b.isi(tube([(P(-.14), .05), (P(-.05, -.01), .125 * k), (P(.06, .02), .105 * k), (P(.17, .06), .05 * k), (P(.27, .11), .004)], dis, 7), bone); b.isi(tube([(P(-.13, 0, -.07), .03), (P(-.04, 0, -.118 * k), .055 * k), (P(.07, .02, -.090 * k), .035 * k), (P(.14, .05, -.05), .004)], ic_, 5), bone)
    alev(FIRE, CORE, "lamba", 1.0); alev(COLD, PALE_, "mavi", 1.15)
    # Kapı: akordeon kafes; yarısı bükülüp açılmış, lamba görünsün
    for x0, x1 in ((.60, .42), (.42, .24)):
        for z0, z1 in ((1.52, 1.86), (1.86, 2.20)): K(cubuk((x0, -D_ - .02, z0), (x1, -D_ - .02, z1), .025, .035, RUST, (0, 1, 0)), "kapi"); K(cubuk((x1, -D_ - .04, z0), (x0, -D_ - .04, z1), .025, .035, RUST, (0, 1, 0)), "kapi")
    K(cubuk((.24, -D_ - .03, 1.48), (.24, -D_ - .03, 2.24), .04, .05, IRON, (0, 1, 0)), "kapi")
    for z0, z1, x1 in ((1.60, 1.78, -.38), (2.00, 2.12, -.30)): K(tube([(V((-.62, -D_ - .02, z0)), .020), (V((-.50, -D_ - .10, (z0 + z1) / 2)), .020), (V((x1, -D_ - .20, z1)), .012)], RUST, 4)) # Kopuk yarısı
    K(put(block((.60, .05, .50), BOARD, 0, 0, .012), (0, -D_ - .045, 1.27))); K(put(block((.60, .05, .32), BOARD, 0, 0, .012), (0, -D_ - .09, 2.34)))
    for x in (-1, 1): K(cubuk((x * .33, -D_ - .06, 1.02), (x * .33, -D_ - .06, 1.52), .05, .05, IRON, (0, 1, 0)))
    # ---- Omuz kirişi ve makara: kuyu başı sırtında
    K(cubuk((-1.02, .06, 2.56), (1.02, .06, 2.56), .26, .22, WOOD, rough=.012)); K(cubuk((-.86, -.16, 2.54), (.86, -.16, 2.54), .10, .18, IRON))
    for x in (-.74, -.40, .40, .74): K(cubuk((x, -.10, 2.68), (x, .22, 2.68), .07, .03, IRON))
    for x in (-1, 1): K(cubuk((x * .34, .30, 2.44), (x * .10, .52, 3.00), .11, .11, WOOD, (0, 1, 0)))
    C = V((0, .52, 2.92)); m = Matrix.Translation(C) @ Matrix.Rotation(math.pi / 2, 4, 'X')
    K(tr(cember([(.52, -.05), (.66, -.075), (.60, .0), (.66, .075), (.52, .05)], IRON, 18), m), "cark"); K(tr(cember([(.52, .05), (.50, 0), (.52, -.05)], RUST, 18), m), "cark"); K(tr(lathe([(.12, -.12), (.12, .12)], IRON, 8, 0), m), "cark")
    for k in range(7): a = math.tau * k / 7; d = V((math.cos(a), 0, math.sin(a))); K(cubuk(C + d * .08, C + d * .53, .05, .06, RUST, (0, 1, 0)), "cark")
    for x in (-1, 1): K(tube([(C + V((x * .62, 0, .0)), .028), (V((x * .60, .50, 2.44)), .028)], ROPE, 4)) # Kendini taşıyan halat: kopmuyor, bırakmıyor
    # ---- Baş: kaskın altında buz yüz, sarkıt sakal
    H0 = V((0, -.34, 2.80)); K(tube([(V((0, .0, 2.55)), .26), (V((0, -.14, 2.68)), .24), (V((0, -.28, 2.78)), .20)], COAT, 8, .01), chain(["gogus", "kafa"], .1)); K(put(orb(.30, SKIN, 2, .012, 4, scale=(1.0, .92, 1.0)), H0), "kafa")
    K(put(orb(.23, DARK, 1, 0, scale=(1.0, .45, .42)), H0 + V((0, -.21, .055))), "kafa")
    for s in (-1, 1): b.isi(put(orb(.048, EYE, 1, 0, scale=(1.3, .55, .72)), H0 + V((s * .108, -.305, .055)), (0, s * .22, 0)), "goz"); K(tube([(H0 + V((s * .02, -.31, .10)), .035), (H0 + V((s * .13, -.32, .15)), .048), (H0 + V((s * .25, -.22, .10)), .02)], BEARD, 5), "kafa"); K(put(orb(.075, SKIN, 1, .004, scale=(1.1, .8, .8)), H0 + V((s * .17, -.24, -.065))), "kafa")
    K(put(orb(.075, SKIN, 1, .004, scale=(.85, 1.1, 1.1)), H0 + V((0, -.34, -.03))), "kafa")
    for s in (-1, 1): # Bıyık: rüzgârla sola yatık olduğu için iki yanı eşit değil
        for k, (x, l, dz) in enumerate(((.04, .30, .10), (.09, .34, .17))): K(diken(H0 + V((s * x, -.34, -.09 - k * .015)), H0 + V((s * (x + l) + .07, -.31, -.09 - dz)), .055, BEARD, 5, .3), "kafa")
    for k in range(13): # Sakal: bir sarkıt perdesi
        a = -1.25 + 2.5 * k / 12; p = H0 + V((math.sin(a) * .235, -math.cos(a) * .24, -.14 - .02 * math.cos(a))); l = (.30 + .42 * math.cos(a) ** 2) * R(.8, 1.15); K(diken(p, p + V((math.sin(a) * .08 + l * .10, -math.cos(a) * .10, -l)), .082, BEARD, 5, .32), "sakal")
    for k in range(6): a = -.9 + 1.8 * k / 5; p = H0 + V((math.sin(a) * .20, -math.cos(a) * .30, -.13)); l = R(.18, .30); K(diken(p, p + V((l * .12, -.06, -l)), .06, BEARD, 4), "sakal")
    HT = Matrix.Translation(H0 + V((0, .02, .16))) @ Matrix.Rotation(-.10, 4, 'X') @ Matrix.Rotation(.05, 4, 'Y')
    K(tr(lathe([(.42, -.02), (.44, .015), (.33, .05), (.315, .16), (.24, .30), (.10, .375), (.03, .385)], HAT, 14, .006), HT), "kafa"); K(tr(lathe([(.335, .05), (.345, .10), (.318, .13)], GLOVE, 14, 0), HT), "kafa"); K(tr(cubuk((0, -.36, .10), (0, .33, .10), .05, .05, HAT), HT @ Matrix.Translation((0, 0, .28)) @ Matrix.Scale(.55, 4)), "kafa")
    K(tr(put(block((.31, .03, .13), BRASS, 0, 0, 0), (0, -.355, .105)), HT), "kafa"); K(tr(levha([(.20, -.31, .05), (.34, -.20, .05), (.36, -.22, .24), (.22, -.33, .25)], PAPER, (.004, -.006, 0), (-.004, .006, 0)), HT), "kafa") # Kuşağına sıkıştırdığı mektup
    for x, l in ((-.30, .10), (-.12, .13), (.10, .17), (.24, .22), (.36, .28)): K(tr(diken((x, -.27 + abs(x) * .4, -.01), (x + .05 + l * .35, -.28 + abs(x) * .4, -.01 - l), .034, BEARD, 4), HT), "kafa")
    # ---- Kollar
    for n, s in (("sol", 1), ("sag", -1)):
        S, E, Wr = (V(bones[q + n][1]) for q in ("kol_", "on_", "el_")); ch = chain(["gogus", "kol_" + n, "on_" + n, "el_" + n], .14)
        K(tube([(S + V((-s * .16, 0, .02)), .20), (S + V((s * .06, 0, .02)), .25), (S.lerp(E, .5), .215), (E, .20), (E.lerp(Wr, .28), .215)], COAT, 8, .015), ch); K(tube([(E.lerp(Wr, .16), .15), (E.lerp(Wr, .65), .135), (Wr, .12)], GLOVE, 7, .008), ch); d = (Wr - E).normalized(); q0 = E.lerp(Wr, .30)
        ring = lambda c, r: [c + d.orthogonal().normalized() * math.cos(t) * r + d.cross(d.orthogonal().normalized()) * math.sin(t) * r for t in [math.tau * k / 8 for k in range(9)]]
        K(yaprak([ring(q0 - d * .10, .19), ring(q0 + d * .12, .27)], COAT, .014), "on_" + n) # Kolluk
        K(put(orb(.36, COAT, 2, .02, 3, scale=(1.0, .95, .62)), S + V((s * .08, 0, .13)), (0, s * .30, 0)), "omuz" if s > 0 else (lambda co: {"gogus": .5, "kol_sag": .5}))
        for k in range(5): a = -1.2 + .6 * k; p = S + V((s * .12 + .16, math.sin(a) * .26, .20)); l = R(.26, .46); K(diken(p, p + V((l * .85, .08, l * .50)), .085, BLOCK, 5, .3), "omuz" if s > 0 else "gogus") # Yana uzayan buz: iki omuzda da aynı yöne
        for t in (.45, .75): p = S.lerp(E, t); K(diken(p + V((s * .1, 0, -.16)), p + V((s * .1 + .06, 0, -.16 - R(.2, .32))), .05, BEARD, 4), "kol_" + n)
    # Sol el: lambayı kapatacak kadar iri; bileğinde durmuş saat
    P = V(bones["el_sol"][1]); K(put(orb(.17, GLOVE, 2, .010, scale=(1.0, .80, 1.0)), P + V((0, -.07, -.06))), "el_sol")
    for q in range(4): r = P + V((-.12 + q * .085, -.12, -.17)); K(tube([(r + V((0, .03, .06)), .062), (r + V((-.005, -.05, -.10)), .055), (r + V((-.01, .01, -.23 + .02 * abs(q - 1.5))), .042), (r + V((-.01, .08, -.29 + .03 * abs(q - 1.5))), .014)], GLOVE, 5), "el_sol")
    K(tube([(P + V((-.13, -.06, -.04)), .06), (P + V((-.25, -.12, -.12)), .052), (P + V((-.27, -.10, -.24)), .016)], GLOVE, 5), "el_sol"); K(tr(lathe([(.10, 0), (.095, .03)], BRASS, 10, 0), yonel(P + V((.03, -.135, .02)), (.6, -.8, .3))), "el_sol")
    # Balyoz: yarılmış meşe sap, demir baş, kırdığı bloğun parçaları
    P = V(bones["el_sag"][1]); K(put(orb(.17, GLOVE, 2, .010, scale=(.95, .95, .85)), P), "el_sag")
    for q in range(4): z = P.z + .11 - q * .072; K(tube([(V((P.x - .12, P.y - .06, z)), .048), (V((P.x - .02, P.y - .17, z)), .050), (V((P.x + .11, P.y - .10, z - .01)), .040)], GLOVE, 5), "el_sag")
    K(tube([(P + V((0, 0, .62)), .060), (P + V((.012, 0, .1)), .066), (P + V((-.01, 0, -.6)), .066), (P + V((0, 0, -1.12)), .075)], WOOD, 7, .005), "cekic"); K(tube([(P + V((0, 0, .56)), .085), (P + V((0, 0, .66)), .080)], IRON, 7), "cekic")
    for z in (-.30, -.52): K(tube([(P + V((0, 0, z)), .088), (P + V((0, 0, z - .07)), .088)], IRON, 7), "cekic")
    hc = P + V((0, 0, -1.14)); K(put(block((.44, .74, .42), IRON, .012, 1, .05), hc), "cekic")
    for y in (-1, 1): K(put(block((.50, .12, .48), RUST, .008, 0, .03), hc + V((0, y * .33, 0))), "cekic")
    for x in (-1, 1):
        for z in (-1, 1): K(diken(hc + V((x * .13, -.38, z * .12)), hc + V((x * .15, -.62, z * .13)), .085, IRON, 4), "cekic") # Buz kıran dişler
    for p, l in (((.20, -.20, .20), (.26, .02, .16)), ((.22, .12, .08), (.34, .08, .02)), ((.20, .28, -.10), (.28, .14, -.06)), ((-.04, .40, .12), (.10, .28, .10))): K(diken(hc + V(p), hc + V(p) + V(l), .10, BLOCK, 5, .35), "cekic")
    # ---- Bacaklar: demirle çemberlenmiş kuyu direkleri; ayak yerine bastığı zeminin bloğu
    for n, s in (("sol", 1), ("sag", -1)):
        A, B, C2 = (V(bones[q + n][1]) for q in ("but_", "diz_", "ayak_"))
        for dx, dy in ((-.10, .05), (.10, .05), (0, -.09)): o_ = V((dx, dy, 0)); K(tube([(A + o_ * .9 + V((0, 0, .05)), .115), (B + o_ + V((0, 0, .02)), .105)], WOOD, 6, .008), "but_" + n); K(tube([(B + o_ * .9 + V((0, 0, .04)), .100), (C2 + o_ * 1.1 + V((0, 0, -.04)), .115)], WOOD, 6, .008), "diz_" + n)
        K(put(orb(.20, IRON, 1, .01, scale=(1, 1, .8)), B + V((0, -.02, .02))), "diz_" + n)
        for t, bn in ((.45, "but_"), ): p = A.lerp(B, t); K(tube([(p + V((0, 0, .05)), .225), (p + V((0, 0, -.05)), .225)], IRON, 9), bn + n)
        p = B.lerp(C2, .55); K(tube([(p + V((0, 0, .05)), .215), (p + V((0, 0, -.05)), .215)], IRON, 9), "diz_" + n)
        K(put(block((.46, .66, .24), BLOCK, .02, 1, .05), C2 + V((s * .02, -.10, -.05))), "ayak_" + n); K(put(block((.40, .50, .14), GLOVE, .01, 0, .03), C2 + V((0, -.05, .09))), "ayak_" + n)
        for k in range(7): a = math.tau * k / 7 + s; q = C2 + V((math.cos(a) * .20, math.sin(a) * .28 - .10, -.14)); K(diken(q, q + V((math.cos(a) * .14 + .06, math.sin(a) * .14, R(.18, .38))), .10, BLOCK, 4), "ayak_" + n)
    # ---- Palto etekleri: yana kalkık donmuş; ucu parça parça
    for a0, bn, l in ((.62, "etek_sol", .95), (1.57, "etek_ark", .92), (2.52, "etek_sag", .85)):
        rows = []
        for i in range(4):
            t = i / 3; row = []
            for j in range(5): a = a0 + (j - 2) * .26; r = .80 + .16 * t + .05 * (j % 2) * t; row.append(V((math.cos(a) * r * .98 + .22 * t * t, math.sin(a) * r * .84, 1.16 - l * t + (.12 * (j % 2) if i == 3 else 0) + .10 * t * t * math.cos(a))))
            rows.append(row)
        K(yaprak(rows, COAT, .014), lambda co, bn=bn: {"govde": 1 - soft((1.16 - co.z) / .2), bn: soft((1.16 - co.z) / .2)})
        for j in (1, 3): p = rows[-1][j]; K(diken(p + V((0, 0, .05)), p + V((.20, .04, -.10)), .05, BEARD, 4), bn)
    K(tube([(V((math.cos(a) * .80, math.sin(a) * .66, 1.10)), .055) for a in [-.35 + (math.pi + .7) * k / 9 for k in range(10)]], GLOVE, 5), "govde")
    # ---- Düdüksüz zincir: omuzdan göğse, ucunda boş halka
    pts = [V((.62, -.50, 2.50)), V((.50, -.62, 2.34)), V((.42, -.66, 2.20)), V((.36, -.67, 2.07)), V((.31, -.67, 1.95)), V((.28, -.67, 1.84)), V((.26, -.67, 1.73))]
    for k, (p, q) in enumerate(zip(pts, pts[1:])): x = V((.028, 0, .01)) if k % 2 else V((0, -.028, 0)); K(tube([(p - (q - p) * .12, .017), ((p + q) / 2 + x, .024), (q + (q - p) * .12, .017)], BRASS, 4), "zincir" if k < 4 else "zincir2")
    K(tube([(V((.25 + math.cos(a) * .058, -.67, 1.655 + math.sin(a) * .058)), .013) for a in [math.tau * k / 8 + .4 for k in range(8)]], BRASS, 4), "zincir2")
    # Kafesin altından ve tavanından sarkan buzlar
    for k in range(9): x = -.60 + k * .15; K(diken((x, -D_ - .03, ZA - .03), (x + .06, -D_ - .02, ZA - .10 - R(.05, .24)), .042, BEARD, 4), "govde")
    for y, z, l in ((-.30, 2.36, .5), (0, 2.36, .36), (.30, 2.36, .44), (-.1, 1.70, .26), (.25, 1.70, .20)): K(diken((W + .05, y, z), (W + .05 + l * .7, y + .06, z - l * .45), .07, BLOCK, 5, .3))
    klipler(b); return b.kapat()

UST = ("kok", "govde", "gogus")
SOL, SAG = ("kol_sol", "on_sol", "el_sol"), ("kol_sag", "on_sag", "el_sag")
ELS, ELG = V((1.12, -.62, 1.62)), V((-1.16, -.52, 1.50))
def durus(p, sol=None, sag=None, ayak_l=(0, 0, 0), ayak_r=(0, 0, 0), sol_r=None, sag_r=(0, 0, 0), dl=(1, .5, -.3), dr=(-1, .6, -.2), al=(0, 0, 0), ar=(0, 0, 0)):
    """Gövdenin pozu ne olursa olsun ayaklar yerde, eller hedeflerinde kalır. ayak_*: bastığı yerden kayma; al/ar: ayak dönüşü."""
    p.setdefault("mavi.s", .02)
    uzuv(p, UST, SOL, ELS if sol is None else sol, dl, sol_r); uzuv(p, UST, SAG, ELG if sag is None else sag, dr, sag_r)
    for n, s, d, r in (("sol", 1, ayak_l, al), ("sag", -1, ayak_r, ar)): uzuv(p, ("kok", "govde"), ("but_" + n, "diz_" + n, "ayak_" + n), V((s * .42, .04, .16)) + V(d), (s * .25, -1, 0), r)
    return p

def klipler(b):
    T = math.tau
    def soluk(t, n=1, g=1.0):
        s = wave(t, n) * g; l = wave(t, n, -.18) * g; f = (wave(t, 7 * n) * .5 + wave(t, 11 * n, .3) * .5)
        return {"gogus": (.018 * s, 0, 0), "kafa": (.03 * l, 0, 0), "sakal": (.03 * wave(t, n, -.3) * g, 0, .02 * l), "lamba.s": (1 + .04 * f, 1 + .04 * f, 1 + .09 * f), "fener": (0, .03 * wave(t, n, -.1), 0), "plaka": (.05 * wave(t, 2 * n, .1) * g, 0, 0), "omuz": (0, -.02 * s, 0), "zincir": (.03 * l, .05 * wave(t, n, -.1) * g, 0), "zincir2": (.05 * l, .10 * wave(t, n, -.25) * g, 0), "etek_sol": (0, -.02 * s, 0), "etek_sag": (0, .02 * s, 0), "etek_ark": (.02 * l, 0, 0), "kapi": (0, 0, .04 * wave(t, n, .2) * g)}
    def idle(t):
        """Balyozuna yaslanır; bir ara bileğindeki saate bakar, başını iki yana sallar: vakit gelmedi. Makara bir diş ilerler, geri kaçar."""
        w = key(t, (.40, 0), (.52, 1), (.70, 1), (.82, 0)); no = wave(t, 10) * key(t, (.60, 0), (.63, 1), (.69, 1), (.72, 0)); s = wave(t, 2); sway = wave(t); tick = key(t, (.05, 0), (.09, 1), (.30, 1), (.34, 0))
        p = ekle(soluk(t, 2), {"govde.p": (-.05 + .03 * sway, 0, -.03 + .015 * s), "govde": (.02, -.03 + .012 * sway, 0), "kafa": (.12 * w, 0, .22 * wave(t, 1, .1) * (1 - w) + .30 * w + .08 * no), "cark": (0, .22 * tick, 0), "goz.s": (1, 1, key(t, (.24, 1), (.26, .1), (.28, 1)))})
        return durus(p, sol=ELS + V((0, 0, .02 * s)) + V((-.34, -.30, .62)) * w, sol_r=(-.1 * w, .75 * w, -.35 * w))
    def run(t):
        """Ağır, topal: her adımda bütün kafes gıcırdayıp sallanır, lamba zincirinde savrulur, balyozu yanında sürükler."""
        s, c = wave(t), wave(t, 1, .25); L, Rr_ = c, -c; ul, ur = max(0, -s), max(0, s)
        p = ekle(soluk(t, 1, .5), {"govde.p": (.07 * s, 0, -.05 + .05 * abs(c)), "govde": (.07, .06 * s, .07 * c), "gogus": (.03 + .02 * wave(t, 2), -.03 * s, -.05 * c), "kafa": (-.04 * wave(t, 2, -.1), 0, -.03 * c), "sakal": (.12 * wave(t, 2, -.2), .06 * s, 0), "fener": (.10 * wave(t, 2, -.1), .16 * wave(t, 1, -.15), 0), "lamba": (0, .16 * wave(t, 1, -.15), 0), "plaka": (.35 * wave(t, 2, -.2), 0, 0), "cark": (0, .25 * wave(t, 1, .1), 0), "zincir": (.12 * wave(t, 2, -.2), .16 * s, 0), "zincir2": (.2 * wave(t, 2, -.3), .2 * wave(t, 1, -.1), 0), "etek_sol": (.10 * wave(t, 2), -.10 * ul, 0), "etek_sag": (.10 * wave(t, 2), .10 * ur, 0), "etek_ark": (.12 + .08 * wave(t, 2, -.2), 0, 0), "kapi": (0, 0, .18 * wave(t, 1, -.1))})
        return durus(p, sol=ELS + V((-.04, -.22 * Rr_, .05 * abs(c))), sag=ELG + V((-.10, .22 + .14 * c, .10 + .06 * wave(t, 2))), sag_r=(.42 + .06 * c, 0, .1), ayak_l=(0, .40 * L * -1, .20 * ul), ayak_r=(0, .40 * L, .20 * ur), al=(-.25 * ul, 0, 0), ar=(-.25 * ur, 0, 0))
    def slam(t):
        """1.357 sn; .95'te vurur: iki eliyle başının üstüne kaldırır, makara geri kurulur, bir an asılı kalır, bütün kafesiyle iner; plakalar şangırdar."""
        u = key(t, (0, 0), (.45, 1), (.60, 1.04), (.70, 0)); d = key(t, (.60, 0), (.70, 1), (.86, .95), (1, 0)); j = yay((t - .7) * 2.4, 2.5, 4) if t > .7 else 0; sh = u * wave(t, 15) * .012
        p = ekle(soluk(t, 1, .3), {"govde.p": (sh, .20 * u - .34 * d, .04 * u - .30 * d + .03 * j), "govde": (-.10 * u + .22 * d, 0, .10 * u - .05 * d), "gogus": (-.12 * u + .20 * d, 0, .10 * u - .10 * d), "kafa": (-.10 * u - .16 * d, 0, 0), "sakal": (-.12 * u + .40 * j, 0, 0), "cark": (0, -1.1 * u + .9 * d, 0), "fener": (.18 * u - .35 * d + .2 * j, .1 * j, 0), "lamba.s": 1 + .15 * u, "plaka": (.7 * d + .5 * j, 0, 0), "zincir": (-.5 * d + .2 * j, 0, 0), "zincir2": (-.5 * d + .4 * j, 0, 0), "etek_ark": (.35 * d, 0, 0), "etek_sol": (0, -.20 * max(0, j), 0), "etek_sag": (0, .20 * max(0, j), 0), "goz.s": 1 + .3 * u, "kapi": (0, 0, .5 * j)})
        g = yol(t, (0, ELG), (.25, (-1.15, -.75, 2.2)), (.45, (-.62, -.42, 3.28)), (.60, (-.60, -.30, 3.36)), (.655, (-.62, -1.15, 2.75)), (.70, (-.55, -1.42, 1.12)), (.86, (-.55, -1.40, 1.12)), (1, ELG)); a = key(t, (0, 0), (.25, -1.4), (.45, -3.35), (.60, -3.6), (.70, -1.12), (.86, -1.12), (1, 0))
        l = yol(t, (0, ELS), (.28, (.45, -.95, 2.0)), (.45, (-.30, -.42, 3.10)), (.60, (-.28, -.30, 3.18)), (.655, (-.30, -1.05, 2.60)), (.70, (-.26, -1.22, 1.22)), (.82, (-.26, -1.20, 1.22)), (1, ELS)); return durus(p, sol=l, sag=g, sag_r=(a, 0, 0), dl=(1, .1, .2), dr=(-1, .1, .2), ayak_l=(0, -.10 * d, 0), ayak_r=(0, .16 * d, 0))
    def breath(t):
        """1.286 sn; .9'da üfler: içine çeker, kafesin lambası kehribardan maviye döner (uyarı), göğsü öne açılır, sakalı savrulur."""
        u = key(t, (0, 0), (.50, 1), (.62, 1.06), (.70, 0)); d = key(t, (.62, 0), (.70, 1), (.90, .92), (1, 0)); m = key(t, (.10, .02), (.45, .9), (.62, 1.15), (.75, 1.45), (.92, 1.1), (1, .02)); sh = wave(t, 17) * .012 * (u + d)
        p = ekle(soluk(t, 1, .3), {"mavi.s": 1.0, "govde.p": (sh, .20 * u - .18 * d, -.02 * u - .10 * d), "govde": (-.14 * u + .12 * d, 0, 0), "gogus": (-.16 * u + .16 * d, sh, 0), "gogus.s": (1 + .05 * u - .02 * d, 1 + .07 * u - .02 * d, 1 + .02 * u), "kafa": (-.30 * u + .10 * d, 0, 0), "sakal": (.22 * u - .75 * d + .12 * wave(t, 14) * d, .08 * wave(t, 11) * d, 0), "plaka": (-.3 * u + .7 * d + .2 * wave(t, 12) * d, 0, 0), "zincir": (-.7 * d, 0, 0), "zincir2": (-.5 * d + .2 * wave(t, 12) * d, 0, 0), "etek_ark": (.30 * d, 0, 0), "etek_sol": (.10 * d, -.15 * d, 0), "etek_sag": (.1 * d, .15 * d, 0), "cark": (0, .5 * u, 0), "kapi": (0, 0, .7 * d + .1 * wave(t, 13) * d), "goz.s": 1 + .3 * d})
        p["mavi.s"] = m; p["lamba.s"] = max(.02, 1 - key(t, (.05, 0), (.40, 1), (.92, 1), (1, 0)))
        return durus(p, sol=ELS + V((.14, .30, .16)) * u + V((.26, .42, .10)) * d, sag=ELG + V((-.05, .16, .10)) * u + V((-.06, .30, .10)) * d, sag_r=(.18 * u + .30 * d, 0, 0), ayak_l=(0, -.16 * d, 0), ayak_r=(0, .14 * d, 0))
    def whistle(t):
        """1.43 sn; 1.0'da: boş halkayı ağzına götürür, üfler; ses çıkmaz, onun yerine makara döner. Sonra kolunu "indirin!" diye savurur: vagon ya da vardiya gelir."""
        u = key(t, (0, 0), (.28, 1), (.56, 1), (.68, 0)); bl = key(t, (.26, 0), (.34, 1), (.54, 1), (.60, 0)); d = key(t, (.60, 0), (.70, 1), (.88, .95), (1, 0)); sp = key(t, (.26, 0), (.70, 1), (1, 1)); sh = bl * wave(t, 16) * .012
        p = ekle(soluk(t, 1, .4), {"govde.p": (sh, .06 * u - .12 * d, .03 * u - .10 * d), "govde": (-.04 * u + .07 * d, 0, -.10 * d), "gogus": (-.06 * u + .09 * d, 0, .08 * u - .18 * d), "gogus.s": (1 + .02 * bl, 1 + .03 * bl, 1), "kafa": (-.10 * u + .03 * d, 0, .16 * u - .10 * d), "sakal": (-.12 * bl + .10 * wave(t, 12) * bl, 0, 0), "cark": (0, T * 2 * sp + .3 * wave(t, 9) * d * (1 - t), 0), "lamba.s": 1 - .25 * bl + .3 * d, "plaka": (.15 * wave(t, 10) * max(bl, d), 0, 0), "etek_ark": (.12 * d, 0, 0), "zincir": (-.30 * d, .1 * d, 0), "zincir2": (-.2 * d, 0, 0), "goz.s": (1, 1, 1 - .5 * bl + .4 * d)})
        q = durus(p, sol=yol(t, (0, ELS), (.27, (.30, -1.00, 2.62)), (.56, (.30, -1.00, 2.63)), (.64, (.95, -.55, 3.05)), (.70, (1.0, -1.35, 1.95)), (.88, (1.0, -1.32, 1.98)), (1, ELS)), sol_r=yol(t, (0, (-.3, 0, 0)), (.27, (-2.4, .2, .5)), (.56, (-2.4, .2, .5)), (.70, (-1.35, 0, 0)), (.88, (-1.35, 0, 0)), (1, (-.3, 0, 0))), dl=(1, .3, -.3), sag=ELG + V((0, 0, .16 * u)), ayak_l=(0, -.08 * d, 0))
        # Halka ağza gider: zincir eli izler
        q["zincir"] = (-1.05 * u - .3 * d, -.10 * u, .25 * u); q["zincir2"] = (-1.15 * u - .2 * d, .1 * u, 0); q["zincir.p"] = (0, -.02 * u, .06 * u); return q
    def comel(c, sh=0.0): return {"govde.p": (sh, -.10 * c, -.24 * c), "govde": (.24 * c, 0, -.42 * c), "gogus": (.22 * c, .10 * c, -.20 * c), "kafa": (-.34 * c, 0, .52 * c), "omuz": (0, .12 * c, 0), "goz.s": 1 + .4 * c, "etek_ark": (.25 * c, 0, 0)}
    def charge(t):
        """1.143 sn; .8'de fırlar: sağ ayağını üç kez yere vurur (her vuruşta kafes çınlar), balyozu geri çeker, sol omzunu indirir."""
        st = [max(0, math.sin(math.pi * max(0, min(1, (t - a) / .17)))) for a in (.02, .21, .40)]; up = sum(st); im = sum(max(0, 1 - abs(t - a - .185) / .05) for a in (.02, .21, .40)); c = key(t, (.30, 0), (.66, 1), (1, 1)); go = key(t, (.66, 0), (.74, 1)); sh = .012 * wave(t, 15) * c
        p = ekle(soluk(t, 1, .3), comel(c, sh), {"govde.p": (.05 * up, .12 * c * (1 - go) - .22 * go, .03 * up - .05 * im), "govde": (0, .05 * up, 0), "plaka": (.5 * im, 0, 0), "fener": (.15 * im, .15 * up, 0), "sakal": (.2 * im, 0, 0), "cark": (0, -.35 * up - 1.2 * c, 0), "zincir": (.2 * im, .1 * up, 0), "lamba.s": 1 + .25 * im + .15 * c, "kapi": (0, 0, .3 * im), "etek_sag": (0, .2 * up, 0)})
        return durus(p, sol=ELS.lerp(V((.55, -1.0, 1.75)), c), sag=ELG.lerp(V((-1.15, .62, 1.55)), c), sag_r=(.75 * c, 0, 0), ayak_r=(0, .34 * c * (1 - .0 * go), .30 * up), ar=(-.2 * up, 0, 0), ayak_l=(0, -.18 * c, 0), dl=(1, -.2, .2))
    def rush(t):
        """Hücum koşusu, döngü: omuz önde, buz ayaklar zemini döver, balyoz arkada sürünür."""
        s, c = wave(t), wave(t, 1, .25); ul, ur = max(0, -s), max(0, s)
        p = ekle(soluk(t, 1, .4), comel(1.0), {"govde.p": (0, -.14, .05 * abs(c) - .02), "govde": (.03 * wave(t, 2), .04 * s, .05 * c), "gogus": (0, 0, -.04 * c), "sakal": (.45 + .12 * wave(t, 2, -.1), 0, 0), "fener": (.40 + .10 * wave(t, 2), .12 * s, 0), "lamba.s": 1.2, "plaka": (.5 + .3 * wave(t, 4), 0, 0), "cark": (0, -T * t, 0), "zincir": (.5 + .15 * wave(t, 2, -.1), 0, 0), "zincir2": (.4 + .2 * wave(t, 2, -.2), 0, 0), "etek_ark": (.45 + .1 * wave(t, 2), 0, 0), "etek_sol": (.4, -.1, 0), "etek_sag": (.4, .1, 0), "kapi": (0, 0, .25 * wave(t, 2))})
        return durus(p, sol=V((.55, -1.02, 1.72 + .04 * c)), sag=V((-1.18, .66 + .06 * c, 1.50 + .05 * wave(t, 2))), sag_r=(.95 + .08 * c, 0, 0), ayak_l=(0, -.10 - .52 * c, .26 * ul), ayak_r=(0, -.05 + .52 * c, .26 * ur), al=(.35 * ul, 0, 0), ar=(.35 * ur, 0, 0), dl=(1, -.2, .2))
    def stunned(t):
        """2.5 sn, bir kez: duvara ya da vagona çarpar, geri seker, tek dizine düşer; lamba deli gibi sallanır (vur!), kapı açılır; son yarım saniyede balyoza dayanıp kalkar."""
        q = t * 2.5; k = key(q, (0, 0), (.12, 1), (.45, 0)); f = key(q, (.10, 0), (.55, 1), (2.0, 1), (2.5, 0)); e = math.exp(-q * .9); w = wave(q, 1.3); up = key(q, (1.95, 0), (2.2, 1), (2.5, 0)); w2 = wave(q, .8)
        p = ekle(soluk(t, 4, .8), {"govde.p": (.05 * w2 * f, .30 * k + .10 * f, -.40 * f + .10 * k), "govde": (-.24 * k + .16 * f, .08 * w2 * f, .04 * f), "gogus": (-.16 * k + .20 * f, .05 * w2 * f, 0), "kafa": (-.35 * k + .32 * f - .3 * up, .14 * wave(q, .8, -.1) * f, .20 * wave(q, .8, -.2) * f), "sakal": (.5 * k, .2 * w * e, 0), "fener": (.35 * wave(q, 1.3, .1) * e, .60 * w * e, 0), "lamba": (0, .60 * w * e, 0), "lamba.s": 1 + .35 * f, "plaka": (.7 * wave(q, 2) * e, 0, 0), "kapi": (0, 0, 1.1 * f + .2 * w * e), "cark": (0, 2.0 * key(q, (0, 0), (1.4, 1), (2.5, 1)), 0), "goz.s": (1, 1, 1 - .75 * f + .4 * up), "zincir": (.2 * w * e, .3 * w * e, 0), "zincir2": (0, .4 * wave(q, 1.3, -.2) * e, 0), "etek_ark": (.30 * f, 0, 0), "etek_sol": (0, -.25 * f, 0), "etek_sag": (0, .25 * f, 0)})
        return durus(p, sol=ELS + V((-.02, -.10, -.75)) * f + V((.3, .1, .7)) * k, sag=ELG + V((.02, -.12, .06)) * f, sag_r=(-.10 * f, .06 * w2 * f, 0), ayak_r=(0, .46 * f, .02 * f), ar=(.6 * f, 0, 0), ayak_l=(0, -.14 * f, 0))
    def hurt(t):
        v = key(t, (0, .4), (.2, 1), (1, 0)); j = yay(t, 2, 3); p = ekle(soluk(t, 1, .2), {"govde.p": (0, .12 * v, -.04 * v), "govde": (-.05 * v, .03 * v, .05 * v), "gogus": (-.08 * v, 0, .08 * v), "kafa": (-.16 * v, .10 * v, .14 * v), "sakal": (.3 * j, .1 * j, 0), "fener": (.2 * j, .35 * j, 0), "lamba": (0, .35 * j, 0), "lamba.s": 1 - .35 * v, "plaka": (.5 * j, 0, 0), "kapi": (0, 0, .3 * v), "goz.s": (1.05, 1, 1 - .6 * v), "zincir": (0, .3 * j, 0), "cark": (0, .2 * j, 0)})
        return durus(p, sol=ELS + V((-.30, -.10, .22)) * v, sag=ELG + V((0, .03, .04)) * v, sag_r=(.05 * v, 0, 0))
    def stage(t):
        """1.6 sn: sol avucunu kafesten içeri uzatıp lambasını örter: yağ pahalı. Işık parmaklarının arasından sızar, başını kaldırıp karanlığa bağırır; elini çekince alev daha büyüktür."""
        c = key(t, (0, 0), (.26, 1), (.70, 1), (.90, 0)); r = key(t, (.32, 0), (.48, 1), (.72, 1), (.86, 0)); sh = r * wave(t, 18) * .012; big = key(t, (.72, 0), (.84, 1), (1, 0))
        p = ekle(soluk(t, 1, .4), {"govde.p": (sh, .05 * c - .05 * big, -.12 * c + .06 * r), "govde": (.08 * c - .16 * r, 0, 0), "gogus": (.08 * c - .16 * r, sh, 0), "kafa": (.28 * c - .75 * r, 0, .14 * wave(t, 3) * r), "sakal": (-.3 * r + .15 * wave(t, 13) * r, 0, 0), "plaka": (.25 * wave(t, 12) * r, 0, 0), "cark": (0, T * key(t, (.3, 0), (.8, 1)), 0), "kapi": (0, 0, .5 * r), "zincir": (-.2 * r, 0, 0), "zincir2": (.3 * wave(t, 6) * r, 0, 0), "etek_ark": (.2 * r, 0, 0), "etek_sol": (0, -.25 * r, 0), "etek_sag": (0, .25 * r, 0), "goz.s": 1 + .28 * r}); p["lamba.s"] = max(.05, 1 - .72 * c + .45 * big)
        return durus(p, sol=ELS.lerp(dunya(p, UST) @ (LAMP + V((-.08, -.58, .24))), c), sol_r=(0, 0, -.25 * c), sag=ELG + V((-.10, -.10, .50)) * r, sag_r=(-.35 * r, .15 * r, 0), dl=(1, -.4, .1))
    def die(t):
        """4 sn. Yukarıdan düdük: başını kaldırıp dinler. Balyozu bırakır (yana devrilir). Diz çöker, sol eliyle lambasını kendi söndürür. Kapı açılır, makara boşalır, kafes yere oturur;
        baş öne düşer, içi boş kalır."""
        q = t * 4; hear = key(q, (.0, 0), (.45, 1), (1.05, 1), (1.6, 0)); drop = key(q, (.75, 0), (1.25, 1)); dj = yay((q - 1.25), 2, 3) if q > 1.25 else 0; kn = key(q, (1.15, 0), (1.85, 1)); pin = key(q, (1.5, 0), (2.1, 1), (2.55, 1), (3.05, 0)); out = key(q, (2.12, 1), (2.30, .0)); fl = 1 + .12 * wave(q, 5); sit = key(q, (2.75, 0), (3.30, 1)); sj = yay((q - 3.30), 2.5, 5) if q > 3.30 else 0; op = key(q, (2.55, 0), (3.10, 1)); s = sit * sit
        p = {"govde.p": (0, .05 * hear + .08 * kn, -.36 * kn - .52 * s + .03 * abs(sj)), "govde": (-.05 * hear + .10 * kn - .10 * s, 0, 0), "gogus": (-.08 * hear + .10 * kn - .10 * s, .0, 0), "kafa": (-.62 * hear + .34 * kn + .36 * s + .06 * sj, .12 * s, .10 * wave(q, .8) * hear), "sakal": (.15 * hear - .30 * s + .2 * sj, 0, 0), "goz.s": (1, 1, max(.02, 1 + .3 * hear - .4 * kn - key(q, (2.3, 0), (3.2, .95)))), "lamba.s": max(.02, out * fl), "mavi.s": .02, "fener": (0, .12 * wave(q, 1) * math.exp(-max(0, q - 2.1)), 0), "plaka": (.25 * wave(q, 2) * hear + .6 * sj, 0, 0), "kapi": (0, 0, 1.6 * op + .2 * sj), "cark": (0, .3 * wave(q, 2) * hear - 9.0 * key(q, (2.6, 0), (3.9, 1)), 0), "zincir": (.0, .2 * hear * wave(q, 1), 0), "zincir2": (.3 * sj, .25 * hear * wave(q, 1, -.2), 0), "etek_ark": (.35 * kn + .55 * s, 0, 0), "etek_sol": (0, -.30 * kn - .65 * s, 0), "etek_sag": (0, .30 * kn + .65 * s, 0), "omuz": (0, .12 * s, 0)}
        L = yol(q, (0, ELS), (.5, ELS + V((.05, -.1, .1))), (1.5, (1.0, -.60, 1.3)), (2.1, dunya(p, UST) @ (LAMP + V((.0, -.58, .22)))), (2.55, dunya(p, UST) @ (LAMP + V((.0, -.58, .22)))), (3.3, (1.12, -.45, .30)))
        G = yol(q, (0, ELG), (.75, ELG), (1.3, (-1.25, -.35, 1.35)), (1.9, (-1.10, -.45, .95)), (3.3, (-1.15, -.35, .28)))
        durus(p, sol=L, sol_r=(.1 * pin, 0, -.25 * pin), sag=G, sag_r=(-.5 * kn, 0, 0), ayak_r=(-.06 * s, .42 * kn - .75 * s, .0), ar=(.55 * kn - .55 * s, 0, 0), ayak_l=(.06 * s, -.10 * kn - .30 * s, 0))
        # Bırakılan balyoz eli izlemez: dünyada kendi başına devrilir.
        Me = dunya(p, UST + SAG); hd = V(bones_el()); fall = 1.45 * drop * drop + .06 * dj; piv = ELG + V((0, 0, -1.30)); Mw = Matrix.Translation(piv) @ Matrix.Rotation(-fall, 4, 'Y') @ Matrix.Translation(-piv); M = Matrix.Translation(-hd) @ Me.inverted() @ Mw @ Matrix.Translation(hd); loc, rot, _ = M.decompose(); e = rot.to_euler('XYZ')
        if q > .75: p["cekic.p"] = tuple(loc); p["cekic"] = (e.x, e.y, e.z)
        return p
    def bones_el(): return ELG
    for n, sec, f in (("idle", 5.0, idle), ("run", 1.5, run), ("slam", 1.357, slam), ("breath", 1.286, breath), ("whistle", 1.43, whistle), ("charge", 1.143, charge), ("rush", .55, rush), ("stunned", 2.5, stunned), ("hurt", .4, hurt), ("stage", 1.6, stage), ("die", 4.0, die)): b.klip(n, sec, f)

if __name__ == "__main__":
    reset(89); pisir("ustabasi", [foreman()], budget=6000)
