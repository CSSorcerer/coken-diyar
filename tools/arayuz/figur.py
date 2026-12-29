"""Oyundaki kahramanın kendi modelinden arayüz resimleri: tecrübe yolunda yürüyen küçük kahraman (8 kare) ve kimlik kartındaki portre.
python3 tools/arayuz/figur.py [CHR_002] -> build/arayuz/yuruyen.png, portre.png (sınıf verilirse adın sonuna _CHR_002)"""
import json, math, pathlib, re, sys
import bpy
from mathutils import Vector
from PIL import Image

ROOT = pathlib.Path(__file__).resolve().parents[2]; OUT = ROOT / "build/arayuz"; FRAMES = 8
WHO = next((a for a in sys.argv[1:] if a.startswith("CHR_")), "CHR_001"); TAG = "" if WHO == "CHR_001" else "_" + WHO
HERO = json.loads((ROOT / f"data/characters/{WHO}.json").read_text()); MODEL = HERO["model"]
ATLAS = re.search(r'"%s": "(\w+)"' % MODEL, (ROOT / "game/scripts/map/models.gd").read_text()).group(1)

def load():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=str(ROOT / f"assets/models/{MODEL}.glb"))
    img = bpy.data.images.load(str(ROOT / f"assets/textures/{ATLAS}_renk.jpg"))
    for m in bpy.data.materials:
        if not m.name.startswith("boya"): continue
        nt = m.node_tree; nt.nodes.clear(); t = nt.nodes.new("ShaderNodeTexImage"); t.image = img; b = nt.nodes.new("ShaderNodeBsdfPrincipled"); o = nt.nodes.new("ShaderNodeOutputMaterial")
        nt.links.new(t.outputs[0], b.inputs["Base Color"]); nt.links.new(t.outputs[0], b.inputs["Emission Color"]); b.inputs["Emission Strength"].default_value = .45; b.inputs["Roughness"].default_value = .85; nt.links.new(b.outputs[0], o.inputs[0])
    for o in list(bpy.context.scene.objects):
        if o.type == "MESH" and o.name.startswith("Icosphere"): bpy.data.objects.remove(o)
    return next(o for o in bpy.context.scene.objects if o.type == "ARMATURE")

def pose(arm, clip, t):
    ad = arm.animation_data
    for track in list(ad.nla_tracks): track.mute = True
    act = next(x for x in bpy.data.actions if x.name.split("_isk")[0].split(".")[0] == clip)
    hide(arm); ad.action = act; ad.action_slot = act.slots[0]; a, b = act.frame_range; bpy.context.scene.frame_set(round(a + (b - a) * t))

def hide(arm):
    """Kuşanılmayan silah başları (CHR `govde.silah_basi`) resimde görünmez."""
    heads = HERO.get("govde", {}).get("silah_basi", {})
    for w, bone in [(w, b) for w, bs in heads.items() for b in ([bs] if isinstance(bs, str) else bs)]:
        if w != HERO["silah"] and bone in arm.pose.bones:
            pb = arm.pose.bones[bone]
            if not pb.constraints: c = pb.constraints.new("LIMIT_SCALE"); [setattr(c, k, v) for ax in "xyz" for k, v in ((f"use_max_{ax}", True), (f"max_{ax}", .001), (f"use_min_{ax}", False))]

def scene():
    sc = bpy.context.scene; cam = bpy.data.cameras.new("k"); cam.type = "ORTHO"; eye = bpy.data.objects.new("k", cam); sc.collection.objects.link(eye); sc.camera = eye
    for e, rot, col in ((4.0, (.75, -.5, 0), (1, .82, .6)), (3.0, (1.9, .8, 0), (.5, .62, 1))):
        s = bpy.data.lights.new("s", "SUN"); s.energy = e; s.color = col; l = bpy.data.objects.new("s", s); l.rotation_euler = rot; sc.collection.objects.link(l)
    w = bpy.data.worlds.new("w"); w.use_nodes = True; w.node_tree.nodes["Background"].inputs[0].default_value = (.14, .14, .26, 1); sc.world = w
    sc.render.engine = "CYCLES"; sc.cycles.samples = 24; sc.cycles.use_denoising = True; sc.render.film_transparent = True; sc.view_settings.view_transform = "Standard"; sc.render.image_settings.color_mode = "RGBA"
    return sc, cam, eye

def snap(sc, cam, eye, yaw, up, look, span, w, h, path):
    d = Vector((math.sin(math.radians(yaw)), -math.cos(math.radians(yaw)), up)).normalized(); cam.ortho_scale = span
    eye.location = Vector(look) + d * 20; eye.rotation_euler = d.to_track_quat("Z", "Y").to_euler(); sc.render.resolution_x, sc.render.resolution_y = w, h; sc.render.filepath = str(path); bpy.ops.render.render(write_still=True)

if __name__ == "__main__":
    OUT.mkdir(parents=True, exist_ok=True); arm = load(); sc, cam, eye = scene()
    pts = [o.matrix_world @ v.co for o in sc.objects if o.type == "MESH" for v in o.data.vertices]; tall = max(p.z for p in pts)
    strip = Image.new("RGBA", (FRAMES * 96, 96))
    for k in range(FRAMES):
        pose(arm, "run", k / FRAMES); snap(sc, cam, eye, -68, .12, (0, 0, tall * .47), tall * 1.12, 96, 96, OUT / "_kare.png"); strip.paste(Image.open(OUT / "_kare.png"), (k * 96, 0))
    strip.save(OUT / f"yuruyen{TAG}.png")
    tall = HERO.get("govde", {}).get("portre_boy", tall) # Boyundan uzun küreği olanın yüzü küçük kalmasın.
    pose(arm, "idle", .2); snap(sc, cam, eye, -24, .1, (0, 0, tall * .62), tall * .95, 320, 384, OUT / f"portre{TAG}.png"); snap(sc, cam, eye, -18, .16, (0, 0, tall * .47), tall * 1.16, 384, 480, OUT / f"boy{TAG}.png")
    (OUT / "_kare.png").unlink(); print("FIGUR", round(tall, 2))
