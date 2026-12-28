"""Batık şehrin süsleri (MDL_090'ın ikinci yarısı; onun ad alanında çalışır): sütun, fener, moloz, tekne, balık, dalga, heykel, saray kapısı, uzak siluetler.
Kural: havada duran her şey dalganın indiği ana aittir; yerde duran her şey sonradan alışılmış hayattır."""
box = lambda s, m, p, r=(0, 0, 0), b=.008, rough=.003: put(block(s, m, rough, 0, b), p, r)

# ================= Sütun: posta kemeraltının direği. Yosun hâlâ yukarı süzülür: deniz gitti, o bilmiyor.
def shaft(z0, z1, r=.36, n=14, jag=None):
    o = lathe([(r * 1.02, z0), (r, z0 + .04), (r * .97, z1 - .04), (r * .95, z1)], STONE, n, .004, 2.5, jag)
    for v in o.data.vertices: a = round(math.atan2(v.co.y, v.co.x) / math.tau * n); k = .90 if a % 2 else 1.0; v.co.x *= k; v.co.y *= k # Yivler
    return o
def base(): return [box((1.2, 1.2, .2), STONE, (0, 0, .08), (0, 0, .02), .03), box((1.0, 1.0, .14), STONE, (0, 0, .25), (0, 0, -.03), .025), lathe([(.46, .32), (.49, .38), (.44, .44), (.40, .47)], STONE, 14, .004)]
ring_crust = lambda z, r, n: [(mussel if k % 3 else barn)((math.cos(a) * r, math.sin(a) * r, z + R(-.09, .07)), R(.055, .1), (math.cos(a), math.sin(a), R(.1, .9))) for k, a in enumerate([math.tau * (j + R(-.3, .3)) / n for j in range(n)])]
cap = [lathe([(.36, 2.18), (.44, 2.26), (.52, 2.46), (.55, 2.5)], COPPER, 14, .006), box((1.16, 1.16, .16), STONE, (0, 0, 2.58), (0, 0, .02), .03), box((.9, .9, .14), STONE, (0, 0, 2.73), (0, 0, -.05), .03)]
cap += [put(carve(box((.42, .06, .28), COPPER, (0, 0, 0)), PARCEL, (0, -.03, 0), (.36, 0, 0), (0, 0, .3), (0, -1, 0)), (math.sin(k * math.pi / 2) * .5, -math.cos(k * math.pi / 2) * .5, 2.36), (-.3, 0, k * math.pi / 2)) for k in range(4)]
add("sutun", base(), shaft(.46, 1.34), shaft(1.34, 2.2, .35), lathe([(.37, 1.28), (.40, 1.31), (.40, 1.39), (.37, 1.42)], BRONZE, 14, .002), cap, ring_crust(.62, .36, 10), crust(5, .35, -.42, .2, .12, .05), [kelp((math.cos(a) * .40, math.sin(a) * .40, .3), l, 5, a) for a, l in ((-1.2, 1.0), (-2.3, .7), (.4, .85), (2.6, .6))], put(orb(.17, BRONZE, 1, 0), (0, 0, 2.93)), soguk=((0, -1.0, 1.7), .55))
# Kırık sütun: üst parçası düşerken havada durmuş; altından geçen başını eğer.
up_ = move([shaft(0, .72, .34, 14, .12), lathe([(.345, .30), (.375, .33), (.375, .40), (.345, .43)], BRONZE, 14, .002)], (.16, -.06, 1.62), (.30, .34, .4))
add("sutun_kirik", base(), shaft(.46, 1.22, .36, 14, .22), up_, [chunk(x, y, z, (s, s * .8, s * .7), STONE) for x, y, z, s in ((-.12, -.2, 1.42, .16), (.3, -.32, 1.40, .11), (-.32, .1, 1.62, .13), (.52, -.1, 1.52, .09), (.05, .3, 1.48, .12), (-.42, -.2, 1.34, .07))], chunk(.62, -.55, .13, (.42, .36, .3), STONE), ring_crust(.62, .36, 12), crust(5, -.45, -.5, .16, .12, .05), [kelp((-.34, -.3, .3), .6, 4, 2.4)], dune(.3, -.66, .5, .2, .12), [drop((x, y, z), r) for x, y, z, r in ((.42, .16, 1.86, .05), (-.24, -.24, 1.9, .035))], soguk=((0, -1.0, 1.5), .6))

# ================= Fener: sokak lambası. Lonca yağı suyun altında da sönmedi; camın yarısı hâlâ deniz. Alev (0.62, 0, 2.14)
x_ = .62
o = [lathe([(.30, 0), (.31, .08), (.22, .13), (.20, .3), (.12, .4), (.085, .5)], BRONZE, 8, .002), tube([(V((0, 0, .45)), .062), (V((.0, 0, 1.4)), .05), (V((0, 0, 2.3)), .042), (V((.09, 0, 2.62)), .038), (V((.32, 0, 2.78)), .034), (V((.54, 0, 2.72)), .03), (V((x_, 0, 2.58)), .024)], BRONZE, 7), lathe([(.07, 1.30), (.09, 1.33), (.09, 1.39), (.065, 1.42)], BRASS, 8, 0)]
o += [tube([(V((0, 0, 1.95)), .02), (V((.24, 0, 2.05)), .026), (V((.34, 0, 2.3)), .022), (V((.22, 0, 2.44)), .016), (V((.16, 0, 2.34)), .012)], BRONZE, 5)] # Dalga kıvrımlı kol
o += [put(lathe([(.03, .44), (.09, .40), (.20, .30), (.21, .27)], COPPER, 6, 0), (x_, 0, 2.12)), put(lathe([(.10, -.2), (.13, -.17), (.13, -.13), (.02, -.24)], BRASS, 6, 0), (x_, 0, 2.12)), put(lathe([(.125, -.13), (.145, -.03), (.13, -.03)], GLASS, 6, 0), (x_, 0, 2.12))]
o += [tube([(V((x_ + math.cos(a) * .13, math.sin(a) * .13, 1.96)), .010), (V((x_ + math.cos(a) * .195, math.sin(a) * .195, 2.41)), .010)], BRASS, 3) for a in [math.tau * k / 6 for k in range(6)]]
o += [carve(put(block((.46, .03, .18), COPPER, .002, 0, .008), (-.02, -.07, 1.72), (0, -.05, 0)), LABEL, (-.02, -.09, 1.72), (.42, 0, 0), (0, 0, .2), (0, -1, 0)), box((.16, .12, .22), BRASS, (0, -.1, 1.02), (0, 0, .03)), box((.11, .02, .03), VOID, (0, -.165, 1.07), (0, 0, .03), 0)] + letter((.02, -.2, 1.075), (.25, 0, .1), .55) # Direğe bağlı küçük posta kutusu
add("fener", o, ring_crust(.52, .1, 6), ring_crust(.16, .27, 7), dune(.05, -.2, .5, .36, .09), kelp((-.16, -.16, .06), .62, 4, 2.6), sicak=((x_, 0, 2.14), .8))
glow("fener", flame((x_, 0, 2.17), .95))

