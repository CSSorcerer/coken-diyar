"""MDL_035 Yerdeki eşya, kurye sandığı ve geçit taşı. Tek atlas: esya.
Her parça bir iz taşır: kese aceleyle yarılmış, şişeler yol için iple sarılmış, geçidin düşen durağının rünü sönmüş."""
import sys, pathlib
sys.path.insert(0, str(pathlib.Path(__file__).parent))
from parca import *

FAST = "--hizli" in sys.argv
reset(35)
GOLD = paint("altin", "8a4c0a", "f0b030", "fff0a0", scale=2.2, edge=1.0, bump=.25)
LEATHER = paint("deri", "24140f", "6a4128", "a87048", scale=1.7, stroke=(1.4, 1.4, .7), edge=.7, bump=.5)
HOLLOW = paint("oyuk", "050409", "0b0910", "14101a", edge=.05)
GLASS_R = paint("cam_k", "2a060c", "7c1c22", "f0a090", scale=1.4, edge=1.0, bump=.1)
GLASS_B = paint("cam_m", "060c2a", "1f3a86", "a8d0f8", scale=1.4, edge=1.0, bump=.1)
CORK = paint("mantar", "4a2f1c", "966940", "cfa272", scale=4, edge=.6, bump=.6)
ROPE = paint("ip", "3d2e20", "97794e", "dcc290", scale=5, edge=.6, bump=.6)
WAX_R = paint("muhur", "56090f", "a81c22", "f2705c", scale=2.2, edge=.8)
WAX_B = paint("muhur_m", "0c2454", "2560b0", "86c4f4", scale=2.2, edge=.8)
PAPER = paint("parsomen", "8a6638", "d9b878", "fff0c4", scale=1.5, stroke=(.4, 2, 2), stain="8a4a20", edge=.7)
PALE = paint("parsomen_m", "5f7288", "b4c4c8", "f0f6ea", scale=1.5, stroke=(.4, 2, 2), stain="3a5a80", edge=.7)
RIBBON = paint("kurdele", "0b2a5e", "2468c4", "7cc6ff", scale=2, stroke=(2, 2, .6), edge=.8)
CLOTH = paint("bez", "8c6642", "dcb484", "ffeec8", scale=1.5, stroke=(2.4, 2.4, .5), stain="a88064", edge=.6, bump=.5)
PATCH = paint("yama", "2c1c2a", "6c4450", "a87878", scale=3, stroke=(4, 4, .5), edge=.6)
INK = paint("murekkep", "120c10", "261a1c", "4a3430", edge=.1)
STEEL = paint("celik", "2a2e3a", "7d8794", "e4ecf0", scale=2, edge=1.0, bump=.3)
WOOD = paint("agac", "20130f", "5b3a24", "96683f", scale=1.7, stroke=(.35, 2, 2), bump=.7, edge=.75, stain="2a2028")
IRON = paint("demir", "0e1018", "2f3340", "7c7f8c", scale=2.4, stain="8a4a28", edge=1.0, bump=.5)
STONE = paint("tas", "1e2430", "505a68", "9ea6a8", moss=.32, moss_color="3a6a58", crack=.7, edge=.8, bump=.5)
WORN = paint("asinmis", "3c4650", "78868e", "bcc6c4", scale=.9, crack=.25, edge=.7, bump=.2)
GROOVE = paint("oluk", "07101a", "0e1c2a", "1c3444", edge=.1)
CYAN, CYAN_DIM = light("run", "5fe4ff"), light("run_sonuk", "1f8fc4")
parts, lit = {}, {}
def add(name, shine=(), *objs, k=1.0, at=None): parts[name] = join(list(objs), name); lit[name] = (join(list(shine), name + "_isik") if shine else None, k, at)
K = 3.0 # Küçük eşya üç kat büyük kurulur.

