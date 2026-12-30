"""metade E da cabeca: escala, corte no meio e no pescoco, encaixe no tubo, malha leve, UV e assado das cores/relevo do Meshy.
blender -b meshy/m1.blend -P build/m2_cabeca.py -- [tris]"""
import bpy, bmesh, os, sys, math, heapq, numpy as np; sys.path.insert(0,os.path.abspath('build')); import esq as E; from mathutils import Vector as V
a=sys.argv[sys.argv.index('--')+1:]; NT=int(a[0]) if a else 4300; sc=bpy.context.scene; o=bpy.data.objects['Alta']; me=o.data
def g(m,n): c=np.empty(len(m.vertices)*3); m.vertices.foreach_get(n,c); return c.reshape(-1,3)
def ops(x): bpy.ops.object.select_all(action='DESELECT'); x.select_set(True); bpy.context.view_layer.objects.active=x
co=g(me,'co')*E.ESC+np.array([0,E.DY,E.DZ])
# encaixe do pescoco: raio por angulo no corte -> raio do tubo
q=co[abs(co[:,1]-E.CORTE)<.03]; zc=E.Z0; an=np.arctan2(abs(q[:,0]),q[:,2]-zc); rr=np.hypot(q[:,0],q[:,2]-zc); bins=np.linspace(0,math.pi,33); med=np.array([np.median(rr[abs(an-b)<.12]) for b in bins]); med=np.convolve(np.pad(med,2,'edge'),np.ones(5)/5,'valid')
def alvo(fi,u): r=E.raio(u); return 1/np.sqrt((np.sin(fi)/r)**2+(np.cos(fi)/np.where(np.cos(fi)>0,E.alt_cima(u),E.alt_baixo(u)))**2)
s=np.clip((co[:,1]+8.7)/(E.CORTE+8.7),0,1); s=s*s*(3-2*s); fi=np.arctan2(abs(co[:,0]),co[:,2]-zc); f=1+s*(alvo(fi,E.CORTE)/np.interp(fi,bins,med)-1); co[:,0]*=f; co[:,2]=zc+(co[:,2]-zc)*f; print('ajuste do pescoco',(alvo(bins,E.CORTE)/med).round(2)[::4])
me.vertices.foreach_set('co',co.ravel()); me.update()
# alta: tira o que passa do pescoco
ops(o); bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT'); bpy.ops.mesh.bisect(plane_co=(0,E.CORTE+.35,0),plane_no=(0,1,0),clear_outer=True); bpy.ops.object.mode_set(mode='OBJECT')
b=o.copy(); b.data=o.data.copy(); sc.collection.objects.link(b); b.name='Baixa'; b.data.name='Baixa'; ops(b); bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT'); bpy.ops.mesh.bisect(plane_co=(0,E.CORTE,0),plane_no=(0,1,0),clear_outer=True); bpy.ops.mesh.select_all(action='SELECT'); bpy.ops.mesh.bisect(plane_co=(0,0,0),plane_no=(1,0,0),clear_inner=True); bpy.ops.object.mode_set(mode='OBJECT')
# pesos da reducao: mais detalhe na frente (olho, boca, dentes), menos no pescoco
n0=len(b.data.polygons); m=b.modifiers.new('d','DECIMATE'); m.ratio=NT/n0; m.use_collapse_triangulate=True; ops(b); bpy.ops.object.modifier_apply(modifier='d'); print('tris',n0,'->',len(b.data.polygons))
bm=bmesh.new(); bm.from_mesh(b.data); 
for v in bm.verts:
    if v.co.x<.012 and v.is_boundary and v.co.y<E.CORTE-.01: v.co.x=0
    if v.co.y>E.CORTE-.14 and v.is_boundary and v.co.x>1e-5 or v.co.y>E.CORTE-.05: v.co.y=E.CORTE
bmesh.ops.remove_doubles(bm,verts=bm.verts,dist=.004); bmesh.ops.dissolve_degenerate(bm,edges=bm.edges,dist=.002); bmesh.ops.triangulate(bm,faces=bm.faces)
# lixo solto pequeno
vis=set(); 
for f0 in list(bm.faces):
    if not f0.is_valid or f0 in vis: continue
    st=[f0]; ig=[]; vis.add(f0)
    while st:
        f=st.pop(); ig.append(f)
        for e in f.edges:
            for h in e.link_faces:
                if h not in vis: vis.add(h); st.append(h)
    if len(ig)<12: print('solto',len(ig),ig[0].calc_center_median()[:]); [bm.faces.remove(f) for f in ig]
bmesh.ops.delete(bm,geom=[v for v in bm.verts if not v.link_faces],context='VERTS'); bm.to_mesh(b.data); print('final',len(bm.faces),'abertas fora do meio/corte',sum(1 for e in bm.edges if e.is_boundary and not all(v.co.x<1e-4 for v in e.verts) and not all(abs(v.co.y-E.CORTE)<1e-3 for v in e.verts)))
# UV por ilhas de normal parecida
LIM=math.cos(math.radians(float(os.environ.get('ANG','44')))); bm.faces.ensure_lookup_table(); bm.faces.index_update(); L=-np.ones(len(bm.faces),int); k=0
for f0 in sorted(bm.faces,key=lambda f:-f.calc_area()):
    if L[f0.index]>=0: continue
    L[f0.index]=k; N=f0.normal*f0.calc_area(); H=[]; cc=[0]
    def poe(f):
        for e in f.edges:
            for h in e.link_faces:
                if L[h.index]<0: cc[0]+=1; heapq.heappush(H,(1-h.normal.dot(N.normalized()),cc[0],h.index))
    poe(f0)
    while H:
        _,_,i=heapq.heappop(H); h=bm.faces[i]
        if L[i]>=0 or h.normal.dot(N.normalized())<LIM: continue
        L[i]=k; N=N+h.normal*h.calc_area(); poe(h)
    k+=1
