"""MDL_116 Saatçi'nin kurdukları (atlas: zemberek). Ön yüz -Y. Hepsi aynı tezgâhtan çıkmıştır: pirinç, mavi çelik, kırmızı kurdele; hiçbiri bitmiş değildir.
serce (SKL_234; iskeletli: idle run attack hit die) · kule_ayak, kule_bas, anahtar (230: kurmalı muhafız; anahtarı boşaldıkça döner) · kapan_taban, kapan_kapak, yay (231; yay uzar) · cark, kol, masa (237: yatan maşa çarkı, iki uçlu dev ibre, sallanan maşa)
ibre (220, 244: saniye ibresi) · disli (230, 233: atılan dişli) · saat (223, 227, 247: köstekli saat, kadranı boş) · akrep, yelkovan (saatin üstünde ayrı döner) · zemberek (236: kurulan ana yay)."""
import sys, pathlib
sys.path.insert(0, str(pathlib.Path(__file__).parent))
from parca import *
from iskelet import *

FAST = "--hizli" in sys.argv
reset(116)
arm_ = rig({"kok": (None, (0, 0, 0)), "govde": ("kok", (0, 0, .0)), "bas": ("govde", (0, -.13, .07)), "gaga": ("bas", (0, -.24, .07)), "kanat_sol": ("govde", (.075, -.01, .05)), "uc_sol": ("kanat_sol", (.23, .0, .06)), "kanat_sag": ("govde", (-.075, -.01, .05)), "uc_sag": ("kanat_sag", (-.23, .0, .06)), "kuyruk": ("govde", (0, .13, .03)), "anahtar": ("govde", (0, .03, .13))})
BRASS = paint("pirinc", "4a2a0c", "b87c2c", "ffd67c", scale=2.4, edge=1.0, bump=.35, stain="2c3c30")
OLD = paint("eski", "2a1c10", "7a5a2c", "c8a060", scale=2.4, edge=1.0, bump=.5, stain="2c4438")
STEEL = paint("mavi", "101a3c", "3058a0", "a8d8ff", scale=2.2, stroke=(1, 1, 3), bump=.2, edge=1.0)
IRON = paint("demir", "0e1018", "383e4c", "8a94a8", scale=3, edge=.95, bump=.4)
TIN = paint("teneke", "4a5460", "9aa8b4", "f0faff", scale=3, edge=1.0, bump=.35, stain="7a4a2a")
RED = paint("kirmizi", "560a10", "c0241e", "f8604a", scale=3, edge=.8)
WOOD = paint("agac", "2a160e", "78482a", "c08850", scale=3, stroke=(3, 3, .3), bump=.6, edge=.85)
IVORY = paint("kadran", "a08c60", "e8d8ac", "fffbe8", scale=4, edge=.6)
INK = paint("murekkep", "0a0a14", "1c2030", "3c4460", scale=4, edge=.4)
GLASS = paint("cam", "0c4450", "3aa0ac", "c8fff8", scale=4, edge=1.0)
EYE, GLOW = light("goz", "ffd070"), light("isik", "ffc25c")
P, L = {}, {}
def gear(r, n, h, mat, deep=.16, hole=0.0, bevel=.0, skew=0.0):
    """Dişli: skew maşa çarkının eğik dişi."""
    o = plate([(math.cos(t) * r * w, math.sin(t) * r * w) for k in range(n) for t, w in ((math.tau * (k - .3) / n, 1 - deep), (math.tau * (k - .16 + skew) / n, 1.0), (math.tau * (k + .16 + skew) / n, 1.0), (math.tau * (k + .3) / n, 1 - deep))], h, mat, bevel, under=True)
    return o
