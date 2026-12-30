"""Closes das juntas (revisao de pose): traseiras e dianteiras E/D, traseira e frente-baixo. Uso: blender -b <clipes.blend> -P 69_closes_juntas.py -- <dir> <clipe> <quadro>"""
import bpy, sys, os, math
from mathutils import Vector as V
A = sys.argv[sys.argv.index("--") + 1:]; OUT = os.path.abspath(A[0]); CL = A[1]; Q = int(A[2]); os.makedirs(OUT, exist_ok=True)
sc = bpy.context.scene; arm = bpy.data.objects["Bufalo_Rig"]
for o in sc.objects:
    if o.type == "MESH" and o.name not in ("Bufalo_Colossal", "Bufalo_Colossal_Rigidos"): o.hide_render = True
arm.animation_data_create(); act = bpy.data.actions["Bufalo_" + CL]; arm.animation_data.action = act; sc.frame_set(int(act.frame_range[0]) + Q)
sc.render.engine = "BLENDER_EEVEE"; sc.view_settings.view_transform = "Standard"
w = bpy.data.worlds.new("C"); w.use_nodes = True; w.node_tree.nodes["Background"].inputs[0].default_value = (0.6, 0.58, 0.55, 1); sc.world = w
sol = bpy.data.lights.new("S", "SUN"); sol.energy = 2.6; so = bpy.data.objects.new("S", sol); sc.collection.objects.link(so); so.rotation_euler = (math.radians(40), 0, math.radians(-55))
bpy.ops.mesh.primitive_plane_add(size=200); ch = bpy.context.active_object; m = bpy.data.materials.new("Ch"); m.use_nodes = True
ck = m.node_tree.nodes.new("ShaderNodeTexChecker"); ck.inputs["Scale"].default_value = 100; ck.inputs["Color1"].default_value = (0.42, 0.40, 0.37, 1); ck.inputs["Color2"].default_value = (0.55, 0.53, 0.49, 1)
m.node_tree.links.new(ck.outputs["Color"], m.node_tree.nodes["Principled BSDF"].inputs["Base Color"]); ch.data.materials.append(m)
cd = bpy.data.cameras.new("Q"); cam = bpy.data.objects.new("Q", cd); sc.collection.objects.link(cam); sc.camera = cam; cd.lens = 40
PB = arm.pose.bones
VISTAS = {"trasE": ("CanelaTrasE", 160, 15), "trasD": ("CanelaTrasD", 20, 15), "dianE": ("CanelaE", 200, 12), "dianD": ("CanelaD", -20, 12), "traseira": ("Pelve", 270, 20), "frente_baixo": ("Coluna3", 90, 8)}
for n, (osso, az, el) in VISTAS.items():
    alvo = arm.matrix_world @ PB[osso].head; alvo.z = max(alvo.z, 1.5)
    d = V((-math.cos(math.radians(az)) * math.cos(math.radians(el)), -math.sin(math.radians(az)) * math.cos(math.radians(el)), math.sin(math.radians(el))))
    cam.location = alvo + d * (14 if n.startswith(("tras", "dian")) else 26); cam.rotation_euler = (alvo - cam.location).to_track_quat("-Z", "Y").to_euler()
    sc.render.resolution_x, sc.render.resolution_y = 560, 420; sc.render.filepath = os.path.join(OUT, "%s_q%03d_%s.png" % (CL, Q, n)); bpy.ops.render.render(write_still=True)
