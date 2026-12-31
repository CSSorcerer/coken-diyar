"""MDL_156 2. perdenin çevre hikâyeleri (GDD 16: 11-21): mühür mantarı, mantar olmuş at, yön levhaları ağacı, yosunlu çan, dinleyen çeşme, ipli âşıklar,
yosun battaniyeli uyuyan, boy tahtası, dinleyici taburesi. Boyası MDL_070'in atlasıdır (orman): yeni doku inmez (devsirme.py). Ön yüz -Y."""
import sys, pathlib
sys.path.insert(0, str(pathlib.Path(__file__).parent))
from devsirme import *
from koylu import boru
reset(156)
def K(x0, y0, x1, y1): return tuple(c / 1400 for c in (x0, y0, x1, y1)) # Atlasın 1400 piksellik resminden köşe
MOR, YOSUN, KOYU, ACIK, KALAS, ALTIN, TAS, MUM, DAMAR, TOPRAK, SOLUK = K(225, 1050, 335, 1180), K(266, 342, 296, 374), K(815, 520, 850, 580), K(70, 990, 140, 1022), K(772, 595, 800, 670), K(553, 448, 598, 502), K(335, 340, 378, 378), K(398, 394, 430, 430), K(770, 455, 820, 505), K(818, 1200, 885, 1300), K(66, 1060, 100, 1160)
YAPRAK = K(403, 342, 431, 373); BRONZ = K(1029, 524, 1055, 535); SOLUNGAC = K(720, 862, 790, 900)
_m = bpy.data.materials.new("boya")
def B(size, k, pos=(0, 0, 0), rot=(0, 0, 0), rough=.008, bevel=0): return put(boya(solid(size, _m, rough, bevel), k, size[0] > size[2]), pos, rot)
def L(prof, k, sides=12, pos=(0, 0, 0), rot=(0, 0, 0), rough=.008): return put(boya(lathe(prof, _m, sides, rough), k), pos, rot)
def T(pts, k, sides=6): return boya(boru([(V(*p), r) for p, r in pts], _m, sides), k)
def O(r, k, pos, scale=(1, 1, 1), rough=.05, d=2): return put(boya(orb(r, _m, d, rough, scale=scale), k), pos)
def P(pts, h, k, pos, rot=(0, 0, 0), under=True): return put(boya(plate(pts, h, _m, under=under), k), pos, rot)
def mantar(x, y, z, r, h, lean=0, kap=MOR, sides=9):
    t = (x + math.sin(lean) * h, y, z + h * math.cos(lean))
    return [T([((x, y, z - .03), r * .34), ((x + (t[0] - x) * .35, y, z + h * .55), r * .22), (t, r * .26)], ACIK, 5), L([(r * .25, -.02), (r * .97, -.05 * r)], SOLUNGAC, sides, t, (0, lean, 0), 0), L([(r * .97, -.06 * r), (r, .04 * r), (r * .84, r * .4), (r * .46, r * .64), (.005, r * .72)], kap, sides, t, (0, lean, 0))]
p = {}

# 11: şapkası balmumu mühür: basılmış halka ve ortasında zarf çizgisi
o = [T([((0, 0, -.05), .1), ((.03, 0, .2), .065), ((0, 0, .42), .075)], ACIK, 7), L([(.06, .4), (.27, .37)], SOLUNGAC, 12, rough=0), L([(.27, .36), (.32, .42), (.29, .52), (.22, .55), (.2, .515), (.005, .53)], MUM, 13, rough=.012)]
o += [put(boya(ring(.135, .016, _m, 12, 4), MUM), (0, 0, .535)), B((.17, .022, .02), MUM, (-.035, 0, .54), (0, 0, .5), 0), B((.17, .022, .02), MUM, (.035, 0, .54), (0, 0, -.5), 0)] + [T([((.27 * math.cos(a), .27 * math.sin(a), .38), .035), ((.29 * math.cos(a), .29 * math.sin(a), .26), .03), ((.29 * math.cos(a), .29 * math.sin(a), .22), .004)], MUM, 5) for a in (.4, 2.2, 3.6, 5.0)]
p["muhur_mantar"] = o