# ---------- Teneke serçe: iki teneke yarısı, perçin, kurma anahtarı; göğsünde kırmızı kurdele. Kızın elindeki oyuncağın eşi.
b_ = [bind(put(orb(.1, TIN, 2, 0, scale=(.85, 1.45, .9)), (0, 0, .03)), "govde"), bind(put(orb(.068, TIN, 2, 0, scale=(.95, 1.05, .95)), (0, -.165, .09)), "bas"), bind(put(ring(.098, .009, BRASS, 12, 3, (.88, 1, .92)), (0, .0, .03), (math.pi / 2, 0, 0)), "govde"), bind(put(ring(.055, .011, RED, 9, 3), (0, -.115, .065), (1.2, 0, 0)), "govde")]
b_ += [bind(put(lathe([(.022, 0), (.0, .07)], BRASS, 5, 0), (0, -.225, .085), (math.pi / 2, 0, 0), (1, .6, 1)), "gaga"), bind(put(plate([(-.028, 0), (.028, 0), (.075, .17), (.02, .15), (0, .175), (-.02, .15), (-.075, .17)], .012, TIN, 0, under=True), (0, .12, .035), (.25, 0, 0)), "kuyruk"), bind(put(plate([(-.012, .02), (.012, .02), (.03, .15), (-.03, .15)], .006, RED, 0), (0, .12, .05), (.25, 0, 0)), "kuyruk")]
for s, n in ((1, "sol"), (-1, "sag")):
    b_.append(bind(put(plate([(0, -.06), (s * .16, -.085), (s * .17, .05), (s * .08, .085), (0, .05)], .012, TIN, 0, under=True), (s * .07, 0, .05)), "kanat_" + n)); b_.append(bind(put(plate([(0, -.082), (s * .11, -.05), (s * .2, .045), (s * .1, .03), (s * .11, .075), (s * .02, .05)], .01, STEEL, 0, under=True), (s * .225, 0, .052)), "uc_" + n)); b_.append(bind(put(orb(.016, BRASS, 1, 0), (s * .08, -.01, .062)), "kanat_" + n))