# --- Altın: ağzı açılmış kese, dökülen sikkeler. Sikkede ulak damgası.
def coin(r=.27, stamp=True):
    o = [lathe([(r, 0), (r * 1.02, .06), (r * .84, .075), (r * .78, .055)], GOLD, 8, 0)]
    if stamp: o.append(put(plate([(0, -r * .45), (r * .4, 0), (0, r * .45), (-r * .4, 0)], .03, GOLD), (0, 0, .05)))
    return o
o = []
bag = cloth([(.12, 0), (.36, .1), (.45, .3), (.4, .52), (.24, .68), (.17, .75), (.24, .86), (.31, .95)], 6, .16, LEATHER, 14, rough=.03)
o += turn([bag, put(ring(.2, .045, ROPE, 7), (0, 0, .75)), put(orb(.235, HOLLOW, 1, 0, scale=(1, 1, .2)), (0, 0, .93)), tube([(V(.2, 0, .75), .035), (V(.34, .1, .62), .03), (V(.42, .1, .4), .04)], ROPE, 4)], (-.34, .4, .3), (1.05, 0, .62), .86)
heap = [(.02, -.12, 0, .05, .1), (.46, -.16, 0, .1, -.1), (.14, -.6, 0, 0, .12), (-.42, -.42, 0, -.06, 0), (.64, .26, 0, .1, .1), (.62, -.6, 0, .02, .1),
        (.22, -.3, .1, .2, .16), (.3, .06, .12, -.24, .25), (-.12, -.38, .09, .2, -.12), (.2, -.12, .22, .12, .3), (.74, -.2, .12, .3, -.6), (-.5, -.74, .24, 1.25, .1)]
for n, (x, y, z, a, b) in enumerate(heap): o += turn(coin(stamp=n > 3), (x, y, z), (a, b, R(0, 3)))
glint = [put(orb(.05, light("pirilti", "fff2b0"), 1, 0, scale=(1, 1, .4)), p) for p in ((.34, .14, .26), (.3, -.03, .36), (-.43, -.7, .46))]
add("altin", glint, *o, k=1 / K)

# --- Can iksiri: yuvarlak karın, ip ağ, mühürlü etiket. Işık bantları sıvının derinliği.
rr = lambda z, r=.47, c=.48: math.sqrt(max(r * r - (z - c) ** 2, .0))
liquid = [tonal(lathe([(rr(z), z) for z in (.05, .13, .24, .36, .48, .6, .7)], CORK, 14, 0), ["6e0614", "b80e1c", "ec2224", "ff5a44"], high=1.15, rise=.2)]
liquid += [put(orb(.07, light("parlti", "ffd8c4"), 1, 0, scale=(.7, .5, 1.5)), (-.2, -.4, .58), (.1, -.3, 0)), put(orb(.035, light("parlti", "ffd8c4"), 1, 0), (.12, -.455, .42)), put(orb(.025, light("parlti", "ffd8c4"), 1, 0), (.2, -.41, .56))]
o = [lathe([(.2, -.0), (.3, .02), (.3, .06), (.2, .1)], GLASS_R, 12, 0), lathe([(rr(.69) + .015, .69), (rr(.78) + .012, .78), (rr(.86), .86), (.17, .93), (.155, 1.12), (.21, 1.14), (.21, 1.2), (.15, 1.21)], GLASS_R, 12, 0),
     put(lathe([(.14, 0), (.165, .2), (.14, .23)], CORK, 9, .012), (0, 0, 1.17), (.08, .05, 0)), put(lathe([(.17, 0), (.18, .05), (.1, .09)], WAX_R, 9, .02), (.01, -.02, 1.36), (.08, .05, 0)),
     put(ring(.175, .035, ROPE, 9), (0, 0, 1.0)), put(ring(.485, .03, ROPE, 9), (0, 0, .5))]
for a in (.55, 2.1, 3.7, 5.3): # Ağ: sırt çantasında kırılmasın.
    o.append(tube([(V(math.cos(a + t) * (rr(z) + .02), math.sin(a + t) * (rr(z) + .02), z), .028) for z, t in ((.06, -.2), (.25, -.08), (.5, 0), (.74, .12), (.9, .25))], ROPE, 3))