# 13: at: diz çökmüş, gövdesi yosun, yelesi mantar; koşumun kayışı boynunda kalmış. Başı sola (-X), arabasına dönük değil.
ET = K(66, 1060, 100, 1160)
o = [O(.5, ET, (.15, 0, .3), (1.35, .72, .8)), O(.36, ET, (.68, .02, .34), (1, .95, .95), d=1), O(.42, YOSUN, (.3, .02, .5), (1.25, .8, .55)), T([((-.3, 0, .42), .27), ((-.62, -.02, .8), .19), ((-.8, -.04, 1.16), .15)], ET, 7)]
o += [T([((-.72, -.04, 1.24), .13), ((-.86, -.07, 1.2), .15), ((-1.06, -.11, 1.0), .11), ((-1.24, -.15, .8), .09), ((-1.3, -.16, .74), .07)], ET, 7)] + [T([((-.78, s * .08 - .04, 1.3), .04), ((-.72, s * .12 - .04, 1.52), .005)], ET, 4) for s in (-1, 1)]
o += [T([((-.2, s * .3, .28), .12), ((-.62, s * .36, .16), .085), ((-.4, s * .4, .04), .065), ((-.2, s * .4, .03), .07)], ET, 5) for s in (-1, 1)] + [T([((.62, s * .3, .25), .15), ((.28, s * .42, .1), .08), ((.62, s * .46, .04), .065)], ET, 5) for s in (-1, 1)]
o += [T([((.98, .02, .42), .05), ((1.14, .05, .2), .07), ((1.12, .02, -.02), .02)], YAPRAK, 5)]
for k in range(7): t = k / 6; o += mantar(-.68 + t * .5, .12, 1.22 - t * .55, .095 - .015 * (k % 3), .12 + .04 * (k % 2), -.1 + .1 * k, MOR, 7) # Yele
for x, y, r, h, a in ((.2, -.05, .24, .3, .1), (.52, .1, .16, .24, .35), (.0, .16, .13, .2, -.3), (.42, -.24, .1, .16, .1)): o += mantar(x, y, .62, r, h, a, MOR if r > .15 else DAMAR, 8)
o += [put(boya(ring(.27, .028, _m, 12, 4), KOYU), (-.42, -.01, .52), (0, -.75, 0)), T([((-.35, -.27, .5), .018), ((.2, -.5, .36), .018), ((.95, -.5, .06), .018), ((1.3, -.45, .0), .018)], KOYU, 4), O(.035, KOYU, (-.94, -.2, 1.14), d=1, rough=0), O(.035, KOYU, (-.94, .06, 1.14), d=1, rough=0), T([((-1.14, -.23, .98), .02), ((-1.17, -.03, .98), .02)], KOYU, 4)]
p["at_mantar"] = o

# 14: levhalar. Bir levha: çivisi (0,0,0)'da, sivri ucu +X. Ağaçta otuz iki çakılı, sekizi oynar (oyun koyar).
def levha(w, h, k, yazi=True):
    o = [P([(-w * .42, -h / 2), (w * .44, -h / 2), (w * .58, 0), (w * .44, h / 2), (-w * .42, h / 2), (-w * .38, 0)], .028, k, (0, .014, 0), (math.pi / 2, 0, 0))]
    if yazi: o += [P([(-w * .3, -.012), (w * .3, -.012), (w * .26, .014), (-w * .3, .012)], .004, TOPRAK, (0, -.012, .012), (math.pi / 2, 0, 0), False), P([(-w * .3, -.01), (w * .06, -.01), (w * .06, .01), (-w * .3, .01)], .004, TOPRAK, (0, -.012, -.035), (math.pi / 2, 0, 0), False)]
    return o