# ================= Mum köşesi: kâğıttan kayıklar. Şehirde kalanlar her gece bir mektubu kayık yapıp mumla uğurlar; su olmadığı için hiçbiri gitmez.
def boat(p, turn, s=1.0):
    P = [(-.2, 0, .12), (.2, 0, .12), (0, -.09, .10), (0, .09, .10), (-.09, 0, 0), (.09, 0, 0), (0, 0, .2)]; f = [(0, 4, 5, 2), (2, 5, 1), (0, 3, 5, 4), (3, 1, 5), (4, 0, 2), (0, 2, 6), (2, 1, 6), (1, 3, 6), (3, 0, 6)]; bm = bmesh.new(); v = [bm.verts.new(q) for q in P]
    for t in f:
        try: bm.faces.new([v[k] for k in t])
        except ValueError: pass
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces); return put(make(bm, PAPER, 0, sharp=10), p, (0, 0, turn), s if isinstance(s, tuple) else (s,) * 3)
o = [put(lathe([(.42, 0), (.44, .05), (.36, .09), (.30, .10)], STONE, 11, .012), (0, 0, 0)), put(lathe([(.30, .085), (.02, .09)], POOL, 11, 0), (0, 0, 0))] + candle(.02, .06, .24, .05, .09) + candle(-.17, -.04, .14, .042, .09) + candle(.20, -.06, .09, .045, .09) + candle(.12, .2, .1, .04, .09, False)
o += [boat((-.05, -.2, .09), .3, .8), boat((-.42, -.28, .0), -.5, 1.0), boat((.42, -.26, 0), .9, .9), mussel((.36, .12, .06), .07), starfish((-.38, .16, .06), .09, .5)] + letter((.12, -.44, .015), (0, 0, -.3), .9)
add("mumlar", o, sicak=((0, -.12, .5), .5)); glow("mumlar", flame((.02, .06, .44), .5), flame((-.17, -.04, .33), .42), flame((.20, -.06, .28), .38))

# ================= Moloz
tile = lambda x, y, z, r=None: put(block((.24, .2, .03), ROOF, .002, 0, .01), (x, y, z), r or (R(-.5, .5), R(-.5, .5), R(0, 6)))
add("moloz_0", chunk(0, 0, .16, (.55, .42, .34)), chunk(.38, -.12, .1, (.3, .26, .22), WALL), stones(4, .1, -.2, .03, .4), crust(6, -.1, -.24, .12, .2, .05), dune(-.2, .1, .5, .34, .09))
add("moloz_1", [tile(R(-.4, .4), R(-.35, .35), .04 + .02 * k) for k in range(9)], chunk(-.1, .1, .1, (.4, .32, .2), WALL), kelp((.3, .22, .03), .42, 4), stones(3, .1, -.1, .03, .4)) # Çatıdan kayan pullar
add("moloz_2", beam((-.62, -.12, .1), (.55, .2, .2), .15, .07, "P"), beam((-.3, .35, .06), (.45, -.38, .1), .14, .06, "P"), beam((-.5, .2, .05), (.1, .42, .06), .1, .1), starfish((.0, -.02, .20), .11, .6), chunk(.05, .25, .09, (.32, .26, .2)), crust(4, -.35, -.2, .05, .12), rope((-.5, -.3, .03), (.2, -.42, .03), -.02, .018))
add("moloz_3", dune(0, 0, .72, .5, .17, .4), stones(5, 0, -.1, .1, .4), crust(7, .05, -.1, .1, .35, .22), put(lathe([(.05, 0), (.055, .16), (.02, .23), (.024, .3)], GLASS, 7, 0), (-.25, .05, .14), (1.2, .2, .7)), starfish((.3, .12, .11), .1, .2)) # Kuma saplanmış şişe
add("moloz_4", chunk(-.1, .05, .17, (.5, .4, .32), WALL), chunk(.26, .2, .1, (.32, .32, .2)), chunk(.05, -.05, .42, (.3, .26, .2)), letter((.12, -.32, .03), (.05, 0, .5), 1.2), letter((-.3, -.28, .06), (.3, .1, -.4), 1.1), crust(5, .3, -.12, .16, .12), stones(3, 0, -.25, .03, .4))

# ================= Kemer köprü (X boyunca 4 m, eni 1.7): kuru kanalın üstünde. Ortasındaki kilit taşında su çizgisi: burada tekneler geçerdi.
bm = bmesh.new(); n = 9; prof = []
for k in range(n): t = k / (n - 1); x = -2.0 + 4.0 * t; prof.append((x, .035 + .035 * math.sin(t * math.pi), -1.35 + 1.0 * math.sin(max(0, min(1, (t - .06) / .88)) * math.pi) ** .6))
for s in (-1, 1):
    a = [(bm.verts.new((x, s * .80, z)), bm.verts.new((x, s * .80, l))) for x, z, l in prof]
    for p, q in zip(a, a[1:]): bm.faces.new((p[0], p[1], q[1], q[0]) if s < 0 else (p[0], q[0], q[1], p[1]))
    if s < 0: left_ = a
    else: right_ = a
for (p, q), (r, s) in zip(zip(left_, left_[1:]), zip(right_, right_[1:])): bm.faces.new((p[1], r[1], s[1], q[1]))
o = [make(bm, STONE, 0, sharp=30)]
for k in range(8): x0, x1 = -2.02 + k * .505, -2.02 + (k + 1) * .505; c = (x0 + x1) / 2; o.append(put(block((.49, 1.62 + R(-.05, .05), .09), PAVE, .008, 0, .018), (c, 0, .012 + .035 * math.sin((c + 2) / 4 * math.pi)), (0, -.027 * math.cos((c + 2) / 4 * math.pi), R(-.01, .01))))
for s in (-1, 1):
    o += [box((3.6, .15, .10), STONE, (0, s * .85, .50), (0, 0, 0), .015)] + [put(lathe([(.065, 0), (.045, .08), (.075, .22), (.045, .38), (.06, .43)], STONE, 6, .002), (x, s * .85, .03)) for x in (-1.3, -.78, -.26, .26, .78, 1.3)] + [box((.28, .26, .66), STONE, (e * 1.84, s * .85, .27), (0, 0, 0), .02) for e in (-1, 1)] + [put(orb(.12, BRONZE, 1, 0), (e * 1.84, s * .85, .70)) for e in (-1, 1)]
    o.append(carve(box((.34, .08, .42), STONE, (0, s * .83, -.2)), SEAL, (0, s * .88, -.2), (.3 * -s, 0, 0), (0, 0, .3), (0, s, 0)))
