"""malha de jogo (metade E): reduz, separa em frente/corpo, UV por ilhas de direcao. bash b.sh Leviata_alta2.blend -P build/m3_baixa.py -- 12300 -> Leviata_baixa.blend"""
import bpy, bmesh, sys, os, math, time, numpy as np
t0=time.time(); log=lambda *a:print('[%.0fs]'%(time.time()-t0),*a,flush=True); TR=int(sys.argv[sys.argv.index('--')+1]) if '--' in sys.argv else 12300
hi=bpy.data.objects['Alta']; lo=hi.copy(); lo.data=hi.data.copy(); lo.name='Baixa'; bpy.context.scene.collection.objects.link(lo); me=lo.data
dt_=np.empty(len(me.vertices),'f'); me.attributes['dente'].data.foreach_get('value',dt_)
for a in('cm','r1','r2','r3','dente','ventre','vis'):
    if a in me.attributes: me.attributes.remove(me.attributes[a])
while me.uv_layers: me.uv_layers.remove(me.uv_layers[0])
me.materials.clear(); n=len(me.vertices); co=np.empty(n*3); me.vertices.foreach_get('co',co); x,y,z=co.reshape(-1,3).T
w=np.ones(n); w[y<-16]=.50; w[(y<-22)]=.42; w[(y<-22.2)&(z>3.0)&(z<7.2)&(x>.0)]=.30; w[(z>9.5)&(x<1.6)]=np.minimum(w[(z>9.5)&(x<1.6)],.6); w[(x>6)|((y>21)&(x>1.6))]=.80
w[((y+23.)**2+(z-8.25)**2<.8)&(x>2.)]=.35; w[dt_>.3]=.24
vg=lo.vertex_groups.new(name='f')
for q in np.unique(w): vg.add(np.where(w==q)[0].tolist(),float(q),'REPLACE')
for o in bpy.context.scene.objects: o.select_set(False)
bpy.context.view_layer.objects.active=lo; lo.select_set(True)
dc=lo.modifiers.new('D','DECIMATE'); dc.ratio=TR/len(me.polygons); dc.use_collapse_triangulate=True; dc.vertex_group='f'; dc.vertex_group_factor=1.; bpy.ops.object.modifier_apply(modifier='D'); me=lo.data; lo.vertex_groups.clear(); log('reduzida',len(me.polygons))
bm=bmesh.new(); bm.from_mesh(me)
for v in bm.verts:
    if v.is_boundary: v.co.x=0
    elif abs(v.co.x)<.03: v.co.x=.03
bmesh.ops.dissolve_degenerate(bm,dist=.004,edges=bm.edges[:]); bmesh.ops.triangulate(bm,faces=[f for f in bm.faces if len(f.verts)>3])
bm.normal_update(); bm.faces.ensure_lookup_table(); F=bm.faces; nf=len(F); fn=np.array([f.normal[:] for f in F]); fa=np.array([f.calc_area() for f in F]); fc=np.array([f.calc_center_median()[:] for f in F]); viz=[[g.index for e in f.edges for g in e.link_faces if g is not f] for f in F]
X,Y,Z=fc.T
# regioes: 0 cabeca/pescoco, 1 nadadeira da frente, 2 boca por dentro, 3 corpo, 4 nadadeira de tras, 5 leque
rg=np.where(Y<-14.4,0,3); rg[(X>6.05)&(Y>-15)&(Y<-3.5)]=1; rg[(X>4.75)&(Y>3)&(Y<14)]=4; rg[(Y>20.4)&(X>1.55)]=5
# boca por dentro: raio para cima/baixo bate na outra mandibula
from mathutils.bvhtree import BVHTree; from mathutils import Vector as V
bv=BVHTree.FromBMesh(bm)
for i in range(nf):
    if Y[i]<-22.2 and 3.0<Z[i]<7.3:
        d=V(fn[i]); p=V(fc[i])+d*.02
        if (Z[i]<5.7 and fn[i,2]>.15 and X[i]<3.1) or (Z[i]>5.7 and fn[i,2]<-.15 and X[i]<2.9) or (Y[i]>-24.2 and fn[i,1]<-.4 and Z[i]>4 and Z[i]<6.7 and X[i]<3.): rg[i]=2
