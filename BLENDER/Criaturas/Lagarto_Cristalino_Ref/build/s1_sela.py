"""sela do Meshy: metade boa espelhada, enrolada no dorso + 2 cilhas com fivela. blender -b review/q/adulto.blend -P build/s1_sela.py -> sela/Lagarto_Sela.blend"""
import bpy, bmesh, sys, os, math, numpy as np; from mathutils import Vector as V, Matrix as M; from mathutils.bvhtree import BVHTree
sc=bpy.context.scene; D=np.load('assado/corpo.npz'); CO,T=D['CO'],D['T']; O=[str(x) for x in D['ossos']]; tr=[O.index(x) for x in('Pelve','Coluna1','Coluna2','Peito')]; w=D['W'][:,tr].sum(1); ok=w>.5; F=T[ok[T].all(1)]; bv=BVHTree.FromPolygons(CO.tolist(),F.tolist())   # so o tronco (sem pernas)
CZ=3.7; ANG=np.radians(np.arange(0,181,4.)); GY=np.arange(-3.2,2.01,.13)
def raio(y,a): d=V((math.sin(a),0,math.cos(a))); h=bv.ray_cast(V((0,y,CZ))+d*8,-d); return h[3] and (8-h[3]) or None
RA=np.array([[raio(y,a) or np.nan for a in ANG] for y in GY]); 
for i in range(len(GY)):
    r=RA[i]; m=~np.isnan(r); RA[i]=np.interp(ANG,ANG[m],r[m])
P=np.pad(RA,1,mode='edge'); RS=np.max([P[1+i:P.shape[0]-1+i,1+j:P.shape[1]-1+j] for i in(-1,0,1) for j in(-1,0,1)],0)
for _ in range(2): P=np.pad(RS,1,mode='edge'); RS=np.mean([P[1+i:P.shape[0]-1+i,1+j:P.shape[1]-1+j] for i in(-1,0,1) for j in(-1,0,1)],0)
def sec(y): i=int(np.clip(np.searchsorted(GY,y)-1,0,len(GY)-2)); f=np.clip((y-GY[i])/(GY[i+1]-GY[i]),0,1); r=RS[i]*(1-f)+RS[i+1]*f; q=np.stack([np.sin(ANG)*r,CZ+np.cos(ANG)*r],1); s=np.r_[0,np.cumsum(np.linalg.norm(np.diff(q,axis=0),axis=1))]; return q,s
def corpo(y,s,h):
    q,S=sec(y); s=min(max(s,0),S[-1]-.05); p=np.array([np.interp(s,S,q[:,k]) for k in(0,1)]); a,b=(np.array([np.interp(x,S,q[:,k]) for k in(0,1)]) for x in(max(s-.35,0),s+.35)); t=(b-a)/np.linalg.norm(b-a); 
    if s<.35: t=np.array([1.,t[1]*s/.35]); t/=np.linalg.norm(t)
    return p+np.array([-t[1],t[0]])*h
bpy.ops.import_scene.gltf(filepath=os.path.abspath('sela/m/modelo.glb')); s=[o for o in bpy.context.selected_objects if o.type=='MESH'][0]; s.name='Lagarto_Sela'; s.data.name=s.name; s.data.transform(s.matrix_world); s.matrix_world=M.Identity(4); s.parent=None
bm=bmesh.new(); bm.from_mesh(s.data); bmesh.ops.bisect_plane(bm,geom=bm.verts[:]+bm.edges[:]+bm.faces[:],plane_co=(0,0,0),plane_no=(0,1,0),clear_outer=True); bmesh.ops.triangulate(bm,faces=bm.faces[:]); print('metade tris',len(bm.faces))
EL,EW,EH,YC=1.80,2.10,1.95,-.52; RF=np.array([(0,.175),(.3,.165),(.45,.115),(.56,.045),(.66,-.03),(.72,-.11),(.765,-.26),(.80,-.60)]); RS_=np.r_[0,np.cumsum(np.linalg.norm(np.diff(RF,axis=0),axis=1))]
def ref(u,z):                                                              # ponto -> (comprimento de arco, altura para fora) na curva de baixo da sela
    best=(9,0,0)
    for i in range(len(RF)-1):
        a,b=RF[i],RF[i+1]; d=b-a; L=np.linalg.norm(d); t=((u-a[0])*d[0]+(z-a[1])*d[1])/L/L; t=min(max(t,0 if i else -9),1 if i<len(RF)-2 else 9); p=a+d*t; q=np.array([u,z])-p; dist=np.hypot(*q); sg=np.sign(q@np.array([-d[1],d[0]])) or 1
        if dist<best[0]-1e-9: best=(dist,RS_[i]+t*L,sg*dist)
    return best[1],best[2]
