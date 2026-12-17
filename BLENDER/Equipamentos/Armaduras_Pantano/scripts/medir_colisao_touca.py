# Quanto o cranio do crocodilo (E2_cabeca) entra na touca (E1_couro): pontos do cranio abaixo do topo da touca, na area da touca.
import bpy, bmesh
from mathutils.bvhtree import BVHTree
def bvh(n):
    o = bpy.data.objects[n]; bm = bmesh.new(); bm.from_mesh(o.data); bm.transform(o.matrix_world); return bm, BVHTree.FromBMesh(bm)
import sys
nome = sys.argv[sys.argv.index('--') + 1] if '--' in sys.argv else 'crocodilo_capuz_E2_cabeca'
cab, _ = bvh(nome); tou, tt = bvh('crocodilo_capuz_E1_couro')
tz = max(v.co.z for v in tou.verts if abs(v.co.y) < 0.6)
print('MED topo da touca z %.3f' % tz)
dentro = []
from mathutils import Vector
for v in cab.verts:
    # dentro da touca = raio para cima acerta a touca
    h = tt.ray_cast(v.co, Vector((0, 0, 1)))
    if h[0] is not None and h[3] < 1.5:
        dentro.append((h[3], v.co.copy()))
dentro.sort(key=lambda d: -d[0])
print('MED vertices do cranio dentro da touca: %d de %d; maior profundidade %.3f' % (len(dentro), len(cab.verts), dentro[0][0] if dentro else 0))
for d, c in dentro[:5]: print('MED  prof %.3f em y %.2f z %.2f' % (d, c.y, c.z))
