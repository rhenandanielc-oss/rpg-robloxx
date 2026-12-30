"""blender -b review/q/adulto.blend -P build/m6_dados.py -> assado/rig.npz (ossos em repouso e vertices por osso, para animar fora do Blender)"""
import bpy, numpy as np, json, os
rg=bpy.data.objects['Escorpiao_Rig']; O=[b.name for b in rg.data.bones]; R=dict(ossos=np.array(O),pais=np.array([b.parent.name if b.parent else '' for b in rg.data.bones]),RM=np.array([np.array(b.matrix_local) for b in rg.data.bones]),cab=np.array([b.head_local[:] for b in rg.data.bones]),pon=np.array([b.tail_local[:] for b in rg.data.bones]))
V,W=[],[]
for o in bpy.data.objects:
    if o.type!='MESH': continue
    gn={g.index:g.name for g in o.vertex_groups}
    for v in o.data.vertices: g=max(v.groups,key=lambda x:x.weight); V.append(v.co[:]); W.append(O.index(gn[g.group]))
np.savez_compressed('assado/rig.npz',V=np.array(V,'f4'),W=np.array(W),**R); print(len(O),'ossos',len(V),'verts'); print({b:(R['cab'][i].round(2).tolist(),R['pon'][i].round(2).tolist()) for i,b in enumerate(O) if b[-1]!='D'})
