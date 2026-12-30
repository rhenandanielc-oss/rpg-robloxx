"""sela (Meshy) ajustada nas costas + correias (arreio). blender -b review/q/adulto.blend -P build/s1_sela.py -> sela/Escorpiao_Sela.blend"""
import bpy, bmesh, sys, os, math, numpy as np; from mathutils import Vector as V, Matrix as M; from mathutils.bvhtree import BVHTree
sc=bpy.context.scene; corpo=bpy.data.objects['Escorpiao_Colossal']; me=corpo.data; gi={g.index:g.name for g in corpo.vertex_groups}
# so o casco do corpo (sem chifres e bolas): usa as pecas altas da baixa
with bpy.data.libraries.load(os.path.abspath('Escorpiao_baixa.blend')) as (a,b): b.objects=['A_Corpo']
ac=bpy.data.objects['A_Corpo']; co=np.empty(len(ac.data.vertices)*3); ac.data.vertices.foreach_get('co',co); co=co.reshape(-1,3); t=np.empty(len(ac.data.polygons)*3,int); ac.data.polygons.foreach_get('vertices',t); t=t.reshape(-1,3); bv=BVHTree.FromPolygons(np.vstack([co,co*(-1,1,1)]).tolist(),np.vstack([t,t[:,::-1]+len(co)]).tolist())
def alt(x,y): h=bv.ray_cast(V((x,y,20)),V((0,0,-1))); return h[0].z if h[0] else None
gx=np.linspace(-3.2,3.2,33); gy=np.linspace(-3.4,2.4,30); H=np.array([[alt(x,y) or np.nan for x in gx] for y in gy]); Hs=H.copy()
for _ in range(2):                                                          # maximo local suavizado: a manta passa por cima das placas
    P=np.pad(Hs,1,mode='edge'); Hs=np.nanmax([P[1+i:P.shape[0]-1+i,1+j:P.shape[1]-1+j] for i in(-1,0,1) for j in(-1,0,1)],0) if _==0 else np.nanmean([P[1+i:P.shape[0]-1+i,1+j:P.shape[1]-1+j] for i in(-1,0,1) for j in(-1,0,1)],0)
Hs=np.where(np.isnan(Hs),np.nanmin(Hs),Hs)
def hs(x,y):
    x=np.clip(x,-3.1,3.1); y=np.clip(y,gy[0],gy[-1]); i=np.clip(np.searchsorted(gy,y)-1,0,len(gy)-2); j=np.clip(np.searchsorted(gx,x)-1,0,len(gx)-2); fy=(y-gy[i])/(gy[i+1]-gy[i]); fx=(x-gx[j])/(gx[j+1]-gx[j]); return (Hs[i,j]*(1-fx)+Hs[i,j+1]*fx)*(1-fy)+(Hs[i+1,j]*(1-fx)+Hs[i+1,j+1]*fx)*fy
bpy.ops.import_scene.gltf(filepath=os.path.abspath('sela/m/modelo.glb')); s=[o for o in bpy.context.selected_objects if o.type=='MESH'][0]; s.name='Escorpiao_Colossal_Sela'; s.data.name=s.name; s.data.transform(s.matrix_world); s.matrix_world=M.Identity(4); s.parent=None
bpy.ops.object.select_all(action='DESELECT'); s.select_set(True); bpy.context.view_layer.objects.active=s; m=s.modifiers.new('d','DECIMATE'); m.ratio=.80; bpy.ops.object.modifier_apply(modifier='d')
n=len(s.data.vertices); c=np.empty(n*3); s.data.vertices.foreach_get('co',c); c=c.reshape(-1,3); E_=2.42; YC=-.68; p=np.stack([-c[:,1]*E_,c[:,0]*E_+YC,c[:,2]*E_],1)
# fundo da manta por faixa de |x|
ax=abs(p[:,0]); bins=np.linspace(0,2.0,11); U=[]
for a,b in zip(bins[:-1],bins[1:]):
    m=(ax>=a)&(ax<b)&(p[:,1]>-1.9 if a>1.3 else p[:,1]>-9); z=p[m,2]; U.append(np.percentile(z,3))
