"""Desvio da malha de jogo: distancia de cada vertice da LOW ate a superficie mais proxima da fonte HIGH (mede inchaco
ou perda de forma; a medida HIGH->LOW engana porque conta as camadas internas da capa do Meshy).
Uso: blender -b <low.blend> -P 24_desvio.py -- <saida.json>"""
import bpy, sys, json, numpy as np
from mathutils.bvhtree import BVHTree
OUT = sys.argv[sys.argv.index("--") + 1]
lo = bpy.data.objects["Bufalo_Colossal"]; hi = bpy.data.objects["Bufalo_HIGH_fonte"]; hm = hi.data; hm.calc_loop_triangles()
n = len(hm.vertices); V = np.empty(n * 3, np.float32); hm.vertices.foreach_get("co", V); V = V.reshape(-1, 3)
nt = len(hm.loop_triangles); T = np.empty(nt * 3, np.int32); hm.loop_triangles.foreach_get("vertices", T); T = T.reshape(-1, 3)
bvh = BVHTree.FromPolygons(V.tolist(), T.tolist())
zf = np.empty(len(lo.data.polygons), np.int32); lo.data.attributes["ZonaFace"].data.foreach_get("value", zf)
d = np.array([bvh.find_nearest(v.co)[3] for v in lo.data.vertices])
zv = np.zeros(len(lo.data.vertices), bool)
for p in lo.data.polygons:
    if zf[p.index] == 1: zv[list(p.vertices)] = True
co = np.array([tuple(v.co) for v in lo.data.vertices])
rel = {}
for nome, m in (("tudo", np.ones(len(d), bool)), ("chifres", zv), ("corpo", ~zv), ("cascos_z<1.2", (co[:, 2] < 1.2) & ~zv)):
    rel[nome] = {"media": round(float(d[m].mean()), 4), "p95": round(float(np.percentile(d[m], 95)), 4), "max": round(float(d[m].max()), 4), "n": int(m.sum())}
print("DESVIO LOW->HIGH", json.dumps(rel)); json.dump(rel, open(OUT, "w"), indent=1)
