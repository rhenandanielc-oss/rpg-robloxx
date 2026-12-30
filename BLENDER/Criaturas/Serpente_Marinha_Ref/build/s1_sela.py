"""sela do Meshy moldada no corpo + arreio (coleira, correias, cordas, argolas). blender -b --factory-startup -P build/s1_sela.py -> sela/Serpente_Sela.blend"""
import bpy, bmesh, sys, os, math, numpy as np; sys.path.insert(0,os.path.abspath('build')); import esq as E, monta as MM; from mathutils import Matrix as M
[bpy.data.objects.remove(o) for o in list(bpy.data.objects)]; bpy.ops.import_scene.gltf(filepath=os.path.abspath('sela/m/modelo.glb')); s=[o for o in bpy.context.selected_objects if o.type=='MESH'][0]; s.data.transform(s.matrix_world); s.parent=None; s.matrix_world=M.Identity(4); bm=bmesh.new(); bm.from_mesh(s.data); bmesh.ops.triangulate(bm,faces=bm.faces); bm.to_mesh(s.data); bm.free(); s.select_set(True); bpy.context.view_layer.objects.active=s; md=s.modifiers.new('d','DECIMATE'); md.ratio=.90; bpy.ops.object.modifier_apply(modifier='d'); me=s.data
n=len(me.vertices); c=np.empty(n*3); me.vertices.foreach_get('co',c); c=c.reshape(-1,3); t=np.empty(len(me.polygons)*3,int); me.polygons.foreach_get('vertices',t); t=t.reshape(-1,3); uv=np.empty(len(me.loops)*2); me.uv_layers.active.data.foreach_get('uv',uv); uv=uv.reshape(-1,3,2)
S=2.30; YC=.80; p=np.stack([-c[:,1],c[:,0]*S+YC,c[:,2]],1); ZC=-.36; th=np.arctan2(p[:,0],p[:,2]-ZC); ro=np.hypot(p[:,0],p[:,2]-ZC)
# avesso da manta: menor distancia ao centro por faixa de comprimento e angulo
gy=np.linspace(p[:,1].min(),p[:,1].max(),15); ga=np.radians(np.linspace(-100,100,21)); G=np.full((15,21),np.nan)
for i,y in enumerate(gy):
    for j,a in enumerate(ga):
        m=(abs(p[:,1]-y)<.26)&(abs(th-a)<math.radians(9)); G[i,j]=ro[m].min() if m.any() else np.nan
for i in range(15): k=~np.isnan(G[i]); G[i]=np.interp(ga,ga[k],G[i][k]) if k.any() else .45
P_=np.pad(G,1,mode='edge'); G=np.minimum(G,sum(P_[1+i:P_.shape[0]-1+i,1+j:P_.shape[1]-1+j] for i in(-1,0,1) for j in(-1,0,1))/9)
def gi(y,a):
    i=np.clip(np.searchsorted(gy,y)-1,0,13); j=np.clip(np.searchsorted(ga,a)-1,0,19); fy=np.clip((y-gy[i])/(gy[i+1]-gy[i]),0,1); fa=np.clip((a-ga[j])/(ga[j+1]-ga[j]),0,1); return (G[i,j]*(1-fa)+G[i,j+1]*fa)*(1-fy)+(G[i+1,j]*(1-fa)+G[i+1,j+1]*fa)*fy
ri=gi(p[:,1],th); esp=np.maximum(ro-ri,0)*S; u=p[:,1]; f=.92*S*.47/1.62; tn=th*f
def pele_(u,a,h):
    """ponto no corpo: angulo a a partir do dorso, h acima da pele"""
    r=E.raio(u); hz=np.where(np.cos(a)>0,E.alt_cima(u),E.alt_baixo(u)); q=np.stack([r*np.sin(a),hz*np.cos(a)],-1); nn=np.stack([np.sin(a)/r,np.cos(a)/hz],-1); nn/=np.linalg.norm(nn,axis=-1,keepdims=True); q=q+nn*np.asarray(h)[...,None]; return np.stack([q[...,0],np.broadcast_to(u,q[...,0].shape),E.Z0+q[...,1]],-1)
