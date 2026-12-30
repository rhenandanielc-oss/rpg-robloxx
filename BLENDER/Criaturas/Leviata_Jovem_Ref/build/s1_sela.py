"""arreio: sela do Meshy ajustada no dorso + correias em volta do corpo, cordas e argolas. bash b.sh review/q/adulto.blend -P build/s1_sela.py -> sela/Leviata_Sela.blend"""
import bpy, bmesh, sys, os, math, numpy as np; from mathutils import Vector as V, Matrix as M; from mathutils.bvhtree import BVHTree
sc=bpy.context.scene; VV,TT,b0=[],[],0
for n in('Leviata_Jovem','Leviata_Jovem_Corpo'):
    me=bpy.data.objects[n].data; c=np.empty(len(me.vertices)*3); me.vertices.foreach_get('co',c); t=np.empty(len(me.polygons)*3,int); me.polygons.foreach_get('vertices',t); VV.append(c.reshape(-1,3)); TT.append(t.reshape(-1,3)+b0); b0+=len(c)//3
bv=BVHTree.FromPolygons(np.vstack(VV).tolist(),np.vstack(TT).tolist()); alt=lambda x,y:(lambda h:h[0].z if h[0] else None)(bv.ray_cast(V((x,y,20)),V((0,0,-1))))
E_=4.15; YC=-9.75; BASE=9.12                                                  # escala (assento p/ pessoa de 5,2), centro, altura da tabua
bpy.ops.import_scene.gltf(filepath=os.path.abspath('sela/m/modelo.glb')); s=[o for o in bpy.context.selected_objects if o.type=='MESH'][0]; s.name=s.data.name='Leviata_Sela'; s.parent=None; s.data.transform(s.matrix_world); s.matrix_world=M.Identity(4)
for o in list(bpy.data.objects):
    if o.type=='EMPTY': bpy.data.objects.remove(o)
