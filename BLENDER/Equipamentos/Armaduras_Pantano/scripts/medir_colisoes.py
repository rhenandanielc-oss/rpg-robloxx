# Colisoes entre camadas de cada peca (crocodilo/basilisco x capuz/peitoral/botas): para cada par de objetos da mesma peca,
# conta vertices de A que estao DENTRO do volume de B (raio impar) e mede a profundidade (distancia ate a superficie de B).
import bpy, bmesh, sys
from mathutils import Vector
from mathutils.bvhtree import BVHTree
alvo = sys.argv[sys.argv.index('--') + 1] if '--' in sys.argv else 'basilisco'
def dados(o):
    bm = bmesh.new(); bm.from_mesh(o.data); bm.transform(o.matrix_world); bm.verts.ensure_lookup_table()
    return bm, BVHTree.FromBMesh(bm)
def dentro(bvh, p):
    n = 0; d = Vector((0.0123, 0.0071, 1)).normalized(); q = p.copy()
    for _ in range(40):
        h = bvh.ray_cast(q, d, 20)
        if h[0] is None: break
        n += 1; q = h[0] + d * 1e-4
    return n % 2 == 1
for peca in ('capuz', 'peitoral', 'botas'):
    obs = [o for o in bpy.data.objects if o.type == 'MESH' and o.name.startswith(alvo + '_' + peca + '_E')]
    D = {o.name: dados(o) for o in obs}
    for a in obs:
        bma, _ = D[a.name]
        for b in obs:
            if a is b: continue
            bmb, bvb = D[b.name]
            fora = 0; prof = []
            for v in bma.verts[::max(1, len(bma.verts) // 1500)]:
                if dentro(bvb, v.co):
                    c = bvb.find_nearest(v.co)
                    if c[0] is not None: prof.append(c[3])
            if prof:
                prof.sort()
                print('COL %-12s %-38s dentro de %-38s n=%4d max %.3f med %.3f' % (peca, a.name.split('_E', 1)[1], b.name.split('_E', 1)[1], len(prof), prof[-1], prof[len(prof)//2]))