# em cima (assento, alcas, rolo) a peca fica reta; embaixo acompanha a curva do corpo
A=pele_(u,tn,esp+.035); topo=E.Z0+E.alt_cima(u)+.035; B=np.stack([p[:,0]*S,u,topo+(p[:,2]-ZC-gi(u,0*th))*S],-1); k=MM.su((esp-.12)/.35)*(1-MM.su((abs(p[:,0])*S-1.0)/.7)); Q=A*(1-k[:,None])+B*k[:,None]
print('sela caixa',Q.min(0).round(2),Q.max(0).round(2),'assento z',np.percentile(Q[(abs(Q[:,0])<.3)&(abs(u-.5)<.3),2],95).round(2))
VS=[Q]; FS=[t]; US=[uv]; nv=n
X0,Y0,W=236,1560,440
def uvp(f_,v0,v1,v): return ((X0+f_*W)/2048,1-(Y0+v0+(v1-v0)*v)/2048)
def fita(pts,nor,larg,esp=.06,rep=1.0):
    """correia chata: pts (n,3), nor (n,3)"""
    global nv
    m=len(pts); T=np.gradient(pts,axis=0); T/=np.linalg.norm(T,axis=1,keepdims=True); S_=np.cross(T,nor); S_/=np.linalg.norm(S_,axis=1,keepdims=True); V=np.concatenate([pts-S_*larg/2-nor*.03,pts-S_*larg/2+nor*esp,pts+S_*larg/2+nor*esp,pts+S_*larg/2-nor*.03]); F=[];U=[]; vv=(.0,.08,.92,1.)
    for i in range(m-1):
        a0,a1=(i%2)/2.,(i%2)/2.+.5
        for k in range(3): q=[(k*m+i,a0,vv[k]),(k*m+i+1,a1,vv[k]),((k+1)*m+i+1,a1,vv[k+1]),((k+1)*m+i,a0,vv[k+1])]; [ (F.append([x[0]+nv for x in tr]),U.append([uvp(x[1],3,107,x[2]) for x in tr])) for tr in ((q[0],q[1],q[2]),(q[0],q[2],q[3]))]
    V,F,U=np.array(V),np.array(F),np.array(U); g=np.cross(V[F[:,1]-nv]-V[F[:,0]-nv],V[F[:,2]-nv]-V[F[:,0]-nv]); no=np.concatenate([nor]*4)[F[:,0]-nv]; si=np.concatenate([-S_,-S_,S_,S_])[F-nv].mean(1); inv=((g*(no+si*.8)).sum(1)<0); F[inv]=F[inv][:,::-1]; U[inv]=U[inv][:,::-1]; VS.append(V); FS.append(F); US.append(U); nv+=len(V)
def tubo(pts,r,v0,v1,fecha=False,lados=5,vira=None):
    global nv
    m=len(pts); T=np.gradient(pts,axis=0) if not fecha else np.roll(pts,-1,0)-np.roll(pts,1,0); T/=np.linalg.norm(T,axis=1,keepdims=True); up=np.array(vira if vira is not None else [0,1.,0]); a=np.cross(T,up); a/=np.linalg.norm(a,axis=1,keepdims=True)+1e-9; b=np.cross(T,a); V=np.concatenate([[pts[i]+r*(a[i]*math.cos(2*math.pi*k/lados)+b[i]*math.sin(2*math.pi*k/lados)) for k in range(lados)] for i in range(m)]); F=[];U=[]
    for i in range(m if fecha else m-1):
        j=(i+1)%m; a0,a1=(i%2)/2.,(i%2)/2.+.5
        for k in range(lados): k2=(k+1)%lados; q=[(i*lados+k,a0,k/lados),(j*lados+k,a1,k/lados),(j*lados+k2,a1,(k+1)/lados),(i*lados+k2,a0,(k+1)/lados)]; [ (F.append([x[0] for x in tr]),U.append([uvp(x[1],v0,v1,x[2]) for x in tr])) for tr in ((q[0],q[1],q[2]),(q[0],q[2],q[3]))]
    V,F,U=np.array(V),np.array(F),np.array(U); ce=np.repeat(pts,lados,0); g=np.cross(V[F[:,1]]-V[F[:,0]],V[F[:,2]]-V[F[:,0]])
    if ((V[F].mean(1)-ce[F].mean(1))*g).sum()<0: F=F[:,::-1]; U=U[:,::-1]
    VS.append(V); FS.append(F+nv); US.append(U); nv+=len(V)
