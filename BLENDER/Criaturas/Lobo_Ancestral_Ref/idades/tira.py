"""Tira de quadros de um clipe JSON numa idade. blender -b idades/export/Lobo_Ancestral_<Idade>.blend -P idades/tira.py -- <json,...> <saida_dir> [n]"""
import bpy, sys, json, os, math
from mathutils import Quaternion, Vector as V
a = sys.argv[sys.argv.index("--") + 1:]; OUT = os.path.abspath(a[1]); os.makedirs(OUT, exist_ok=True); N = int(a[2]) if len(a) > 2 else 8
sc = bpy.context.scene; ARM = [o for o in bpy.data.objects if o.type == "ARMATURE"][0]
sc.render.engine = "BLENDER_EEVEE"; sc.render.resolution_x, sc.render.resolution_y = 340, 280; sc.view_settings.view_transform = "Standard"
w = bpy.data.worlds.new("W"); sc.world = w; w.use_nodes = True; w.node_tree.nodes["Background"].inputs[0].default_value = (0.5, 0.56, 0.62, 1)
bpy.ops.mesh.primitive_plane_add(size=200, location=(0, 0, 0)); ch = bpy.context.object; mc = bpy.data.materials.new("Ch"); mc.use_nodes = True
mc.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (0.22, 0.3, 0.16, 1); ch.data.materials.append(mc)
s = bpy.data.objects.new("S", bpy.data.lights.new("S", "SUN")); s.data.energy = 3; s.rotation_euler = (math.radians(48), 0, math.radians(35)); sc.collection.objects.link(s)
cd = bpy.data.cameras.new("C"); cam = bpy.data.objects.new("C", cd); sc.collection.objects.link(cam); sc.camera = cam
cam.location = (19, -13, 8); cam.rotation_euler = (V((0, -0.8, 3.2)) - cam.location).to_track_quat("-Z", "Y").to_euler(); cd.lens = 46
for pb in ARM.pose.bones: pb.rotation_mode = "QUATERNION"
for f in a[0].split(","):
    d = json.load(open(f)); n = d["quadros"]; nome = d["nome"].split("_", 1)[1]
    for i in range(N):
        q = round(i * (n - 1) / (N - 1))
        for b, c in d["ossos"].items():
            k = c[q * 7:q * 7 + 7]; pb = ARM.pose.bones[b]; pb.rotation_quaternion = Quaternion((k[3], k[0], k[1], k[2])); pb.location = V(k[4:])
        sc.render.filepath = os.path.join(OUT, "%s_%02d.png" % (nome, i)); bpy.ops.render.render(write_still=True)
