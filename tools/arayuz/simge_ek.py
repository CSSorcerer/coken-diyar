"""Eşya simgelerinin veriden gelen kalıpları (`simge: {tur, renk, malzeme}`) ve T-F11 yeteneklerinin tarifleri. simgeler.py kullanır.
Aynı kalıp, veride yazan renge ve malzemeye boyanır: yeni eşya için burada satır gerekmez."""
import math, random
import parca3b as p
from parca3b import *
H = math.pi / 2

WORDS = ( # malzeme sözcüğü -> benzediği dokunun adı (ilk tutan)
    ("altin", "gold gilt gilded"), ("pirinc", "brass bronze"), ("celik", "silver steel wire tin"), ("demir", "iron chain"), ("cam_s", "glass crystal"), ("mum", "wax tallow beeswax"),
    ("kagit", "paper vellum"), ("kemik", "bone"), ("agac", "oak wood pine beech board boards door"), ("deri", "leather hide"), ("bez", "cloth silk felt wool linen velvet canvas oilcloth dust quilted"))
def like(text, default):
    """Son geçen malzeme sözcüğü asıl malzemedir ("oak and brass" -> asa ahşap, uç pirinç)."""
    words = text.replace(",", " ").split()
    for name, keys in WORDS:
        if any(w in keys.split() for w in words): return name
    return default
def mix(a, b, t): return "".join("%02x" % round(int(a[i:i + 2], 16) * (1 - t) + int(b[i:i + 2], 16) * t) for i in (0, 2, 4))
def tint(hex_, base):
    """`base` dokusunun `hex_` rengine boyanmışı. Koyu renk biraz açılır ki simge zeminde kaybolmasın."""
    hex_ = hex_.lower(); lum = sum(int(hex_[i:i + 2], 16) for i in (0, 2, 4)) / 765
    if lum < .3: hex_ = mix(hex_, "a8a0b8", .3 - lum)
    name = "%s_%s" % (base, hex_)
    if name not in p.TONES:
        p.TONES[name] = (mix(hex_, "06040c", .72), hex_, mix(hex_, "fff4e0", .55), p.TONES[base][3])
        if base in p._metal: p._metal.add(name)
    return name
def bright(hex_): return mix(hex_, "ffffff", .25)

# ---------- Yeni kalıplar
def helm(mat, trim, seed):
    o = [put(lathe([(.02, .78), (.3, .72), (.56, .48), (.68, .1), (.7, -.3), (.62, -.32)][::-1], M(mat), 28, .008), (0, 0, .05)), put(ring(.7, .06, M(trim), rot=(0, 0, 0)), (0, 0, -.22))]
    if seed % 2: o += [shape([(-.09, .3), (.09, .3), (.07, -.62), (0, -.72), (-.07, -.62)], M(trim), .1, .03, pos=(0, -.68, .1))] # Burunluk
    else: o += [shape([(-.52, .1), (.52, .1), (.4, -.6), (0, -.78), (-.4, -.6)], M(mat), .14, .05, pos=(0, -.62, 0))] + [put(block((.34, .06, .055), M("murekkep"), 0, 0, .01), (s * .22, -.72, .0)) for s in (-1, 1)]
    return o + [put(orb(.1, M(trim), 2, 0), (0, 0, .85)), put(ring(.36, .045, M(trim), n=20, arc=.5), (0, .02, .42), (0, 0, H))] + rivets([(math.cos(a) * .7, -.2) for a in (.5, 1.1, 2.0, 2.6)], trim, .045, -.62)