def anel(u0,a0,a1,m): a=np.radians(np.linspace(a0,a1,m)); P=pele_(np.full(m,u0),a,np.full(m,.02)); N=P-pele_(np.full(m,u0),a,np.full(m,-.1)); return P,N/np.linalg.norm(N,axis=1,keepdims=True)
def corda(u0,h=.07): a=np.radians(np.arange(0,360,15)); tubo(pele_(np.full(24,u0),np.where(a>np.pi,a-2*np.pi,a),np.full(24,h)),.095,122,192,True)
# duas barrigueiras
for u0 in (-.75,1.55): P,N=anel(u0,38,322,23); fita(P,N,.44)
# coleira na base do pescoco com corda dos dois lados
UC=-3.06; a=np.radians(np.linspace(0,360,25)); P=pele_(np.full(25,UC),np.where(a>np.pi,a-2*np.pi,a),np.full(25,.02)); N=P-pele_(np.full(25,UC),np.where(a>np.pi,a-2*np.pi,a),np.full(25,-.1)); fita(P,N/np.linalg.norm(N,axis=1,keepdims=True),.46); corda(UC-.29,.06); corda(UC+.29,.06)
def toro(c0,nor,R,r):
    x=np.cross(nor,[.1,1,.2]); x/=np.linalg.norm(x); y=np.cross(nor,x); q=np.arange(12)*2*np.pi/12; tubo(np.array([c0+R*(x*math.cos(a)+y*math.sin(a)) for a in q]),r,286,346,True,5,nor)
for sg in (1,-1):
    for (ua,aa,ub,ab) in ((UC+.2,62,-.95,50),(UC+.2,118,-.75,104)):
        k=np.linspace(0,1,8); uu=ua+(ub-ua)*k; an=sg*np.radians(aa+(ab-aa)*k); P=pele_(uu,an,np.full(8,.03)); N=P-pele_(uu,an,np.full(8,-.1)); fita(P,N/np.linalg.norm(N,axis=1,keepdims=True),.26,.05)
        P1=pele_(np.array([ua-.2]),np.array([sg*np.radians(aa)]),np.array([.12]))[0]; N1=P1-pele_(np.array([ua-.2]),np.array([sg*np.radians(aa)]),np.array([-.1]))[0]; toro(P1,N1/np.linalg.norm(N1),.17,.045)
V=np.concatenate(VS); F=np.concatenate(FS); U=np.concatenate(US)
o=bpy.data.meshes.new('Serpente_Sela'); o.from_pydata(V.tolist(),[],F.tolist()); l=o.uv_layers.new(name='UVMap'); l.data.foreach_set('uv',U.reshape(-1).astype('f4')); o.polygons.foreach_set('use_smooth',np.ones(len(F),bool)); o.update(); x=bpy.data.objects.new('Serpente_Sela',o); bpy.context.scene.collection.objects.link(x)
pes=MM.coluna(V[:,1],1.3); B,Wt=MM.limpa(pes,len(V))
for j,b in enumerate(B):
    q=np.where(Wt[:,j]>0)[0]
    if len(q): g=x.vertex_groups.new(name=b); [g.add([int(i)],float(Wt[i,j]),'REPLACE') for i in q]
import m5_monta as M5; x.data.materials.append(M5.material('M_Serpente_Sela','tex/sela_cor.png','tex/sela_normal.png','tex/sela_rug.png')); bpy.data.objects.remove(s); print('sela tris',len(F),'verts',len(V),'grupos',[g.name for g in x.vertex_groups]); bpy.ops.wm.save_as_mainfile(filepath=os.path.abspath('sela/Serpente_Sela.blend')); print('PRONTO')
