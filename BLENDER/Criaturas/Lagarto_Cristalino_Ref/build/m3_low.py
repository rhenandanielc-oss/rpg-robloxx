"""meia ALTA (+X) com curvaturas e meia BAIXA com ilhas de UV abertas (sem empacotar). blender -b meshy/m2.blend -P build/m3_low.py -- [tris da metade]
-> Lagarto_metades.blend (A_Corpo, B_Corpo) + assado/uv0.npz"""
import bpy, bmesh, sys, os, math, time, heapq, numpy as np
A=sys.argv[sys.argv.index('--')+1:] if '--' in sys.argv else []; TRIS=int(A[0]) if A else 8700; t0=time.time(); sc=bpy.context.scene
def log(*a): print('[%.0fs]'%(time.time()-t0),*a,flush=True)
hi=bpy.data.objects['Alta']; hi.name='A_Corpo'; me=hi.data
bm=bmesh.new(); bm.from_mesh(me); bmesh.ops.bisect_plane(bm,geom=bm.verts[:]+bm.edges[:]+bm.faces[:],plane_co=(0,0,0),plane_no=(1,0,0),clear_inner=True,dist=.0008); bmesh.ops.triangulate(bm,faces=[f for f in bm.faces if len(f.verts)>3]); bm.to_mesh(me); bm.free(); me.update(); n=len(me.vertices); log('metade',n)
def arr(m,k,a,d,t='f'): v=np.empty(len(m)*d,t); m.foreach_get(a,v); return v.reshape(-1,d) if d>1 else v
co=arr(me.vertices,0,'co',3).astype(float); no=arr(me.vertices,0,'normal',3).astype(float); ed=arr(me.edges,0,'vertices',2,'i')
meio=abs(co[:,0])<1e-4
def suave(p,k):
    p=p.copy(); g=np.bincount(ed.ravel(),minlength=n).astype(float)
    for _ in range(k):
        s=np.stack([np.bincount(ed[:,0],p[ed[:,1],i],n)+np.bincount(ed[:,1],p[ed[:,0],i],n) for i in range(3)],1); q=(s+p)/(g+1)[:,None]; q[meio,0]=0; p=q
    return p
s1=suave(co,8); s2=suave(s1,60); s3=suave(s2,240); c=[((co-s)*no).sum(1) for s in (s1,s2,s3)]; [log('curv',np.percentile(x,[2,20,50,80,98]).round(4)) for x in c]
for k,x in zip(('conv1','conv2','conv3'),c): me.attributes.new(k,'FLOAT','POINT').data.foreach_set('value',x.astype('f'))
np.savez('assado/alta_curv.npz',co=co.astype('f4'),c=np.stack(c,1).astype('f4'))
# BAIXA
lo=hi.copy(); lo.data=me.copy(); lo.name='B_Corpo'; sc.collection.objects.link(lo); lm=lo.data
for a in ('conv1','conv2','conv3'): lm.attributes.remove(lm.attributes[a])
x,y,z=co.T; w=np.full(n,.9); w[(y<-8.2)]=.50; w[(y<-9)]=.42; w[z<1.0]=.62; w[(z<1.9)&(x<2.0)]=np.minimum(w[(z<1.9)&(x<2.0)],.75); w[(y>3)]=.95; w[(abs(no[:,2]+1)<.4)&(z>1.2)]=1.0; w[z<.06]=1.0
vg=lo.vertex_groups.new(name='f')
for q in np.unique(w.round(2)): vg.add(np.where(w.round(2)==q)[0].tolist(),float(q),'REPLACE')
bpy.ops.object.select_all(action='DESELECT'); lo.select_set(True); bpy.context.view_layer.objects.active=lo
d=lo.modifiers.new('D','DECIMATE'); d.ratio=TRIS/len(lm.polygons); d.use_collapse_triangulate=True; d.vertex_group='f'; d.vertex_group_factor=1.0; bpy.ops.object.modifier_apply(modifier='D'); lm=lo.data
bm=bmesh.new(); bm.from_mesh(lm)
for v in bm.verts:
    if v.is_boundary and abs(v.co.x)<.12: v.co.x=0
