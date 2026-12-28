"""MDL_093 Dördüncü perdenin tuzakları ve merdiveni. Tek atlas: tuzak_saat (1024 renk, 512 kabartma). Boyalar: pirinc.py.
dalga_dip + dalga (TRP_014): şehrin su gideri; deniz her altı saniyede bir geri dönmeyi dener. Halkası sudan parlamış, midyesi canlı.
pres_dip + pres (TRP_015): iade presi. Yerdeki levhada tersten RETURNED okunur; bastığına işaret koyar. pres z=0'da yere değmiştir, oyunda 1,5 m yukarıda bekler.
izgara + buhar (TRP_016): ocağın emniyet ızgarası; vanası sökülmüş, buhar artık yalnız buradan çıkar. buhar y'de uzar.
sarkac_kol + sarkac (TRP_017): X boyunca salınır, mili z=2,9. Yerdeki pirinç yay, yüz yıldır aynı yerden geçtiğini gösterir.
merdiven_4: makinenin bir üst katına inen/çıkan bakım merdiveni; dibinde ışık yanıyor, biri hâlâ mesaide."""
import sys, pathlib
sys.path.insert(0, str(pathlib.Path(__file__).parent))
from pirinc import *
import pirinc
FAST = "--hizli" in sys.argv
random.seed(93)
WATER = ek(crypt("su", "04222c", "1c6470", "9ce0d8", scale=1.2, stroke=(.6, .6, 2.6), crack=0, edge=1.0, bump=.5))
FOAM = ek(crypt("kopuk", "4c8c94", "b8dcd8", "ffffff", scale=3.2, edge=.6, bump=.7))
STEAM = ek(crypt("buhar", "5c5a62", "a8a4a8", "f4ece4", scale=1.6, stroke=(1.6, 1.6, .4), edge=.3, bump=.3))
WARN = ek(crypt("turuncu", "5a1c04", "d86014", "ffb050", scale=3, crack=.5, edge=.8), is_=.35)
FINE.update({WATER.name: .8, FOAM.name: .8, STEAM.name: .5, WARN.name: 1.2})
sil_ = lambda o: bpy.data.objects.remove(o)

# --- Gider: mermer çerçeve, pirinç ızgara, su halkası
random.seed(930); a = [math.tau * k / 14 for k in range(14)]
add("dalga_dip", [flag([(-.97, -.97), (-.02, -.97), (-.02, -.02), (-.97, -.02)], MARBLE, .1, .01, .5, .2)] + [flag(p, MARBLE, .1, .01, .5, .2) for p in ([(.02, -.97), (.97, -.97), (.97, -.02), (.02, -.02)], [(.02, .02), (.97, .02), (.97, .97), (.02, .97)], [(-.97, .02), (-.02, .02), (-.02, .97), (-.97, .97)])],
    lathe([(.72, .0), (.72, .05), (.6, .06), (.58, .02)], COPPER, 18, .003), put(lathe([(.58, .0), (.58, .022), (.05, .024)], VOID, 14, 0)), [put(block((1.14 * math.sqrt(max(0.1, 1 - (y / .58) ** 2)), .05, .04), BRASS, 0, 0, 0), (0, y, .045)) for y in (-.42, -.21, 0, .21, .42)],
    [put(lathe([(.06, 0), (.04, .05), (.02, .055), (.014, .02)], ENAMEL, 6, .004), (math.cos(t) * .8, math.sin(t) * .8, .0), (R(-.3, .3), R(-.3, .3), 0), R(.7, 1.3)) for t in a if R(0, 1) < .75], letter((.62, -.7, .02), (.05, .02, .6), .9))
# --- Dönen dalga: kıvrılıp kendi üstüne kapanan duvar; içinde bir balık ve hiç açılmamış mektuplar
def dalga():
    prof = [(.98, 0), (.62, .22), (.36, .62), (.26, 1.05), (.10, 1.42), (-.22, 1.62), (-.54, 1.52), (-.72, 1.28), (-.70, 1.10), (-.56, 1.24), (-.32, 1.32), (-.10, 1.16), (-.04, .8), (-.12, .4), (-.44, .1), (-.95, 0)]
    bm = bmesh.new(); xs = [-1.5 + 3.0 * k / 10 for k in range(11)]; g = []
    for x in xs:
        w = 1 - .94 * abs(x / 1.5) ** 2.2; b = (x / 1.5) ** 2 * .5
        g.append([bm.verts.new((x + .06 * noise.noise(V((x * 2, z * 2, 1))), y * (.45 + .55 * w) + b, max(0, z * w * (1 + .16 * noise.noise(V((x * 2.2, z, 5))))))) for y, z in prof])
    for p, q in zip(g, g[1:]):
        for k in range(len(prof) - 1): bm.faces.new((p[k], q[k], q[k + 1], p[k + 1]))
    bm.normal_update(); bmesh.ops.recalc_face_normals(bm, faces=bm.faces); o = shell(bm, WATER, 60); o.data.materials.append(FOAM)
    for p in o.data.polygons:
        if p.center.z > 1.0 * (1 - .94 * abs(p.center.x / 1.5) ** 2.2) * 1.12 and p.center.y < -.2: p.material_index = 1
    return o
