"""bash b.sh review/q/adulto.blend -P build/m6_dados.py -> assado/rig.npz (ossos em repouso + pele com 4 pesos, para animar fora do Blender)"""
import bpy, numpy as np, math, sys, os; sys.path.insert(0,os.path.abspath('build')); from m5_monta import _r
rg=bpy.data.objects['Leviata_Rig']; O=[b.name for b in rg.data.bones]; V,I,P=[],[],[]
for n in('Leviata_Jovem','Leviata_Jovem_Corpo'):
    o=bpy.data.objects[n]; gn={g.index:O.index(g.name) for g in o.vertex_groups}
    for v in o.data.vertices: g=sorted([(x.weight,gn[x.group]) for x in v.groups],reverse=True)[:4]; g+=[(0.,0)]*(4-len(g)); s=sum(x[0] for x in g); V.append(v.co[:]); I.append([x[1] for x in g]); P.append([x[0]/s for x in g])
np.savez_compressed('assado/rig.npz',ossos=np.array(O),pais=np.array([b.parent.name if b.parent else '' for b in rg.data.bones]),RM=np.array([np.array(b.matrix_local) for b in rg.data.bones]),cab=np.array([b.head_local[:] for b in rg.data.bones]),pon=np.array([b.tail_local[:] for b in rg.data.bones]),V=np.array(V,'f4'),WI=np.array(I,'i2'),WP=np.array(P,'f4'),eixo_palp=_r,ang_palp=48.,assento=np.array([0,-9.35,9.9]))
print(len(O),'ossos',len(V),'verts'); print({b.name:([round(x,1) for x in b.head_local],[round(x,1) for x in b.tail_local]) for b in rg.data.bones if b.name[-1]!='D'})