p["levha"] = levha(.86, .2, KALAS) + [O(.022, TAS, (0, -.03, 0), d=1, rough=0)]
o = [T([((0, 0, -.1), .3), ((.03, 0, .3), .2), ((-.05, .02, 1.2), .17), ((.05, 0, 2.2), .15), ((-.02, 0, 3.05), .13)], SOLUK, 8)]
for a in (.3, 1.6, 2.9, 4.0, 5.3): o.append(T([((.12 * math.cos(a), .12 * math.sin(a), .22), .1), ((.42 * math.cos(a), .42 * math.sin(a), .05), .07), ((.7 * math.cos(a + .2), .7 * math.sin(a + .2), -.05), .02)], KOYU, 5))
o += mantar(-.02, 0, 2.98, .62, .22, .08, MOR, 14) + mantar(.42, -.42, 0, .16, .26, .15) + mantar(-.5, -.3, 0, .12, .18, -.2, DAMAR)
for k in range(32):
    z = .52 + k * .072 + R(-.02, .02); a = (k * 2.4) % math.tau; w = R(.5, .8); yon = 1 if k % 2 else -1
    l = levha(w, R(.12, .16), (KALAS, ACIK, KOYU, SOLUK)[k % 4], k % 3 != 2)
    if yon < 0: turn(l, (0, 0, 0), (0, 0, math.pi))
    turn(l, (yon * w * .22, yon * (-.19 - .02 * (k % 4 // 2)), 0))
    turn(l, (0, 0, 0), (0, R(-.16, .16), 0)); turn(l, (0, 0, z), (0, 0, a))
    o += l
p["levha_agaci"] = o

# 15: çan: yan yatmış, yarısı yosunda. Dili yok. Yama ayrı parçadır; halka geçince kurur.
can = [L([(.74, -.02), (.76, .04), (.66, .12), (.5, .3), (.44, .56), (.42, .74), (.3, .88), (.1, .93), (.005, .94)], BRONZ, 18, rough=.01), L([(.72, .0), (.44, .3), (.32, .7), (.005, .75)], TOPRAK, 16, rough=0), put(boya(ring(.5, .025, _m, 16, 4), KOYU), (0, 0, .34)), put(boya(ring(.44, .02, _m, 14, 4), KOYU), (0, 0, .7)), put(boya(ring(.13, .04, _m, 9, 5), KOYU), (0, 0, 1.04), (math.pi / 2, 0, 0))]
turn(can, (.02, .1, .2), (.42, 0, .5))
o = can + [O(.42, YOSUN, (.1, .5, .12), (1.7, .9, .7)), O(.3, YAPRAK, (-.62, .2, .05), (1.2, 1.2, .6)), O(.28, YOSUN, (.68, .16, .06), (1, 1.3, .6)), O(.3, YAPRAK, (-.1, .52, 1.0), (1.2, .9, .4), d=1), O(.4, YOSUN, (-.42, .12, .6), (.9, 1.2, .9)), O(.3, YAPRAK, (.16, .0, 1.06), (1.2, 1, .5)), O(.17, YOSUN, (-.05, -.36, .95), (.9, .6, 1.5), d=1), O(.2, YOSUN, (.42, .3, .72), (.9, 1, .6), d=1), O(.3, YOSUN, (.2, -.62, .02), (1.9, .8, .5), d=1)]
o += mantar(.5, .55, .32, .16, .25, .2) + mantar(-.62, .5, .2, .12, .2, -.2, DAMAR)
p["can_yosun"] = o
p["yosun_yama"] = [O(.34, YAPRAK, (0, 0, .0), (1.15, .85, .26), .07), O(.16, YOSUN, (.3, .14, .0), (1, 1, .4), .05, 1), O(.13, YOSUN, (-.3, -.12, .0), (1.1, .9, .4), .05, 1)]

# 16: çeşme: teknesi sekizgen, sütununda taş bir kulak; ağzı değil kulağı var. Levhası önünde eğik.
o = [L([(.98, -.05), (1.02, .06), (.92, .14), (.94, .44), (1.02, .46), (1.02, .56), (.84, .56), (.8, .34)], TAS, 8, rough=.015), L([(.83, .47), (.005, .475)], DAMAR, 8, rough=0), L([(.3, .3), (.24, .5), (.2, .6), (.18, 1.25), (.27, 1.34), (.3, 1.46), (.1, 1.56), (.005, 1.6)], TAS, 8, (0, .3, 0), rough=.012)]
o += [T([((.0, .1, 1.36), .05), ((-.17, .08, 1.3), .055), ((-.2, .08, 1.1), .055), ((-.09, .09, .92), .06), ((.04, .1, .86), .065)], ACIK, 6), T([((.02, .1, 1.24), .035), ((-.08, .09, 1.2), .035), ((-.09, .09, 1.08), .035), ((.0, .1, 1.02), .04)], ACIK, 5)] # Kulak
o += [B((.62, .04, .34), KALAS, (.95, -.72, .42), (-.3, .06, .25), .01), B((.07, .06, .62), KOYU, (.98, -.66, .22), (-.25, 0, .2))] + [turn([B((.44 - .1 * k, .008, .03), TOPRAK, (-.03 * k, -.026, .08 - k * .08), rough=0)], (.95, -.72, .42), (-.3, .06, .25))[0] for k in range(3)]
o += [O(.2, YOSUN, (-.7, -.5, .52), (1.2, .8, .4), d=1), O(.24, YAPRAK, (-.85, .3, .05), (1, 1.2, .6), d=1), O(.16, YOSUN, (.15, .3, 1.58), (1.4, 1, .4), d=1)] + mantar(-.95, -.55, 0, .15, .24, -.2) + mantar(.8, .6, .1, .2, .34, .2)
p["cesme"] = o

# 17: âşık: gövdesi eşine (+X) eğilir; iki kez konur. İp boyunca zarf kayar (oyun).
o = [T([((-.2, 0, -.05), .13), ((-.17, 0, .3), .09), ((-.04, 0, .75), .08), ((.1, 0, 1.12), .09)], ACIK, 8), L([(.1, -.02), (.42, -.04)], SOLUNGAC, 14, (.12, 0, 1.14), (0, .38, 0), 0), L([(.42, -.05), (.44, .02), (.38, .16), (.22, .27), (.005, .31)], MOR, 14, (.12, 0, 1.14), (0, .38, 0)), O(.2, YOSUN, (-.2, 0, 0), (1.3, 1.1, .4), d=1)] + mantar(-.42, -.14, 0, .1, .16, -.2, DAMAR, 7) + [put(boya(ring(.1, .016, _m, 8, 4), ALTIN), (.06, 0, 1.0), (0, .3, 0))]
p["asik"] = o
p["asik_ip"] = [T([((-.6 + 1.2 * k / 8, 0, 1.0 - .16 * (1 - (k / 4 - 1) ** 2)), .013) for k in range(9)], ALTIN, 4)]

# 18: uyuyan: yosun battaniye, altında dizleri; başında ulak şapkası yüzüne inmiş, yastığı posta torbası. Kalkan: aynı yosun ayakta.
def sapka(pos, rot, s=1.0): return turn([L([(.34 * s, 0), (.3 * s, .03), (.17 * s, .06), (.13 * s, .2 * s), (.07 * s, .36 * s), (.005, .46 * s)], KALAS, 11, rough=.014), put(boya(ring(.165 * s, .022, _m, 11, 4), MUM), (0, 0, .07))], pos, rot)
o = [O(.5, YOSUN, (.1, 0, .06), (1.5, .72, .48), .07), O(.24, YAPRAK, (.62, -.06, .2), (1.1, 1.0, .85), .05), O(.24, YOSUN, (.42, .12, .24), (1.2, .9, .7), .05, 1), O(.17, YAPRAK, (-.3, -.24, .2), (1.4, .8, .7), .04, 1), O(.25, KALAS, (-.86, .06, .12), (1, 1.3, .62), .03), O(.3, YAPRAK, (.0, -.36, -.02), (2.4, .6, .3), .06, 1)]
o += sapka((-.7, -.02, .26), (-.35, -.75, .15)) + mantar(.2, .1, .3, .1, .14, .1, DAMAR, 7) + mantar(.36, -.12, .28, .07, .1, -.1, MOR, 7)
p["uyuyan"] = o
o = [L([(.34, -.02), (.3, .25), (.24, .55), (.27, .85), (.2, 1.02), (.12, 1.12)], YOSUN, 10, rough=.05), O(.19, YAPRAK, (0, -.03, 1.2), (1, 1, 1.05), .03)] + [T([((s * .22, 0, .95), .09), ((s * .34, -.05, .68), .075), ((s * .33, -.12, .42), .05), ((s * .32, -.12, .26), .012)], YAPRAK, 5) for s in (-1, 1)]
o += [T([((.3 * math.cos(a), .3 * math.sin(a), .3), .05), ((.36 * math.cos(a), .36 * math.sin(a), .08), .03), ((.4 * math.cos(a), .4 * math.sin(a), -.02), .005)], YOSUN, 4) for a in (.2, 1.3, 2.5, 3.6, 4.4, 5.3)] + sapka((0, -.02, 1.27), (-.12, .1, 0)) + mantar(-.18, -.05, .98, .08, .1, -.4, DAMAR, 7)
p["kalkan"] = o

# 20: boy tahtası: duvara dayalı kalas, dokuz çizik; yukarı çıktıkça çiziğin ucunda mantar büyür. En üstü kahramana kalır.
o = [B((.62, .07, 2.1), ACIK, (0, 0, 1.05), rough=.012, bevel=.01), B((.74, .1, .12), KOYU, (0, 0, 2.1)), B((.74, .12, .1), KOYU, (0, 0, .04))]
for k in range(9):
    z = .5 + k * .13; w = .3 - (k % 3) * .04
    o.append(B((w, .012, .024), TOPRAK, (-.24 + w / 2, -.038, z), (0, R(-.04, .04), 0), 0))
    if k > 1: r = .022 + .011 * k; o += [T([((.1, -.03, z - .02), r * .4), ((.15, -.08, z - .01), r * .34), ((.17, -.1, z + r), r * .3)], ACIK, 4), L([(r, 0), (r * .85, r * .5), (.004, r * .8)], MOR if k % 2 else DAMAR, 7, (.17, -.1, z + r), rough=0)]
p["boy_tahtasi"] = o
p["centik"] = [B((.4, .014, .034), ALTIN, (0, 0, 0), (0, .03, 0), 0)]

# 12: çekilen perde: kıvrımlı kumaş, üstünden asılı
p["perde"] = [B((.09, .03 + .025 * (k % 2), .52), MUM, (-.165 + k * .082, -.012 * (k % 2), -.26), (0, R(-.03, .03), 0), .006) for k in range(5)]

# 21: tabure
p["tabure"] = [L([(.16, .29), (.2, .3), (.2, .35), (.18, .37), (.005, .365)], KALAS, 10, rough=.006), L([(.005, .285), (.16, .29)], KOYU, 8, rough=0)] + [T([((.1 * math.cos(a), .1 * math.sin(a), .3), .028), ((.18 * math.cos(a), .18 * math.sin(a), 0), .022)], KOYU, 5) for a in (.5, 2.6, 4.7)]
bitir(p, "assets/models/MDL_156.glb", 16000)