def balik(p, rot, s=1.0): return move([put(orb(.12, COPPER, 1, 0, 3, (1.7, .5, .8))), put(block((.12, .02, .2), COPPER, 0, 0, 0), (-.24, 0, 0), (0, .3, 0)), orb(.02, ENAMEL, 1, 0)], p, rot, s)
add("dalga", dalga(), [put(orb(R(.07, .13), FOAM, 2, .06, 9, (1.4, 1, .8)), (x, -.72 + .3 * (x / 1.5) ** 2 + R(-.06, .06), 1.22 * (1 - .94 * abs(x / 1.5) ** 2.2) + R(-.05, .08))) for x in [-1.1 + .275 * k for k in range(9)]],
    [put(orb(R(.07, .12), FOAM, 1, .05, 9, (2.0, 1, .4)), (x, -.95 + .5 * (x / 1.5) ** 2, .04)) for x in (-1.0, -.6, -.15, .3, .75, 1.1)], balik((.3, -.2, 1.62), (.2, -.4, .6)), letter((-.4, -.5, 1.66), (.4, .3, .4)), letter((.75, .3, .86), (.9, .1, .2)), letter((-.2, -.99, .1), (.2, .1, 1.5)))

# --- İade presi: yerdeki levha, iki dişli kolon, tepede volan
random.seed(931)
add("pres_dip", put(block((1.9, 1.5, .08), IRON, .006, 0, .02), (0, 0, .0)), carve(put(block((1.24, 1.0, .06), BRASS, .004, 0, .012), (0, 0, .05)), IADE, (0, 0, .08), (-1.16, 0, 0), (0, .92, 0), (0, 0, 1)),
    [[put(block((.24, .3, .2), STONE, .012, 0, .025), (s * .86, 0, .08)), put(block((.15, .17, 2.5), IRON, .005, 0, .015), (s * .86, 0, 1.3)), [put(block((.05, .19, .05), BRASS, 0, 0, 0), (s * .775, 0, z)) for z in [.5 + .26 * k for k in range(7)]], rivet((s * .86, -.09, .3), .03), rivet((s * .86, -.09, 2.3), .03)] for s in (-1, 1)],
    put(block((2.0, .32, .26), IRON, .008, 0, .03), (0, 0, 2.6)), carve(put(block((.9, .03, .2), GOLD, .002, 0, .01), (0, -.175, 2.6)), BAND, (0, -.19, 2.6), (.84, 0, 0), (0, 0, .18), (0, -1, 0)), wheel((0, 0, 2.95), .42, (0, 0, .3)), lathe([(.09, 2.7), (.09, 2.96), (.05, 3.0)], BRASS, 8, 0), pipe(bend((.98, .12, .1), (.98, .12, 2.75), (.4, .12, 2.75), .16), .045, None, (0, 1)),
    [quad((x - .06, -.72, .045), (x + .06, -.72, .045), (x + .14, -.6, .045), (x + .02, -.6, .045), WARN, (0, 0, 1)) for x in [-.8 + .24 * k for k in range(7)]], sheet_((.5, -.62, .06), (.02, .05, .4), 1.1), letter((-.55, .6, .06), (0, 0, 1.2), .9, BURN))
add("pres", put(block((1.16, .92, .3), IRON, .01, 1, .035), (0, 0, .24)), put(block((1.2, .96, .07), BRASS, .003, 0, .012), (0, 0, .12)), put(block((1.04, .8, .06), WAX, .012, 0, .01), (0, 0, .05)), [put(block((.12, .24, .22), RUST, .003, 0, .015), (s * .66, 0, .3)) for s in (-1, 1)],
    lathe([(.2, .36), (.2, .46), (.1, .5), (.075, .55), (.075, 1.12), (.1, 1.14), (.1, 1.2)], GOLD, 10, 0), [rivet((x, y, .39), .035) for x in (-.45, .45) for y in (-.34, .34)], letter((.3, -.475, .24), (1.45, .15, 0), 1.0), carve(put(block((.5, .02, .16), ENAMEL, .001, 0, 0), (-.2, -.47, .26)), IADE, (-.2, -.482, .26), (.46, 0, 0), (0, 0, .2), (0, -1, 0)))

