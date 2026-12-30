"""Teste de parede interna: de pontos dentro do tronco, conta interseccoes de raios em 26 direcoes com a malha LOW.
1 interseccao = so a pele externa; >1 = ha superficie interna (cavidade) presa a pele.
Uso: blender -b <low.blend> -P 21_interno.py -- [objeto=Bufalo_Colossal]"""
import bpy, sys, itertools
from mathutils import Vector
from mathutils.bvhtree import BVHTree
A = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
o = bpy.data.objects[A[0] if A else "Bufalo_Colossal"]; me = o.data; me.calc_loop_triangles()
bvh = BVHTree.FromPolygons([v.co for v in me.vertices], [list(t.vertices) for t in me.loop_triangles])
dirs = [Vector(d).normalized() for d in itertools.product((-1, 0, 1), repeat=3) if any(d)]
for p in ((0, -3, 9), (0, 0, 9), (0, 4, 8), (0, -6, 11)):
    cont = []
    for d in dirs:
        q = Vector(p); n = 0
        for _ in range(50):
            r = bvh.ray_cast(q, d)
            if r[0] is None: break
            n += 1; q = r[0] + d * 1e-3
        cont.append(n)
    print("PONTO", p, "interseccoes por raio: min", min(cont), "max", max(cont), "media", round(sum(cont) / len(cont), 2))