fundo=np.full(len(p),-.33)
# tira os estribos do Meshy (ficariam dentro do casco); entram estribos deitados na encosta
q=p.copy(); xs=np.clip(p[:,0],-1.98,1.98); cai=np.clip(fundo-.02-p[:,2],0,None); sx=np.sign(p[:,0]); xq=p[:,0]+sx*np.where(ax>1.15,cai*.75,0); q[:,0]=xq; q[:,2]=np.where(ax>1.15,np.maximum(p[:,2]-fundo,.02),p[:,2]-fundo)+hs(xq,p[:,1])+.05
apaga=(p[:,2]<-.42)&(ax>1.1)
# achata o que afundar no casco (so a manta)
d=q[:,2]-hs(q[:,0],q[:,1]); print('folga min',d.min().round(2),'abaixo',(d<0).sum())
# estribos e abas: penduram para fora da lateral
s.data.vertices.foreach_set('co',q.ravel()); s.data.update()
bm=bmesh.new(); bm.from_mesh(s.data); bm.verts.ensure_lookup_table(); bmesh.ops.delete(bm,geom=[bm.verts[k] for k in np.where(apaga)[0]],context='VERTS'); bm.to_mesh(s.data); bm.free(); print('estribos fora',apaga.sum())
# ------------------------------------------------ correias
uvl=s.data.uv_layers.active; uv=np.empty(len(uvl.data)*2); uvl.data.foreach_get('uv',uv); uv=uv.reshape(-1,2); CO_=(1490/2048,1-1150/2048,1575/2048,1-880/2048); MT=(200/2048,1-300/2048,380/2048,1-265/2048)
VS,FS,UVS=[],[],[]
def fita(pts,nor,larg,lado,esp=.07,rep=2.2):
    b=len(VS); n=len(pts); L=0
    for i,(P_,N_) in enumerate(zip(pts,nor)):
        P_,N_=V(P_),V(N_).normalized(); T_=(V(pts[min(i+1,n-1)])-V(pts[max(i-1,0)])).normalized(); S_=T_.cross(N_).normalized(); L+= (P_-V(pts[i-1])).length if i else 0
        for k,(u,h) in enumerate(((-1,0),(-1,1),(1,1),(1,0))): VS.append(tuple(P_+S_*u*larg/2+N_*h*esp)); UVS.append((L,(.05,.2,.8,.95)[k]))
    for i in range(n-1):
        for k in range(3): FS.append((b+i*4+k,b+i*4+k+1,b+(i+1)*4+k+1,b+(i+1)*4+k))
def cont(y,ths,off=.05):
    P_,N_=[],[]
    for a in ths:
        d_=V((math.sin(a),0,math.cos(a))); h=bv.ray_cast(V((0,y,3.3))+d_*9,-d_)
        if h[0] is None: continue
        P_.append(h[0]+d_*off); N_.append(d_)
    # contorno convexo por suavizacao: a correia estica por cima dos vaos
    R=[(p_-V((0,y,3.3))).length for p_ in P_]
    for _ in range(3): R=[max(R[i],(R[max(i-1,0)]+R[min(i+1,len(R)-1)])/2) for i in range(len(R))]
    return [V((0,y,3.3))+n_*r for n_,r in zip(N_,R)],N_
for y in (-.62,1.18):
    for sg in (1,-1):
        P_,N_=cont(y,[sg*math.radians(a) for a in np.linspace(33,180,17)]); fita([tuple(p_) for p_ in P_],N_,.42,sg)
for sg in (1,-1):                                                           # redeas curtas: da alca ate a argola na testa
    ps=[]; ns=[]
    for y in np.linspace(-2.75,-4.05,6): z=max(alt(sg*.52,y+dy) or 0 for dy in(-.1,0,.1)); ps.append((sg*.52,y,z+.05)); ns.append((0,-.25,1))
    fita(ps,ns,.26,sg,.05)
# argolas e fivelas de latao: toro simples; UV num ponto do metal
def toro(c0,eixo,R,r,ns=12,nr=5):
    b=len(TV); z=V(eixo).normalized(); x=z.orthogonal().normalized(); y=z.cross(x)
    for i in range(ns):
        for j in range(nr): a=2*math.pi*i/ns; e=2*math.pi*j/nr; TV.append(tuple(V(c0)+(x*math.cos(a)+y*math.sin(a))*(R+r*math.cos(e))+z*r*math.sin(e)))
    for i in range(ns):
        for j in range(nr): TF.append((b+i*nr+j,b+((i+1)%ns)*nr+j,b+((i+1)%ns)*nr+(j+1)%nr,b+i*nr+(j+1)%nr))
TV,TF=[],[]
for sg in (1,-1):
    toro((sg*.52,-4.12,(alt(sg*.52,-4.12) or 4.6)+.10),(0,-.3,1),.17,.05)
    for y in (-.62,1.18):
        P_,N_=cont(y,[sg*math.radians(62)],.13); toro(P_[0],N_[0],.24,.055)
