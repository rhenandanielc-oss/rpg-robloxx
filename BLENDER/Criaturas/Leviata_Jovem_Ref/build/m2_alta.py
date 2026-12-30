"""metade E da malha do Meshy + campos por vertice (relevo em 3 escalas, cor do Meshy). bash b.sh meshy/m1.blend -P build/m2_alta.py -> Leviata_alta.blend, assado/alta.npz"""
import bpy, bmesh, sys, os, time, numpy as np
t0=time.time(); log=lambda *a:print('[%.0fs]'%(time.time()-t0),*a,flush=True)
o=bpy.data.objects['Alta']; me=o.data; n=len(me.vertices); co=np.empty(n*3); me.vertices.foreach_get('co',co); co=co.reshape(-1,3)
b=(abs(co[:,0])<2)&(co[:,1]>-12)&(co[:,1]<8); z0=co[b][:,2].min(); co[:,2]-=z0; print('barriga z',z0,'nadadeira min',co[:,2].min())
# simetria: melhor plano x
def erro(d):
    q=co[::40]; from mathutils import kdtree
    k=kdtree.KDTree(len(q)); [k.insert(v,i) for i,v in enumerate(q)]; k.balance(); r=q[::7]*(-1,1,1)+(2*d,0,0); return np.mean([k.find(v)[2] for v in r])
E={d:erro(d) for d in(-.3,-.15,-.05,0,.05,.15,.3)}; print({k:round(v,4) for k,v in E.items()})
me.vertices.foreach_set('co',co.ravel())
im=[i for i in bpy.data.images if i.name=='Image_0'][0]; W,H=im.size; px=np.empty(W*H*4,'f'); im.pixels.foreach_get(px); px=px.reshape(H,W,4)
uv=np.empty(len(me.loops)*2); me.uv_layers[0].data.foreach_get('uv',uv); uv=uv.reshape(-1,2); vi=np.empty(len(me.loops),int); me.loops.foreach_get('vertex_index',vi)
c=np.zeros((n,4),'f'); c[:,3]=1; c[vi,:3]=px[np.clip((uv[:,1]*H).astype(int),0,H-1),np.clip((uv[:,0]*W).astype(int),0,W-1),:3]
a=me.attributes.new('cm','FLOAT_COLOR','POINT'); a.data.foreach_set('color',c.ravel())
bm=bmesh.new(); bm.from_mesh(me); bmesh.ops.remove_doubles(bm,verts=bm.verts,dist=1e-4); log('unido',len(bm.verts))
bmesh.ops.bisect_plane(bm,geom=bm.verts[:]+bm.edges[:]+bm.faces[:],plane_co=(0,0,0),plane_no=(1,0,0),clear_inner=True,dist=1e-4); bmesh.ops.triangulate(bm,faces=[f for f in bm.faces if len(f.verts)>3])
# so o maior pedaco
bm.verts.ensure_lookup_table(); vis=np.zeros(len(bm.verts),bool); comp=[]
for v in bm.verts:
    if vis[v.index]: continue
    st=[v]; vis[v.index]=True; q=[]
    while st:
        u=st.pop(); q.append(u)
        for e in u.link_edges:
            w=e.other_vert(u)
            if not vis[w.index]: vis[w.index]=True; st.append(w)
    comp.append(q)
comp.sort(key=len,reverse=True); print('pecas',[(len(q),np.mean([v.co[:] for v in q],0).round(1).tolist()) for q in comp[:12]],len(comp))
for q in comp[1:]:
    if len(q)<400: bmesh.ops.delete(bm,geom=q,context='VERTS')
bm.normal_update(); bm.to_mesh(me); bm.free(); me.update(); n=len(me.vertices); co=np.empty(n*3); me.vertices.foreach_get('co',co); co=co.reshape(-1,3); no=np.empty(n*3); me.vertices.foreach_get('normal',no); no=no.reshape(-1,3); T=np.empty(len(me.polygons)*3,int); me.polygons.foreach_get('vertices',T); T=T.reshape(-1,3); log('metade',n,len(T))
ed=np.empty(len(me.edges)*2,int); me.edges.foreach_get('vertices',ed); ed=ed.reshape(-1,2); A=np.concatenate([ed[:,0],ed[:,1]]); B=np.concatenate([ed[:,1],ed[:,0]]); g=np.bincount(A,minlength=n).astype(float); borda=abs(co[:,0])<1e-3
def suav(p,k):
    for _ in range(k):
        s=np.stack([np.bincount(A,p[B,i],n) for i in range(p.shape[1])],1)/g[:,None]; p=p+(s-p)*.6; 
        if p.shape[1]==3: p[borda,0]=0
    return p
R={}; p=co.copy(); k0=0
for nm,k in(('r1',12),('r2',80),('r3',500)): p=suav(p,k-k0); k0=k; R[nm]=((co-p)*no).sum(1); log(nm,np.percentile(R[nm],[1,10,50,90,99]).round(3))
cm=np.empty(n*4,'f'); me.attributes['cm'].data.foreach_get('color',cm); cm=cm.reshape(-1,4)[:,:3]
for nm in R: a=me.attributes.new(nm,'FLOAT','POINT'); a.data.foreach_set('value',R[nm].astype('f'))
np.savez_compressed('assado/alta.npz',co=co.astype('f4'),no=no.astype('f4'),T=T,cm=cm,**{k:v.astype('f4') for k,v in R.items()})
o.name='Alta'; me.name='Alta'; bpy.ops.wm.save_as_mainfile(filepath=os.path.abspath('Leviata_alta.blend'),compress=True); log('PRONTO')
