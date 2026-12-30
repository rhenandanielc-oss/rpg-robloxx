"""Closes da sela (cameras em coordenadas absolutas do mundo: frente -Y, x+ = lado E). Com e sem o manequim de teste.
Uso: blender -b montaria/Bufalo_M1_sela.blend -P build/montaria/m1_closes.py -- <dir>"""
import bpy, sys, os, math, json
from mathutils import Vector as V, Matrix as M
A = sys.argv[sys.argv.index("--") + 1:]; OUT = os.path.abspath(A[0]); os.makedirs(OUT, exist_ok=True)
RAIZ = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, RAIZ); sys.path.insert(0, os.path.abspath(os.path.join(RAIZ, "..", "..", "..", "Crocodilo_Primordial_Ref", "scripts")))
import manequim_r15 as mq, m1_sela_bufalo as sl
mq.SENTADO = sl.SENTADO_BUFALO; sc = bpy.context.scene; arm = bpy.data.objects["Bufalo_Rig"]; arm.animation_data_create(); arm.animation_data.action = None
for pb in arm.pose.bones: pb.rotation_quaternion = (1, 0, 0, 0); pb.location = (0, 0, 0)
sela = bpy.data.objects[sl.NOME]; bpy.context.view_layer.update()
bpy.ops.mesh.primitive_plane_add(size=400); ch = bpy.context.active_object; mc = bpy.data.materials.new("_c"); mc.use_nodes = True
ck = mc.node_tree.nodes.new("ShaderNodeTexChecker"); ck.inputs["Scale"].default_value = 100; mc.node_tree.links.new(ck.outputs["Color"], mc.node_tree.nodes["Principled BSDF"].inputs["Base Color"]); ch.data.materials.append(mc)
w = bpy.data.worlds.new("N"); sc.world = w; w.use_nodes = True; w.node_tree.nodes["Background"].inputs[0].default_value = (0.62, 0.64, 0.66, 1)
sol = bpy.data.lights.new("Sol", "SUN"); sol.energy = 2.4; so = bpy.data.objects.new("Sol", sol); sc.collection.objects.link(so); so.rotation_euler = (math.radians(50), 0, math.radians(35))
sc.render.engine = "BLENDER_EEVEE"; sc.view_settings.view_transform = "Standard"
cd = bpy.data.cameras.new("C"); cam = bpy.data.objects.new("C", cd); sc.collection.objects.link(cam); sc.camera = cam; cd.lens = 50
ra, mob, alvos = mq.criar()
for pb in ra.pose.bones:
    for c in pb.constraints: c.mute = False
q = V(sela["quadril"]); bl = arm.data.bones["Coluna1"].matrix_local
Mq = arm.matrix_world @ arm.pose.bones["Coluna1"].matrix @ bl.inverted() @ M.Translation(q)
for k_, v_ in json.loads(sela["sentado"]).items(): mq.SENTADO[tuple(k_.split("|"))] = tuple(v_)
mq.sentado(ra, alvos, Mq); bpy.context.view_layer.update()
CAM = {"assento_tras34E": ((7, 11, 17), (0, 3.6, 12.7)), "assento_lado_E": ((12, 4.2, 13.6), (0, 4.0, 12.6)), "alca_frente34": ((5, -2, 16.5), (0, 3.0, 13.2)),
       "topo": ((0, 4.6, 24), (0, 4.4, 12.5)), "cilha_D": ((-14, 2.1, 7.5), (-3, 2.1, 7.5)), "franja_tras": ((0, 14, 14), (0, 5.5, 12))}
for com in (False, True):
    mob.hide_render = not com
    for n, (p, a) in CAM.items():
        cam.location = V(p); cam.rotation_euler = (V(a) - V(p)).to_track_quat("-Z", "Y").to_euler()
        sc.render.resolution_x, sc.render.resolution_y = 720, 480; sc.render.filepath = os.path.join(OUT, "close_%s%s.png" % (n, "_cav" if com else "")); bpy.ops.render.render(write_still=True)
print("CLOSES_OK")
