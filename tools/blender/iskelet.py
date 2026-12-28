"""İskelet ve klipler (T-F03). Köşe -> kemik ağırlığı kodla verilir, klipler işlevle örneklenir.
Dönüşler dünya eksenindedir: +x öne eğer (ön = -Y), asılı uzuvda -x öne kaldırır."""
import math
import bpy
from mathutils import Euler, Quaternion, Vector
from sanat import ROOT, join

FPS = 30
_heads = {}

def rig(bones):
    """bones: {ad: (üst kemik, eklem noktası)}. Bütün kemikler yukarı bakar."""
    arm = bpy.data.armatures.new("iskelet"); o = bpy.data.objects.new("iskelet", arm)
    bpy.context.scene.collection.objects.link(o)
    bpy.context.view_layer.objects.active = o
    bpy.ops.object.mode_set(mode='EDIT')
    _heads.clear()
    for name, (parent, head) in bones.items():
        b = arm.edit_bones.new(name); b.head = head; b.tail = Vector(head) + Vector((0, 0, .1)); b.roll = 0
        if parent: b.parent = arm.edit_bones[parent]
        _heads[name] = Vector(head)
    bpy.ops.object.mode_set(mode='OBJECT')
    return o

def soft(x): x = max(0.0, min(1.0, x)); return x * x * (3 - 2 * x)

def chain(names, r):
    """Zincir boyunca yumuşak geçiş; bir köşe en çok iki kemiğe bağlanır."""
    def f(co):
        out = {names[0]: 1.0}
        for n in range(1, len(names)):
            a, b = names[n - 1], names[n]
            # Eklemin yönü: varsa sonraki kemiğe doğru (omuz gövdeden yukarıda olabilir).
            way = _heads[names[n + 1]] - _heads[b] if n + 1 < len(names) else _heads[b] - _heads[a]
            d = (co - _heads[b]).dot(way.normalized())
            w = soft((d + r) / (2 * r))
            if w <= 0: break
            out = {a: 1 - w, b: w} if w < 1 else {b: 1.0}
        return out
    return f

def bind(o, how, ring=0):
    """how: kemik adı ya da köşe -> {kemik: ağırlık} işlevi. ring: borunun kenar sayısı; halka bütün hâlinde bağlanır, kol ağzı yırtılmaz."""
    f = (lambda co: {how: 1.0}) if isinstance(how, str) else how
    vs = o.data.vertices
    for v in vs:
        near = [vs[k].co for k in range(v.index // ring * ring, v.index // ring * ring + ring)] if ring else [v.co]
        w = sorted(f(sum(near, Vector()) / len(near)).items(), key=lambda p: -p[1])[:2]; total = sum(x for _, x in w)
        for name, x in w:
            if x <= 0.001: continue
            assert name in _heads, name
            g = o.vertex_groups.get(name) or o.vertex_groups.new(name=name)
            g.add([v.index], x / total, 'REPLACE')
    return o

def key(t, *points):
    """(zaman, değer) noktaları arasında yumuşak geçiş."""
    if t <= points[0][0]: return points[0][1]
    for (a, x), (b, y) in zip(points, points[1:]):
        if t <= b: return x + (y - x) * soft((t - a) / (b - a))
    return points[-1][1]

def wave(t, turns=1, shift=0.0): return math.sin(math.tau * (t * turns + shift))

def clip(arm, name, seconds, pose):
    """pose(t 0..1) -> {kemik: (rx, ry, rz)} ve {kemik + '.p': (x, y, z)}, {kemik + '.s': ölçek ya da (x, y, z) ezilme}."""
    if not arm.animation_data: arm.animation_data_create()
    act = bpy.data.actions.new(name); arm.animation_data.action = act
    n = max(2, round(seconds * FPS))
    for pb in arm.pose.bones: pb.rotation_mode = 'QUATERNION'
    last = {}
    for f in range(n + 1):
        p = pose(f / n)
        for k in p: assert k.split(".")[0] in arm.pose.bones, k
        for pb in arm.pose.bones:
            rest = pb.bone.matrix_local.to_3x3()
            q = (rest.inverted() @ Euler(p.get(pb.name, (0, 0, 0)), 'XYZ').to_matrix() @ rest).to_quaternion()
            if pb.name in last and last[pb.name].dot(q) < 0: q.negate()
            last[pb.name] = q
            pb.rotation_quaternion = q
            pb.location = rest.inverted() @ Vector(p.get(pb.name + ".p", (0, 0, 0)))
            s = p.get(pb.name + ".s", 1.0); pb.scale = (s[0], s[2], s[1]) if hasattr(s, "__len__") else (s, s, s) # Kemik yukarı bakar: yerel Y = dünya Z
            for ch in ("rotation_quaternion", "location", "scale"): pb.keyframe_insert(ch, frame=f)
    track = arm.animation_data.nla_tracks.new(); track.name = name
    strip = track.strips.new(name, 0, act); strip.name = name
    arm.animation_data.action = None
    for pb in arm.pose.bones: pb.matrix_basis.identity()

def export_rig(arm, mesh, path, budget):
    mesh.parent = arm
    m = mesh.modifiers.new("iskelet", 'ARMATURE'); m.object = arm
    for o in bpy.context.scene.objects: o.select_set(o in (arm, mesh))
    tris = sum(len(p.vertices) - 2 for p in mesh.data.polygons)
    assert tris <= budget, f"{path}: {tris} üçgen > {budget}"
    empty = [v.index for v in mesh.data.vertices if not v.groups]
    assert not empty, f"{len(empty)} köşe kemiğe bağlı değil"
    bpy.context.scene.render.fps = FPS
    bpy.ops.export_scene.gltf(filepath=str(ROOT / path), export_format='GLB', export_yup=True, use_selection=True,
        export_animations=True, export_animation_mode='NLA_TRACKS', export_force_sampling=True, export_optimize_animation_size=True,
        export_skins=True, export_influence_nb=4, export_tangents=True, export_vertex_color='NONE', export_attributes=False)
    print(f"{path}: {len(arm.pose.bones)} kemik, {tris} üçgen, {len(arm.animation_data.nla_tracks)} klip")