# --- Buhar ızgarası
random.seed(932); hole = [(-.68, -.68), (.68, -.68), (.68, .68), (-.68, .68)]
add("izgara", [put(block(s, IRON, .006, 0, .02), p) for s, p in (((1.94, .28, .1), (0, -.83, .0)), ((1.94, .28, .1), (0, .83, .0)), ((.28, 1.4, .1), (-.83, 0, .0)), ((.28, 1.4, .1), (.83, 0, .0)))], quad(*[(x, y, -.04) for x, y in hole], EMBER, (0, 0, 1)),
    [beam((-.6 + .2 * k, -.7, .035), (-.6 + .2 * k, .7, .035), .07, .06, "IRON", 0, 0, 0) for k in range(7)], [beam((-.7, y, .015), (.7, y, .015), .06, .04, "RUST", 0, 0, 0) for y in (-.3, .3)],
    [quad((x - .07, -.94, .054), (x + .07, -.94, .054), (x + .16, -.74, .054), (x + .02, -.74, .054), WARN, (0, 0, 1)) for x in [-.8 + .25 * k for k in range(7)]], [quad((x - .07, .74, .054), (x + .07, .74, .054), (x + .16, .94, .054), (x + .02, .94, .054), WARN, (0, 0, 1)) for x in [-.8 + .25 * k for k in range(7)]],
    [rivet((sx * .84, sy * .84, .05), .04) for sx in (-1, 1) for sy in (-1, 1)], put(lathe([(.1, .05), (.1, .1), (.06, .13), (.05, .2)], BRASS, 8, 0), (-.84, .1, 0)), letter((.15, .1, .075), (.15, .1, .5), 1.0, BURN), sicak=((0, 0, .02), .4))
def jet(x, y, h, r, k):
    """Püsküren buhar: dipte ince, yukarıda boğum boğum şişen, tepesi dağılan kütle."""
    n = 8; prof = [(0, .3), (.12, .45), (.26, .62), (.36, .8), (.45, .74), (.56, 1.12), (.66, 1.0), (.78, 1.35), (.9, 1.0), (.97, .5)]; bm = bmesh.new(); rs = []
    for t, q in prof:
        cx, cy = x * (1 + .7 * t) + .09 * math.sin(k * 2 + t * 5) * t, y * (1 + .7 * t) + .09 * math.cos(k * 3 + t * 5) * t
        rs.append([bm.verts.new((cx + math.cos(a) * r * q * w, cy + math.sin(a) * r * q * w, .02 + h * t + .05 * (w - 1))) for a in [math.tau * j / n + t * 2 for j in range(n)] for w in [1 + .5 * noise.noise(V((math.cos(a) * 1.4, math.sin(a) * 1.4, t * 6 + k)))]])
    top = bm.verts.new((sum(v.co.x for v in rs[-1]) / n, sum(v.co.y for v in rs[-1]) / n, .02 + h))
    for a, b in zip(rs, rs[1:]):
        for j in range(n): bm.faces.new((a[j], a[(j + 1) % n], b[(j + 1) % n], b[j]))
    for j in range(n): bm.faces.new((rs[-1][j], rs[-1][(j + 1) % n], top))
    return shell(bm, STEAM, 100)
add("buhar", [jet(x, y, h, r, k) for k, (x, y, h, r) in enumerate(((0, 0, 2.3, .26), (-.42, -.3, 1.7, .18), (.42, -.25, 1.85, .19), (-.3, .4, 1.9, .18), (.42, .38, 1.5, .16)))], sheet_((.2, -.2, 1.5), (.5, .8, .3), 1.0, BURN))