add("kemer_kopru", o, crust(9, -1.6, -.88, -.3, .3, .02), [icicle((x, -.7, -.5), .5, .05, KELP) for x in (-.7, .1, .8)], kelp((1.7, -.92, .1), .6), soguk=((0, -.6, -1.4), 1.0))

# ================= Asılı kayık: ipi YUKARI gergin değil, aşağı gergindir: kayık yüzer sanıyor, bağını çekiyor.
def hull_(l, w, h, mat, inner):
    bm = bmesh.new(); st = [(-1, .42, .12), (-.72, .86, .02), (-.2, 1, 0), (.35, .92, .02), (.78, .5, .10), (1.0, .03, .26)]; rs = []
    for t, b, lift in st: x = t * l / 2; rs.append([bm.verts.new((x, y * w / 2 * b, z * h + lift * h * (1.4 if z == 1 else .8))) for y, z in ((-1, 1), (-.82, .45), (-.35, .06), (0, 0), (.35, .06), (.82, .45), (1, 1))])
    for a, b in zip(rs, rs[1:]):
        for k in range(6): bm.faces.new((a[k], a[k + 1], b[k + 1], b[k]))
    bm.faces.new(rs[0]); bmesh.ops.recalc_face_normals(bm, faces=bm.faces); up = sum(f.normal.z * f.calc_area() for f in bm.faces)
    if up > 0: bmesh.ops.reverse_faces(bm, faces=bm.faces)
    out = make(bm, mat, 0, sharp=40); inn = out.copy(); inn.data = out.data.copy(); bpy.context.scene.collection.objects.link(inn); inn.data.flip_normals(); inn.data.materials.clear(); inn.data.materials.append(inner)
    for v in inn.data.vertices: v.co.x *= .97; v.co.y *= .93; v.co.z = v.co.z * .96 + .035
    return [out, inn], [(V((t * l / 2, s * w / 2 * b, h + lift * h * 1.4)), .035) for s in (-1, 1) for t, b, lift in st]
h_, edge_ = hull_(2.5, 1.05, .5, PX, TX); by = h_ + [tube(edge_[:6], TX, 4), tube(edge_[6:], TX, 4)] + [box((.2, .92, .05), TX, (x, 0, .36)) for x in (-.55, .25)] + [box((.34, .26, .22), CARD, (-.1, .12, .2), (0, 0, .3)), box((.26, .22, .18), CARD, (-.15, -.2, .17), (0, 0, -.2))] + letter((-.08, .12, .32), (0, 0, .5), 1.2)
by += [carve(box((.5, .03, .16), BRASS, (-.1, -.505, .33), (-.32, 0, 0)), BAND, (-.1, -.53, .33), (.46, 0, 0), (0, 0, .14), (0, -1, 0)), tube([(V((-.55, -.5, .56)), .02), (V((-1.05, -1.0, .28)), .02), (V((-1.2, -1.15, .2)), .05)], TX, 5), tube([(V((.62, 0, .55)), .014), (V((.66, 0, 1.25)), .012)], TZ, 5), put(orb(.07, BRASS, 1, 0), (.68, 0, 1.22))]
o = move(by, (0, .05, 1.32), (.10, -.13, .25)) + [tube([(V((-.62, .35, 0)), .09), (V((-.6, .35, .62)), .075)], TZ, 7), box((.24, .24, .06), BRONZE, (-.6, .35, .62))]
o += [rope((-.60, .35, .5), (.96, .30, 1.98), -.0, .018, 3), dune(-.5, .2, .5, .4, .13), dune(.55, -.3, .4, .3, .08)] + [drop((x, y, z), r) for x, y, z, r in ((.1, -.2, 1.12, .05), (.4, .1, .98, .035), (-.3, 0, .9, .03), (.2, .3, .8, .025))] + crust(6, -.6, .22, .3, .1, .03) + [kelp((.62, -.28, .06), .42), starfish((.3, -.5, .02), .12, .3)]
add("kayik_asili", o, soguk=((0, 0, .7), .9))

# ================= Asılı balıklar: 0 sürü (yüzer gibi durur), 1 bekleyen kedi
sw = [(.0, 0, 1.7, .44, .2), (.42, .2, 1.95, .34, .3), (-.4, -.15, 1.5, .36, .1), (-.55, .3, 1.9, .3, .25), (.25, -.35, 1.42, .28, .2), (.7, -.1, 1.62, .26, .35), (-.1, .42, 2.15, .27, .1)]
add("asili_balik_0", [fish((x, y, z), l, a, None, R(-.2, .2)) for x, y, z, l, a in sw], [drop((x + R(-.3, .3), y + R(-.2, .2), z + R(-.4, .3)), R(.02, .05)) for x, y, z, l, a in sw for _ in range(2)], [put(orb(.06, WATER, 1, .004), (.15, .1, 1.3))], soguk=((0, 0, 1.2), .8))
add("asili_balik_1", fish((0, -.18, 1.32), .62, .35, None, .1, 1.2), [drop((.12 + R(-.3, .3), -.2 + R(-.2, .2), 1.2 + R(-.3, .4)), R(.02, .045)) for _ in range(7)], cat((.05, .1, .035), .15, 1.15), put(block((.5, .44, .045), CLOTH, .012, 2, .01), (.05, .1, .02), (0, 0, .2)), put(lathe([(.08, .015), (.12, .05), (.115, .055), (.07, .025)], PEARL, 8, 0), (-.38, -.12, 0)), soguk=((0, -.6, 1.3), .6)) # Kabı boş, minderi eski: her gün gelir

# ================= Dalga duvarı (4 m, derinliği 1.8): inerken durmuş dalga; içinde sokak lambaları ve sürüler
def wavewall(name, cells, seed):
    o = wave(4.1, 3.3, 1.0, None, None, 13, seed); im = o[0]; a = im.data.attributes.new("resim", 'FLOAT_VECTOR', 'POINT'); w = im.data.attributes.new("resim_yon", 'FLOAT_VECTOR', 'POINT')
    for v, d, e in zip(im.data.vertices, a.data, w.data): # İki resim yan yana: solda biri, sağda öteki
        left = v.co.x < 0; u = (v.co.x + 1.02 if left else v.co.x - 1.02) / 1.95 + .5; low = v.co.y < .3 and v.co.z < 2.2
        d.vector = ((u - .5) * 1.35 + .5, (v.co.z - .10) / 1.45, cells[0 if left else 1] if low else -1); e.vector = (0, -1, 0)
    add(name, o, fingers(4.1, 3.3, 1.0, 9), [dune(R(-1.7, 1.7), -.95, .6, .22, .1) for _ in range(3)], [fish((R(-1.6, 1.6), -1.1, R(1.0, 2.0)), .34, R(-.3, .3)) for _ in range(2)], letter((R(-1, 1), -1.15, 1.3), (1.1, .3, .2), 1.3), soguk=((0, -1.3, 1.6), 1.1))