for v in bm.verts:
    c=v.co.copy(); u=max(0,-c.y); s_,h=ref(u,c.z); y=c.x*EL+YC; p=corpo(y,s_*EW,max(h*EH,0)+.045+max(-h,0)*.1); v.co=V((0. if u<1e-4 else max(p[0],0),y,p[1]))
bm.verts.index_update(); g=bmesh.ops.duplicate(bm,geom=bm.verts[:]+bm.edges[:]+bm.faces[:])['geom']; dv=[x for x in g if isinstance(x,bmesh.types.BMVert)]; df=[x for x in g if isinstance(x,bmesh.types.BMFace)]
for v in dv: v.co.x*=-1
bmesh.ops.reverse_faces(bm,faces=df); c_=[v for v in bm.verts if abs(v.co.x)<1e-5]; bmesh.ops.remove_doubles(bm,verts=c_,dist=1e-3); bm.to_mesh(s.data); bm.free(); s.data.update()
# a metade boa estava em -Y do Meshy, que virou +X: confere o lado das faces
n0=np.array([p.normal.z for p in s.data.polygons]); ce=np.array([p.center[:] for p in s.data.polygons]); m=(ce[:,2]>np.percentile(ce[:,2],70)); print('normais para cima no assento',(n0[m]>0).mean().round(2))
if (n0[m]>0).mean()<.5: s.data.flip_normals(); print('virou normais')
# ------------------------------------------------ cilhas
uvl=s.data.uv_layers.active; VS,FS,UVS=[],[],[]; TV,TF=[],[]
CO_=(1490/2048,1-1150/2048,1575/2048,1-880/2048)
def fita(pts,nor,larg,esp=.07):
    b=len(VS); n=len(pts); L=0
    for i,(P_,N_) in enumerate(zip(pts,nor)):
        P_,N_=V(P_),V(N_).normalized(); T_=(V(pts[min(i+1,n-1)])-V(pts[max(i-1,0)])).normalized(); S_=T_.cross(N_).normalized(); L+=(P_-V(pts[i-1])).length if i else 0
        for k,(u,h) in enumerate(((-1,0),(-1,1),(1,1),(1,0))): VS.append(tuple(P_+S_*u*larg/2+N_*h*esp)); UVS.append((L,(.05,.2,.8,.95)[k]))
    for i in range(n-1):
        for k in range(3): FS.append((b+i*4+k,b+i*4+k+1,b+(i+1)*4+k+1,b+(i+1)*4+k))
def toro(c0,eixo,cima,R,r,ns=4,nr=5,ach=1.25):                              # fivela quadrada
    b=len(TV); z=V(eixo).normalized(); y=V(cima); y=(y-z*y.dot(z)).normalized(); x=y.cross(z)
    for i in range(ns):
        for j in range(nr): a=2*math.pi*(i+.5)/ns; e=2*math.pi*j/nr; TV.append(tuple(V(c0)+(x*math.cos(a)+y*math.sin(a)*ach)*(R*1.35+r*math.cos(e))+z*r*math.sin(e)))
    for i in range(ns):
        for j in range(nr): TF.append((b+i*nr+j,b+((i+1)%ns)*nr+j,b+((i+1)%ns)*nr+(j+1)%nr,b+i*nr+(j+1)%nr))
for y,L0 in ((-1.42,.62),(.02,.62)):
    yb=y-.15 if y<-1 else -.72
    for sg in(1,-1):
        q,S=sec(y); ps,ns=[],[]
        for k in range(19):
            f=k/18; yy=y+(yb-y)*(3*f*f-2*f**3); Sm=sec(yy)[1][-1]; s_=L0*EW+(Sm-L0*EW)*f; p=corpo(yy,s_,.05); p2=corpo(yy,s_,.25); ps.append((sg*max(p[0],0),yy,p[1])); ns.append((sg*(p2-p)[0],0,(p2-p)[1]))
        ps[-1]=(0,yb,ps[-1][2]); ns[-1]=(0,0,-1); fita(ps,ns,.40); toro(V(ps[7])+V(ns[7]).normalized()*.10,ns[7],V(ps[6])-V(ps[8]),.19,.05)