# --- Sarkaç: iki yanda ayaklı çatkı, tepede mil ve mandal; yerde aşınmış yay
random.seed(933)
def ayak(s): return [beam((-.62, s * .96, 0), (-.06, s * .9, 2.95), .15, .15, "T", .008, 1), beam((.62, s * .96, 0), (.06, s * .9, 2.95), .15, .15, "T", .008, 1), beam((-.4, s * .94, 1.1), (.4, s * .94, 1.1), .1, .1, "T", .006, 0), put(block((.3, .24, .3), IRON, .004, 0, .02), (0, s * .9, 2.92)), [put(block((.28, .26, .1), STONE, .01, 0, .02), (x, s * .96, .03)) for x in (-.62, .62)], [rivet((x, s * .9 - .13 * s, 2.92), .025) for x in (-.08, .08)]]
yay = [put(block((.3, .14, .024), BRASS, 0, 0, .004), (x, 0, .008)) for x in (-1.6, -1.28, -.96, -.64, -.32, 0, .32, .64, .96, 1.28, 1.6)]
add("sarkac_kol", ayak(-1), ayak(1), put(lathe([(.07, -1.0), (.07, 1.0)], IRON, 9, 0), (0, 0, 2.9), (1.57, 0, 0)), put(lathe([(.13, -.1), (.13, .1)], GOLD, 10, 0), (0, 0, 2.9), (1.57, 0, 0)), yay, clock((0, -1.02, 2.5), .2, (1.4, 0, 0)), gear(.3, 10, .06, BRASS, .64, 4, .25, .17, (0, -1.03, 2.92), (1.57, 0, 0)), letter((.4, -.6, .012), (0, 0, .7), 1.0))
add("sarkac", tube([(V((0, 0, 2.9)), .045), (V((0, 0, 1.2)), .04)], IRON, 6), [put(block((.12, .1, .14), GOLD, .002, 0, .01), (0, 0, z)) for z in (2.7, 1.3)], carve(put(lathe([(.05, -.16), (.42, -.09), (.55, 0), (.42, .09), (.05, .16)], BRASS, 20, 0), (0, 0, .82), (1.57, 0, 0)), SEAL, (0, -.12, .82), (.8, 0, 0), (0, 0, .8), (0, -1, 0)), put(lathe([(.56, -.012), (.64, 0), (.56, .012)], WARN, 20, 0), (0, 0, .82), (1.57, 0, 0)), put(lathe([(.1, 0), (.02, -.14)], BRASS, 7, 0), (0, 0, .24)))
P_ = parts["sarkac"]; P_.data.transform(Matrix.Translation((0, 0, -2.9))); # Mil başlangıç noktasıdır

# --- Bakım merdiveni: yere açılan kapak, aydınlık boşluğa inen demir basamaklar
random.seed(934)
add("merdiven_4", [put(block(s, STONE, .015, 0, .03), p) for s, p in (((1.96, .26, .2), (0, .85, .06)), ((.3, 1.5, .2), (-.83, 0, .06)), ((.3, 1.5, .2), (.83, 0, .06)))], quad((-.7, -.94, -.02), (.7, -.94, -.02), (.7, .74, -.02), (-.7, .74, -.02), VOID, (0, 0, 1)), [put(block((1.3 - .05 * k, .24, .05), IRON, .003, 0, .01), (0, -.8 + .26 * k, .16 - .03 * k)) for k in range(6)], [put(block((1.3 - .05 * k, .03, .055), GOLD, 0, 0, 0), (0, -.92 + .26 * k, .162 - .03 * k)) for k in range(6)],
    quad((-.6, .72, -.01), (.6, .72, -.01), (.6, .73, .15), (-.6, .73, .15), EMBER, (0, -1, 0)), [tube([(V((s * .74, -.85, 0)), .03), (V((s * .74, -.85, .85)), .03), (V((s * .74, .5, .62)), .03), (V((s * .74, .7, .1)), .03)], BRASS, 6) for s in (-1, 1)], [tube([(V((s * .74, y, 0)), .02), (V((s * .74, y, .72)), .02)], IRON, 5) for s in (-1, 1) for y in (-.4, .1)],
    [beam((s * .8, .92, 0), (s * .8, .92, 1.9), .13, .13, "T", .006, 0) for s in (-1, 1)], put(block((1.9, .16, .16), TX, .01, 0, .02), (0, .92, 1.95)), clock((0, .8, 1.62), .22, (1.35, 0, 0)), carve(put(block((1.1, .04, .24), GOLD, .002, 0, .01), (0, .83, 1.28)), BAND, (0, .81, 1.28), (1.04, 0, 0), (0, 0, .22), (0, -1, 0)), chain([(-.45, .84, 1.4), (-.45, .86, 1.9)], RUST, .1, .012), chain([(.45, .84, 1.4), (.45, .86, 1.9)], RUST, .1, .012), sicak=((0, .5, .1), .9))

counts = {n: tri(o) for n, o in parts.items()}; print("üçgen:", counts, sum(counts.values()))
if "--olc" in sys.argv: sys.exit()
pirinc.pisir("tuzak_saat", 512 if FAST else 1024, 3 if FAST else 8)
if not FAST: p = ROOT / "assets/textures/tuzak_saat_kabartma.png"; Image.open(p).convert("RGB").resize((512, 512), Image.BOX).save(p, optimize=True)
parts["sarkac"].location = (0, 0, 2.9)
for o in parts.values():
    for a in ("oyma", "yon", "kayma", "acik", "pay", "resim", "nur_soguk", "nur_sicak", "nur_guc", "kul_kenar"):
        if a in o.data.attributes: o.data.attributes.remove(o.data.attributes[a])
export(list(parts.values()), "assets/models/MDL_093.glb", 8000)