def plate(mat, trim, seed):
    o = [shape([(-.36, .85), (.36, .85), (.7, .6), (.66, .05), (.52, -.7), (0, -.95), (-.52, -.7), (-.66, .05), (-.7, .6)], M(mat), .55, .24, wrinkle=.01), shape([(0, .7), (.12, .1), (0, -.85), (-.12, .1)], M(trim), .1, .04, pos=(0, -.3, 0)), put(ring(.3, .07, M(trim), squash=.5), (0, -.05, .84), (H, 0, 0))]
    for s in (-1, 1): o += [put(orb(.33, M(mat), 3, .01), (s * .72, -.02, .55), scale=(1, .9, .8)), put(ring(.3, .035, M(trim), rot=(0, .3 * s, 0)), (s * .74, -.02, .44))]
    return o + rivets([(s * .45, z) for s in (-1, 1) for z in (.35, 0, -.35)], trim, .05, -.27) + ([put(ring(.2, .035, M(trim)), (0, -.35, .25))] if seed % 2 else [])
def vest(mat, trim): return [shape([(-.3, .85), (-.1, .5), (.1, .5), (.3, .85), (.62, .7), (.56, .2), (.62, -.72), (0, -.85), (-.62, -.72), (-.56, .2), (-.62, .7)], M(mat), .55, .2, wrinkle=.03), put(tube([(Vector((0, -.29, .5)), .03), (Vector((0, -.3, -.8)), .03)], M(trim), 5))] + [put(block((.3, .1, .26), M(trim), .01, 0, .03), (s * .33, -.28, -.35)) for s in (-1, 1)] + rivets([(.12, z) for z in (.3, 0, -.3, -.6)], "pirinc", .05, -.31)
def slippers(mat, trim): return [q for x, y, a in ((-.36, .3, .12), (.34, -.25, -.12)) for q in [put(orb(.5, M(trim), 3, .01), (x, y, -.18), (0, 0, a), (.72, 1.45, .22)), put(orb(.46, M(mat), 4, .02), (x, y - .26, .02), (.2, 0, a), (.8, 1.0, .55)), put(orb(.12, M(trim), 3, .04, 8), (x, y - .6, .26))]]
def ledger(mat, trim, seed):
    o = [block((1.15, .34, 1.45), M("kagit"), .008, 1, .02)] + [put(block((1.25, .06, 1.56), M(mat), .012, 1, .03), (0, y, 0)) for y in (-.2, .2)] + [put(block((.1, .46, 1.56), M(mat), .01, 1, .04), (-.6, 0, 0))]
    o += [put(block((.24, .07, .24), M(trim), 0, 0, .03), (x, -.22, z), (0, .78, 0)) for x in (-.42, .5) for z in (-.62, .62)] + [put(block((.16, .5, .2), M(trim), 0, 0, .03), (.62, -.02, 0)), cord([(-.62, -.26, .2), (0, -.27, .22), (.62, -.26, .2)], M("ip"), .03)]
    return o + ([put(lathe([(.2, 0), (.23, .05), (.17, .09), (.02, .06)], M("mum"), 16, .012), (0, -.24, .22), (H, 0, 0))] if seed % 2 else [put(ring(.22, .035, M(trim)), (0, -.25, -.12))])
def chain_belt(mat, buckle):
    o = []
    for k in range(18):
        a = math.tau * k / 18; o.append(put(ring(.15, .042, M(mat), rot=(H * (k % 2), 0, 0), n=16, squash=.75), (math.cos(a) * .95, math.sin(a) * .5, 0), (0, 0, a + H)))
    return o + [put(ring(.22, .055, M(buckle), n=4, start=math.pi / 4, sides=6), (0, -.58, 0), scale=(1.15, 1, 1))] + [put(tube([(Vector((-.2, -.62, 0)), .03), (Vector((.18, -.62, 0)), .025)], M(buckle), 6))]