o += turn([plate([(-.13, -.02), (.13, -.02), (.14, .24), (0, .36), (-.14, .24)], .025, PAPER), put(lathe([(.1, 0), (.09, .035), (.05, .04)], WAX_R, 8, .008), (0, .1, .02))], (.24, -.47, .52), (1.25, 0, .5))
o.append(tube([(V(.13, -.13, 1.0), .015), (V(.25, -.34, .9), .015), (V(.3, -.4, .82), .015)], ROPE, 3))
add("iksir", liquid, *o, k=1 / K)

# --- Mana iksiri: altı köşe, sivri omuz; gümüş kafes. Siluet can iksirinden ayrılır.
liquid = [tonal(lathe([(.4, .06), (.46, .16), (.42, .36), (.34, .58), (.25, .78), (.2, .9)], CORK, 6, 0), ["0a1c78", "1746d8", "3a84ff", "7cc8ff"], high=1.35, rise=.3)]
liquid += [put(orb(.05, light("parlti_m", "e4f6ff"), 1, 0, scale=(.7, .4, 2.6)), (-.17, -.33, .45), (.22, 0, 0)), put(orb(.03, light("parlti_m", "e4f6ff"), 1, 0), (.1, -.34, .33)), put(orb(.022, light("parlti_m", "e4f6ff"), 1, 0), (.06, -.29, .52))]
o = [lathe([(.38, 0), (.44, .03), (.42, .08)], STEEL, 6, 0), lathe([(.21, .88), (.15, 1.0), (.13, 1.24), (.2, 1.26), (.2, 1.32), (.13, 1.33)], GLASS_B, 6, 0),
     put(lathe([(.12, 0), (.15, .15), (.11, .2)], CORK, 8, .01), (0, 0, 1.29)), put(lathe([(.15, 0), (.17, .04), (.07, .12)], WAX_B, 8, .015), (0, 0, 1.44)), put(ring(.165, .03, STEEL, 8), (0, 0, 1.04)), put(ring(.36, .022, STEEL, 6), (0, 0, .58))]
for k in range(6):
    a = math.tau * k / 6; o.append(tube([(V(math.cos(a) * r * 1.03, math.sin(a) * r * 1.03, z), .026) for r, z in ((.46, .1), (.46, .17), (.34, .58), (.21, .9), (.155, 1.04))], STEEL, 3))
moon = [(math.cos(a) * .13, math.sin(a) * .13) for a in [.6 + 5.1 * k / 8 for k in range(9)]] + [(math.cos(a) * .085 + .05, math.sin(a) * .085 + .02) for a in (5.4, 4.4, 3.4, 2.4, 1.3)]
o += turn([plate(moon, .03, STEEL)], (.2, -.42, .7), (1.2, 0, .3)); o.append(tube([(V(.1, -.13, 1.03), .014), (V(.19, -.33, .92), .014), (V(.2, -.4, .8), .014)], STEEL, 3))
add("iksir_mana", liquid, *o, k=1 / K)

# --- Tomarlar
def roll(r, length, mat, sides=14):
    """Sarılı kâğıt: iki ucunda kat kat görünen koyu iz."""
    o = [put(lathe([(r * .6, -length / 2 + .03), (r, -length / 2), (r * 1.02, -length * .2), (r, length * .2), (r, length / 2), (r * .6, length / 2 - .03)], mat, sides, .008), (0, 0, 0), (0, math.pi / 2, 0))]
    for s_ in (-1, 1): o.append(put(ring(r * .78, .016, INK, 8, 3), (s_ * (length / 2 - .012), 0, 0), (0, math.pi / 2, 0)))
    return o
