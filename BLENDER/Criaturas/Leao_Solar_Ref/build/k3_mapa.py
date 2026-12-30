# dados do adulto para pintar as cores: posicao, normal, sombra entre as mechas (raios). blender -b Leao_Solar_Ref_E5_rig.blend -P build/k3_mapa.py
import bpy,numpy as np,math,os
from mathutils import Vector as V
from mathutils.bvhtree import BVHTree
o=bpy.data.objects["Leao_Solar_E4b"]; me=o.data; n=len(me.vertices); co=np.empty(n*3); me.vertices.foreach_get("co",co); co=co.reshape(-1,3); no=np.empty(n*3); me.vertices.foreach_get("normal",no); no=no.reshape(-1,3)
arv=BVHTree.FromPolygons([V(c) for c in co],[tuple(p.vertices) for p in me.polygons]); rg=np.random.default_rng(3); D=rg.normal(size=(56,3)); D/=np.linalg.norm(D,axis=1)[:,None]; ao=np.zeros(n)
for i in range(n):
    N=V(no[i]); p=V(co[i])+N*.03; t=s=0
    for d in D:
        v=V(d); k=v.dot(N)
        if k<0: v=-v; k=-k
        if k<.08: continue
        t+=k; h=arv.ray_cast(p,v,5.0)
        if h[0] is None: s+=k
        else: s+=k*min(1,(h[3]/5.0))**1.0*.6
    ao[i]=s/t
me.calc_loop_triangles(); uu=np.empty(len(me.loops)*2,np.float32); me.uv_layers["UV"].data.foreach_get("uv",uu)
np.savez_compressed("export/clipes/mapa_adulto.npz",uv=uu.reshape(-1,2)[np.array([t.loops for t in me.loop_triangles])],v=np.array([t.vertices for t in me.loop_triangles]),co=co,no=no,ao=ao); print("MAPA_OK",n,np.percentile(ao,[5,25,50,75,95]).round(2))