def shard(color, s=1.0): return [put(lathe([(.02, -.35), (.2, -.12), (.23, .2), (.02, .68)], glow(bright(color), 1.1), 6, 0), (0, 0, 1.75), (0, .12, 0), s)] + [put(tube([(Vector((math.cos(a) * .1, math.sin(a) * .1, 1.2)), .05), (Vector((math.cos(a) * .3, math.sin(a) * .3, 1.62)), .045), (Vector((math.cos(a) * .2, math.sin(a) * .2, 2.0)), .012)], M("pirinc"), 6)) for a in (.5, 2.6, 4.7)]
def pole_hook(trim, color): return lambda: [cord([(0, 0, 1.35), (0, 0, 1.75), (.12, 0, 2.05), (.42, 0, 2.1), (.6, 0, 1.85), (.5, 0, 1.6)], M(trim), .09, 8), put(ring(.15, .05, M(trim), rot=(0, 0, 0)), (0, 0, 1.35)), put(orb(.13, glow(bright(color), 1.6), 3, 0), (.42, -.04, 1.42)), cord([(.5, 0, 1.6), (.44, -.02, 1.5)], M("ip"), .025)]
def big_lamp(metal, color, seed): return lantern((0, 0, -.55), 1.9, bright(color), metal) + [put(ring(.4, .035, M(metal), arc=.5), (0, 0, .75))] + ([put(ring(.44, .05, M(metal), rot=(0, 0, 0)), (0, 0, -.55))] if seed % 2 else [put(ring(.46, .03, M("ip"), rot=(0, .2, 0)), (0, 0, -.1))])
def cut_gem(color, grade):
    """Taşın üç derecesi: çatlak kıymık, kesilmiş taş, altın yuvalı kusursuz taş."""
    m = M(tint(color, "cam_k"))
    if grade == 0: return [put(lathe([(.02, -.5), (.3, -.05), (.26, .22), (.02, .4)], m, 5, .03), rot=(.3, .35, .2)), put(lathe([(.02, -.2), (.13, 0), (.02, .16)], m, 5, .02), (.34, -.1, -.34), (.4, .6, 0))]
    o = [put(lathe([(.02, -.55), (.5, .08), (.36, .32), (.02, .34)], m, 8 if grade == 1 else 12, 0), rot=(.35, 0, .2))]
    if grade == 2: o += [put(tube([(Vector((math.cos(a) * .56, math.sin(a) * .56, -.02)), .05), (Vector((math.cos(a) * .44, math.sin(a) * .44, .22)), .02)], M("altin"), 6), rot=(.35, 0, .2)) for a in [math.tau * k / 6 for k in range(6)]] + [put(ring(.52, .045, M("altin"), rot=(0, 0, 0)), (0, 0, 0), (.35, 0, .2)), put(orb(.05, glow("ffffff", 3), 2, 0), (-.14, -.42, .3))]
    return o
RUNES = [[(0, .28), (0, -.28)], [(-.18, .22), (.18, 0), (-.18, -.22)], [(-.2, -.2), (0, .24), (.2, -.2)], [(-.2, .2), (.2, -.2), (.2, .2)], [(0, .28), (0, -.05), (-.2, -.26)], [(-.2, 0), (0, .26), (.2, 0), (0, -.26), (-.2, 0)],
    [(-.18, -.26), (-.18, .24), (.16, .08), (-.18, -.04)], [(-.2, .24), (.2, .24), (-.2, -.24), (.2, -.24)], [(-.2, -.24), (-.2, .2), (.2, -.2), (.2, .24)], [(0, -.28), (0, .06), (.22, .26), (0, .06), (-.22, .26)], [(.2, .24), (-.2, .24), (-.2, 0), (.2, 0), (.2, -.24), (-.2, -.24)], [(-.22, -.1), (0, .26), (.22, -.1), (-.22, -.1), (0, -.28), (.22, -.1)]]
RUNE_TONES = ["6cc4ff", "ff7a4a", "6cf0a0", "c08aff", "ffd36b", "f4f0ff"]
def slate(k): return [shape([(-.36, .42), (.3, .48), (.42, -.3), (.1, -.52), (-.4, -.4)] if k % 2 else [(-.3, .5), (.36, .4), (.38, -.42), (-.12, -.5), (-.42, -.1)], M("tas"), .22, .07, wrinkle=.02), cord([(x, -.13, z) for x, z in RUNES[k % 12]], glow(RUNE_TONES[k % 6], 2.6), .035)] + rivets([(-.26, .3), (.24, -.36)], "pirinc", .04, -.12)