D6=np.array([[1,0,0],[-1,0,0],[0,-1,0],[0,1,0],[0,0,1],[0,0,-1]],float); s=np.maximum(fn@D6.T,0)**1.5*np.array([1.25,.9,.8,.8,1,1]); 
s[rg==1]*=np.array([.35,.35,.5,.5,1.4,1.4]); s[rg==4]*=np.array([.35,.35,.5,.5,1.4,1.4]); s[rg==5]*=np.array([.3,.3,.3,.4,1.5,1.5]); s[rg==3]*=np.array([1.3,.5,.4,.4,1.,1.])
u=s*fa[:,None]; lab=u.argmax(1)+10*rg
for it in range(30):
    sm=u*.9
    for i in range(nf):
        for j in viz[i]:
            if rg[j]==rg[i]: sm[i,lab[j]%10]+=fa[j]*.6+.004
    sm[(fn@D6.T)<-.25]=-1; lab=sm.argmax(1)+10*rg
def comps(l):
    cp=-np.ones(nf,int); k=0; t=[]
    for i in range(nf):
        if cp[i]>=0: continue
        st=[i]; cp[i]=k; q=0
        while st:
            a=st.pop(); q+=1
            for j in viz[a]:
                if cp[j]<0 and l[j]==l[a]: cp[j]=k; st.append(j)
        t.append(q); k+=1
    return cp,np.array(t)
def junta(l,mi):
    for _ in range(8):
        cp,t=comps(l); mu=0
        for k in np.where(t<mi)[0]:
            fs=np.where(cp==k)[0]; ct={}
            for i in fs:
                for j in viz[i]:
                    if cp[j]!=k and rg[j]//3==rg[i]//3: ct[l[j]]=ct.get(l[j],0)+1
            if ct: l[fs]=max(ct,key=ct.get); mu+=1
        if not mu: break
    return l
lab=junta(lab,22)
cort=np.digitize(Y,[-24.5,-14.4,-4,6,14.5]); lab=np.where((rg==3)|(rg==0),lab+1000*cort,lab); lab=junta(lab,18); cp,t=comps(lab); log('ilhas',len(t),'menores',(t<18).sum())
for e in bm.edges: e.seam=bool(len(e.link_faces)<2 or cp[e.link_faces[0].index]!=cp[e.link_faces[1].index])
parte=np.isin(rg,(0,1,2)); lay=bm.faces.layers.int.new('frente')
for f in F: f[lay]=int(parte[f.index]); f.smooth=True
r2=bm.faces.layers.int.new('reg'); i2=bm.faces.layers.int.new('ilha')
for f in F: f[r2]=int(rg[f.index]); f[i2]=int(cp[f.index])
bm.to_mesh(me); bm.free(); me.uv_layers.new(name='UVMap')
bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT'); bpy.ops.uv.unwrap(method='ANGLE_BASED',margin=.001); bpy.ops.uv.minimize_stretch(iterations=40); bpy.ops.uv.average_islands_scale(); bpy.ops.object.mode_set(mode='OBJECT'); log('aberto')
q=np.empty(len(me.loops)*2); me.uv_layers[0].data.foreach_get('uv',q); q=q.reshape(-1,3,2); ar=.5*np.abs((q[:,1,0]-q[:,0,0])*(q[:,2,1]-q[:,0,1])-(q[:,1,1]-q[:,0,1])*(q[:,2,0]-q[:,0,0])); ks=len(t); fa=np.array([p.area for p in me.polygons]); mode=lambda v:np.bincount(v).argmax(); ri=np.array([mode(rg[cp==k]) for k in range(ks)]); yi=np.array([Y[cp==k].mean() for k in range(ks)]); zi=np.array([fn[cp==k][:,2].mean() for k in range(ks)])
IMP=np.array([1.18,1.0,.85,1.,1.,1.]); 
for k in range(ks):
    m=cp==k; f_=math.sqrt(fa[m].sum()/max(ar[m].sum(),1e-9))*IMP[ri[k]]*(1.12 if ri[k]==0 and yi[k]<-17 and zi[k]>-.5 else 1.)*(.80 if ri[k] in(0,3) and zi[k]<-.6 else 1.); c0=q[m].reshape(-1,2).mean(0); q[m]=(q[m]-c0)*f_+c0
