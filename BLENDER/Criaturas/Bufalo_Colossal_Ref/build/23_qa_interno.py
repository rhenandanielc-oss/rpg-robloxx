"""QA: faces internas (nenhum de 42 raios a partir da face escapa) e ilhas da malha de jogo; grava atributo 'Interna'
por face e mostra a caixa das faces internas. Uso: blender -b <low.blend> -P 23_qa_interno.py -- [objeto]"""
import bpy, sys, math, bmesh, numpy as np
from mathutils import Vector
from mathutils.bvhtree import BVHTree
A = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
o = bpy.data.objects[A[0] if A else "Bufalo_Colossal"]; me = o.data
bvh = BVHTree.FromPolygons([v.co for v in me.vertices], [list(p.vertices) for p in me.polygons])
dirs = []
for i in range(42):
    z = 1 - 2 * (i + 0.5) / 42; r = math.sqrt(max(0.0, 1 - z * z)); t = math.pi * (3 - math.sqrt(5)) * i; dirs.append(Vector((r * math.cos(t), r * math.sin(t), z)))
inter = np.zeros(len(me.polygons), bool); area = np.array([p.area for p in me.polygons])
for p in me.polygons:
    q = p.center + p.normal * 0.01
    if all(bvh.ray_cast(q, d, 80)[0] is not None for d in dirs): inter[p.index] = True
print("FACES internas", int(inter.sum()), "de", len(inter), "area interna %.1f de %.1f" % (area[inter].sum(), area.sum()))
if inter.any():
    c = np.array([tuple(me.polygons[i].center) for i in np.nonzero(inter)[0]]); print("CAIXA internas", c.min(0).round(2), c.max(0).round(2))
bm = bmesh.new(); bm.from_mesh(me); bm.verts.ensure_lookup_table(); vis = set(); ilhas = []
for v in bm.verts:
    if v in vis: continue
    pilha = [v]; vis.add(v); n = 0
    while pilha:
        x = pilha.pop(); n += 1
        for e in x.link_edges:
            y = e.other_vert(x)
            if y not in vis: vis.add(y); pilha.append(y)
    ilhas.append(n)
print("ILHAS", len(ilhas), sorted(ilhas, reverse=True)[:8], "bordas abertas", sum(1 for e in bm.edges if e.is_boundary), "nao-manifold", sum(1 for e in bm.edges if not e.is_manifold))
at = me.attributes.get("Interna") or me.attributes.new("Interna", "BOOLEAN", "FACE"); at.data.foreach_set("value", inter)
bpy.ops.wm.save_mainfile()