def sheet(curve, length, mat, thick=.022):
    """Açılmış kâğıt ucu: curve (y, z) eğrisi, kenarı yıpranmış."""
    bm = bmesh.new(); rows = []
    for y, z in curve:
        e = [-length / 2 + R(-.025, .025), 0, length / 2 + R(-.025, .025)]
        rows.append([bm.verts.new((x, y, z + thick)) for x in e] + [bm.verts.new((x, y, z)) for x in reversed(e)])
    for a, b in zip(rows, rows[1:]):
        for k in range(6): bm.faces.new((a[k], a[(k + 1) % 6], b[(k + 1) % 6], b[k]))
    bm.faces.new(rows[0]); bm.faces.new(rows[-1])
    return make(bm, mat, .004, sharp=60)
def eye(z):
    lid = [(math.cos(a) * .21, math.sin(a) * .21 * abs(math.sin(a)) ** .35 * .72) for a in [math.tau * k / 14 for k in range(14)]]
    return [plate(lid, .03, INK), put(lathe([(.1, 0), (.095, .035)], PAPER, 9, 0), (0, 0, .012))]
o = turn(roll(.28, 1.25, PAPER), (0, .12, .29)) + [sheet([(-.12, .36), (-.2, .2), (-.3, .08), (-.45, .03), (-.62, .02), (-.78, .05), (-.84, .11)], 1.2, PAPER)]
o += [put(lathe([(.07, -.75), (.12, -.72), (.12, -.66), (.06, -.62), (.06, .62), (.12, .66), (.12, .72), (.07, .75)], WOOD, 7, 0), (0, .1, .3), (0, math.pi / 2, 0))]
o += [put(orb(.09, GOLD, 1, 0), (s * .8, .1, .3)) for s in (-1, 1)]
for k, (l, x) in enumerate(((.95, 0), (.7, -.12), (.86, -.04))): o.append(put(solid((l, .025, .008), INK, 0), (x, -.42 - k * .12, .056 + (k == 2) * .012)))
seal = [lathe([(.3, 0), (.315, .04), (.27, .07), (.24, .055)], WAX_R, 12, .02)] + turn(eye(0), (0, 0, .055))
o += turn(seal, (0, -.06, .555), (.55, 0, 0)); o += [put(ring(.315, .028, ROPE, 12), (x, .1, .3), (0, math.pi / 2, 0)) for x in (-.36, .36)]
iris = turn([lathe([(.062, 0), (.05, .02)], light("goz", "ffd45a"), 8, 0)], (0, 0, .1)); turn(iris, (0, -.06, .555), (.55, 0, 0))
add("tomar", iris, *o, k=1 / K)

def rune(at, s, mat, w=.05):
    """Dönüş rünü: halka içinde eve inen ok. Geçit taşının ortasında da bu durur."""
    o = [strip([at(math.cos(a) * s, math.sin(a) * s) for a in [-.95 + 5.05 * k / 11 for k in range(12)]], w, mat)]
    o += [strip([at(0, s * .62), at(0, -s * .5)], w, mat), strip([at(-s * .42, -s * .02), at(0, -s * .52), at(s * .42, -s * .02)], w, mat)]
    return o
o = turn(roll(.26, 1.2, PALE), (0, 0, .28))
o += [put(lathe([(.29, 0), (.3, .1), (.27, .12)], STEEL, 12, .0), (s * .56 - .06, 0, .28), (0, math.pi / 2, 0)) for s in (-1, 1)]
for x, lean in ((-.24, .12), (.3, -.1)): o.append(put(lathe([(.285, -.055), (.3, 0), (.285, .055)], RIBBON, 12, .006), (x, 0, .28), (0, math.pi / 2, lean)))
for s in (-1, 1): # Fiyonk ve yere inen uçlar.
    o.append(tube([(V(.3, -.12, .56), .03), (V(.3 + s * .12, -.2, .68), .075), (V(.3 + s * .24, -.26, .62), .075), (V(.3 + s * .1, -.18, .55), .03)], RIBBON, 4))
    o.append(tube([(V(.3, -.14, .55), .03), (V(.3 + s * .1, -.36, .4), .05), (V(.32 + s * .2, -.5, .12), .055), (V(.34 + s * .34, -.68, .03), .05)], RIBBON, 4))
