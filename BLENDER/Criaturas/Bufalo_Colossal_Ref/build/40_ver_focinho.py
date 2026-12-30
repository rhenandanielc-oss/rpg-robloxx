"""Diagnostico do focinho (malha de jogo E3 em pecas): vistas ortograficas de lado e de frente com grade de 0,25 stud
(textura real) e perfil da linha media (x ~ 0) para localizar a linha dos labios. Uso: blender -b E3_partes.blend -P 40_ver_focinho.py -- <prefixo>"""
import bpy, sys, os, math, numpy as np
OUT = os.path.abspath(sys.argv[sys.argv.index("--") + 1])
sc = bpy.context.scene; sc.render.engine = "BLENDER_EEVEE"; sc.view_settings.view_transform = "Standard"
w = bpy.data.worlds.new("C"); w.use_nodes = True; w.node_tree.nodes["Background"].inputs[0].default_value = (0.5, 0.5, 0.5, 1); sc.world = w
for o in sc.objects:
    if o.type == "MESH": o.hide_render = o.name not in ("Bufalo_Colossal", "Bufalo_Colossal_Rigidos")
me = bpy.data.objects["Bufalo_Colossal"].data; C = np.array([tuple(v.co) for v in me.vertices]); y0 = C[:, 1].min()
fr = C[C[:, 1] < y0 + 2.5]; print("FOCINHO y0 %.2f  z %.2f..%.2f  x %.2f..%.2f" % (y0, fr[:, 2].min(), fr[:, 2].max(), fr[:, 0].min(), fr[:, 0].max()))
for yy in np.arange(y0, y0 + 2.6, 0.25):
    s = C[(np.abs(C[:, 1] - yy) < 0.13) & (np.abs(C[:, 0]) < 0.35)]
    if len(s): print("PERFIL y %.2f  z: %s" % (yy, np.round(np.sort(s[:, 2]), 2)[:: max(1, len(s) // 12)]))
cd = bpy.data.cameras.new("Q"); cam = bpy.data.objects.new("Q", cd); sc.collection.objects.link(cam); sc.camera = cam; cd.type = "ORTHO"; cd.ortho_scale = 4.0
zc = float(os.environ.get("ZC", np.median(fr[:, 2]))); yc = y0 + float(os.environ.get("DY", 1.6))
for nome, loc, rot in (("lado", (-30, yc, zc), (90, 0, -90)), ("frente", (0, y0 - 30, zc), (90, 0, 0)), ("baixo", (0, yc, -10), (180, 0, 0))):
    cam.location = loc; cam.rotation_euler = [math.radians(a) for a in rot]; sc.render.resolution_x = sc.render.resolution_y = 800
    sc.render.filepath = OUT + nome + ".png"; bpy.ops.render.render(write_still=True)
print("CENTRO_Z", zc, "Y0", y0)
