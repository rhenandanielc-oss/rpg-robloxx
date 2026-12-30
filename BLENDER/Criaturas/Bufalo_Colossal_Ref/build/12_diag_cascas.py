"""Diagnostico: pinta cascas por criterio (vermelho = sat < LIM na regiao da cabeca) e renderiza a cabeca em 4 vistas.
Uso: blender -b E0_cascas.blend -P 12_diag_cascas.py -- <cascas.json> <lim_sat> <saida_prefixo>"""
import bpy, sys, os, json, math, numpy as np
A = sys.argv[sys.argv.index("--") + 1:]; tab = json.load(open(A[0])); LIM = float(A[1]); OUT = os.path.abspath(A[2])
ob = bpy.data.objects["Bufalo_Meshy"]; me = ob.data; n = len(me.vertices)
cs = np.empty(n, np.int32); me.attributes["Casca"].data.foreach_get("value", cs)
sel = np.array([c["sat"] < LIM and c["max"][1] < -6.0 and c["min"][2] > 5.5 for c in tab])
cor = np.where(sel[cs][:, None], np.array([1, 0.05, 0.05, 1], np.float32), np.array([0.5, 0.45, 0.4, 1], np.float32))
at = me.color_attributes.new("Diag", "FLOAT_COLOR", "POINT"); at.data.foreach_set("color", cor.ravel())
me.color_attributes.active_color = at
sc = bpy.context.scene; sc.render.engine = "BLENDER_WORKBENCH"; sc.display.shading.light = "STUDIO"; sc.display.shading.color_type = "VERTEX"
cd = bpy.data.cameras.new("Q"); cam = bpy.data.objects.new("Q", cd); sc.collection.objects.link(cam); sc.camera = cam; cd.type = "ORTHO"; cd.ortho_scale = 14
for nome, loc, rot in (("frente", (0, -60, 9), (90, 0, 0)), ("topo", (0, -9, 60), (0, 0, 0)), ("dir", (-60, -9, 9), (90, 0, -90)), ("esq", (60, -9, 9), (90, 0, 90))):
    cam.location = loc; cam.rotation_euler = [math.radians(a) for a in rot]
    sc.render.resolution_x = sc.render.resolution_y = 600; sc.render.filepath = OUT + nome + ".png"; bpy.ops.render.render(write_still=True)
print("SEL", int(sel.sum()), [c["id"] for c, s in zip(tab, sel) if s][:60])