b_ += [bind(tube([(V(0, .03, .1), .008), (V(0, .03, .15), .008)], IRON, 4), "anahtar")] + [bind(put(ring(.026, .009, BRASS, 7, 3), (s * .03, .03, .165), (math.pi / 2, 0, 0)), "anahtar") for s in (-1, 1)]
P["serce"] = join(b_, "serce"); L["serce"] = join([bind(put(orb(.013, EYE, 1, 0), (s * .05, -.2, .105)), "bas") for s in (-1, 1)], "serce_i")
# ---------- Kurmalı muhafız: üç ayak, davul gövde, dişli ağızlı baş; tek gözü mercek
o = [put(gear(.2, 11, .035, OLD), (0, 0, .33)), put(lathe([(.09, 0), (.12, .03), (.1, .1), (.06, .14)], BRASS, 9, 0), (0, 0, .36)), put(lathe([(.045, 0), (.05, .05), (.045, .1)], IRON, 7, 0), (0, 0, .48))]
for k in range(3): a = math.tau * k / 3 + .5; c_, s_ = math.cos(a), math.sin(a); o += [tube([(V(c_ * .08, s_ * .08, .38), .03), (V(c_ * .26, s_ * .26, .32), .026), (V(c_ * .34, s_ * .34, .02), .02)], BRASS, 5), put(orb(.035, IRON, 1, 0), (c_ * .26, s_ * .26, .32)), put(lathe([(.05, 0), (.045, .02), (.02, .035)], IRON, 6, 0), (c_ * .34, s_ * .34, 0))]
P["kule_ayak"] = join(o, "kule_ayak")
o = [put(lathe([(.05, 0), (.16, .02), (.18, .1), (.175, .2), (.13, .28), (.05, .32), (.02, .325)], BRASS, 12, .002), (0, 0, 0)), put(ring(.178, .014, RED, 12, 3), (0, 0, .045)), put(lathe([(.075, 0), (.08, .05), (.06, .12), (.068, .16), (.045, .162)], IRON, 9, 0), (0, -.13, .13), (math.pi / 2, 0, 0)), put(gear(.075, 8, .03, STEEL), (.175, 0, .14), (0, math.pi / 2, 0)), put(gear(.075, 8, .03, STEEL), (-.205, 0, .14), (0, math.pi / 2, 0)), tube([(V(0, 0, .31), .012), (V(0, .02, .4), .01)], IRON, 4), put(plate([(-.04, 0), (.04, 0), (.055, .07), (0, .05), (-.055, .07)], .01, RED, 0, under=True), (0, .02, .36), (math.pi / 2, 0, 0))]
o += [put(solid((.012, .02, .05), INK, 0), (s * .055, -.165, .235), (0, s * .5, 0)) for s in (-1, 1)] # Kaşları çatık: işine ciddi
P["kule_bas"] = join(o, "kule_bas"); L["kule_bas"] = join([put(orb(.028, GLOW, 1, 0, scale=(1, .5, 1)), (s * .062, -.158, .2)) for s in (-1, 1)], "kule_i")
P["anahtar"] = join([tube([(V(0, 0, 0), .018), (V(0, .13, 0), .016)], IRON, 5)] + [put(ring(.05, .017, BRASS, 8, 4), (s * .055, .155, 0)) for s in (-1, 1)], "anahtar"); [setattr(v, "co", V(v.co.x, .155 + (v.co.y - .155) * .45, v.co.z) if abs(v.co.x) > .02 else v.co) for v in P["anahtar"].data.vertices]
# ---------- Yaylı kapan
o = [put(gear(.46, 14, .05, OLD, .1), (0, 0, 0)), put(ring(.3, .02, IRON, 14, 4), (0, 0, .055))] + [put(solid((.07, .12, .09), IRON, 0), (math.cos(a) * .34, math.sin(a) * .34, .07), (0, 0, a + math.pi / 2)) for a in (.8, 2.9, 5.0)]
P["kapan_taban"] = join(o, "kapan_taban")
P["kapan_kapak"] = join([lathe([(.02, 0), (.27, 0), (.29, .02), (.27, .045), (.1, .05), (.06, .062)], BRASS, 14, 0), put(ring(.17, .012, RED, 12, 3), (0, 0, .05))] + [put(solid((.03, .1, .012), INK, 0), (math.cos(a) * .22, math.sin(a) * .22, .05), (0, 0, a + math.pi / 2)) for a in (0, math.pi / 2, math.pi, -math.pi / 2)], "kapan_kapak")
P["yay"] = join([tube([(V(math.cos(t) * .13, math.sin(t) * .13, .05 + t * .9 / (math.tau * 4)), .02) for t in [math.tau * k / 7 for k in range(29)]], STEEL, 4)], "yay")
# ---------- Büyük Maşa: yatan maşa çarkı (dişleri eğik), ortada sütun, iki uçlu dev ibre, üstünde sallanan maşa
R0 = 1.25
o = [put(gear(R0, 18, .07, OLD, .16, skew=.18), (0, 0, .02)), put(ring(R0 * .74, .05, BRASS, 18, 4), (0, 0, .09)), put(lathe([(.3, 0), (.26, .08), (.14, .14), (.1, .5), (.13, .55), (.1, .6), (.09, 1.0), (.14, 1.06), (.05, 1.12)], BRASS, 10, .003), (0, 0, .08))]
for k in range(4): a = math.tau * k / 4 + .4; o.append(put(solid((R0 * .62, .1, .05), IRON, .002), (math.cos(a) * R0 * .47, math.sin(a) * R0 * .47, .1), (0, 0, a)))
for k in range(8): a = math.tau * k / 8; o.append(put(orb(.045, STEEL, 1, 0, scale=(1, 1, .6)), (math.cos(a) * R0 * .74, math.sin(a) * R0 * .74, .14)))
P["cark"] = join(o, "cark")
dal = [(.0, -.05), (1.1, -.035), (1.25, -.16), (1.55, -.2), (1.8, -.1), (2.35, 0), (1.8, .1), (1.55, .2), (1.25, .16), (1.1, .035), (0, .05)]
o = [put(plate(dal, .045, STEEL, .014, under=True), (0, 0, 0)), put(plate([(x * 1.0, y * .55) for x, y in dal], .045, STEEL, .012, under=True), (0, 0, 0), (0, 0, math.pi)), put(lathe([(.18, 0), (.2, .03), (.16, .08), (.05, .1)], BRASS, 10, 0), (0, 0, -.02)), put(ring(.17, .03, BRASS, 10, 4), (1.53, 0, .022)), put(ring(.1, .025, BRASS, 9, 4), (-1.53, 0, .022))]
P["kol"] = join(o, "kol")
P["masa"] = join([put(plate([(-.62, -.34), (-.5, -.36), (-.36, -.08), (0, .06), (.36, -.08), (.5, -.36), (.62, -.34), (.5, .06), (.12, .24), (-.12, .24), (-.5, .06)], .08, BRASS, .014, under=True), (0, .04, 0), (math.pi / 2, 0, 0)), put(solid((.09, .1, .16), RED, 0), (-.56, 0, -.36), (0, .3, 0)), put(solid((.09, .1, .16), RED, 0), (.56, 0, -.36), (0, -.3, 0)), put(lathe([(.09, 0), (.09, .13), (.05, .15)], STEEL, 8, 0), (0, .07, .08), (math.pi / 2, 0, 0))], "masa")
# ---------- Atılanlar
P["ibre"] = join([put(plate([(-.02, -.3), (.02, -.3), (.014, .1), (.05, .16), (.014, .24), (0, .55), (-.014, .24), (-.05, .16), (-.014, .1)], .024, STEEL, .007, under=True), (0, 0, -.012)), put(ring(.055, .018, BRASS, 9, 4), (0, -.33, 0)), put(lathe([(.045, 0), (.03, .03)], BRASS, 7, 0), (0, 0, 0))], "ibre"); P["ibre"].data.transform(Matrix.Rotation(math.pi, 4, 'Z')) # Ucu -Y: öne
P["disli"] = join([put(gear(.17, 9, .04, BRASS, .24), (0, 0, -.02)), put(lathe([(.07, 0), (.05, .02)], STEEL, 7, 0), (0, 0, .018))], "disli")
o = [put(lathe([(.3, 0), (.47, .03), (.5, .09), (.44, .14), (.42, .12)], BRASS, 20, 0), (0, 0, -.07)), put(lathe([(.43, 0), (.4, .012)], IVORY, 20, 0), (0, 0, .05)), put(ring(.11, .035, BRASS, 9, 4), (0, .66, 0)), put(lathe([(.05, 0), (.065, .08)], BRASS, 7, 0), (0, .5, 0), (-math.pi / 2, 0, 0))]
for k in range(12): a = math.tau * k / 12; o.append(put(solid((.022 if k % 3 else .034, .05 if k % 3 else .085, .006), INK if k else RED, 0), (math.sin(a) * .35, math.cos(a) * .35, .066), (0, 0, -a)))
P["saat"] = join(o, "saat")
for n, l, w in (("akrep", .22, .035), ("yelkovan", .34, .022)): P[n] = join([put(plate([(-w * .5, -.05), (w * .5, -.05), (w * .4, l * .5), (w * 1.3, l * .72), (0, l), (-w * 1.3, l * .72), (-w * .4, l * .5)], .012, STEEL, 0), (0, 0, .07 if n == "akrep" else .084)), put(lathe([(.03, 0), (.02, .012)], BRASS, 7, 0), (0, 0, .082 if n == "akrep" else .096))], n)
P["zemberek"] = join([tube([(V(math.cos(t) * (.06 + .026 * t), math.sin(t) * (.06 + .026 * t), 0), .02) for t in [k * .55 for k in range(32)]], STEEL, 4), put(lathe([(.07, 0), (.05, .04)], BRASS, 7, 0), (0, 0, -.01)), put(solid((.05, .14, .07), RED, 0), (math.cos(31 * .55) * .5, math.sin(31 * .55) * .5, 0), (0, 0, 31 * .55))], "zemberek")
BIG = {"serce": 2.0, "kule_bas": 1.5, "kule_ayak": 1.2, "anahtar": 1.3, "kapan_taban": .8, "kapan_kapak": 1.2, "yay": .8, "cark": .5, "kol": .55, "masa": .8, "disli": 1.6, "ibre": 1.3, "akrep": 1.2, "yelkovan": 1.2}
for n, k in BIG.items(): shrink(P[n], k)
bake(list(P.values()), "zemberek", 512 if FAST else 1024, 6 if FAST else 32)
for n, k in BIG.items(): shrink(P[n], 1 / k)
for n, x in L.items(): P[n] = join([P[n], x], n)

