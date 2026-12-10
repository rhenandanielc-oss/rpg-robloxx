"""Folha de revisao do nado: blender -b <blend> -P comportamento/render_nado.py -- <dir_saida> <altura da agua> <Clipe,...> [todos]"""
import bpy, sys, os, math
from mathutils import Vector as V
A = sys.argv[sys.argv.index("--") + 1:]; OUT = os.path.abspath(A[0]); os.makedirs(OUT, exist_ok=True); ZA = float(A[1])
sc = bpy.context.scene; arm = bpy.data.objects["Lobo_Ancestral_Rig"]; LO = bpy.data.objects["Lobo_Ancestral_LOW"]
for o in sc.objects:
    if o is not LO and o.type in ("MESH", "EMPTY"): o.hide_render = True
for pb in arm.pose.bones:
    for c in pb.constraints: c.mute = True
sc.render.engine = "BLENDER_EEVEE"; sc.eevee.taa_render_samples = 8; sc.render.resolution_x, sc.render.resolution_y = 640, 440
w = bpy.data.worlds.new("Wp"); sc.world = w; w.use_nodes = True
w.node_tree.nodes["Background"].inputs[0].default_value = (0.62, 0.70, 0.78, 1)
sol = bpy.data.objects.new("SolP", bpy.data.lights.new("SolP", "SUN")); sc.collection.objects.link(sol); sol.data.energy = 3.5; sol.rotation_euler = (math.radians(40), 0, math.radians(-35))
m = bpy.data.materials.new("Agua"); m.use_nodes = True; b = [n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED"][0]
b.inputs["Base Color"].default_value = (0.05, 0.25, 0.45, 1); b.inputs["Alpha"].default_value = 0.35; m.surface_render_method = "BLENDED"
bpy.ops.mesh.primitive_plane_add(size=40, location=(0, 0, ZA)); bpy.context.object.data.materials.append(m)
cam = bpy.data.objects.new("CamP", bpy.data.cameras.new("CamP")); sc.collection.objects.link(cam); sc.camera = cam; cam.data.lens = 38
arm.animation_data_create(); alvo = V((0, -0.5, 4.0)); VIS = {"lado": V((14, 0, 1.6)), "tresq": V((10, -10, 5))}
for nome in A[2].split(","):
    act = bpy.data.actions["Lobo_" + nome]; arm.animation_data.action = act
    if len(act.slots): arm.animation_data.action_slot = act.slots[0]
    n = int(act.frame_range[1])
    for q in range(1, n + 1, 1 if len(A) > 3 else max(1, n // 4)):
        sc.frame_set(q)
        for v, d in VIS.items():
            cam.location = alvo + d; cam.rotation_euler = (alvo - cam.location).to_track_quat("-Z", "Y").to_euler()
            sc.render.filepath = os.path.join(OUT, "%s_%s_%03d.png" % (nome, v, q)); bpy.ops.render.render(write_still=True)
print("NADO_OK")