def by_hint(data, seed, kit):
    """Veri ipucundan parça listesi. `kit`: simgeler.py (kalıplar). Tanımadığı türde None."""
    s = data.get("simge") or {}; kind, color, stuff = s.get("tur"), s.get("renk", "8a7050"), s.get("malzeme", ""); n = int(data["id"][-3:]); r = random.Random(seed)
    soft = tint(color, like(stuff, "deri")); cloth = tint(color, like(stuff, "bez")); metal = tint(color, like(stuff, "celik")); trim = r.choice(["pirinc", "celik", "demir"]); hide = r.choice(["deri", "deri_koyu"])
    if like(stuff, "") in ("altin", "celik"): trim = "altin"
    make = {"gem": lambda: cut_gem(color, (n - 76) % 3), "rune": lambda: slate(n), "coat": lambda: kit.coat(cloth, hide, n % 2 == 0, trim, data["boyut"][1] >= 3), "vest": lambda: vest(cloth, hide), "plate": lambda: plate(metal, trim, n),
        "boots": lambda: kit.boots(soft, "deri_koyu", trim if n % 2 else None, r.choice(["ip", "kizil", "altin"])), "treads": lambda: kit.boots(soft, "demir", "demir", "celik"), "slippers": lambda: slippers(cloth, r.choice(["beyaz", "ip", "altin"])),
        "gloves": lambda: kit.gloves(soft, hide), "wraps": lambda: kit.gloves(cloth, "ip"), "cap": lambda: kit.cap(cloth, hide, trim), "helm": lambda: helm(metal, trim, n),
        "strap": lambda: kit.belt(soft, trim), "chain": lambda: chain_belt(metal, trim), "shield": lambda: kit.shield(tint(color, like(stuff, "agac")), trim if trim != "altin" else "pirinc", round_=n % 2 == 0), "ledger": lambda: ledger(soft, trim, n),
        "staff": lambda: kit.staff(kit.hook_lantern(bright(color), trim), tint(mix(color, "5b3a24", .5), "agac")), "wand": lambda: kit.staff(lambda: shard(color, 1.2), tint(mix(color, "3a2830", .6), "agac"), "kizil", 3.6), "pole": lambda: kit.staff(pole_hook(trim, color), "agac", soft),
        "spade": lambda: kit.staff(lambda: [q for q in kit.shovel()] + [put(orb(.09, glow(bright(color), 1.4), 2, 0), (0, -.2, 1.35))], tint(mix(color, "5b3a24", .6), "agac"), soft), "lamp": lambda: big_lamp(tint(mix(color, "5a5048", .5), "pirinc"), color, n),
        "ring": lambda: kit.finger_ring(metal, lambda: [put(q, (0, -.05, .36), scale=.55) for q in cut_gem(r.choice(["c02030", "3a6ad0", "2f9a5a", "e8b030", "9a50d0"]), 1)] if n % 3 else [put(lathe([(.2, 0), (.24, .05), (.18, .09), (.02, .06)], M(trim), 18, 0), (0, -.04, .3), (H * .9, 0, 0)), put(orb(.07, glow(bright(color), 1.4), 2, 0), (0, -.14, .32))]),
        "amulet": lambda: kit.amulet([put(q, (0, 0, -.28), scale=.85) for q in cut_gem(color, 1)] + [ring(.42, .035, M(trim), (0, .02, -.28))]) if n % 2 else kit.amulet([put(lathe([(.36, -.05), (.4, 0), (.36, .05), (.28, .03), (.02, .06)], M(metal), 22, .008), (0, 0, -.3), (H, 0, 0)), put(orb(.12, glow(bright(color), 1.6), 3, 0), (0, -.07, -.3)), ring(.25, .025, M(trim), (0, -.05, -.3))])}.get(kind)
    return make() if make else None