wavewall("dalga_duvari_0", (IS_LAMBA, IS_BALIK), 3.0); wavewall("dalga_duvari_1", (IS_MEKTUP, IS_BALIK), 9.0)

# ================= Su perdesi (2 m): çatıdan dökülürken durmuş ince su. Mekanik kendi saydam boyasıyla çizer.
def sheet(W, H, seed, pic):
    bm = bmesh.new(); lay = bm.verts.layers.float.new("kf"); nx, nz = 11, 8; rs = []
    for j in range(nz + 1):
        t = j / nz; row = []
        for i in range(nx): u = i / (nx - 1); x = (u - .5) * W; q = bm.verts.new((x, .10 * math.sin(u * math.tau * 2 + seed) * (1 - .4 * t) + .05 * noise.noise(V((x * 2, t * 2, seed))) - .10 * (1 - t) ** 3, H * t + (.05 * noise.noise(V((x * 3, 0, seed))) if j == nz else 0))); q[lay] = (1.0 if j == 0 else .45 if j == 1 else .75 if j == nz else .0); row.append(q)
        rs.append(row)
    for a, b in zip(rs, rs[1:]):
        for k in range(nx - 1): bm.faces.new((a[k], a[k + 1], b[k + 1], b[k]))
    ks = [v[lay] for v in bm.verts]; o = shell_two(bm, ks); return picture(o, pic, (0, 0, 1.15), (1.9, 0, 0), (0, 0, 1.9), (0, -1, 0))
def shell_two(bm, ks):
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    if sum(f.normal.y for f in bm.faces) > 0: bmesh.ops.reverse_faces(bm, faces=bm.faces)
    o = make(bm, WATER, 0, sharp=80); a = o.data.attributes.new("kopuk", 'FLOAT_VECTOR', 'POINT')
    for d, k in zip(a.data, ks): d.vector = (k, 0, 0)
    if "kf" in o.data.attributes: o.data.attributes.remove(o.data.attributes["kf"])
    return o
add("su_perdesi", sheet(2.04, 2.5, .5, IS_BALIK), soguk=((0, -.9, 1.2), .5))
# Asılı su (yarıçap 1): mekaniğin tavanda bekleyen dalgası; oyun `yaricap` kadar büyütür. Dibi sarkmış, üstü köpüklü.
bl = put(orb(1.0, WATER, 3, 0), (0, 0, 0))
for v in bl.data.vertices: q = noise.noise(v.co * 1.5 + V((5, 0, 0))); v.co *= 1 + .16 * q; v.co.z = v.co.z * (.34 if v.co.z > 0 else .46) + (.10 * noise.noise(v.co * 4))
foam(bl, lambda c: .62 * max(0, min(1, (math.hypot(c.x, c.y) - .80) * 4)) + .30 * max(0, noise.noise(c * 3)))
add("asili_su", bl, soguk=((0, 0, 1.0), .5))
# Birikinti: dalga indikten sonra kalan ayna; içinde bir balık pulu ışığı.
def puddle():
    bm = bmesh.new(); ks = []; c = bm.verts.new((0, 0, .02)); rs = []
    for r, z in ((.72, .02), (.94, .018), (1.0, .0)): rs.append([bm.verts.new((math.cos(a) * r * (1 + .16 * math.sin(a * 3 + 1) + .07 * math.sin(a * 7)), math.sin(a) * r * (1 + .16 * math.sin(a * 3 + 1) + .07 * math.sin(a * 7)), z)) for a in [math.tau * k / 22 for k in range(22)]])
    for k in range(22): bm.faces.new((c, rs[0][k], rs[0][(k + 1) % 22]))
    for a, b in zip(rs, rs[1:]):
        for k in range(22): bm.faces.new((a[k], b[k], b[(k + 1) % 22], a[(k + 1) % 22]))
    return foam(make(bm, POOL, 0), lambda c: max(0, (math.hypot(c.x, c.y) - .9) * 2.6))
add("birikinti", puddle(), soguk=((0, 0, 1), .3))

add("balik", fish((0, 0, 0), .5), soguk=((0, -1, 0), .5)) # Tek balık: perdede döner, inen dalgadan sıçrar

# ================= Midye kümesi, sepet, çekmeceli dolap (kırılabilir)
o = [chunk(0, 0, .2, (.62, .5, .44)), chunk(.34, .14, .12, (.34, .3, .26))] + [mussel((math.cos(a) * r, math.sin(a) * r * .8 - .04, .40 - r * r * 1.1), R(.12, .2), (math.cos(a) * r * 3, math.sin(a) * r * 3, .9)) for a, r in [(R(0, 6.2), R(.02, .36)) for _ in range(16)]] + crust(5, 0, -.3, .1, .3, .05)
add("midye_kume", o, put(orb(.05, PEARL, 2, 0), (.06, -.2, .42)), kelp((-.3, .1, .2), .5), dune(0, -.05, .62, .46, .08), soguk=((0, -.8, .7), .4)) # Birinin içinde inci
wk = [lathe([(.27, 0), (.34, .22), (.37, .42), (.35, .43), (.30, .30)], CORD, 12, .008, 9)] + [put(lathe([(r, z), (r + .025, z + .02), (r, z + .045)], TX, 12, 0), (0, 0, 0)) for r, z in ((.29, .03), (.335, .2), (.365, .39))] + [tube([(V((s * .36, 0, .38)), .018), (V((s * .47, 0, .5)), .018), (V((s * .36, .1, .42)), .016)], CORD, 4) for s in (-1, 1)]
add("mektup_sepeti", wk, [letter((R(-.2, .2), R(-.2, .2), .36 + .012 * k), (R(-.5, .5), R(-.5, .5), R(0, 6)), 1.25) for k in range(9)], letter((.42, -.25, .02), (0, 0, .4), 1.1), letter((-.36, -.36, .02), (0, .1, -.6), 1.1), starfish((.1, -.2, .47), .08, 1), dune(0, .05, .5, .36, .06)) # Islak mektuplar kurusun diye serilmiş
dc = [box((1.3, .52, 1.62), TX, (0, .1, .84), (0, 0, 0), .015), box((1.42, .62, .08), PX, (0, .08, 1.68), (0, 0, 0), .012), box((1.38, .58, .1), PX, (0, .08, .05), (0, 0, 0), .012)]
for j in range(5):
    for i in range(4):
        x, z = -.47 + i * .313, .26 + j * .3; op = (i, j) in ((1, 2), (3, 0), (0, 4)); y = -.17 - (.24 if op else 0)
        dc.append(put(shared("cekmece", 5, lambda: [carve(put(block((.28, .035, .25), PX, .002, 0, .010), (0, 0, 0)), LABEL, (0, -.018, .03), (.17, 0, 0), (0, 0, .1), (0, -1, 0))])[0], (x, y, z))); dc.append(put(orb(.02, BRASS, 1, 0), (x, y - .03, z - .06)))
        if op: dc += [box((.26, .25, .02), VOID, (x, y + .13, z + .06), (0, 0, 0), 0), box((.02, .25, .2), TY, (x - .13, y + .13, z), (0, 0, 0), 0), box((.02, .25, .2), TY, (x + .13, y + .13, z), (0, 0, 0), 0)] + letter((x, y + .12, z + .09), (.5, .2, .3), 1.0)
