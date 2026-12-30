"""UV: ilhas maiores (cresce por normal media, com limite), abre por angulo e empacota tudo num atlas"""
import bpy, bmesh, math, sys, os, numpy as np, heapq
from mathutils import Vector as V
DENS={'Corpo':1.0,'Mao':1.0,'Dedo':1.05,'Quelicera':1.35,'Ferrao':1.25,'Chifre':.60,'Bola':.75,'BolaP':.75,'Quadril':.9,'Coxa':.95,'Canela':1.0,'Pe':1.05}
bx={o.name[2:]:o for o in bpy.context.scene.objects if o.name.startswith('B_')}; LIM=math.cos(math.radians(float(os.environ.get('ANG','62'))))
def ops(o): bpy.ops.object.select_all(action='DESELECT'); o.select_set(True); bpy.context.view_layer.objects.active=o
tot=0
for n,o in bx.items():
    LIM=math.cos(math.radians({'Corpo':float(os.environ.get('AC','44'))}.get(n,62))); b=bmesh.new(); b.from_mesh(o.data); b.faces.ensure_lookup_table(); L=-np.ones(len(b.faces),int); fs=sorted(b.faces,key=lambda f:-f.calc_area()); k=0
    for f0 in fs:                                                          # cresce ilha do maior para o menor, pela normal media
        if L[f0.index]>=0: continue
        L[f0.index]=k; N=f0.normal*f0.calc_area(); q=[(0,f0.index)]; H=[]; c=0
        def poe(f):
            global c
            for e in f.edges:
                for g in e.link_faces:
                    if L[g.index]<0: c+=1; heapq.heappush(H,(1-g.normal.dot(N.normalized()),c,g.index))
        poe(f0)
        while H:
            _,_,i=heapq.heappop(H); g=b.faces[i]
            if L[i]>=0 or g.normal.dot(N.normalized())<LIM: continue
            L[i]=k; N=N+g.normal*g.calc_area(); poe(g)
        k+=1
    # junta ilhas pequenas na vizinha com mais borda comum
    for _ in range(6):
        ar=np.bincount(L,weights=[f.calc_area() for f in b.faces],minlength=k); cnt=np.bincount(L,minlength=k); tt=ar.sum(); mud=0
        for i in np.argsort(ar):
            if cnt[i]==0 or (cnt[i]>5 and ar[i]>tt*.012): continue
            viz={}; Ni=V((0,0,0))
            for f in b.faces:
                if L[f.index]!=i: continue
                Ni+=f.normal*f.calc_area()
                for e in f.edges:
                    for g in e.link_faces:
                        if L[g.index]!=i: viz[L[g.index]]=viz.get(L[g.index],0)+e.calc_length()*max(.05,.6+f.normal.dot(g.normal))
            if viz: j=max(viz,key=viz.get); L[L==i]=j; cnt[j]+=cnt[i]; cnt[i]=0; mud+=1
        if not mud: break
    for e in b.edges: e.seam=bool(len(e.link_faces)<2 or L[e.link_faces[0].index]!=L[e.link_faces[-1].index])
    b.to_mesh(o.data); b.free(); tot+=len(np.unique(L)); ni=len(np.unique(L))
    ops(o); bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT'); bpy.ops.uv.unwrap(method='MINIMUM_STRETCH',iterations=30,margin=.002); bpy.ops.uv.average_islands_scale(); bpy.ops.object.mode_set(mode='OBJECT')
    uv=o.data.uv_layers.active; uv.name='UVMap'; u=np.empty(len(uv.data)*2); uv.data.foreach_get('uv',u); t=u.reshape(-1,3,2); d1,d2=t[:,1]-t[:,0],t[:,2]-t[:,0]; cr=(d1[:,0]*d2[:,1]-d1[:,1]*d2[:,0]); Li=np.unique(L,return_inverse=True)[1]; sg=np.bincount(Li,weights=cr); vi=sg[Li]<0; t[vi,:,0]*=-1; u=t.reshape(-1,2).ravel(); cr=np.where(vi,-cr,cr); au=abs(cr).sum()/2; a3=sum(p.area for p in o.data.polygons); uv.data.foreach_set('uv',(u*math.sqrt(a3/au)*DENS.get(n,1.0)*.02).ravel()); print(n,'ilhas',ni,'viradas',int((cr<0).sum()))
bpy.ops.object.select_all(action='DESELECT')
for o in bx.values(): o.select_set(True)
bpy.context.view_layer.objects.active=bx['Corpo']; bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT'); bpy.ops.uv.select_all(action='SELECT'); bpy.ops.uv.pack_islands(rotate=True,scale=True,margin_method='FRACTION',margin=.0022,shape_method='CONCAVE'); bpy.ops.object.mode_set(mode='OBJECT')
oc=0; import json; TU={}
for i,(n,o) in enumerate(bx.items()):
    k=np.empty(len(o.data.uv_layers.active.data)*2); o.data.uv_layers.active.data.foreach_get('uv',k); t=k.reshape(-1,3,2); d1,d2=t[:,1]-t[:,0],t[:,2]-t[:,0]; au=abs(d1[:,0]*d2[:,1]-d1[:,1]*d2[:,0]).sum()/2; oc+=au; a3=sum(p.area for p in o.data.polygons); print('%s %.0f'%(n,1024*math.sqrt(au/a3)),end='  '); TU[n]=t.round(5).tolist()
json.dump(TU,open('review/q/uv.json','w')); print('\nILHAS',tot,'ocupacao',round(oc,3))
bpy.ops.wm.save_as_mainfile(filepath=os.path.abspath('Escorpiao_baixa.blend'),compress=True)