def ucus(t, n, up, fold=0.0): # Teneke kanat: esnemez, tak tak çırpar.
    a = wave(t, n); b = wave(t, n, -.16); return {"kanat_sol": (0, -(up * a) + fold, 0), "uc_sol": (0, -(up * .6 * b) + fold, 0), "kanat_sag": (0, up * a - fold, 0), "uc_sag": (0, up * .6 * b - fold, 0), "kok.p": (0, 0, -.03 * a), "anahtar": (0, 0, -math.tau * t)}
def idle(t):
    p = ucus(t, 4, .75); k = key(t, (.3, 0), (.36, 1), (.55, 1), (.6, 0)); p.update({"govde": (-.25, 0, .04 * wave(t)), "bas": (.2, 0, .6 * k * (1 if t < .46 else -1)), "kuyruk": (.12 * wave(t, 2), 0, .1 * wave(t))}); return p
def run(t):
    p = ucus(t, 3, .95); p.update({"govde": (.18, .06 * wave(t), 0), "bas": (-.15, 0, 0), "kuyruk": (.1 * wave(t, 3), 0, .1 * wave(t))}); return p
def attack(t):
    v = key(t, (0, 0), (.2, -.6), (.45, 1), (.6, .5), (1, 0)); p = ucus(t, 1, .3, .5 * max(v, 0)); p.update({"kok.p": (0, -.18 * v, .10 * -v), "govde": (.75 * v, 0, 0), "bas": (.4 * v, 0, 0), "gaga": (.5 * max(v, 0), 0, 0), "kuyruk": (-.5 * v, 0, 0)}); return p