add("cekmece_dolap", dc, carve(box((.6, .03, .16), BRASS, (0, -.22, 1.60)), BAND, (0, -.235, 1.60), (.56, 0, 0), (0, 0, .14), (0, -1, 0)), fish((.3, -.02, 1.80), .32, .4, None, 1.3), letter((-.3, -.45, .02), (0, 0, .3), 1.2), letter((.35, -.6, .02), (0, 0, -.5), 1.2), crust(7, -.4, -.2, .12, .25, .02), dune(.3, -.3, .5, .2, .09), kelp((-.62, -.12, .06), .5), soguk=((0, -1, 1), .4))

# ================= Gemi direği: gövdesi kumun altında. Gözcü sepetinde bir fener yeri, yırtık yelkeninde lonca mührü
bm = bmesh.new(); g = []
for j in range(5): t = j / 4; g.append([bm.verts.new((-.86 + 1.5 * u - .1 * t * u, -.10 - .30 * math.sin(math.pi * (.25 + .75 * t)) * math.sin(math.pi * u) - .06, 3.0 - 1.62 * t * (1 - .45 * abs(math.sin(u * 7)) * (t == 1)))) for u in (0, .2, .4, .6, .8, 1)])
for a, b in zip(g, g[1:]):
    for k in range(5): bm.faces.new((a[k], b[k], b[k + 1], a[k + 1])); bm.faces.new([bm.verts.new(v.co + V((0, .012, 0))) for v in (a[k + 1], b[k + 1], b[k], a[k])])
sl = shell(bm, SAIL); carve(sl, SEAL, (-.1, -.4, 2.3), (.7, 0, 0), (0, 0, .7), (0, -1, 0)) if "oyma" in sl.data.attributes else None
o = [tube([(V((0, 0, -.1)), .15), (V((.05, 0, 1.8)), .125), (V((.16, .02, 3.9)), .085)], TZ, 8), tube([(V((-1.0, -.08, 3.08)), .05), (V((.1, -.08, 3.06)), .065), (V((.95, -.08, 2.98)), .045)], TX, 6), sl, put(lathe([(.2, 0), (.30, .04), (.33, .3), (.31, .3), (.27, .06)], TZ, 9, .004), (.13, .02, 3.3))]
o += [rope((s * .85, y, .05), (.13, .0, 3.25), 0, .018, 2) for s, y in ((-1, .55), (1, .6), (1, -.65))] + [rope((-.95, -.08, 3.0), (-.7, -.3, 1.55), .05, .014, 3), put(lathe([(.36, 0), (.38, .06), (.3, .16), (.18, .2)], TX, 10, .012), (0, 0, 0)), box((1.2, .16, .12), PX, (.3, .42, .1), (.1, -.1, .3)), box((.9, .16, .1), PX, (-.45, -.42, .07), (0, .08, -.25))]
add("gemi_direk", o, [strap(z, r, 8, .07, BRONZE) for z, r in ((.5, .15), (1.5, .135))], crust(9, 0, -.18, .55, .1, .03), dune(0, 0, .85, .66, .17), kelp((.4, -.35, .12), .7), kelp((-.35, .3, .12), .6), put(orb(.1, BRASS, 1, 0), (.17, .02, 3.98)), soguk=((-.2, -1.2, 2.2), .6))

# ================= Pazar tezgâhı (3.4 m): öğle vaktiydi. Terazinin bir kefesi havada, tartılan balık öteki kefenin üstünde duruyor
o = [box((3.1, .9, .07), PX, (0, .05, .84), (0, 0, 0), .012)] + [box((1.02, .05, .7), PZ if k % 2 else TZ, (-1.03 + k * 1.03, -.36, .46), (R(-.03, .03), 0, R(-.02, .02)), .01) for k in range(3)] + [tube([(V((s * 1.5, y, 0)), .05), (V((s * 1.5, y, 2.1 if y > 0 else 1.86)), .042)], TZ, 6) for s in (-1, 1) for y in (-.5, .55)]
for k in range(10):
    x0 = -1.7 + k * .34; o.append(slope([(x0, .62, 2.12), (x0 + .34, .62, 2.12), (x0 + .34, -.74, 1.80), (x0, -.74, 1.80)], CLOTH if k % 2 else LINEN)); o.append(put(block((.32, .02, .2), CLOTH if k % 2 else LINEN, .006, 0, .003), (x0 + .17, -.76, 1.70), (R(-.35, .15), 0, 0)))
o += [box((.62, .5, .13), TX, (x, .0, .94), (.2, 0, r), .01) for x, r in ((-1.12, .04), (-.38, -.03), (.36, .02))] + [fish((-1.12 + R(-.18, .18), R(-.18, .15), 1.03 + R(0, .04)), .34, 1.57 + R(-.2, .2), None, 1.45) for _ in range(4)] + [mussel((-.38 + R(-.22, .22), R(-.18, .15), 1.0), R(.1, .16)) for _ in range(7)] + [put(orb(.085, CLOTH, 1, .006), (.36 + R(-.2, .2), R(-.16, .16), 1.03)) for _ in range(6)]
o += [tube([(V((1.12, -.05, .87)), .03), (V((1.12, -.05, 1.42)), .022)], BRASS, 6), tube([(V((.82, -.05, 1.47)), .013), (V((1.12, -.05, 1.42)), .02), (V((1.42, -.05, 1.33)), .013)], BRASS, 5)] + [put(lathe([(.02, 0), (.13, .035), (.12, .04)], BRASS, 9, 0), (x, -.05, z)) for x, z in ((.82, 1.18), (1.42, 1.02))] + [rope((x, -.05, z0), (x + d, -.05, z1), 0, .006, 1, BRASS) for x, z0, z1 in ((.82, 1.46, 1.21), (1.42, 1.32, 1.05)) for d in (-.11, .11)] + fish((.82, -.06, 1.36), .3, .3)
for x, y in ((-1.12, -.33), (-.38, -.33), (.36, -.33)): o.append(carve(box((.2, .015, .13), PAPER, (x, y - .02, 1.02), (-.2, 0, R(-.1, .1)), .003), LABEL, (x, y - .03, 1.02), (.17, 0, 0), (0, 0, .1), (0, -1, 0)))
o += [put(lathe([(.2, 0), (.26, .2), (.24, .4), (.25, .42)], TZ, 9, .006), (1.55, -.75, 0)), [fish((1.55 + R(-.1, .1), -.75 + R(-.1, .1), .5), .3, R(0, 6), None, .4) for _ in range(3)]]
add("pazar_tezgahi", o, dune(-.9, -.55, .8, .24, .15), dune(.9, .6, .7, .3, .13), crust(10, -.6, -.40, .3, .7, .02), [drop((R(.6, 1.0), -.06, R(1.45, 1.7)), .025) for _ in range(4)], kelp((-1.62, -.4, .05), .55), soguk=((0, -1.3, 1.3), .6))

