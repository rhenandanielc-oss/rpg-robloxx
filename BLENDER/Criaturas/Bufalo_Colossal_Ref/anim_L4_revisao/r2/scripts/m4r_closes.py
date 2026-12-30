"""L4 revisao: closes com camera absoluta e baixa (so leitura). Uso:
blender -b <clipes.blend> -P m4r_closes.py -- <dir> <prefixo> <clipe> <q1,q2,...> <cx,cy,cz> <ax,ay,az> [lente=35] [res=480]
q = indice 0-based no clipe (quadro do Blender = q + 1). Plano de chao xadrez de 1 stud; luz fixa."""
import bpy, sys, os, math
from mathutils import Vector as V
A = sys.argv[sys.argv.index("--") + 1:]; OUT = os.path.abspath(A[0]); PRE = A[1]; CL = A[2]; QS = [int(x) for x in A[3].split(",")]
CP = V([float(x) for x in A[4].split(",")]); AL = V([float(x) for x in A[5].split(",")]); LENTE = float(A[6]) if len(A) > 6 else 35; RES = int(A[7]) if len(A) > 7 else 480
os.makedirs(OUT, exist_ok=True); sc = bpy.context.scene; arm = bpy.data.objects["Bufalo_Rig"]; arm.animation_data_create(); act = bpy.data.actions["Bufalo_" + CL]; arm.animation_data.action = act
for o in sc.objects:
    if o.type == "MESH" and o.name not in ("Bufalo_Colossal", "Bufalo_Colossal_Rigidos"): o.hide_render = True
sc.render.engine = "BLENDER_EEVEE"; sc.view_settings.view_transform = "Standard"
w = bpy.data.worlds.new("C"); w.use_nodes = True; w.node_tree.nodes["Background"].inputs[0].default_value = (0.6, 0.58, 0.55, 1); sc.world = w
sol = bpy.data.lights.new("S", "SUN"); sol.energy = 2.6; so = bpy.data.objects.new("S", sol); sc.collection.objects.link(so); so.rotation_euler = (math.radians(40), 0, math.radians(-55))
bpy.ops.mesh.primitive_plane_add(size=200); ch = bpy.context.active_object; m = bpy.data.materials.new("Ch"); m.use_nodes = True
ck = m.node_tree.nodes.new("ShaderNodeTexChecker"); ck.inputs["Scale"].default_value = 100; ck.inputs["Color1"].default_value = (0.42, 0.40, 0.37, 1); ck.inputs["Color2"].default_value = (0.55, 0.53, 0.49, 1)
m.node_tree.links.new(ck.outputs["Color"], m.node_tree.nodes["Principled BSDF"].inputs["Base Color"]); ch.data.materials.append(m)
cd = bpy.data.cameras.new("Q"); cam = bpy.data.objects.new("Q", cd); sc.collection.objects.link(cam); sc.camera = cam; cd.lens = LENTE
cam.location = CP; cam.rotation_euler = (AL - CP).to_track_quat("-Z", "Y").to_euler()
sc.render.resolution_x, sc.render.resolution_y = int(RES * 1.5), RES
for q in QS:
    sc.frame_set(int(act.frame_range[0]) + q); sc.render.filepath = os.path.join(OUT, "%s_q%03d.png" % (PRE, q)); bpy.ops.render.render(write_still=True)
print("CLOSES_OK", PRE)