o.append(put(orb(.07, RIBBON, 1, .01), (.3, -.13, .59)))
o += turn([lathe([(.23, 0), (.24, .05), (.2, .07)], WAX_B, 12, .01)], (-.16, -.08, .52), (.4, 0, 0))
glyph = turn(rune(lambda x, y: V(x, y, 0), .13, CYAN, .045), (0, 0, .085)); turn(glyph, (-.16, -.08, .52), (.4, 0, 0))
add("tomar_donus", glyph, *o, k=1 / K)

# --- Çıkın: düğümlü bez; içinden kılıç kabzası ve tomar çıkar. Işık yüzeyi = nadirlik kurdelesi.
o = [cloth([(.34, 0), (.6, .07), (.7, .25), (.66, .48), (.46, .7), (.22, .86), (.15, .94), (.24, 1.06)], 9, .15, CLOTH, 22, .88, .025)]
for a, l in ((.5, .42), (2.5, .46), (3.9, .34), (5.5, .38)): # Düğümün dört ucu.
    d = V(math.cos(a), math.sin(a) * .8, 0)
    o.append(tube([(V(0, 0, .95), .08), (d * l * .5 + V(0, 0, 1.12), .13), (d * l + V(0, 0, 1.1), .1), (d * l * 1.45 + V(0, 0, .96), .012)], CLOTH, 4))
o += turn([plate([(-.17, -.15), (.16, -.17), (.18, .14), (-.15, .17)], .03, PATCH, 0, .01)] + [put(solid((.02, .08, .012), PAPER, 0), (x, y, .03), (0, 0, t)) for x, y, t in ((-.17, -.05, 1.57), (-.16, .07, 1.57), (.17, -.04, 1.57), (.17, .07, 1.57), (-.05, .155, 0), (.07, .15, 0), (0, -.16, 0))], (-.42, -.47, .32), (1.32, 0, -.7))
hilt = [put(solid((.12, .05, .5), STEEL, 0), (0, 0, .2)), put(solid((.5, .1, .09), GOLD, .01, .02), (0, 0, .45)), put(lathe([(.05, 0), (.06, .12), (.045, .3)], LEATHER, 6, .006), (0, 0, .48)), put(orb(.085, GOLD, 1, 0), (0, 0, .84))]
o += turn(hilt, (.24, .08, .42), (-.12, .72, .15))
o += turn([lathe([(.075, 0), (.075, .5), (.05, .5), (.04, .44)], PAPER, 7, .006), put(ring(.08, .02, ROPE, 7), (0, 0, .36))], (-.2, .14, .55), (-.3, -.6, 0))
o += [put(plate([(-.1, 0), (.1, 0), (.1, .2), (0, .29), (-.1, .2)], .02, PAPER), (.12, -.5, .62), (.95, 0, .3)), tube([(V(.02, -.16, .88), .014), (V(.06, -.36, .84), .014)], ROPE, 3)]
WHITE = light("nadirlik", "f4ead2")
bow = [put(ring(.17, .05, WHITE, 10, 4, (1, .92, 1)), (0, 0, .9))] + [tube([(V(-.08, -.15, .9), .03), (V(-.08 + x * .5, -.36, .84), .045), (V(-.08 + x, -.6, .6), .05), (V(-.08 + x * 1.3, -.7, .36), .035)], WHITE, 4) for x in (-.22, .1)]
add("cikin", bow, *o, k=1 / K)

