"""Uygulama simgesi: kahramanın yüzü (MDL_025, boyalı). Kullanım: python3 tools/blender/simge.py"""
import pathlib
import bpy
from mathutils import Vector

ROOT = pathlib.Path(__file__).resolve().parents[2]
OUT = ROOT / "assets/icon"

def render(name, size, scale, transparent):
    scene = bpy.context.scene
    scene.camera.data.ortho_scale = scale
    scene.render.film_transparent = transparent
    scene.render.resolution_x = scene.render.resolution_y = size
    scene.render.filepath = str(OUT / name)
    bpy.ops.render.render(write_still=True)

bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=str(ROOT / "assets/models/MDL_025.glb"))
scene = bpy.context.scene
# Boya oyunda ayrı atlastan gelir; burada malzemeye takılır.
for mat in bpy.data.materials:
    if mat.name.startswith("boya"):
        mat.use_nodes = True
        tree = mat.node_tree
        picture = tree.nodes.new("ShaderNodeTexImage")
        picture.image = bpy.data.images.load(str(ROOT / "assets/textures/kurye_renk.jpg"))
        shade = next(n for n in tree.nodes if n.type == 'BSDF_PRINCIPLED')
        tree.links.new(picture.outputs[0], shade.inputs["Base Color"])
        tree.links.new(picture.outputs[0], shade.inputs["Emission Color"])
        shade.inputs["Emission Strength"].default_value = 0.35
        shade.inputs["Roughness"].default_value = 1.0
top = max((o.matrix_world @ Vector(c)).z for o in scene.objects if o.type == 'MESH' for c in o.bound_box)
cam = bpy.data.cameras.new("c"); cam.type = 'ORTHO'
eye = bpy.data.objects.new("c", cam)
direction = Vector((0.45, -1.0, 0.3)).normalized()
eye.location = Vector((0, 0, top * 0.66)) + direction * 20
eye.rotation_euler = direction.to_track_quat('Z', 'Y').to_euler()
scene.collection.objects.link(eye); scene.camera = eye
for energy, color, rot in ((4.5, (1, .85, .6), (0.9, 0.2, 0.5)), (2.0, (.4, .5, 1), (0.9, 0, -2.2))):
    sun = bpy.data.lights.new("s", 'SUN'); sun.energy = energy; sun.color = color
    lamp = bpy.data.objects.new("s", sun); lamp.rotation_euler = rot
    scene.collection.objects.link(lamp)
world = bpy.data.worlds.new("w"); world.use_nodes = True
world.node_tree.nodes["Background"].inputs[0].default_value = (0.012, 0.018, 0.045, 1)
scene.world = world
scene.render.engine = 'CYCLES'; scene.cycles.samples = 48
render("simge.png", 192, top * 1.05, False)
# Uyarlanır simgede yalnız ortadaki üçte iki görünür.
render("on.png", 432, top * 1.6, True)
for o in list(scene.objects):
    if o.type == 'MESH':
        o.hide_render = True
render("arka.png", 432, 1, False)