# ---------- T-F11 yetenekleri: her simge yeteneğin yaptığını gösterir
def skills(kit):
    FEN, TES, YOL, M_ = kit.FEN, kit.TES, kit.YOL, M
    beam = lambda a, b, c, w=.07: tube([(Vector(a), w), (Vector(b), w * 1.6)], glow(c, 2.2), 8)
    bird = lambda x, y, z, s: [put(orb(.22 * s, M("beyaz"), 3, .02), (x, y, z), (0, .3, 0), (1.5, .9, .9)), put(orb(.13 * s, M("gri"), 3, 0), (x + .34 * s, y - .02, z + .12 * s)), put(tube([(Vector((x + .44 * s, y - .02, z + .12 * s)), .05 * s), (Vector((x + .58 * s, y - .02, z + .08 * s)), .005)], M("hardal"), 5))] + wing((x - .05 * s, y - .12, z + .05), .95 * s, "beyaz", -1) + [put(q, (x + .05 * s, y - .2, z - .25 * s), (0, .2, 0), .22 * s) for q in kit.envelope()]
    stamp = lambda: [put(lathe([(.62, 0), (.66, .06), (.6, .1), (.02, .1)], M("mum"), 26, .015), (0, 0, -.1), (H, 0, 0)), put(ring(.5, .035, M("altin")), (0, -.12, -.1))] + [put(lathe([(.02, 0), (.15, 0), (.17, .04), (.02, .05)], M("altin"), 16, 0), (0, -.12, -.1), (H, 0, 0), 1.4)]
    fence = lambda: [put(block((1.9, .16, .32), M(m), .012, 1, .03), (0, -.1, z), (0, a, 0)) for z, a, m in ((.35, .1, "kizil"), (-.15, -.06, "beyaz"))] + [tube([(Vector((s * .7, .05, -.95)), .09), (Vector((s * .66, .05, .8)), .07)], M("agac"), 8) for s in (-1, 1)] + kit.rivets([(s * .68, z) for s in (-1, 1) for z in (.35, -.15)], "demir", .06, -.2) + [put(q, (.66, -.05, .7), scale=.6) for q in lantern((0, 0, 0), 1.0, "ff6a3a")]
    skullish = lambda x, z, s=1.0: [put(orb(.3 * s, M("kemik"), 3, .02), (x, 0, z)), *[put(orb(.075 * s, glow("3dff9a", 3), 2, 0), (x + d * s, -.28 * s, z + .03)) for d in (-.11, .11)]]
    return {
    "SKL_030": (FEN, lambda: [put(q, (-.85, 0, -.35), (0, .15, 0), 1.0) for q in lantern((0, 0, 0), 1.3)] + [beam((-.6, -.1, -.1), (1.5, -.1, .85), "fff0b0", .1), beam((-.6, -.05, -.1), (1.5, -.05, .85), "ffb03a", .2)]),
    "SKL_031": (FEN, lambda: [put(orb(.42, glow("ffffff", 3), 3, 0), (0, 0, 0))] + kit.rays(20, .5, 1.6, "fff0b0", (0, .1, 0), .09) + [put(ring(1.0, .05, glow("ffd36b", 1.6)), (0, .2, 0))]),
    "SKL_032": (FEN, lambda: skullish(-.95, -.65) + skullish(.05, .55) + skullish(1.0, -.4) + [cord([(-.95, -.3, -.5), (-.75, -.32, .05), (-.4, -.32, -.05), (.05, -.3, .55), (.35, -.32, .1), (.55, -.32, .3), (1.0, -.3, -.35)], glow("ffe070", 2.8), .055)]),
    "SKL_033": (FEN, lambda: [tube([(Vector((0, .05, -1.35)), .11), (Vector((0, .05, .1)), .08)], M("agac"), 8)] + lantern((0, 0, .05), 1.35) + [shape([(-.5, -1.1), (.5, -1.1), (.3, -1.35), (-.3, -1.35)], M("tas"), .5, .1)] + [beam((.35, -.1, .4), (1.3, -.1, .05), "ffb03a", .045), beam((-.35, -.1, .4), (-1.3, -.1, .05), "ffb03a", .045)]),
    "SKL_034": (FEN, lambda: [put(q, (0, 0, -.2), scale=1.05) for q in kit.candle()] + [cord([(.25, -.1, .7), (.55, -.1, 1.0), (.4, -.1, 1.25), (.7, -.1, 1.5)], M("gri"), .05)]),
    "SKL_035": (FEN, lambda: lantern((0, -.1, -.3), 1.1) + [put(ring(R, w, glow("ffc860", g), rot=(1.1, 0, 0)), (0, 0, -.2)) for R, w, g in ((.8, .05, 2.0), (1.15, .04, 1.4), (1.5, .03, 1.0))]),
    "SKL_036": (FEN, lambda: [q for a in range(6) for q in lantern((math.cos(math.tau * a / 6 + .5) * 1.1, .2, math.sin(math.tau * a / 6 + .5) * 1.1 - .15), .55)] + [beam((math.cos(math.tau * a / 6 + .5) * .95, .1, math.sin(math.tau * a / 6 + .5) * .95), (0, 0, 0), "ffd36b", .05) for a in range(6)] + [put(orb(.38, glow("ffffff", 3.5), 3, 0), (0, -.1, 0))]),
    "SKL_040": (TES, lambda: [put(q, (0, .1, .25), (0, -.15, 0), 1.5) for q in [block((1.0, .08, .75), M("kagit"), .008, 1, .02)]] + stamp() + kit.coins(5, .8)),
    "SKL_041": (TES, lambda: parcel((0, .1, -.25), (1.15, .85, .85), (.2, -.35, .25), "kagit", "kizil") + [cord([(.1, -.1, .3), (.25, -.1, .65), (.05, -.1, .85), (.35, -.1, 1.1)], M("ip"), .04), put(orb(.13, glow("fff0a0", 3), 3, 0), (.35, -.1, 1.12))] + kit.rays(8, .12, .5, "ff7a2e", (.35, -.1, 1.12), .035) + kit.flames([(-.8, -.2, -.85, .6, "ff7a2e"), (.85, -.2, -.85, .55, "ffb03a")])),
    "SKL_042": (TES, lambda: bird(-.1, 0, .1, 1.7)),
    "SKL_043": (TES, lambda: parcel((0, .1, -.1), (.95, .7, .7), (.15, 0, .3)) + [put(ring(1.05, .08, M("altin"), arc=.72, start=.6), (0, .05, 0)), shape([(-.22, 0), (.22, 0), (0, .38)], M("altin"), .14, .04, smooth=False, pos=(.82, .0, .72), rot=(0, 1.0, 0))]),
    "SKL_044": (TES, lambda: kit.paper_roll([put(q, (.35, -.35, -.2), (0, .5, 0), .8) for q in kit.feather()] + [cord([(-.3, -.32, .25), (-.1, -.33, .38), (0, -.33, .2), (.15, -.33, .36), (.3, -.32, .22)], M("murekkep"), .03)])),
    "SKL_045": (TES, lambda: [put(ring(.55, .1, M("ip"), rot=(H + k * .5, k * .7, 0)), (-.1, 0, 0)) for k in range(5)] + [put(orb(.5, M("ip"), 3, .02), (-.1, 0, 0)), cord([(.3, -.35, -.2), (.7, -.4, -.5), (1.1, -.4, -.35), (1.35, -.4, -.8)], M("ip"), .05)] + [put(lathe([(.02, -.12), (.06, 0), (.02, .2)], glow("d0f0ff", 1.2), 4, 0), (x, -.45, z), (0, a, 0)) for x, z, a in ((.5, -.3, .4), (.85, -.35, -.5), (1.15, -.4, .8), (-.3, .3, .3), (.15, .1, -.7))]),
    "SKL_046": (TES, lambda: [q for x, y, z, s, a in ((-.7, .3, .75, .6, .4), (.55, .1, .95, .7, -.3), (-.15, -.2, .1, .85, .2), (.85, .2, -.1, .55, .6)) for q in parcel((x, y, z), (s, s * .75, s * .75), (.3, a, a))] + kit.streaks([((x, .4, z + 1.0), (x, .4, z + .3)) for x, z in ((-.7, .85), (.55, 1.05), (-.15, .3), (.85, .0))], "ffb070") + [cord([(-1.2, -.2, -1.05), (-.5, -.2, -.9), (-.1, -.2, -1.1), (.4, -.2, -.88), (1.2, -.2, -1.05)], glow("ff7a2e", 1.8), .05)]),
    "SKL_050": (YOL, lambda: [put(q, (0, 0, 0), scale=1.0) for q in kit.signpost()] + [put(ring(1.25, .035, glow("8ad8ff", 1.8), arc=.35, start=s), (0, .2, 0)) for s in (.4, 3.5)]),
    "SKL_051": (YOL, fence),
    "SKL_052": (YOL, lambda: [put(q, (.45, 0, .1), (0, .5, 0), 1.0) for q in kit.one_boot()] + kit.streaks([((-1.5, .2, .75), (-.1, .2, .5)), ((-1.6, .2, .3), (-.2, .2, .15)), ((-1.5, .2, -.15), (-.2, .2, -.2)), ((-1.35, .2, -.6), (-.1, .2, -.5))], "a8e8f0") + skullish(1.35, .9, .8)),
    "SKL_053": (YOL, lambda: kit.pocket_watch((-.1, 0, 0), 2.7) + wing((-.75, -.35, .15), 1.0, "beyaz", -1) + wing((.6, -.35, .15), 1.0, "beyaz", 1)),
    "SKL_054": (YOL, lambda: [shape([(-.5, -1.2), (.7, -1.2), (.35, -.2), (.42, .3), (.12, .9), (-.02, .9), (.1, .3), (-.1, -.2)], M("hardal"), .1, .04, pos=(0, .1, 0)), put(orb(.42, glow("ffe9a0", 1.6), 3, 0), (.05, .3, 1.05)), tube([(Vector((-.75, -.1, -1.1)), .07), (Vector((-.65, -.1, .35)), .05)], M("agac"), 8)] + [put(q, (-.62, -.1, .35), scale=.8) for q in lantern()]),
    "SKL_055": (YOL, lambda: [put(q, (.1, 0, .35), (0, -.1, 0), .85) for q in kit.one_boot("gece", "celik")] + [put(lathe([(.02, 0), (.15, .1), (.12, .55), (.02, .95)], glow("8ad8ff", .9), 5, 0), (x, -.1, -.95), (0, a, 0), s) for x, a, s in ((-1.05, -.35, .9), (-.65, .15, 1.15), (.35, -.2, .7), (.95, .35, 1.0))] + [shape([(-1.4, -1.0), (1.4, -1.0), (1.1, -.75), (-1.1, -.75)], M("mavi"), .4, .06)]),
    "SKL_056": (YOL, lambda: skullish(-1.0, -.55, .9) + skullish(.0, -.85, .9) + skullish(1.0, -.45, .9) + [cord([(-1.35, -.2, .9), (-1.0, -.3, -.2), (-.5, -.3, .75), (0, -.3, -.5), (.5, -.3, .85), (1.0, -.3, -.1)], glow("a8f0ff", 2.4), .06), shape([(-.2, 0), (.2, 0), (0, .36)], glow("a8f0ff", 2.4), .08, .02, smooth=False, pos=(1.0, -.32, .05), rot=(0, math.pi, 0))]),
    }