# --- Kurye sandığı: ön -Y. İçi oyuk; kapak açılınca teslim edilmemiş koliler görünür.
def crest(s):
    """Ulak arması: zarf ve iki kanat."""
    o = [solid((s, .02, s * .66), GOLD, 0, .008), tube([(V(-s * .46, -.018, s * .3), .012), (V(0, -.022, -s * .04), .014), (V(s * .46, -.018, s * .3), .012)], IRON, 3)]
    for k in (-1, 1):
        for n in range(3): o.append(tube([(V(k * s * .5, 0, s * (.22 - n * .2)), .02), (V(k * s * (.98 - n * .16), 0, s * (.42 - n * .26)), .006)], GOLD, 3))
    return o
o = []
for s in (-1, 1): # Uzun yüzler: dört tahta, araları koyu.
    for n in range(3):
        w = (.21, .19, .2)[n]; z = .115 + (0, .2, .395)[n]
        if s > 0 and n < 2: continue # Arka alt tahtalar görünmez.
        o.append(put(solid((1.24, .06, w - .012), WOOD, .008, .014), (0, s * .36, z), (R(-.015, .015), 0, R(-.008, .008))))
    for n in range(2): o.append(put(solid((.06, .7, .28), WOOD, .008, .012), (s * .61, 0, .155 + n * .29)))
o += [put(solid((1.18, .68, .04), HOLLOW, 0), (0, 0, .1)), put(solid((1.2, .04, .5), HOLLOW, 0), (0, .32, .32))]
for x in (-.46, .46): # Kuşak: öndeki çiviler dövme.
    o += [put(solid((.1, .035, .6), IRON, .005, .01), (x, -.4, .3)), put(solid((.1, .035, .6), IRON, .005), (x, .4, .3))]
    o += [put(lathe([(.026, 0), (.012, .02)], IRON, 5, 0), (x, -.415, z), (math.pi / 2, 0, 0)) for z in (.1, .3, .5)]
for x in (-1, 1):
    for y in (-1, 1): o.append(put(solid((.09, .09, .2), IRON, .008, .015), (x * .61, y * .36, .09)))
    o += [put(ring(.09, .018, ROPE, 8, 4, (1, 1.3, 1)), (x * .67, 0, .32), (0, math.pi / 2 - x * .25, 0)), put(solid((.03, .3, .06), IRON, 0), (x * .645, 0, .42))]
o += [put(solid((.2, .03, .2), IRON, .003, .01), (0, -.405, .48))] + turn(crest(.19), (0, -.408, .25)) # Kilit aynası ve arma.
o.append(put(lathe([(.02, 0), (.02, .01)], HOLLOW, 6, 0), (0, -.42, .46), (math.pi / 2, 0, 0)))
o += [put(solid((.36, .28, .24), LEATHER, .012, .02), (-.36, .08, .36), (0, .05, .2)), put(solid((.3, .24, .2), CLOTH, .012, .02), (.02, -.12, .33), (.06, 0, -.25)), put(solid((.32, .3, .26), PAPER, .01, .02), (.4, .1, .36), (0, -.08, .1)),
      tube([(V(-.12, .2, .42), .045), (V(.2, .24, .5), .045)], PALE, 6), put(solid((.38, .03, .02), ROPE, 0), (-.36, .08, .49), (0, .05, .2)), put(solid((.03, .3, .02), ROPE, 0), (.4, .1, .5), (0, -.08, .1))]
o += turn(turn(tag(.12, .2, PAPER, INK, ROPE), (0, -.2, 0)), (-.29, -.43, .4), (1.45, 0, .1)); o.append(tube([(V(-.44, -.425, .5), .007), (V(-.29, -.44, .41), .007)], ROPE, 3))
o += [put(solid((.012, .012, h), PAPER, 0), (.2 + n * .035, -.395, .33), (0, .12 * (n == 4) , 0)) for n, h in enumerate((.09, .085, .095, .09))] # Dört çentik: dört sahip.
add("sandik", (), *o)
o = []; N = 6
for n in range(N): # Bombeli kapak: altı tahta. Merkez (0, 0, .6), yarıçap .39 / yükseklik .36.
    a = math.pi * (n + .5) / N; y, z = -math.cos(a) * .385, .605 + math.sin(a) * .33
    ang = math.atan2(math.cos(a) * .33, math.sin(a) * .385)
    o.append(put(solid((1.26, .2, .045), WOOD, .007, .012), (0, y, z), (ang, 0, R(-.006, .006))))
