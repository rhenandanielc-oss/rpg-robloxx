# Checa se a cabeca quadrada (1,16, centro z=4,87) aparece por fora do capuz: raios saindo da superficie da cabeca.
import bpy, sys, math
from mathutils import Vector
from mathutils.bvhtree import BVHTree
dg = bpy.context.evaluated_depsgraph_get()
for cj, x0 in (('lobo', -2.4), ('urso', 2.4)):
    obs = [o for o in bpy.data.collections[cj + '_capuz'].objects]
    import bmesh
    bm = bmesh.new()
    for o in obs:
        t = bmesh.new(); t.from_mesh(o.data); t.transform(o.matrix_world); me = bpy.data.meshes.new('t'); t.to_mesh(me); bm.from_mesh(me); bpy.data.meshes.remove(me); t.free()
    tree = BVHTree.FromBMesh(bm)
    h = 0.58; c = Vector((x0, 0, 4.87)); fora = []; tot = 0
    N = 9
    for eixo in range(3):
        for sg in (-1, 1):
            for i in range(N):
                for j in range(N):
                    u = -h + 2 * h * i / (N - 1); w = -h + 2 * h * j / (N - 1)
                    p = [0, 0, 0]; p[eixo] = sg * h; o2 = [k for k in range(3) if k != eixo]; p[o2[0]] = u; p[o2[1]] = w
                    p = c + Vector(p); n = [0, 0, 0]; n[eixo] = sg; n = Vector(n)
                    if eixo == 2 and sg < 0: continue                      # embaixo = pescoco
                    rel = p - c
                    if rel.y < -0.57 and rel.z < 0.45 and abs(rel.x) < 0.45: continue   # rosto (livre de proposito)
                    tot += 1
                    # direcoes de saida: normal e diagonais para fora
                    vis = False
                    for d in (n, (n + rel.normalized()).normalized()):
                        hit = tree.ray_cast(p + d * 0.002, d, 3.0)
                        if hit[0] is None: vis = True
                    if vis: fora.append(tuple(round(x, 2) for x in rel))
    print('CHECK', cj, 'pontos', tot, 'visiveis por fora', len(fora), fora[:12])