for _ in range(8):
    ar=np.bincount(L,weights=[f.calc_area() for f in bm.faces],minlength=k); cnt=np.bincount(L,minlength=k); tt=ar.sum(); mud=0
    for i in np.argsort(ar):
        if cnt[i]==0 or (cnt[i]>4 and ar[i]>tt*.0012): continue
        viz={}
        for f in bm.faces:
            if L[f.index]!=i: continue
            for e in f.edges:
                for h in e.link_faces:
                    if L[h.index]!=i: viz[L[h.index]]=viz.get(L[h.index],0)+e.calc_length()*max(.05,.6+f.normal.dot(h.normal))
        if viz: j=max(viz,key=viz.get); L[L==i]=j; cnt[j]+=cnt[i]; cnt[i]=0; mud+=1
    if not mud: break
for e in bm.edges: e.seam=bool(len(e.link_faces)<2 or L[e.link_faces[0].index]!=L[e.link_faces[-1].index])
bm.to_mesh(b.data); bm.free(); print('ilhas',len(np.unique(L)))
for u in list(b.data.uv_layers)[1:]: b.data.uv_layers.remove(u)
b.data.uv_layers[0].name='UVMap'; b.data.materials.clear(); ops(b); bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT'); bpy.ops.uv.select_all(action='SELECT'); bpy.ops.uv.unwrap(method='MINIMUM_STRETCH',iterations=30,margin=.002); bpy.ops.uv.average_islands_scale(); bpy.ops.object.mode_set(mode='OBJECT')
# mais pixels na cara, menos no pescoco e dentro da boca; ilhas viradas voltam
u=np.empty(len(b.data.loops)*2); uv=b.data.uv_layers.active; uv=b.data.uv_layers.active; uv.data.foreach_get('uv',u); t=u.reshape(-1,3,2); cr=(t[:,1,0]-t[:,0,0])*(t[:,2,1]-t[:,0,1])-(t[:,1,1]-t[:,0,1])*(t[:,2,0]-t[:,0,0]); Li=np.unique(L,return_inverse=True)[1].ravel(); print('uv crua',abs(cr).sum()); sg=np.bincount(Li,weights=cr); vi=sg[Li]<0; t[vi,:,0]*=-1
ct=np.array([p.center[:] for p in b.data.polygons]); aa=np.array([p.area for p in b.data.polygons]); cy=np.bincount(Li,weights=ct[:,1]*aa)/np.bincount(Li,weights=aa); de=np.interp(cy,[-12,-9.8,-8.6,-7.6],[1.25,1.1,.85,.7]); t*=de[Li][:,None,None]; uv=b.data.uv_layers.active; uv.data.foreach_set('uv',t.ravel())
bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT'); bpy.ops.uv.select_all(action='SELECT'); bpy.ops.uv.pack_islands(rotate=True,scale=True,margin_method='FRACTION',margin=.0035,shape_method='CONCAVE'); bpy.ops.object.mode_set(mode='OBJECT'); uv=b.data.uv_layers.active; uv.data.foreach_get('uv',u); q=u.reshape(-1,2); q-=q.min(0)-.003; q/=q.max()+.003; uv.data.foreach_set('uv',q.ravel()); print('caixa uv',q.max(0)); uv=b.data.uv_layers.active; uv.data.foreach_get('uv',u); t=u.reshape(-1,3,2); cr=abs((t[:,1,0]-t[:,0,0])*(t[:,2,1]-t[:,0,1])-(t[:,1,1]-t[:,0,1])*(t[:,2,0]-t[:,0,0])).sum()/2; print('ocupa',round(float(cr),3),'px/stud em 1024:',round(676*math.sqrt(cr/aa.sum()),1),'area',round(float(aa.sum()),1))
bpy.ops.object.shade_smooth(); bpy.ops.outliner.orphans_purge(do_recursive=True); bpy.ops.wm.save_as_mainfile(filepath=os.path.abspath('assado/cabeca.blend'),compress=True); print('PRONTO',g(b.data,'co').min(0),g(b.data,'co').max(0))
# esticamento por ilha: area uv / area 3d
uv=b.data.uv_layers.active; uv.data.foreach_get('uv',u); t=u.reshape(-1,3,2); cr=abs((t[:,1,0]-t[:,0,0])*(t[:,2,1]-t[:,0,1])-(t[:,1,1]-t[:,0,1])*(t[:,2,0]-t[:,0,0]))/2; aa=np.array([p.area for p in b.data.polygons]); r=np.sqrt(cr/np.maximum(aa,1e-9))*676; print('densidade por triangulo: p1 %.0f p5 %.0f p50 %.0f p95 %.0f'%tuple(np.percentile(r,[1,5,50,95])),'tri virado',0)
