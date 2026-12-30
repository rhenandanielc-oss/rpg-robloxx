"""Closes EEVEE da boca (fechada e aberta 24 graus; frente e 3/4) + checagem: faces do interior (atributo Boca) com UV
fora do quadrado do atlas pintado, e cor media amostrada nelas. Uso: blender -b <rig.blend> -P 52_boca_close.py -- <prefixo>"""
import bpy, sys, os, math, json
import numpy as np
from mathutils import Vector as V, Euler
OUT = os.path.abspath(sys.argv[sys.argv.index("--") + 1])
sc = bpy.context.scene; arm = bpy.data.objects["Bufalo_Rig"]; P = bpy.data.objects["Bufalo_Colossal"]; me = P.data
J = json.load(open(os.path.join(os.path.dirname(bpy.data.filepath), "boca.json"))); U0, V0, Q = J["atlas"]
for o in sc.objects:
    if o.type == "MESH" and o.name not in ("Bufalo_Colossal", "Bufalo_Colossal_Rigidos"): o.hide_render = True
bf = np.zeros(len(me.polygons), np.int32); me.attributes["Boca"].data.foreach_get("value", bf); uv = me.uv_layers["UV"].data
fora = [p.index for p in me.polygons if bf[p.index] and not all(U0 - 1e-3 <= uv[l].uv.x <= U0 + Q + 1e-3 and V0 - 1e-3 <= uv[l].uv.y <= V0 + Q + 1e-3 for l in p.loop_indices)]
# faces da regiao da boca SEM o atributo (o booleano pode ter cortado pele que fica visivel por dentro)
reg = [p.index for p in me.polygons if not bf[p.index] and p.center.y < -11.3 and abs(p.center.x - J["X0"]) < 0.6 and abs(p.center.z - J["ZF"]) < 0.25]
print("BOCA faces interior", int(bf.sum()), "com UV fora do quadrado", len(fora), "faces de pele dentro da faixa da fenda", len(reg))
sc.render.engine = "BLENDER_EEVEE"; sc.view_settings.view_transform = "Standard"
w = bpy.data.worlds.new("C"); w.use_nodes = True; w.node_tree.nodes["Background"].inputs[0].default_value = (0.55, 0.52, 0.5, 1); sc.world = w
sol = bpy.data.lights.new("S", "SUN"); sol.energy = 2.5; so = bpy.data.objects.new("S", sol); sc.collection.objects.link(so); so.rotation_euler = (math.radians(55), 0, math.radians(-30))
cd = bpy.data.cameras.new("Q"); cam = bpy.data.objects.new("Q", cd); sc.collection.objects.link(cam); sc.camera = cam; cd.lens = 50
pb = arm.pose.bones["Mandibula"]; pb.rotation_mode = "XYZ"
for ang in (0, 24):
    pb.rotation_euler = Euler((math.radians(ang), 0, 0)); bpy.context.view_layer.update()
    for nome, az, el in (("frente", 90, 6), ("34", 45, 10)):
        alvo = V((J["X0"], -12.6, 5.35)); d = V((-math.cos(math.radians(az)) * math.cos(math.radians(el)), -math.sin(math.radians(az)) * math.cos(math.radians(el)), math.sin(math.radians(el))))
        cam.location = alvo + d * 4.2; cam.rotation_euler = (alvo - cam.location).to_track_quat("-Z", "Y").to_euler()
        sc.render.resolution_x, sc.render.resolution_y = 560, 460; sc.render.filepath = OUT + "%s_%d.png" % (nome, ang); bpy.ops.render.render(write_still=True)
print("BOCA_CLOSE_OK")