# estribos: trapezio de bronze deitado na encosta do casco, com correia curta
def tubo(ps,r,nr=5):
    b=len(TV); n=len(ps)
    for i in range(n):
        a_=(V(ps[(i+1)%n])-V(ps[i-1])).normalized(); x=a_.orthogonal().normalized(); y=a_.cross(x)
        if i and (V(TV[b+(i-1)*nr])-V(ps[i-1])).dot(x)<0: x=-x; y=-y
        for j in range(nr): e=2*math.pi*j/nr; TV.append(tuple(V(ps[i])+(x*math.cos(e)+y*math.sin(e))*r))
    for i in range(n):
        for j in range(nr): TF.append((b+i*nr+j,b+((i+1)%n)*nr+j,b+((i+1)%n)*nr+(j+1)%nr,b+i*nr+(j+1)%nr))
for sg in (1,-1):
    AL=lambda x_,y: max((alt(sg*x_,y+k_) or 0) for k_ in(-.12,0,.12))
    def pt(s_,y,of=.11,y_=-1.95):                                           # encosta: segue o casco e, passando da borda, continua a inclinacao (nada espetado)
        a_,b_=AL(1.55,y_),AL(2.05,y_); r=b_+(b_-a_)/.5*(s_-2.05); q=AL(s_,y); return (sg*s_,y,(q if s_<2.05 else max(q,r) if q>r-.35 else r)+of)
    y0=-1.95; tubo([pt(1.90,y0-.10),pt(1.90,y0+.10),pt(2.10,y0+.25),pt(2.38,y0+.36),pt(2.44,y0+.27),pt(2.44,y0-.27),pt(2.38,y0-.36),pt(2.10,y0-.25)],.07)
    ps=[pt(x_,y0,.09) for x_ in(1.50,1.70,1.92)]; fita(ps,[(sg*.4,0,1)]*3,.26,sg,.06)
b=len(VS); me2=bpy.data.meshes.new('cor'); me2.from_pydata(VS,[],FS); ul=me2.uv_layers.new(name=uvl.name); mxL=max(u[0] for u in UVS)
for l in me2.loops: L,w=UVS[l.vertex_index]; ul.data[l.index].uv=(CO_[0]+(CO_[2]-CO_[0])*w,CO_[1]+(CO_[3]-CO_[1])*(.5+.5*math.sin(L*.7)))
co2=bpy.data.objects.new('cor',me2); sc.collection.objects.link(co2); me2.materials.append(s.data.materials[0])
me3=bpy.data.meshes.new('arg'); me3.from_pydata(TV,[],TF); ul=me3.uv_layers.new(name=uvl.name); me3.materials.append(s.data.materials[0]); im=[x for x in s.data.materials[0].node_tree.nodes if x.type=='TEX_IMAGE']; print([ (x.image.name,x.image.size[:]) for x in im])
for l in me3.loops: k=l.vertex_index; ul.data[l.index].uv=(MT[0]+(MT[2]-MT[0])*((k*.137)%1),MT[1]+(MT[3]-MT[1])*((k*.31)%1))
co3=bpy.data.objects.new('arg',me3); sc.collection.objects.link(co3)
for o in (co2,co3):
    b_=bmesh.new(); b_.from_mesh(o.data); bmesh.ops.recalc_face_normals(b_,faces=b_.faces[:]); bmesh.ops.triangulate(b_,faces=b_.faces[:]); b_.to_mesh(o.data); b_.free()
bpy.ops.object.select_all(action='DESELECT'); [o.select_set(True) for o in (s,co2,co3)]; bpy.context.view_layer.objects.active=s; bpy.ops.object.join(); s.data.polygons.foreach_set('use_smooth',np.ones(len(s.data.polygons),bool)); s.data.uv_layers.active.name='UVMap'
v=np.array([x.co[:] for x in s.data.vertices]); print('SELA tris',len(s.data.polygons),v.min(0).round(2),v.max(0).round(2)); m=(abs(v[:,0])<.5)&(abs(v[:,1]+.6)<.5); print('assento z',v[m,2].max().round(2))
bpy.data.objects.remove(ac); bpy.ops.wm.save_as_mainfile(filepath=os.path.abspath('review/q/sela_t.blend'),compress=True)
s.parent=None
for o in list(bpy.data.objects):
    if o!=s: bpy.data.objects.remove(o)
bpy.ops.outliner.orphans_purge(do_recursive=True); bpy.ops.wm.save_as_mainfile(filepath=os.path.abspath('sela/Escorpiao_Sela.blend'),compress=True); print('PRONTO')