q/=80; me.uv_layers[0].data.foreach_set('uv',q.ravel()); me.update()
# ---- olho e palpebras (E): bola na orbita, com ilha propria e mais pixels
OC=np.array([2.47,-22.99,8.24]); OR=.54; di=V((.90,-.42,.03)).normalized(); rr=V((0,0,1)).cross(di).normalized(); uu=di.cross(rr).normalized(); PX=1/80*2.6
bm=bmesh.new(); bm.from_mesh(me); uvl=bm.loops.layers.uv.active; L_={k:bm.faces.layers.int[k] for k in('frente','reg','ilha')}; il=int(cp.max())+1
def calota(R,a0,a1,b0,b1,na,nb,reg,il,ox,oy,s=PX,polo=False):
    G=[]
    for i in range(na+1):
        a=math.radians(a0+(a1-a0)*i/na); l=[]
        for j in range(nb+(0 if polo else 1)):
            b=math.radians(b0+(b1-b0)*j/nb); d=(di*math.cos(a)+(rr*math.cos(b)+uu*math.sin(b))*math.sin(a)) if polo else ((di*math.cos(a)+uu*math.sin(a))*math.cos(b)+rr*math.sin(b)); p=(a*math.cos(b),a*math.sin(b)) if polo else (b,a); l.append((bm.verts.new(V(OC)+d*R),(ox+p[0]*R*s,oy+p[1]*R*s)))
        G.append(l)
    fs=[]; n_=len(G[0])
    for i in range(na):
        for j in range(n_ if polo else n_-1):
            j1=(j+1)%n_; fs.append([G[i][j],G[i+1][j],G[i+1][j1],G[i][j1]])
    if polo: fs.insert(0,[q for q in G[0]])
    for f_ in fs:
        pts_=[q[0].co for q in f_]; nn=(pts_[1]-pts_[0]).cross(pts_[2]-pts_[0]); c_=sum(pts_,V())/len(pts_)-V(OC)
        if nn.dot(c_)<0: f_=f_[::-1]
        F_=bm.faces.new([q[0] for q in f_]); F_.smooth=True; F_[L_['frente']]=1; F_[L_['reg']]=reg; F_[L_['ilha']]=il
        for l_,q in zip(F_.loops,f_): l_[uvl].uv=q[1]
calota(OR,14,98,0,360,4,10,7,il,3.,3.,polo=True); calota(OR*1.10,17,100,-84,84,4,6,8,il+1,3.,3.4); calota(OR*1.09,-98,-30,-84,84,3,6,6,il+2,3.,3.8)
bmesh.ops.triangulate(bm,faces=[f for f in bm.faces if len(f.verts)>3]); bm.to_mesh(me); bm.free(); me.update()
# separa as duas malhas (com as normais do conjunto para nao marcar a emenda)
bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='DESELECT'); bpy.ops.object.mode_set(mode='OBJECT'); fr=np.empty(len(me.polygons),int); me.attributes['frente'].data.foreach_get('value',fr); me.polygons.foreach_set('select',fr.astype(bool)); bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.separate(type='SELECTED'); bpy.ops.object.mode_set(mode='OBJECT')
ob=[o for o in bpy.context.scene.objects if o.type=='MESH' and o.name.startswith('Baixa')]
for o in ob:
    fr=o.data.attributes['frente'].data[0].value; o.name=o.data.name='L_frente' if fr else 'L_corpo'
    for p in bpy.context.scene.objects: p.select_set(False)
    o.select_set(True); bpy.context.view_layer.objects.active=o; bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT'); bpy.ops.uv.select_all(action='SELECT'); bpy.ops.uv.pack_islands(margin=.0042,rotate=True,rotate_method='ANY',shape_method='CONCAVE',margin_method='FRACTION'); bpy.ops.object.mode_set(mode='OBJECT')
    m=o.data; bpy.ops.object.mode_set(mode='OBJECT'); q=np.empty(len(m.loops)*2); m.uv_layers[0].data.foreach_get('uv',q); q=q.reshape(-1,3,2); A=.5*np.abs((q[:,1,0]-q[:,0,0])*(q[:,2,1]-q[:,0,1])-(q[:,1,1]-q[:,0,1])*(q[:,2,0]-q[:,0,0])); S=np.array([p.area for p in m.polygons]); print(o.name,'tris',len(m.polygons),'uv usada %.2f'%A.sum(),'px/stud mediana',round(float(np.median(np.sqrt(A/np.maximum(S,1e-9))*1024)),1),'min/max uv',q.min().round(3),q.max().round(3))
bpy.data.objects.remove(hi); bpy.ops.outliner.orphans_purge(do_recursive=True); bpy.ops.wm.save_as_mainfile(filepath=os.path.abspath('Leviata_baixa.blend'),compress=True); log('PRONTO')
