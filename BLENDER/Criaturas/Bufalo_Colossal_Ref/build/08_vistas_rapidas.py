"""Vistas ortograficas rapidas (Workbench, cor da textura) para diagnostico: frente, topo, lado. Com grade de 1 stud.
Uso: blender -b <arquivo.blend> -P 08_vistas_rapidas.py -- <saida_prefixo>"""
import bpy, sys, math
import os
OUT = os.path.abspath(sys.argv[sys.argv.index("--") + 1])
sc = bpy.context.scene; sc.render.engine = "BLENDER_WORKBENCH"
sc.display.shading.light = "STUDIO"; sc.display.shading.color_type = "TEXTURE"
w = bpy.data.worlds.new("C"); w.color = (0.3, 0.3, 0.3); sc.world = w
cd = bpy.data.cameras.new("Q"); cam = bpy.data.objects.new("Q", cd); sc.collection.objects.link(cam); sc.camera = cam; cd.type = "ORTHO"
# linha central (eixo Y) e linha do chao como referencia
import bmesh
me = bpy.data.meshes.new("eixo"); bm = bmesh.new()
for x0, y0, x1, y1 in ((0, -20, 0, 20), (-10, 0, 10, 0)):
    a = bm.verts.new((x0, y0, 0.02)); b = bm.verts.new((x1, y1, 0.02)); c = bm.verts.new((x1 + 0.05, y1 + 0.05, 0.02)); d = bm.verts.new((x0 + 0.05, y0 + 0.05, 0.02)); bm.faces.new((a, b, c, d))
bm.to_mesh(me); o = bpy.data.objects.new("eixo", me); sc.collection.objects.link(o)
for nome, loc, rot, esc in (("frente", (0, -60, 8), (90, 0, 0), 20), ("topo", (0, 0, 60), (0, 0, 0), 30), ("cabeca_topo", (0, -9, 60), (0, 0, 0), 14), ("cabeca_frente", (0, -60, 9), (90, 0, 0), 14)):
    cd.ortho_scale = esc; cam.location = loc; cam.rotation_euler = [math.radians(a) for a in rot]
    sc.render.resolution_x = sc.render.resolution_y = 800; sc.render.filepath = OUT + nome + ".png"; bpy.ops.render.render(write_still=True)