bpy.ops.object.select_all(action='DESELECT'); s.select_set(True); bpy.context.view_layer.objects.active=s; m=s.modifiers.new('d','DECIMATE'); m.ratio=.86; bpy.ops.object.modifier_apply(modifier='d')
n=len(s.data.vertices); c=np.empty(n*3); s.data.vertices.foreach_get('co',c); c=c.reshape(-1,3); fz=np.percentile(c[(abs(c[:,1])<.3)][:,2],1); print('fundo da tabua',fz.round(3)); FR=float(sys.argv[-1]) if sys.argv[-1] in('1','-1') else 1.
p=np.stack([-FR*c[:,1]*E_,FR*c[:,0]*E_+YC,(c[:,2]-fz)*E_+BASE],1)
# abas e estribos (|x| > 1.75) descem acompanhando a encosta
ax=np.abs(p[:,0]); sg=np.sign(p[:,0]); k=np.clip((ax-1.62)/1.3,0,1)
top=lambda x,y:max((alt(x+dx,y+dy) or 0) for dx in(-.15,0,.15) for dy in(-.2,0,.2))
cai=np.array([0 if ax[i]<1.62 else top(p[i,0],p[i,1])-top(sg[i]*1.62,p[i,1]) for i in range(n)]); p[:,2]+=np.where(ax>1.62,np.minimum(cai,0)*.55*k,0)
s.data.vertices.foreach_set('co',p.ravel()); s.data.update()
fol=np.array([p[i,2]-top(p[i,0],p[i,1]) for i in range(0,n,7)]); print('folga da sela',fol.min().round(2),np.percentile(fol,5).round(2),'x',p[:,0].min().round(2),p[:,0].max().round(2),'y',p[:,1].min().round(2),p[:,1].max().round(2),'z',p[:,2].min().round(2),p[:,2].max().round(2))
uvl=s.data.uv_layers.active
# ---- pontos do atlas para couro, corda, bronze e madeira (medidos na cor)
def ler(p):
    i=bpy.data.images.load(os.path.abspath(p)); i.colorspace_settings.name='Non-Color'; w,h=i.size; q=np.empty(w*h*4,'f'); i.pixels.foreach_get(q); q=q.reshape(h,w,4)[::-1,:,:3]; bpy.data.images.remove(i); return q[::max(1,h//2048),::max(1,w//2048)]
im=ler('sela/m/T_base_color.png'); me_=ler('sela/m/T_metallic.png')[...,0]; me_=np.kron(me_,np.ones((im.shape[0]//me_.shape[0],)*2)) if me_.shape[0]<im.shape[0] else me_[::me_.shape[0]//im.shape[0],::me_.shape[0]//im.shape[0]]; H,W_=im.shape[:2]; uv=np.empty(len(uvl.data)*2); uvl.data.foreach_get('uv',uv); uv=uv.reshape(-1,3,2)
def acha(f,lado):
    """quadrado do atlas onde f (criterio) e mais uniforme"""
    g=f.astype('f4'); st=lado//2; best=(-1,0,0)
    for y in range(0,H-lado,st):
        for x in range(0,W_-lado,st):
            q=g[y:y+lado:4,x:x+lado:4].mean()
            if q>best[0]: best=(q,x,y)
    q,x,y=best; print('atlas',lado,round(float(q),2),x,y); return (x/W_,1-(y+lado)/H,(x+lado)/W_,1-y/H)
r,g_,b_=im[...,0],im[...,1],im[...,2]; lum=im.mean(2); usado=lum>.03
CO=acha((lum>.10)&(lum<.30)&(r>g_*1.12)&(me_<.3),150*H//2048); CD=acha((lum>.42)&(r>b_*1.15)&(me_<.3),110*H//2048); MT=acha((me_>.55)&usado,56*H//2048); MD=acha((lum>.28)&(lum<.48)&(r>b_*1.18)&(me_<.3),90*H//2048)
PV,PF,PU=[],[],[]
def add(vs,fs,us): b=len(PV); PV.extend(vs); PF.extend([tuple(i+b for i in f) for f in fs]); PU.extend(us)
def reg(R,u,v): u=abs((u%2)-1); v=min(max(v,0),1); return (R[0]+(R[2]-R[0])*(.06+.88*u),R[1]+(R[3]-R[1])*(.06+.88*v))
def fita(pts,nor,larg,esp=.11,R=CO,passo=1.3):
    n=len(pts); vs,us,L=[],[],0
    for i in range(n):
        P=V(pts[i]); N=V(nor[i]).normalized(); T=(V(pts[min(i+1,n-1)])-V(pts[max(i-1,0)])).normalized(); S=T.cross(N).normalized(); L+=(P-V(pts[i-1])).length if i else 0
        for u,h,w in((-1,-.6,0),(-.96,.8,.06),(-.72,1.,.2),(.72,1.,.8),(.96,.8,.94),(1,-.6,1)): vs.append(tuple(P+S*u*larg/2+N*h*esp)); us.append(reg(R,L/passo,w))
    fs=[(i*6+k,i*6+k+1,(i+1)*6+k+1,(i+1)*6+k) for i in range(n-1) for k in range(5)]; fs+=[tuple(range(6)),tuple(range((n-1)*6,n*6))[::-1]]; add(vs,fs,us)
def tubo(pts,r,R=CD,nr=6,fecha=False,passo=.55,trama=0.):
    n=len(pts); vs,us,L=[],[],0; x=None
    for i in range(n):
        P=V(pts[i]); T=(V(pts[(i+1)%n] if fecha else pts[min(i+1,n-1)])-V(pts[i-1] if fecha else pts[max(i-1,0)])).normalized(); x=(T.orthogonal() if x is None else x-T*x.dot(T)).normalized(); y=T.cross(x); L+=(P-V(pts[i-1])).length if i else 0
        for j in range(nr): e=2*math.pi*j/nr; vs.append(tuple(P+(x*math.cos(e)+y*math.sin(e))*r)); us.append(reg(R,L/passo+trama*j/nr,abs(2*j/nr-1)))
    m=n if fecha else n-1; fs=[(i*nr+j,((i+1)%n)*nr+j,((i+1)%n)*nr+(j+1)%nr,i*nr+(j+1)%nr) for i in range(m) for j in range(nr)]; add(vs,fs,us)
def toro(c0,eixo,R_,r,n=14,nr=6,mat=MT):
    z=V(eixo).normalized(); x=z.orthogonal().normalized(); y=z.cross(x); tubo([V(c0)+(x*math.cos(2*math.pi*i/n)+y*math.sin(2*math.pi*i/n))*R_ for i in range(n)],r,mat,nr,True,.4)
def placa(c0,N,T,a,b,h=.12,mat=MT):
    """chapa de bronze com 4 rebites"""
    c0,N=V(c0),V(N).normalized(); T=(V(T)-N*V(T).dot(N)).normalized(); S=N.cross(T); vs=[tuple(c0+T*u*a/2*k+S*v*b/2*k+N*z) for z,k in((-.08,1),(h*.7,1),(h,.88)) for u,v in((-1,-1),(1,-1),(1,1),(-1,1))]; fs=[(i+4*l,(i+1)%4+4*l,(i+1)%4+4*l+4,i+4*l+4) for l in(0,1) for i in range(4)]+[(8,9,10,11)]; add(vs,fs,[reg(mat,.5+.35*((q*37)%7)/7,.2+.6*((q*13)%5)/5) for q in range(12)])
    for u in(-1,1):
        for v in(-1,1): q=c0+T*u*a*.33+S*v*b*.30+N*h; r=.055; vs=[tuple(q+T*r*x_+S*r*y_+N*z_) for x_,y_,z_ in((-1,-1,0),(1,-1,0),(1,1,0),(-1,1,0))]+[tuple(q+N*.05)]; add(vs,[(0,1,4),(1,2,4),(2,3,4),(3,0,4)],[reg(mat,.9,.9)]*5)
CC=np.vstack(VV); TT_=np.vstack(TT); so=(np.abs(CC[TT_][:,:,0]).max(1)<6.75); bc=BVHTree.FromPolygons(CC.tolist(),TT_[so].tolist())
def volta(yf,a0,a1,sg,z0=4.6,n=40,of=.06,larg=.5):
    """correia esticada de um lado do corpo (sg): yf(angulo)->y ; angulo 0 = topo, 180 = barriga"""
    O,D,r=[],[],[]; an=np.radians(np.linspace(a0,a1,n))
    for a in an:
        d=V((sg*math.sin(a),0,math.cos(a))); o=V((0,yf(math.degrees(a)),z0)); R_=0
        for dy in(-larg/2,0,larg/2):
            h=bc.ray_cast(o+V((0,dy,0))+d*10,-d,10)
            if h[0] is not None: R_=max(R_,10-h[3])
        O.append(o); D.append(d); r.append(R_)
    r=np.array(r); r=np.where(r<1,np.median(r),r)
    for _ in range(16):
        q=r.copy()
        for i in range(1,n-1):
            A=r[i-1]*np.array([math.sin(an[i-1]),math.cos(an[i-1])]); B_=r[i+1]*np.array([math.sin(an[i+1]),math.cos(an[i+1])]); d=np.array([math.sin(an[i]),math.cos(an[i])]); nn=np.array([-(B_-A)[1],(B_-A)[0]]); den=nn@d
            if abs(den)>1e-6: q[i]=max(r[i],min(float(nn@A/den),r[i]+.15))
        r=q
    return [o+d*(ri+of) for o,d,ri in zip(O,D,r)],D
suv=lambda t:(lambda t:t*t*(3-2*t))(min(max(t,0),1)); npz=len(PV)
XT,ZT=1.66,BASE+.30                                                          # borda da tabua, onde ficam as argolas do Meshy
for sg in(1,-1):
    anc=[]
    for yt,yl,l in((-13.05,-14.05,.74),(-6.35,-3.75,.82)):
        P,N=volta(lambda a:yt+(yl-yt)*suv((a-18)/48),24,180,sg,larg=l); ini=V((sg*(XT-.05),yt,ZT-.12)); P=[ini]+P; N=[V((sg*.35,0,1)).normalized()]+N; fita(P,N,l,.12); m=len(P)
        placa(P[0]+V((sg*.10,0,.10)),N[0],P[1]-P[0],.70,l*1.15,.13)
        i=11; placa(P[i]+N[i]*.10,N[i],P[i+1]-P[i-1],.95,l*1.18); toro(P[i]+N[i]*.50,V((0,1,0)).cross(N[i]) if False else (0,1,0),.34,.085); anc.append((P[i]+N[i]*.62,N[i]))
        i=26; placa(P[i]+N[i]*.10,N[i],P[i+1]-P[i-1],1.15,l*1.14)
        # segunda tira mais fina, colada, para dar corpo
        fita([p+n*.13 for p,n in zip(P[2:],N[2:])],N[2:],l*.46,.07,MD if False else CO,.9)
    # 2) tira de ligacao na barriga, por baixo da nadadeira
    ps,ns=[],[]
    for y in np.linspace(-13.9,-4.0,16):
        d=V((sg*math.sin(math.radians(143)),0,math.cos(math.radians(143)))); rr=max((10-h[3]) for dy in(-.3,0,.3) for h in[bc.ray_cast(V((0,y+dy,4.6))+d*10,-d,10)] if h[0] is not None); ps.append(V((0,y,4.6))+d*(rr+.05)); ns.append(d)
    fita(ps,ns,.55,.10)
    # 3) corda entre as argolas, por cima do ombro
    A,B_=anc[0][0],anc[1][0]; ps=[]
    for i in range(19):
        t=i/18; y=A.y+(B_.y-A.y)*t; x=abs(A.x)+(abs(B_.x)-abs(A.x))*t; z=A.z+(B_.z-A.z)*t; h=max((bc.ray_cast(V((sg*(x+dx),y+dy,20)),V((0,0,-1)))[0] or V((0,0,0))).z for dx in(-.12,.12) for dy in(-.25,0,.25)); ps.append(V((sg*x,y,max(z-.9*math.sin(math.pi*t),h+.17))))
    for _ in range(2): ps=[ps[0]]+[V((ps[i].x,ps[i].y,max(ps[i].z,(ps[i-1].z+ps[i+1].z)/2-.03))) for i in range(1,len(ps)-1)]+[ps[-1]]
    tubo(ps,.15,CD,7,False,.5,.5)
    for q in(0,-1): tubo([ps[q]+V((0,(1 if q==0 else -1)*(.10+.11*j),0))+V((math.cos(j*1.05)*.0,0,0)) for j in range(5)],.21,CD,7,False,.3,.5)
    # 4) redeas de corda: da barra da frente ate as argolas de bronze na nuca
    ps=[V((sg*.66,-12.18,BASE+1.10)),V((sg*.72,-12.46,BASE+1.12)),V((sg*.86,-12.85,BASE+.86)),V((sg*1.05,-13.35,BASE+.62))]
    for i in range(12):
        t=i/11; y=-13.9-5.6*t; x=1.25+1.15*t; h=max((alt(sg*(x+dx),y+dy) or 0) for dx in(-.15,0,.15) for dy in(-.25,0,.25)); ps.append(V((sg*x,y,h+.15)))
    z_=[p.z for p in ps]
    for _ in range(3): z_=[z_[0]]+[max(z_[i],(z_[i-1]+z_[i+1])/2) for i in range(1,len(z_)-1)]+[z_[-1]]
    ps=[V((p.x,p.y,z)) for p,z in zip(ps,z_)]; tubo(ps,.115,CD,6,False,.45,.5); f=ps[-1]; placa(V((f.x,f.y-.45,(alt(f.x,f.y-.45) or f.z)+.10)),(sg*.35,0,1),(0,1,0),.85,.85,.14); toro(V((f.x,f.y-.22,f.z+.12)),(1,0,0),.27,.075)
arr=len(PV); print('correias verts',arr,'faces',len(PF))
me2=bpy.data.meshes.new('cor'); me2.from_pydata([tuple(v) for v in PV],[],PF); ul=me2.uv_layers.new(name=uvl.name)
for l in me2.loops: ul.data[l.index].uv=PU[l.vertex_index]
o2=bpy.data.objects.new('cor',me2); sc.collection.objects.link(o2); me2.materials.append(s.data.materials[0]); b_=bmesh.new(); b_.from_mesh(me2); bmesh.ops.recalc_face_normals(b_,faces=b_.faces[:]); bmesh.ops.triangulate(b_,faces=b_.faces[:]); b_.to_mesh(me2); b_.free()
# ---- pesos: sela presa no Corpo; correias e cordas seguem a pele que esta embaixo
for x in list(s.vertex_groups): s.vertex_groups.remove(x)
s.vertex_groups.new(name='Corpo').add(list(range(len(s.data.vertices))),1.,'REPLACE'); WG={}
bod=[bpy.data.objects[n] for n in('Leviata_Jovem','Leviata_Jovem_Corpo')]; import mathutils; kd=mathutils.kdtree.KDTree(len(CC)); [kd.insert(V(c_),i) for i,c_ in enumerate(CC)]; kd.balance(); n1=len(VV[0]); gn=[{g.index:g.name for g in o.vertex_groups} for o in bod]
def pw(i): o=0 if i<n1 else 1; return {gn[o][g.group]:g.weight for g in bod[o].data.vertices[i if o==0 else i-n1].groups}
for i,v in enumerate(me2.vertices):
    w={}; near=kd.find_n(v.co,6); S=0
    for c_,j,d in near:
        k=1/(d+.15)**2; S+=k
        for b,x in pw(j).items(): b='Corpo' if b[:3]=='Nad' or b=='Raiz' or b=='Mandibula' else b; w[b]=w.get(b,0)+k*x
    t=suv((abs(v.co.x)-1.55)/1.2) if v.co.y>-13.9 else 1.                     # perto da tabua fica rigido com a sela
    w={b:x/S*t for b,x in w.items()}; w['Corpo']=w.get('Corpo',0)+1-t
    for b,x in w.items():
        if x>.01: WG.setdefault(b,[]).append((i,x))
for b,l in WG.items():
    g=o2.vertex_groups.new(name=b); [g.add([i],x,'REPLACE') for i,x in l]
print('ossos das correias',{b:len(l) for b,l in WG.items()})
bpy.ops.object.select_all(action='DESELECT'); s.select_set(True); o2.select_set(True); bpy.context.view_layer.objects.active=s; bpy.ops.object.join(); s.data.polygons.foreach_set('use_smooth',np.ones(len(s.data.polygons),bool)); s.data.uv_layers.active.name='UVMap'
v=np.array([x.co[:] for x in s.data.vertices]); print('SELA tris',len(s.data.polygons),v.min(0).round(2),v.max(0).round(2)); m=(abs(v[:,0])<.6)&(abs(v[:,1]+9.3)<.6); print('assento z em y -9.9..-8.7',v[m,2].max().round(2),'por y',[(y_,v[(abs(v[:,0])<.5)&(abs(v[:,1]-y_)<.3),2].max().round(2)) for y_ in np.arange(-13,-5.9,.7).round(1)])
s.data.materials[0].name='M_Leviata_Sela_Jogo'
for o in list(bpy.data.objects):
    if o!=s: bpy.data.objects.remove(o)
bpy.ops.outliner.orphans_purge(do_recursive=True); bpy.ops.wm.save_as_mainfile(filepath=os.path.abspath('sela/Leviata_Sela.blend'),compress=True); print('PRONTO')
