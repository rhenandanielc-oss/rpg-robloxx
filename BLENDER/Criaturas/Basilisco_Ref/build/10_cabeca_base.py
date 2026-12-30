"""Base da cabeca do Basilisco para esculpir. Perfil medido em ref/cabeca_crop.png (1 px = 0,005 un); larguras inferidas (a referencia so mostra o lado).
Uso: blender -b --factory-startup --python build/10_cabeca_base.py"""
import bpy, bmesh, math, os
import numpy as np
RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__))); K = 0.005
bpy.ops.wm.read_factory_settings(use_empty=True)
P = lambda d: (np.array([a for a, _ in d], float), np.array([b for _, b in d], float))
topo = P([(50,284),(66,262),(90,238),(120,214),(155,194),(220,174),(290,154),(330,132),(420,112),(520,116),(620,132),(760,160),(900,215),(1040,275)])
boca = P([(50,296),(110,303),(150,306),(220,310),(290,318),(350,340),(420,358),(500,352),(560,372),(620,410),(700,432),(780,450),(1040,470)])
quei = P([(62,312),(85,332),(112,352),(150,378),(250,412),(350,432),(450,456),(550,490),(650,530),(760,572),(900,640),(1040,715)])
larg = P([(50,8),(66,24),(90,40),(120,54),(155,66),(220,84),(290,104),(330,124),(420,164),(520,184),(620,200),(760,206),(900,212),(1040,225)])
_X = np.linspace(40, 1070, 1031); _G = np.exp(-0.5 * (np.arange(-60, 61) / 16.0) ** 2); _G /= _G.sum()
_C = {}
def f(c, x):                                                    # perfil com cantos suavizados (o bico fica como medido)
    k = id(c)
    if k not in _C:
        y = np.interp(_X, *c); ys = np.convolve(np.pad(y, 60, mode='edge'), _G, 'valid'); m = np.clip((_X - 60) / 50, 0, 1); _C[k] = y * (1 - m) + ys * m
    return float(np.interp(x, _X, _C[k]))
def loft(nome, x0, x1, cima, baixo, k_larg, e_cima, e_baixo, nx=90, na=72):
    bm = bmesh.new(); aneis = []
    for i in range(nx + 1):
        u = i / nx; x = x0 + (x1 - x0) * u
        t, b, w = cima(x), baixo(x), f(larg, x) * k_larg
        zc = (t + b) / 2; h = max(2, (b - t) / 2); anel = []
        for j in range(na):
            a = 2 * math.pi * j / na; c, s = math.cos(a), math.sin(a)
            e = e_cima if s > 0 else e_baixo
            y = math.copysign(abs(c) ** (2 / e), c) * w; z = math.copysign(abs(s) ** (2 / e), s) * h
            anel.append(bm.verts.new((x * K, y * K, -(zc - z) * K)))
        aneis.append(anel)
    for i in range(nx):
        for j in range(na):
            bm.faces.new((aneis[i][j], aneis[i][(j + 1) % na], aneis[i + 1][(j + 1) % na], aneis[i + 1][j]))
    bm.faces.new(aneis[0][::-1]); bm.faces.new(aneis[-1]); bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    me = bpy.data.meshes.new(nome); bm.to_mesh(me); bm.free(); o = bpy.data.objects.new(nome, me); bpy.context.collection.objects.link(o); return o
cr = loft("cranio", 50, 1040, lambda x: f(topo, x), lambda x: f(boca, x), 1.0, 2.15, 4.0)
ja = loft("queixo", 62, 1040, lambda x: f(boca, x) - 4 - 130 * max(0.0, min(1.0, (x - 730) / 150)) ** 2, lambda x: f(quei, x), 0.93, 4.0, 2.4)
bpy.ops.object.select_all(action='DESELECT')
for o in (cr, ja): o.select_set(True)
bpy.context.view_layer.objects.active = cr; bpy.ops.object.join(); o = bpy.context.object; o.name = "Basilisco_Cabeca"
o.location = (-560 * K, 0, 340 * K); bpy.ops.object.transform_apply(location=True)
o.data.remesh_voxel_size = 0.0125; o.data.use_remesh_preserve_volume = True; bpy.ops.object.voxel_remesh()
bpy.ops.object.shade_smooth(); o.data.use_mirror_x = False; o.data.use_mirror_y = True; o.data.use_mirror_z = False
im = bpy.data.images.load(RAIZ + "/ref/cabeca_crop.png"); im.pack(); im.name = "REF_cabeca"
bpy.ops.wm.save_as_mainfile(filepath=RAIZ + "/Basilisco_Cabeca.blend"); print("VERTS", len(o.data.vertices))