# ================= Ulak heykeli: şehrin ilk ulağı. Burnu elle parlatılmış (uğur). Elindeki mektup taş değil, gerçek.
def statue():
    o = [box((1.3, 1.3, .24), STONE, (0, 0, .1), (0, 0, .02), .03), box((.92, .92, .78), STONE, (0, 0, .58), (0, 0, 0), .03), box((1.06, 1.06, .12), STONE, (0, 0, 1.0), (0, 0, 0), .025), carve(box((.6, .05, .4), BRASS, (0, -.47, .62)), TABLET, (0, -.5, .62), (.56, 0, 0), (0, 0, .42), (0, -1, 0))]
    b = [tube([(V((-.11, -.16, .06)), .075), (V((-.12, -.13, .45)), .075), (V((-.09, -.02, .82)), .115)], BRONZE, 7), tube([(V((.14, .30, .10)), .07), (V((.12, .12, .46)), .078), (V((.08, .0, .82)), .115)], BRONZE, 7), box((.13, .28, .1), BRONZE, (-.11, -.21, .05), (0, 0, .05), .03), box((.13, .25, .1), BRONZE, (.14, .27, .07), (.6, 0, 0), .03)]
    coat = lathe([(.36, .55), (.27, .78), (.20, 1.0), (.24, 1.24), (.235, 1.36), (.15, 1.46), (.08, 1.5)], BRONZE, 12, .015)
    for v in coat.data.vertices: t = max(0, 1.0 - v.co.z); v.co.y = v.co.y * .8 + t * .42; v.co.x *= 1 + .1 * math.sin(v.co.z * 9)
    b += [coat, tube([(V((-.22, 0, 1.36)), .08), (V((-.36, -.12, 1.55)), .068), (V((-.34, -.30, 1.84)), .05), (V((-.33, -.33, 1.93)), .045)], BRONZE, 7), tube([(V((.23, 0, 1.34)), .08), (V((.36, .12, 1.12)), .068), (V((.30, -.05, .95)), .05)], BRONZE, 7)]
    b += letter((-.33, -.37, 2.04), (1.35, .1, .1), 1.5) + [put(orb(.125, BRONZE, 2, 0, scale=(.92, 1.0, 1.15)), (0, -.04, 1.63)), put(orb(.035, BRASS, 1, 0, scale=(.9, 1.3, 1)), (0, -.17, 1.62)), put(lathe([(.17, 0), (.15, .02), (.13, .1), (.05, .13)], BRONZE, 10, 0), (0, -.02, 1.70), (-.08, 0, 0)), box((.2, .12, .02), BRONZE, (0, -.17, 1.71), (.2, 0, 0))]
    b += [box((.34, .14, .28), BRONZE, (.30, .05, .86), (0, .1, .1), .02), tube([(V((.30, .05, 1.0)), .02), (V((.1, -.2, 1.25)), .02), (V((-.16, -.1, 1.42)), .02)], BRONZE, 4), carve(box((.2, .03, .16), BRASS, (.30, -.03, .87), (0, .1, .1)), SEAL, (.30, -.05, .87), (.15, 0, 0), (0, 0, .15), (0, -1, 0))]
    sc_ = tube([(V((0, .05, 1.48)), .07), (V((.12, .3, 1.5)), .06), (V((.16, .58, 1.58)), .055), (V((.1, .8, 1.52)), .02)], BRONZE, 5); return o, move(b + [sc_], (0, 0, 1.05), (0, 0, .12), .98)
p_, s_ = statue(); add("heykel_ulak", p_, s_, crust(12, 0, -.5, .5, .42, .03), dune(-.5, -.6, .5, .22, .12), dune(.6, .5, .4, .4, .15), [barn((.3, -.56, .25), .08), starfish((.36, -.45, 1.07), .1, .7)], [put(orb(.022, BRASS, 1, 0, scale=(1, 1, .3)), (R(-.4, .4), R(-.75, -.62), .23)) for _ in range(5)], kelp((-.56, .3, .2), .8), soguk=((-.2, -1.3, 2.2), .55)) # Ayak dibinde uğur pulları

# ================= Mermer iskele merdiveni: tekneler en üst basamağa yanaşırdı; şimdi hiçbir yere çıkmaz
o = []
for k in range(5): o.append(box((1.7, .38, .24 * (k + 1)), STONE, (R(-.01, .01), -.72 + k * .36, .12 * (k + 1)), (0, 0, R(-.008, .008)), .015))
o += [box((.18, 1.86, .2), STONE, (s * .88, .02, .1), (0, 0, 0), .015) for s in (-1, 1)] + [put(lathe([(.09, 0), (.1, .06), (.07, .12), (.075, .9), (.1, 1.0), (.03, 1.08)], BRONZE, 8, .002), (s * .78, .76, 1.18)) for s in (-1, 1)] + [link((s * .78, .66, 1.95), (0, 0, 1), (1, 0, 0), .2, .2, .018, BRASS, 8) for s in (-1, 1)]
add("merdiven_mermer", o, rope((.78, .66, 1.9), (.2, -.2, .72), .1, .02, 5), [tube([(V((.2, -.2, .74)), .02), (V((.05, -.32, .74)), .02), (V((.22, -.42, .5)), .02), (V((.1, -.52, .5)), .016)], CORD, 4)], letter((-.3, .05, .75), (0, 0, .3), 1.2), boat((-.42, -.34, .5), .6, 1.0), crust(12, 0, -.92, .14, .7, .02), dune(-.5, -.9, .5, .1, .14), [kelp((-.8, -.6, .2), .5), kelp((.76, .1, .2), .6)], soguk=((0, -1.0, 1.6), .5))