half = [(math.cos(a) * .37, math.sin(a) * .32) for a in [math.pi * k / 8 for k in range(9)]]
for s in (-1, 1): o.append(put(plate(half, .05, WOOD), (s * .6 - .025, 0, .605), (math.pi / 2, 0, math.pi / 2)))
o.append(put(plate(half, 1.14, HOLLOW), (-.57, 0, .606), (math.pi / 2, 0, math.pi / 2), (.94, .94, 1)))
for x in (-.46, .46):
    pts = [(-math.cos(a) * .425, .6 + math.sin(a) * .37) for a in [math.pi * k / 8 for k in range(9)]]
    bm = bmesh.new(); rows = [[bm.verts.new((x + sx * .052, y * f, .6 + (z - .6) * f)) for sx, f in ((-1, .94), (-1, 1.0), (1, 1.0), (1, .94))] for y, z in pts]
    for a, b in zip(rows, rows[1:]):
        for k in range(3): bm.faces.new((a[k], a[k + 1], b[k + 1], b[k]))
    o.append(make(bm, IRON, .003))
    for k in (1, 3, 5, 7): o.append(put(orb(.026, IRON, 1, 0), (x, pts[k][0], pts[k][1])))
    o.append(put(lathe([(.032, -.07), (.032, .07)], IRON, 6, 0), (x, .425, .6), (0, math.pi / 2, 0)))
o += [put(solid((.13, .035, .2), GOLD, .004, .012), (0, -.425, .6)), put(ring(.045, .014, IRON, 7), (0, -.45, .54), (math.pi / 2, 0, 0))]
o += turn(turn(crest(.26), (0, 0, 0)), (0, -.2, .915), (-.95, 0, 0)) # Kapakta büyük arma: yukarıdan okunur.
o += [put(solid((.24, .16, .012), PAPER, .003), (.27, .13, .955), (-.22, 0, .25)), put(lathe([(.03, 0), (.025, .015)], WAX_R, 7, .003), (.27, .09, .975), (-.22, 0, 0))] # Teslim makbuzu.
add("sandik_kapak", (), *o, at=(0, .42, .6))

# --- Geçit taşı: iki basamak, dokuz durak rünü. Biri kırık ve sönük: o yol çöktü.
o, shine = [], []; TOP = .235
arc = lambda a0, a1, r0, r1, n: [(math.cos(a) * r1, math.sin(a) * r1) for a in [a0 + (a1 - a0) * k / n for k in range(n + 1)]] + [(math.cos(a) * r0, math.sin(a) * r0) for a in [a1 + (a0 - a1) * k / n for k in range(n + 1)]]
for k in range(9): # Dış halka taşları: hiçbiri aynı boyda değil.
    a0, a1 = math.tau * k / 9 + .025, math.tau * (k + 1) / 9 - .025; dead = k == 4
    s = put(plate(arc(a0, a1, .6, R(.87, .93), 3), R(.12, .155), STONE, .022, .008), (0, 0, 0))
    if dead: s = put(s, (-.05, .015, -.03), (.05, -.09, .05))
    o.append(s)
o.append(plate([(math.cos(a) * .645, math.sin(a) * .645) for a in [math.tau * k / 24 for k in range(24)]], TOP - .012, STONE, .03, .004))
o.append(put(plate([(math.cos(a) * .5, math.sin(a) * .5) for a in [math.tau * k / 20 for k in range(20)]], .016, WORN, .012, .003), (0, 0, TOP - .016)))
def carve(points, w, z, mat, close=False): # Oluk + içindeki ışık.
    pts = [V(x, y, z) for x, y in points]
    o.append(strip(pts, w * 2.1, GROOVE, close))
    if mat: shine.append(strip([p + V(0, 0, .004) for p in pts], w, mat, close))