bmesh.ops.dissolve_degenerate(bm,dist=.003,edges=bm.edges[:]); bmesh.ops.triangulate(bm,faces=[f for f in bm.faces if len(f.verts)>3]); 
nm=[e for e in bm.edges if len(e.link_faces)>2 or (len(e.link_faces)==1 and (abs(e.verts[0].co.x)>1e-4 or abs(e.verts[1].co.x)>1e-4))]; log('baixa',len(bm.faces),'arestas ruins',len(nm))
bm.to_mesh(lm); bm.free(); lm.update(); lo.vertex_groups.clear()
while lm.uv_layers: lm.uv_layers.remove(lm.uv_layers[0])
lm.uv_layers.new(name='UVMap'); lm.materials.clear()
# ilhas por normal alisada
b=bmesh.new(); b.from_mesh(lm); b.faces.ensure_lookup_table(); F=b.faces; nf=len(F); fn=np.array([f.normal[:] for f in F]); fa=np.array([f.calc_area() for f in F]); fc=np.array([f.calc_center_median()[:] for f in F]); viz=[[g.index for e in f.edges for g in e.link_faces if g is not f] for f in F]
N=fn*fa[:,None]
for _ in range(10): N=np.array([N[i]*.5+sum((N[j] for j in viz[i]),np.zeros(3))*.5/max(1,len(viz[i])) for i in range(nf)])
Nu=N/np.linalg.norm(N,axis=1,keepdims=True); LIM=math.cos(math.radians(float(os.environ.get('ANG','58')))); L=-np.ones(nf,int); k=0
corte=np.digitize(fc[:,1],[-8.0,-1.0,2.6,7.0])
for i0 in np.argsort(-(fa*(1+4*(abs(Nu[:,2])>.8)))):                                             # cresce ilha pela normal media
    if L[i0]>=0: continue
    L[i0]=k; S=Nu[i0]*fa[i0]; H=[]
    def poe(i):
        for j in viz[i]:
            if L[j]<0 and corte[j]==corte[i0]: heapq.heappush(H,(1-Nu[j]@(S/np.linalg.norm(S)),j))
    poe(i0)
    while H:
        _,j=heapq.heappop(H)
        if L[j]>=0 or Nu[j]@(S/np.linalg.norm(S))<LIM or fn[j]@(S/np.linalg.norm(S))<-.25: continue
        L[j]=k; S=S+Nu[j]*fa[j]; poe(j)
    k+=1
for _ in range(12):                                                                              # junta as pequenas na vizinha
    ar=np.bincount(L,fa,k); ct=np.bincount(L,minlength=k); T=ar.sum(); mu=0
    for i in np.argsort(ar):
        if ct[i]==0 or (ct[i]>30 and ar[i]>T*.012): continue
        V={}
        for f in np.where(L==i)[0]:
            for e in F[f].edges:
                for g in e.link_faces:
                    if L[g.index]!=i: V[L[g.index]]=V.get(L[g.index],0)+e.calc_length()*max(.05,.6+Nu[f]@Nu[g.index])
        if V: j=max(V,key=V.get); L[L==i]=j; ct[j]+=ct[i]; ct[i]=0; mu+=1
    if not mu: break
for e in b.edges: e.seam=bool(len(e.link_faces)<2 or L[e.link_faces[0].index]!=L[e.link_faces[-1].index])
b.to_mesh(lm); b.free(); L=np.unique(L,return_inverse=True)[1]; log('ilhas',L.max()+1)
bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT'); bpy.ops.uv.unwrap(method='ANGLE_BASED',margin=.002); bpy.ops.uv.minimize_stretch(iterations=40); bpy.ops.object.mode_set(mode='OBJECT')
u=np.empty(len(lm.loops)*2); lm.uv_layers.active.data.foreach_get('uv',u); t=u.reshape(-1,3,2).copy(); a3=np.array([p.area for p in lm.polygons]); cr=lambda t:(t[:,1,0]-t[:,0,0])*(t[:,2,1]-t[:,0,1])-(t[:,1,1]-t[:,0,1])*(t[:,2,0]-t[:,0,0])
for i in range(L.max()+1):                                                                       # 1 unidade de UV = 1 stud, sem ilha virada
    m=L==i; s=cr(t[m]).sum()/2
    if s<0: t[m,:,0]*=-1; s=-s
    t[m]*=math.sqrt(a3[m].sum()/s)
c_=cr(t); log('faces viradas',int((c_<0).sum()),'esticadas',int((abs(c_)/2<a3*.35).sum())); vi=arr(lm.loops,0,'vertex_index',1,'i').reshape(-1,3); cl=arr(lm.vertices,0,'co',3)
np.savez('assado/uv0.npz',t=t,L=L,area=a3,tri=vi,co=cl,cen=cl[vi].mean(1)); bpy.ops.wm.save_as_mainfile(filepath=os.path.abspath('Lagarto_metades.blend'),compress=True); print('PRONTO')
