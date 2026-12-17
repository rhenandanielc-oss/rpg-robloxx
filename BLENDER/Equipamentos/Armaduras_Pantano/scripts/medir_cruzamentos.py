# Cruzamentos reais de superficie: pares de triangulos que se atravessam (BVHTree.overlap) entre camadas do conjunto vestido
# (capuz + peitoral + botas juntos). Espinhos/laminas/presas encravados de proposito (crista, osso, brilho) sao listados a parte.
import bpy, bmesh, sys
from mathutils.bvhtree import BVHTree
alvo = sys.argv[sys.argv.index('--') + 1]
obs = [o for o in bpy.data.objects if o.type == 'MESH' and o.name.startswith(alvo + '_')]
T = {}
for o in obs:
    bm = bmesh.new(); bm.from_mesh(o.data); bm.transform(o.matrix_world); T[o.name] = BVHTree.FromBMesh(bm); bm.free()
enc = ('crista', 'osso', 'brilho', 'musgo')
tot = totenc = 0
for i, a in enumerate(obs):
    for b in obs[i + 1:]:
        n = len(T[a.name].overlap(T[b.name]))
        if not n: continue
        ka = a.name[len(alvo) + 1:]; kb = b.name[len(alvo) + 1:]
        sem = lambda k: k[:-2] if k.endswith(('_E', '_D')) else k     # 17/12: sufixo de lado (_E/_D) escondia a camada
        e = any(x in sem(ka).split('_E')[-1] or x in sem(kb).split('_E')[-1] for x in enc)
        if e: totenc += n
        else: tot += n
        print('CRZ %s %-34s x %-34s %5d' % ('enc' if e else 'VIS', ka, kb, n))
print('CRZ TOTAL visiveis %d | encravados de proposito %d' % (tot, totenc))