def hit(t):
    v = key(t, (0, .5), (.2, 1), (1, 0)); p = ucus(t, 2, .5); p.update({"govde": (-.5 * v, .8 * v * wave(t, 1), 0), "bas": (-.3 * v, 0, .4 * v)}); return p
def die(t):
    """Kurması biter: kanat bir kez daha çırpar, düşer, seker, yan yatar."""
    d = key(t, (.15, 0), (.45, 1)); h = key(t, (.45, 0), (.56, 1), (.68, 0)); p = ucus(min(t, .3), 3, .7 * (1 - d), .55 * d); p.update({"kok.p": (0, 0, -.95 * d * d + .14 * h), "govde": (.5 * d - .3 * h, 1.1 * key(t, (.45, 0), (.75, 1)), .3 * d), "bas": (.4 * d, 0, .3 * d), "anahtar": (0, 0, -2 * key(t, (0, 0), (.7, 1)))}); return p
for n, sec, f in (("idle", 1.2, idle), ("run", .5, run), ("attack", .45, attack), ("hit", .3, hit), ("die", .9, die)): clip(arm_, n, sec, f)
total = 0
P["serce"].parent = arm_; m = P["serce"].modifiers.new("iskelet", 'ARMATURE'); m.object = arm_
assert not [v for v in P["serce"].data.vertices if not v.groups]
for n, o in P.items(): tris = sum(len(p.vertices) - 2 for p in o.data.polygons); total += tris; print(n, tris, end=" ")
assert total <= 5400, total
for o in bpy.context.scene.objects: o.select_set(o == arm_ or o in P.values())
bpy.context.scene.render.fps = FPS
bpy.ops.export_scene.gltf(filepath=str(ROOT / "assets/models/MDL_116.glb"), export_format='GLB', export_yup=True, use_selection=True, export_animations=True, export_animation_mode='NLA_TRACKS', export_force_sampling=True, export_optimize_animation_size=True, export_skins=True, export_influence_nb=4, export_tangents=True, export_vertex_color='NONE', export_attributes=False)
print("\nassets/models/MDL_116.glb", total)
