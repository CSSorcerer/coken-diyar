"""Model betiklerinin ortak yardımcıları (GDD 08).
Blender'da ileri -Y (Godot'da +Z), yukarı +Z, 1 birim = 1 m, orijin ayak altı.
Renkler köşe rengi; parlayan parçalar ayrı yayıcı malzeme."""
import json, math, pathlib, random
import bpy, bmesh
from mathutils import Vector

ROOT = pathlib.Path(__file__).resolve().parents[2]
_vc = None
_glow = {}

def reset(seed=7):
    global _vc
    random.seed(seed)
    bpy.ops.wm.read_factory_settings(use_empty=True)
    _glow.clear()
    _vc = bpy.data.materials.new("renk")
    _vc.use_nodes = True
    nt = _vc.node_tree
    bsdf = nt.nodes["Principled BSDF"]
    bsdf.inputs["Roughness"].default_value = 0.9
    attr = nt.nodes.new("ShaderNodeVertexColor")
    attr.layer_name = "Col"
    nt.links.new(attr.outputs["Color"], bsdf.inputs["Base Color"])

def linear(hex_color):
    def f(c):
        return c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4
    return tuple(f(int(hex_color[i:i + 2], 16) / 255) for i in (0, 2, 4))

def glow(hex_color, strength=3.0):
    if hex_color not in _glow:
        m = bpy.data.materials.new("isik_" + hex_color)
        m.use_nodes = True
        b = m.node_tree.nodes["Principled BSDF"]
        b.inputs["Base Color"].default_value = (*linear(hex_color), 1)
        b.inputs["Emission Color"].default_value = (*linear(hex_color), 1)
        b.inputs["Emission Strength"].default_value = strength
        _glow[hex_color] = m
    return _glow[hex_color]

def mesh(verts, faces, color, vary=0.08, shine=None, shades=None):
    """color: hex. shades: yüz başına parlaklık çarpanı. shine: yayıcı malzeme."""
    me = bpy.data.meshes.new("m")
    me.from_pydata(verts, [], faces)
    me.update()
    bm = bmesh.new()
    bm.from_mesh(me)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(me)
    bm.free()
    attr = me.color_attributes.new("Col", 'FLOAT_COLOR', 'CORNER')
    base = linear(color) if color else (1, 1, 1)
    for n, poly in enumerate(me.polygons):
        k = (1 + random.uniform(-vary, vary)) * (shades[n] if shades else 1)
        for li in poly.loop_indices:
            attr.data[li].color = (*[min(1, c * k) for c in base], 1)
    me.materials.append(shine or _vc)
    o = bpy.data.objects.new("p", me)
    bpy.context.scene.collection.objects.link(o)
    return o

def _from_bm(bm, color, pos, rot, scale, vary, shine):
    verts = [v.co.copy() for v in bm.verts]
    faces = [[v.index for v in f.verts] for f in bm.faces]
    bm.free()
    o = mesh(verts, faces, color, vary, shine)
    o.location, o.rotation_euler, o.scale = pos, rot, scale
    return o

def box(pos, size, color, rot=(0, 0, 0), bevel=0.0, vary=0.08, shine=None):
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=1)
    bmesh.ops.scale(bm, vec=size, verts=bm.verts)
    if bevel:
        bmesh.ops.bevel(bm, geom=bm.edges, offset=bevel, segments=1, affect='EDGES')
    bm.verts.index_update()
    return _from_bm(bm, color, pos, rot, (1, 1, 1), vary, shine)

def cone(pos, r1, r2, height, color, sides=8, rot=(0, 0, 0), vary=0.08, shine=None):
    bm = bmesh.new()
    bmesh.ops.create_cone(bm, cap_ends=True, segments=sides, radius1=r1, radius2=r2, depth=height)
    bm.verts.index_update()
    return _from_bm(bm, color, pos, rot, (1, 1, 1), vary, shine)

def ball(pos, radius, color, scale=(1, 1, 1), detail=1, rot=(0, 0, 0), vary=0.08, shine=None):
    bm = bmesh.new()
    bmesh.ops.create_icosphere(bm, subdivisions=detail, radius=radius)
    bm.verts.index_update()
    return _from_bm(bm, color, pos, rot, scale, vary, shine)

def join(objects, name):
    for o in bpy.context.scene.objects:
        o.select_set(False)
    for o in objects:
        o.select_set(True)
    bpy.context.view_layer.objects.active = objects[0]
    if len(objects) > 1:
        bpy.ops.object.join()
    o = bpy.context.view_layer.objects.active
    o.name = o.data.name = name
    return o

def pivot(obj, point):
    """Nesnenin dönme noktasını taşır (animasyon için)."""
    bpy.context.view_layer.update()
    world = obj.matrix_world.copy()
    obj.data.transform(world)
    obj.matrix_world.identity()
    obj.data.transform(__import__("mathutils").Matrix.Translation(-Vector(point)))
    obj.location = point

def finish(model_id, parts=None):
    """Bütçeyi denetler, GLB yazar, /tmp'ye önizleme çizer. parts yoksa hepsi birleşir."""
    data = json.loads((ROOT / f"data/models/{model_id}.json").read_text(encoding="utf-8"))
    scene = bpy.context.scene
    if parts is None:
        join(list(scene.objects), model_id)
    bpy.context.view_layer.update()
    tris = sum(len(p.vertices) - 2 for o in scene.objects for p in o.data.polygons)
    assert tris <= data["ucgen_butce"], f"{model_id}: {tris} üçgen > bütçe {data['ucgen_butce']}"
    out = ROOT / data["dosya"]
    bpy.ops.export_scene.gltf(filepath=str(out), export_format='GLB', export_yup=True,
                              export_animations=False, export_vertex_color='ACTIVE',
                              export_active_vertex_color_when_no_material=True)
    print(f"{model_id}: {tris} üçgen -> {data['dosya']}")
    preview(model_id)

def preview(model_id, size=256):
    scene = bpy.context.scene
    corners = [o.matrix_world @ Vector(c) for o in scene.objects for c in o.bound_box]
    low = Vector([min(c[i] for c in corners) for i in range(3)])
    high = Vector([max(c[i] for c in corners) for i in range(3)])
    center, radius = (low + high) / 2, max((high - low).length / 2, 0.3)
    cam = bpy.data.cameras.new("c")
    cam.type = 'ORTHO'
    cam.ortho_scale = radius * 2.1
    eye = bpy.data.objects.new("c", cam)
    direction = Vector((0.55, -1.0, 0.8)).normalized()
    eye.location = center + direction * 20
    eye.rotation_euler = direction.to_track_quat('Z', 'Y').to_euler()
    scene.collection.objects.link(eye)
    scene.camera = eye
    sun = bpy.data.lights.new("s", 'SUN')
    sun.energy = 4
    lamp = bpy.data.objects.new("s", sun)
    lamp.rotation_euler = (0.7, 0.4, 0.3)
    scene.collection.objects.link(lamp)
    world = bpy.data.worlds.new("w")
    world.use_nodes = True
    world.node_tree.nodes["Background"].inputs[0].default_value = (0.12, 0.13, 0.22, 1)
    scene.world = world
    scene.render.engine = 'CYCLES'
    scene.cycles.samples = 12
    scene.render.resolution_x = scene.render.resolution_y = size
    scene.render.filepath = f"/tmp/{model_id}.png"
    bpy.ops.render.render(write_still=True)