# ================= Çapa: zinciri yukarı, denize gergin. Denizdeki gemi hâlâ buna bağlı.
a_ = [tube([(V((0, 0, .15)), .10), (V((0, 0, 1.5)), .075)], IRON, 7), tube([(V((-.78, 0, .72)), .02), (V((-.62, 0, .42)), .085), (V((-.3, 0, .17)), .11), (V((0, 0, .1)), .13), (V((.3, 0, .17)), .11), (V((.62, 0, .42)), .085), (V((.78, 0, .72)), .02)], IRON, 7), tube([(V((0, -.55, 1.36)), .05), (V((0, 0, 1.38)), .065), (V((0, .55, 1.36)), .05)], TY, 6), link((0, 0, 1.63), (0, 0, 1), (1, 0, 0), .3, .28, .035, IRON, 9)] + [box((.3, .06, .3), IRON, (s * .70, 0, .52), (0, s * .5, 0)) for s in (-1, 1)]
ch = chain([(.03, -.03, 1.72), (.04, .10, 4.6)], IRON, .34, .04)
add("zincir_capa", move(a_, (0, 0, -.12), (.12, .22, .3)) , move(ch, (.36, -.08, -.12)), dune(-.2, 0, .85, .6, .24, .3), crust(10, -.3, -.35, .2, .4, .1), kelp((-.45, .2, .15), .7), starfish((.42, -.42, .05), .14, .2), [drop((.40 + R(-.15, .15), R(-.15, .15), R(2, 4.2)), R(.02, .04)) for _ in range(5)], soguk=((0, -.9, 1.8), .5))

# ================= Posta sarayının kapısı (~6 m): saati 11.59'da. Büyük yarığından dökülen mektuplar havada durur
o = [box((1.5, 1.3, 4.1), WALL, (s * 2.15, .15, 1.95), (0, 0, 0), .03, .012) for s in (-1, 1)] + [box((1.66, 1.46, .16), STONE, (s * 2.15, .15, z), (0, 0, 0), .02) for s in (-1, 1) for z in (.12, 2.9, 4.0)]
for s in (-1, 1): o += [put(shaft(0, 2.75, .2, 12), (s * x, -.62, .15)) for x in (1.62, 2.66)] + [put(lathe([(.2, 0), (.28, .1), (.3, .16)], COPPER, 10, 0), (s * x, -.62, 2.75)) for x in (1.62, 2.66)] + window((s * 2.15, -.50, 1.25), .5, 1.0, (0, -1, 0), False, IS_CAM0 if s < 0 else IS_CAM1) + window((s * 2.15, -.50, 3.15), .44, .55, (0, -1, 0), False, IS_BALIK) + hip(1.5, 1.3, 4.06, .8, .75, None, .08, s * 2.15, .15)
arch = [(1.42 * math.cos(a), 2.15 + 1.3 * math.sin(a)) for a in [math.pi * k / 8 for k in range(9)]]
for (x0, z0), (x1, z1) in zip(arch, arch[1:]): o.append(put(block((math.hypot(x1 - x0, z1 - z0) + .10, 1.05, .34), STONE, .006, 0, .02), ((x0 + x1) / 2 * 1.06, .1, (z0 + z1) / 2 + .05), (0, -math.atan2(z1 - z0, x1 - x0), 0)))
o += [box((2.9, .9, .95), WALL, (0, .15, 3.95), (0, 0, 0), .02, .01), box((3.1, 1.1, .14), STONE, (0, .15, 4.46), (0, 0, 0), .02), *hip(2.9, .9, 4.5, .72, .5, COPPER, .1, 0, .15)]
DIAL = sehir(crypt('kadran', 'b8b496', 'dcd8bc', 'f6f2dc', edge=.2, bump=.05), resim=True)
dial = put(lathe([(.62, -.02), (.62, .04), (.56, .05), (.02, .055)], DIAL, 20, 0), (0, -.36, 3.98), (math.pi / 2, 0, 0)); picture(dial, SAAT, (0, -.42, 3.98), (1.12, 0, 0), (0, 0, 1.12), (0, -1, 0)); o += [dial, tube([(V((math.cos(t) * .64, -.42, 3.98 + math.sin(t) * .64)), .05) for t in [math.tau * k / 16 for k in range(17)]], BRASS, 4)]
for s in (-1, 1): lf = [box((1.2, .1, 2.5), PZ, (0, 0, 1.25), (0, 0, 0), .012)] + [box((1.0, .05, .08), BRASS, (0, -.06, z), (0, 0, 0), .006) for z in (.35, 1.9)] + [carve(box((.7, .04, .7), BRONZE, (0, -.06, 1.1)), PARCEL, (0, -.085, 1.1), (.62, 0, 0), (0, 0, .68), (0, -1, 0))]; o += move(move(lf, (s * -.6, 0, 0)), (s * 1.3, .05, .05), (0, 0, s * .95))
o += [box((2.0, .16, .5), BRASS, (0, -.42, 3.08), (0, 0, 0), .015), carve(box((1.86, .05, .24), COPPER, (0, -.51, 3.20)), BAND, (0, -.54, 3.20), (1.8, 0, 0), (0, 0, .24), (0, -1, 0)), box((1.6, .05, .1), VOID, (0, -.51, 2.95), (0, 0, 0), 0)] + [q for k in range(13) for q in letter((R(-.75, .75), -.6 - R(0, .5), R(.4, 2.9)), (R(.2, 1.6), R(-.6, .6), R(0, 6)), R(1.3, 1.9))] + [q for k in range(8) for q in letter((R(-1.0, 1.0), -.7 - R(0, .3), .06), (R(-.1, .2), 0, R(0, 6)), 1.4)]
add("posta_sarayi_kapi", o, [box((3.6, .5, .12), STONE, (0, -.7, .03), (0, 0, 0), .02)], crust(12, 0, -.86, .5, 2.8, .05), dune(-2.2, -.85, .9, .3, .2), dune(2.3, -.9, .7, .28, .16), [kelp((x, -.85, .1), l) for x, l in ((-1.3, .9), (1.25, .7), (2.95, 1.1), (-2.95, .8))], soguk=((0, -1.2, 2.3), 1.3))

# ================= Pişirme
_p30 = _k30.split("# ================= Hiç görünmeyen yüzler")[1].split("bake_weighted(list(parts")[0]
_a = "t.data.transform(Matrix.Translation((n % 7 * 14, n // 7 * 14, 0)))"; assert _a in _p30
_p30 = _p30.replace('if kind == "renk" else 4', 'if kind == "renk" else 2').replace(_a, "kay(t, V((n % 7 * 14, n // 7 * 14, 0)))")
_b = 'img.filepath_raw = str('; assert _b in _p30; _p30 = _p30.replace(_b, '(img.scale(size // 2, size // 2) if kind == "kabartma" else None); ' + _b) # Kabartma yarı boy: indirme küçülür
def kay(t, d): # Pişirme dizilişi deseni ve ışığın yerini bozmasın
    t.data.transform(Matrix.Translation(d))
    for name, s in (("kayma", -1), ("nur_soguk", 1), ("nur_sicak", 1)):
        for e in t.data.attributes[name].data: e.vector = V(e.vector) + d * s
