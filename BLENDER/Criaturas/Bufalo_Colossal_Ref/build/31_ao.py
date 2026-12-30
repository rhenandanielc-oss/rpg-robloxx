"""Assa a oclusao ambiente (AO) da fonte HIGH na UV da malha de jogo (Cycles, selecionado->ativo): as mechas da capa
existem em geometria na HIGH; a sombra entre elas define cada mecha (a referencia tem esse contraste). O 30_pelagem.py
multiplica esse mapa no albedo (normalizado pela media do pelo).
Uso: blender -b <jogo.blend> -P 31_ao.py -- <dir_tex> [amostras=64] [distancia=0.6] [extrusao=0.30]"""
import bpy, sys, os, time
import numpy as np
A = sys.argv[sys.argv.index("--") + 1:]; TEX = os.path.abspath(A[0])
AM = int(A[1]) if len(A) > 1 else 64; DIST = float(A[2]) if len(A) > 2 else 0.6; EXT = float(A[3]) if len(A) > 3 else 0.30
sc = bpy.context.scene; lo = bpy.data.objects["Bufalo_Colossal"]; hi = bpy.data.objects["Bufalo_HIGH_fonte"]
hi.hide_render = False; hi.hide_viewport = False
nt = lo.data.materials[0].node_tree; R = nt.nodes["cor"].image.size[0]
im = bpy.data.images.new("_ao", R, R, alpha=False); im.colorspace_settings.name = "Non-Color"
nd = nt.nodes.new("ShaderNodeTexImage"); nd.image = im
for x in nt.nodes: x.select = False
nd.select = True; nt.nodes.active = nd
sc.render.engine = "CYCLES"; sc.cycles.samples = AM; w = sc.world or bpy.data.worlds.new("W"); sc.world = w
w.light_settings.distance = DIST                                   # alcance do AO (stud)
bk = sc.render.bake; bk.margin = 8; bk.use_selected_to_active = True; bk.cage_extrusion = EXT; bk.max_ray_distance = 3 * EXT
for o in sc.objects: o.select_set(False)
hi.select_set(True); lo.select_set(True); bpy.context.view_layer.objects.active = lo
t = time.time(); bpy.ops.object.bake(type="AO"); print("BAKE AO", round(time.time() - t, 1), "s", flush=True)
a = np.array(im.pixels[:], np.float32).reshape(R, R, 4)[..., 0]; print("AO media", round(float(a[a > 0].mean()), 3), "p5", round(float(np.percentile(a[a > 0], 5)), 3))
im.filepath_raw = os.path.join(TEX, "Bufalo_Colossal_ao_%d.png" % R); im.file_format = "PNG"; im.save()
nt.nodes.remove(nd); bpy.data.images.remove(im)
sc.render.engine = "BLENDER_EEVEE"; hi.hide_render = True; hi.hide_viewport = True
bpy.ops.wm.save_mainfile(); print("AO_OK")
