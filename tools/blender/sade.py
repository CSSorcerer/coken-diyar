"""Zayıf bilgisayarın sade takımı: python3 tools/blender/sade.py MDL_070  ->  assets/models/MDL_070_sade.glb
Ekranı dolduran parçaların (karo, duvar, kule, küçük mantar) az üçgenli hâli. Godot'nun kendi sadeleştirmesi karonun üstündeki
taşı ve karı yutuyordu; burada her taş ayrı ayrı azaltılır, boyanın yeri (UV) korunur. Aynı atlası kullanır; oyun bunu yalnız düşük kalitede yükler (map/models.gd: lean)."""
import bpy, bmesh, math, pathlib, sys
K = pathlib.Path(__file__).resolve().parents[2]
HEDEF = {"zemin": 105, "saat": 120, "duvar": 260, "kule": 210, "mantar": 110, "fener": 380, "agac": 620} # parça başına üçgen (dev mantar dışında)
AYRI = {"MDL_030": HEDEF | {"zemin": 150, "kemikler": 170, "moloz": 130, "kitabe": 330, "lahit": 620, "lahit_kirik": 520, "mumlar": 330, "kule": 170, "vazo": 230, "vazo_kirik": 150, "sutun": 560, "sutun_kirik": 380}, "MDL_070": {"zemin": 116, "duvar": 325, "mantar": 120}, "MDL_091": HEDEF | {"saat_10": 420, "zemin_2": 180, "zemin_13": 180, "zemin_8": 250, "zemin_5": 300, "saat_2": 190, "saat_13": 190}} # Ormanın karosu dört beş ayrı taş ve kök taşır

def azalt(o, hedef):
    b = bmesh.new(); b.from_mesh(o.data); bmesh.ops.remove_doubles(b, verts=b.verts, dist=1e-4)
    b.faces.ensure_lookup_table()
    bmesh.ops.delete(b, geom=[f for f in b.faces if f.normal.z < -.8], context="FACES") # Kamera hep yukarıda: alt yüz görünmez.
    for e in b.edges: e.smooth = len(e.link_faces) == 2 and e.calc_face_angle(0) < math.radians(38)
    bmesh.ops.dissolve_limit(b, angle_limit=math.radians(4), verts=b.verts, edges=b.edges, delimit={"UV", "MATERIAL"})
    bmesh.ops.triangulate(b, faces=b.faces)
    # Her taş kendi payını alır: pay yüzeyiyle büyür, birkaç üçgenlik kâğıt ve çivi olduğu gibi kalır.
    uv = b.loops.layers.uv.active; grup = b.verts.layers.int.new("g"); say = 0; kume = []
    for v in b.verts: v.tag = False
    for v in b.verts:
        if v.tag: continue
        yig = [v]; v.tag = True; f = set()
        while yig:
            q = yig.pop(); q[grup] = say; f.update(q.link_faces)
            for e in q.link_edges:
                w = e.other_vert(q)
                if not w.tag: w.tag = True; yig.append(w)
        kume.append((len(f), sum(x.calc_area() for x in f))); say += 1
    b.to_mesh(o.data); b.free()
    ufak = sum(n for n, _ in kume if n <= 8); buyuk = [(k, n, a) for k, (n, a) in enumerate(kume) if n > 8]
    kalan = max(hedef - ufak, len(buyuk) * 6); top = sum(math.sqrt(a) for _, _, a in buyuk) or 1
    oran = {k: min(1, max(6, kalan * math.sqrt(a) / top) / n) for k, n, a in buyuk}
    return oran

def uygula(o, oran):
    """Payı farklı olan taşlar ayrılıp tek tek azaltılır, sonra birleşir."""
    me = o.data; at = me.attributes["g"].data; parcalar = []
    for k, r in oran.items():
        if r >= 1: continue
        parcalar.append((k, r))
    ana = bmesh.new(); ana.from_mesh(me); g = ana.verts.layers.int["g"]; out = bmesh.new(); out.from_mesh(me); go = out.verts.layers.int["g"]
    sec = {k for k, _ in parcalar}; bmesh.ops.delete(out, geom=[v for v in out.verts if v[go] in sec], context="VERTS")
    for k, r in parcalar:
        t = ana.copy(); gt = t.verts.layers.int["g"]; bmesh.ops.delete(t, geom=[v for v in t.verts if v[gt] != k], context="VERTS")
        m = bpy.data.meshes.new("t"); t.to_mesh(m); t.free()
        for s in me.materials: m.materials.append(s)
        x = bpy.data.objects.new("t", m); bpy.context.collection.objects.link(x)
        d = x.modifiers.new("d", "DECIMATE"); d.ratio = r; d.use_collapse_triangulate = True
        y = bpy.data.meshes.new_from_object(x.evaluated_get(bpy.context.evaluated_depsgraph_get())); out.from_mesh(y); bpy.data.objects.remove(x)
    ana.free()
    for e in out.edges: e.smooth = len(e.link_faces) == 2 and e.calc_face_angle(0) < math.radians(38)
    for f in out.faces: f.smooth = True
    out.to_mesh(me); out.free(); me.attributes.remove(me.attributes["g"]); return len(me.polygons)

for kimlik in sys.argv[1:]:
    bpy.ops.wm.read_factory_settings(use_empty=True); bpy.ops.import_scene.gltf(filepath=str(K / f"assets/models/{kimlik}.glb")); eski = yeni = 0
    for o in list(bpy.data.objects):
        tur = o.name.split("_")[0]
        if o.type != "MESH" or tur not in HEDEF | AYRI.get(kimlik, {}) or o.name.startswith("mantar_dev"): bpy.data.objects.remove(o); continue
        o.data.calc_loop_triangles(); n = len(o.data.loop_triangles)
        if o.data.has_custom_normals:
            bpy.context.view_layer.objects.active = o; bpy.ops.mesh.customdata_custom_splitnormals_clear()
        y = uygula(o, azalt(o, AYRI.get(kimlik, HEDEF).get(o.name, AYRI.get(kimlik, HEDEF).get(tur, HEDEF.get(tur))))); eski += n; yeni += y; print(f"{o.name}: {n} -> {y}")
    for im in list(bpy.data.images): bpy.data.images.remove(im)
    yol = K / f"assets/models/{kimlik}_sade.glb"
    bpy.ops.export_scene.gltf(filepath=str(yol), export_format="GLB", export_animations=False, export_yup=True, export_apply=False)
    print(f"{kimlik}: {eski} -> {yeni} üçgen, {yol.stat().st_size // 1024} KB")