circ = lambda r, n=22: [(math.cos(a) * r, math.sin(a) * r) for a in [math.tau * k / n for k in range(n)]]
carve(circ(.555), .022, TOP - .008, CYAN_DIM, True)
s = .27
carve([(math.cos(a) * s, math.sin(a) * s) for a in [-.95 + 5.05 * k / 14 for k in range(15)]], .042, TOP + .003, CYAN)
carve([(0, s * .62), (0, -s * .5)], .042, TOP + .004, CYAN); carve([(-s * .42, -s * .02), (0, -s * .52), (s * .42, -s * .02)], .042, TOP + .005, CYAN)
GLYPHS = [[[(-.8, -.9), (0, .9), (.8, -.9)], [(0, .9), (0, -.9)]], [[(0, -1), (0, 1)], [(-.8, .3), (0, 1), (.8, .3)]], [[(0, 1), (0, -1)], [(-.8, .7), (.8, .1)], [(-.8, 0), (.8, -.6)]], [[(-.8, -1), (-.8, 1), (.8, 0), (-.8, -.2)]], [[(-.7, 1), (0, 0), (.7, 1)], [(0, 0), (0, -1)]],
          [[(-.8, -.6), (0, .8), (.8, -.6), (-.8, -.6)]], [[(0, 1), (.8, 0), (0, -1), (-.8, 0), (0, 1)]], [[(-.8, -1), (-.8, .3), (.8, -.3), (.8, 1)]], [[(-.8, .8), (.8, .8), (0, -.2), (0, -1)]]]
for k, g in enumerate(GLYPHS):
    a = math.tau * (k + .5) / 9; c, q = V(math.cos(a) * .755, math.sin(a) * .755, 0), a - math.pi / 2
    for line in g:
        pts = [(c.x + (x * math.cos(q) - y * math.sin(q)) * .072, c.y + (x * math.sin(q) + y * math.cos(q)) * .072) for x, y in line]
        carve(pts, .024, .163 if k != 4 else .15, None if k == 4 else CYAN)
for x, y, t in ((-.13, -.4, .15), (.12, -.42, -.12)): # Bin ulağın durduğu yer: iki ayak çukuru.
    o.append(put(plate([(-.03, -.09), (.03, -.09), (.045, -.02), (.05, .06), (.02, .1), (-.03, .09), (-.048, .03)], .006, GROOVE, .003), (x, y, TOP - .003), (0, 0, t)))
# Yolculuğa çıkanın bağladığı etiketler: dönenler kendininkini söker.
o += [put(lathe([(.035, 0), (.03, .2), (.045, .22), (.02, .26)], IRON, 6, 0), (.78, -.52, 0), (0, .15, 0)), put(ring(.05, .012, IRON, 7), (.82, -.52, .2), (1.3, 0, .5))]
for x, y, z, rx, t in ((.83, -.62, .19, -.5, 3.5), (.93, -.55, .15, -.9, 4.5), (.74, -.66, .17, -.35, 2.8)):
    o += turn(tag(.09, .15, PAPER if t != 4.5 else PALE, INK, ROPE), (x, y, z - .02), (rx * .3, 0, t + math.pi)); o.append(tube([(V(.82, -.53, .21), .007), (V(x, y, z), .007)], ROPE, 3))
add("gecit_tasi", shine, *o)

objs = list(parts.values())
bake(objs, "esya", 1024, 4 if FAST else 24)
for name, (l, k, at) in lit.items():
    if l: parts[name] = join([parts[name], l], name)
    shrink(parts[name], k)
    if at: pivot(parts[name], at)
    print(name, sum(len(p.vertices) - 2 for p in parts[name].data.polygons), [round(x, 2) for x in parts[name].dimensions])
export(list(parts.values()), "assets/models/MDL_035.glb", 9000)