exec(compile("#" + _p30, "MDL_030.py", "exec"), globals())
def tri(o): return sum(len(p.vertices) - 2 for p in o.data.polygons)
print("üçgen:", {n: tri(o) for n, o in parts.items()}, sum(map(tri, parts.values())))
if "--olc" in sys.argv: sys.exit()
bake_weighted(list(parts.values()), "sehir", 1024 if FAST else 2048, 3 if FAST else 6)
for name, l in lights.items(): parts[name] = join([parts[name], l], name)

# ================= Uzak siluetler: boyanın birer noktasını paylaşır (dokuda yer tutmaz)
def tap(part, test=lambda p: p.normal.z > .9, k=0): p = sorted((p for p in parts[part].data.polygons if test(p)), key=lambda p: -p.area)[k]; q = [parts[part].data.uv_layers[0].data[l].uv.copy() for l in p.loop_indices]; return sum(q, V((0, 0))) / len(q)
SPOT = {"su": tap("dalga_duvari_0", lambda p: p.normal.y > .8 and p.center.z < 2), "kopuk": tap("dalga_duvari_0", lambda p: p.center.z > 3.0 and p.normal.z > .3), "duvar": tap("duvar_0", lambda p: p.normal.y > .9 and p.center.z > .7), "cati": tap("duvar_0", lambda p: p.normal.z > .4 and p.center.z > 1.2), "tas": tap("zemin_0")}
def far(name, *objs):
    flat = []
    def ac(x):
        for y in x: ac(y) if isinstance(y, (list, tuple)) else flat.append(y)
    ac(objs)
    for o in flat:
        fk = [d.vector[0] for d in o.data.attributes["kopuk"].data] if "kopuk" in o.data.attributes else None; mt = o.data.materials[0].name
        while o.data.uv_layers: o.data.uv_layers.remove(o.data.uv_layers[0])
        uv = o.data.uv_layers.new(name="UVMap"); sp = SPOT[{"su": "su", "siva": "duvar", "kiremit": "cati"}.get(mt, "tas")]
        for q in o.data.polygons:
            s = SPOT["kopuk"] if fk and sum(fk[v] for v in q.vertices) / len(q.vertices) > .55 else sp
            for l in q.loop_indices: p = o.data.vertices[o.data.loops[l].vertex_index].co; uv.data[l].uv = s + V((math.sin(p.x * .7 + p.y), math.sin(p.z * .55 + p.y))) * .004
        o.data.materials.clear(); o.data.materials.append(bpy.data.materials["boya"])
    parts[name] = join(flat, name)
def giant(W, H, D, seed, x=0, y=0, turn=0, n=11): return move(wave(W, H, D, None, None, n, seed), (x, y, 0), (0, 0, turn))
def spire(x, y, w, h, roof=3.0, lean=0.0): return [put(block((w, w, h), WALL, .05, 0, .1), (x, y, h / 2), (0, lean, .1)), put(sanat.lathe([(w * .82, 0), (w * .45, roof * .5), (.05, roof)], ROOF, 6, 0), (x + math.sin(lean) * h, y, h)), put(block((w * 1.15, w * 1.15, .3), STONE, 0, 0, .05), (x, y, h * .72), (0, lean, .1))]
far("kule_0", giant(17, 17, 4.6, 2.0), giant(9, 11, 3.2, 5.0, -5, -4.5, .25, 8), spire(3.2, -5.6, 1.7, 8.5), spire(6.0, -5.0, 1.3, 5.5, 2.2, .12), spire(-.4, -6.4, 1.2, 5.0, 2.0, -.08)) # Şehrin üstüne eğilen dev dalga
dl = put(sanat.lathe([(1.45, 0), (1.45, .15), (.02, .2)], STONE, 14, 0), (0, -1.95, 13.6), (math.pi / 2, 0, 0))
far("kule_1", spire(0, 0, 3.6, 16.5, 6.0), dl, spire(-3.6, .6, 2.6, 8.5, 2.6), spire(3.8, .4, 2.4, 7.5, 2.6), spire(-6.2, 0, 1.8, 6.0, 2.0), giant(11, 5.5, 2.4, 7.0, 1, -3.4, .1, 8)) # Saray kulesi: saati durduran şehir
def seabed(): # Asılı deniz: göğe açılan su tavanı, altından damla ve gemi karinası sarkar
    bm = bmesh.new(); rs = []
    for j, (y, z) in enumerate(((3, 20), (1.6, 17), (-1, 15.4), (-3.5, 15.2), (-5.4, 16.4), (-6, 18.4))): rs.append([bm.verts.new(((k / 8 - .5) * 17, y + 1.2 * noise.noise(V((k * .6, j, 1))), z + 1.8 * noise.noise(V((k * .7, j * .5, 4))))) for k in range(9)])
    for a, b in zip(rs, rs[1:]):
        for k in range(8): bm.faces.new((a[k], a[k + 1], b[k + 1], b[k]))
    ks = [1.0 if v.co.z > 18.6 else 0 for v in bm.verts]; bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    if sum(f.normal.y + f.normal.z for f in bm.faces) > 0: bmesh.ops.reverse_faces(bm, faces=bm.faces)
    o = make(bm, WATER, 0, sharp=60); a = o.data.attributes.new("kopuk", 'FLOAT_VECTOR', 'POINT')
    for d, k in zip(a.data, ks): d.vector = (k, 0, 0)
    return o
h2, _ = hull_(6.0, 2.2, 1.6, TX, TX); bpy.data.objects.remove(h2[1])
far("kule_2", seabed(), move(h2[:1], (1.5, -4.2, 14.2), (.1, .12, .3)), [put(sanat.lathe([(.7, 0), (.42, -2.4), (.12, -l), (.02, -l - 1)], WATER, 6, 0), (x, -3, 16)) for x, l in ((-5, 7), (-2.6, 4), (5.5, 9), (7, 4))], spire(-4, -2, 1.8, 6.5, 2.4), spire(4.4, -1, 2.0, 4.6, 2.0), spire(0, -1.5, 1.5, 4.0, 1.6))
for o in parts.values():
    for a in ("oyma", "yon", "kayma", "acik", "pay", "kopuk", "resim", "resim_yon", "nur_soguk", "nur_sicak", "nur_guc"):
        if a in o.data.attributes: o.data.attributes.remove(o.data.attributes[a])
export(list(parts.values()), "assets/models/MDL_090.glb", 45000)