im=[x.image for x in s.data.materials[0].node_tree.nodes if x.type=='TEX_IMAGE']; ic=im[0]; px=np.empty(ic.size[0]*ic.size[1]*4,'f'); ic.pixels.foreach_get(px); px=px.reshape(ic.size[1],ic.size[0],4)
def ret(alvo,h,w):                                                         # acha no atlas um retangulo liso com a cor pedida
    k=16; q=px[::k,::k,:3]; d=np.abs(q-np.array(alvo)).sum(-1); hh,ww=h//k,w//k; I=np.pad(np.cumsum(np.cumsum(d,0),1),((1,0),(1,0))); S_=I[hh:,ww:]-I[:-hh,ww:]-I[hh:,:-ww]+I[:-hh,:-ww]; i,j=np.unravel_index(S_.argmin(),S_.shape); print('ret',alvo,i*k,j*k,S_.min()/hh/ww); return (j*k/2048,i*k/2048,(j*k+w)/2048,(i*k+h)/2048)
CO_=ret((.20,.12,.075),260,96); MT=ret((.36,.34,.33),48,64)
def junta(nome,vs,fs,uvf):
    me=bpy.data.meshes.new(nome); me.from_pydata(vs,[],fs); ul=me.uv_layers.new(name=uvl.name); me.materials.append(s.data.materials[0])
    for l in me.loops: ul.data[l.index].uv=uvf(l.vertex_index)
    o=bpy.data.objects.new(nome,me); sc.collection.objects.link(o); b_=bmesh.new(); b_.from_mesh(me); bmesh.ops.recalc_face_normals(b_,faces=b_.faces[:]) if nome=='arg' else None; bmesh.ops.triangulate(b_,faces=b_.faces[:]); b_.to_mesh(me); b_.free(); return o
o2=junta('cor',VS,FS,lambda k:(CO_[0]+(CO_[2]-CO_[0])*UVS[k][1],CO_[1]+(CO_[3]-CO_[1])*(.5+.48*math.sin(UVS[k][0]*.75)))); o3=junta('arg',TV,TF,lambda k:(MT[0]+(MT[2]-MT[0])*((k*.137)%1),MT[1]+(MT[3]-MT[1])*((k*.31)%1)))
# normais das fitas para fora
b_=bmesh.new(); b_.from_mesh(o2.data); [f.normal_flip() for f in b_.faces if (f.calc_center_median()-V((0,f.calc_center_median().y,CZ))).dot(f.normal)<-.2]; b_.to_mesh(o2.data); b_.free()
bpy.ops.object.select_all(action='DESELECT'); [o.select_set(True) for o in(s,o2,o3)]; bpy.context.view_layer.objects.active=s; bpy.ops.object.join(); s.data.polygons.foreach_set('use_smooth',np.ones(len(s.data.polygons),bool)); s.data.uv_layers.active.name='UVMap'
# pesos: so tronco, conforme o y (acompanha as costas)
v=np.array([x.co[:] for x in s.data.vertices]); do=(CO[:,2]>4.4)&(abs(CO[:,0])<2)&(CO[:,1]>-3.5)&(CO[:,1]<2.2)&ok; ys=np.linspace(-3.2,2,27); TW=np.array([(lambda q:q.mean(0)/q.mean(0).sum())(D['W'][do&(abs(CO[:,1]-y)<.35)][:,tr]) for y in ys]); print('pesos por y',dict(zip(ys[::5].round(1),TW[::5].round(2).tolist())))
s.vertex_groups.clear(); G=[s.vertex_groups.new(name=O[i]) for i in tr]; wq=np.array([np.interp(v[:,1],ys,TW[:,k]) for k in range(4)]).T; wq[wq<.02]=0; wq/=wq.sum(1,keepdims=True); wq=wq.round(3)
for k in range(4):
    for q in np.unique(wq[:,k]):
        if q>0: G[k].add(np.where(wq[:,k]==q)[0].tolist(),float(q),'REPLACE')
print('SELA tris',len(s.data.polygons),v.min(0).round(2),v.max(0).round(2)); m=(abs(v[:,0])<.5)&(abs(v[:,1]+.5)<.35); print('assento z',v[m,2].max().round(2))
rg=bpy.data.objects['Lagarto_Rig']; s.parent=rg; m=s.modifiers.new('Rig','ARMATURE'); m.object=rg; bpy.ops.wm.save_as_mainfile(filepath=os.path.abspath('review/q/sela_t.blend'),compress=True); s.parent=None; s.modifiers.clear()
for o in list(bpy.data.objects):
    if o!=s: bpy.data.objects.remove(o)
bpy.ops.outliner.orphans_purge(do_recursive=True); bpy.ops.wm.save_as_mainfile(filepath=os.path.abspath('sela/Lagarto_Sela.blend'),compress=True); print('PRONTO')
