"""corta a boca, espelha, faz boca/dentes/olhos/palpebras, esqueleto e pesos do corpo. blender -b Lagarto_assado.blend -P build/m5_corpo.py -> assado/corpo.npz (tudo o que o m6 usa para montar qualquer idade)"""
import bpy, bmesh, sys, os, math, json, numpy as np
from mathutils import Vector as V
from mathutils.bvhtree import BVHTree
sc=bpy.context.scene; ob=bpy.data.objects['B_Corpo']; me=ob.data; X1=np.load('assado/uv1.npz'); EX={k[3:]:X1[k] for k in X1.files if k.startswith('ex_')}
LY=[-10.95,-10.82,-10.6,-10.4,-10.2,-10.0,-9.8,-9.6,-9.4,-9.2,-9.0,-8.8]; LZ=[3.27,3.33,3.405,3.47,3.545,3.62,3.70,3.81,3.92,3.965,3.975,3.98]; CANTO=-9.02
lin=lambda y:float(np.interp(y,LY,LZ)); su=lambda t:(lambda t:t*t*(3-2*t))(min(1,max(0,t)))
bm=bmesh.new(); bm.from_mesh(me)
for v in bm.verts: v.co.z-=lin(v.co.y)
reg=[f for f in bm.faces if any(v.co.y<CANTO for v in f.verts)]; ge=set(reg); [ge.update(f.edges) or ge.update(f.verts) for f in reg]
bmesh.ops.bisect_plane(bm,geom=list(ge),plane_co=(0,0,0),plane_no=(0,0,1),dist=.004); bmesh.ops.triangulate(bm,faces=[f for f in bm.faces if len(f.verts)>3])
ce=[e for e in bm.edges if abs(e.verts[0].co.z)<.005 and abs(e.verts[1].co.z)<.005 and max(e.verts[0].co.y,e.verts[1].co.y)<=CANTO+.03]
up=bm.faces.layers.int.new('cima')
for f in bm.faces: f[up]=1 if f.calc_center_median().z>0 else 0
bmesh.ops.split_edges(bm,edges=ce); borda=[v for v in bm.verts if abs(v.co.z)<.005 and v.co.y<CANTO+.03 and v.is_boundary]; print('CORTE',len(ce),'borda',len(borda))
pts=sorted({(round(v.co.y,3),round(abs(v.co.x),3)) for v in borda}); ma=bm.verts.layers.float.new('mand')
for v in bm.verts:
    y,z=v.co.y,v.co.z; fs=v.link_faces; acima=all(f[up] for f in fs) if fs else z>0; w=0
    if y<-7.9:
        if y<=CANTO:
            if z<-.004 or (abs(z)<=.005 and not acima): w=.45+.55*su((CANTO-y)/.5)
            else: w=.40*(1-su((CANTO-y)/.25))*(1-su(z/.3))
        else: w=.45*(1-su((y-CANTO)/.75))*(1-su((z+.10)/.40))
        if y>CANTO and z<-.25: w=max(w,su((-8.05-y)/.9)*.8*su((-z-.2)/.4))
    v[ma]=w
for v in bm.verts: v.co.z+=lin(v.co.y)
bm.faces.layers.int.remove(up)
# orbita do olho: afunda a pele em volta (o osso da sobrancelha fica)
OC=np.array([0,-9.66,4.13]); RO=.215
for v in bm.verts:
    d=math.hypot(v.co.y-OC[1],(v.co.z-OC[2])*1.15)
    if d<.42 and v.co.x>.25: v.co.x-=.10*(1-su((d-.16)/.26))
bmesh.ops.triangulate(bm,faces=[f for f in bm.faces if len(f.verts)>3]); bm.to_mesh(me); bm.free(); me.update()
# espelho com a mesma UV
nv=len(me.vertices); co=np.empty(nv*3); me.vertices.foreach_get('co',co); co=co.reshape(-1,3); tri=np.empty(len(me.loops),int); me.loops.foreach_get('vertex_index',tri); tri=tri.reshape(-1,3); uv=np.empty(len(me.loops)*2); me.uv_layers.active.data.foreach_get('uv',uv); uv=uv.reshape(-1,3,2); mand=np.empty(nv); me.attributes['mand'].data.foreach_get('value',mand)
co[abs(co[:,0])<2e-3,0]=0; mi=np.where(co[:,0]==0,np.arange(nv),np.arange(nv)+nv); CO=np.vstack([co,co*(-1,1,1)]); T=np.vstack([tri,mi[tri][:,::-1]]); UV=np.vstack([uv,uv[:,::-1]]); MA=np.r_[mand,mand]; us=np.unique(T); nov=np.zeros(len(CO),int); nov[us]=np.arange(len(us)); CO,MA,T=CO[us],MA[us],nov[T]; print('CORPO verts',len(CO),'tris',len(T))
for ya,yb,q_ in((-9,-4.4,.007),(-1.2,2.3,-.095)):                  # solas das 4 patas em z = 0
    m=(abs(CO[:,0])>1.2)&(CO[:,1]>ya)&(CO[:,1]<yb)&(CO[:,2]<1.3); CO[m,2]+=q_*(lambda t:1-t*t*(3-2*t))(np.clip((CO[m,2]-.3)/1.0,0,1))
ys=np.array([p[0] for p in pts]); xs=np.array([p[1] for p in pts]); yy=np.linspace(ys.min(),CANTO,40); lx=np.array([xs[abs(ys-y)<.10].max() if (abs(ys-y)<.10).any() else 0 for y in yy]); lx=np.maximum.accumulate(np.convolve(np.pad(lx,2,mode='edge'),np.ones(5)/5,'valid')); XL=lambda y:float(np.interp(y,yy,lx)); print('LABIO',ys.min(),[(round(a,2),round(XL(a),2)) for a in (-10.8,-10.6,-10.3,-10,-9.6,-9.2)])
# ------------------------------------------------- pecas
P=dict(V=[],F=[],U=[],B=[])                                     # B = mand (0..1) ; 2/3 = palpebra E/D ; 0 = cabeca
def add(vs,fs,q,uvf,m):
    b=len(P['V']); P['V']+=[tuple(v) for v in vs]; P['B']+=m if isinstance(m,list) else [m]*len(vs); x0,y0,x1,y1=EX[q]
    for f in fs:
        for k in range(1,len(f)-1):
            t=(f[0],f[k],f[k+1]); P['F'].append([b+i for i in t]); P['U'].append([(x0+(x1-x0)*(.04+.92*min(1,max(0,uvf(vs[i],i)[0]))),y0+(y1-y0)*(.04+.92*min(1,max(0,uvf(vs[i],i)[1])))) for i in t])
wm=lambda y:1.0 if y<CANTO-.5 else (.45+.55*su((CANTO-y)/.5) if y<CANTO else .45*(1-su((y-CANTO)/.75)))
FUNDO=-8.15; NY,NX=11,6; y0=ys.min()+.03
def chapa(s):
    vs,m=[],[]
    for i in range(NY+1):
        y=y0+(FUNDO-y0)*i/NY; hx=XL(min(y,CANTO))*(.965 if y<CANTO else .965-.35*su((y-CANTO)/.9)); hx=max(hx,.10)
        for j in range(NX+1):
            u=j/NX*2-1; ar=1-u*u; z=lin(y)+s*(.012+ar*(.24 if s>0 else .16)*su(i/NY*5))-(0 if y<CANTO else .02*s); vs.append((u*hx,y,z)); m.append(0. if s>0 else wm(y))
    fs=[]
    for i in range(NY):
        for j in range(NX): a=i*(NX+1)+j; q=[a,a+1,a+NX+2,a+NX+1]; fs.append(q if s<0 else q[::-1])
    add(vs,fs,'carne',lambda v,i:(.5+v[0]/2.6,(v[1]-y0)/(FUNDO-y0)),m)
chapa(1); chapa(-1)
vs,fs=[],[]; n=8                                                # lingua
for i in range(n+1):
    t=i/n; y=-10.45+t*1.95; hw=.20*(.45+.55*su(t*2.2))*(1+.35*t); zc=lin(y)-.075+.02*math.sin(t*3)
    for j in range(6): a=j/6*2*math.pi; vs.append((math.cos(a)*hw,y,zc+math.sin(a)*.055))
for i in range(n):
    for j in range(6): a=i*6+j; b=i*6+(j+1)%6; fs.append([a,a+6,b+6,b])
fs+=[list(range(6)),[n*6+j for j in range(6)][::-1]]; add(vs,fs,'ling',lambda v,i:(v[0]*1.6+.5,(v[1]+10.45)/1.95),[wm(v[1]) for v in vs])
def dente(y,L,R,sx,cima,fora=1.0,frente=None):
    x=sx*XL(y)*fora; y_=y
    if frente is not None: x=frente; y_=ys.min()+(.02 if cima else .06)+abs(x)*.25
    z0=lin(y_)+(.055 if cima else -.05); d=-1 if cima else 1; o=1 if x>0 else -1; vs=[]
    for h,r in ((0,1),(.5,.72),(1,.04)):
        for j in range(5): a=j/5*2*math.pi; vs.append((x+math.cos(a)*R*r+o*(.05*h*L if cima else -.03*h*L),y_+math.sin(a)*R*r*1.2+h*h*.16*L,z0+d*h*L))
    fs=[]
    for i in range(2):
        for j in range(5): a=i*5+j; b=i*5+(j+1)%5; q=[a,b,b+5,a+5]; fs.append(q if d>0 else q[::-1])
    add(vs,fs,'dente',lambda v,i:((i%5)/5,(i//5)/2),0. if cima else wm(y_))
for sx in (1,-1):
    for y,L,R in ((-10.70,.30,.065),(-10.52,.20,.05),(-10.33,.36,.075),(-10.13,.21,.05),(-9.95,.24,.055),(-9.76,.29,.062),(-9.57,.19,.048)): dente(y,L,R,sx,True,1.015)
    for y,L,R,f in ((-10.61,.27,.06,1.03),(-10.42,.17,.045,.9),(-10.22,.20,.05,.9),(-10.03,.17,.045,.9),(-9.84,.22,.052,1.02),(-9.66,.15,.04,.9)): dente(y,L,R,sx,False,f)
for x in (.09,.24):
    for s in (1,-1): dente(0,.17 if x<.2 else .24,.05,s*x,True,1,s*x); dente(0,.13,.042,s*x*.85,False,1,s*x*.85)
# olho e palpebras
bv=BVHTree.FromPolygons(CO.tolist(),T.tolist()); h=bv.ray_cast(V((5,OC[1],OC[2])),V((-1,0,0)))[0]; dirO=V((.90,-.42,.04)).normalized(); OL=V((h.x-RO*.56,OC[1],OC[2])); print('OLHO',h.x,tuple(OL))
def base(s): f=V((dirO.x*s,dirO.y,dirO.z)); r=V((0,0,1)).cross(f).normalized(); return f,r,f.cross(r).normalized()
for s in (1,-1):
    c=V((OL.x*s,OL.y,OL.z)); f,rr,u=base(s); vs=[]; N1,N2=5,12
    for i in range(N1+1):
        a=i/N1*math.pi*.55
        for j in range(N2): b=j/N2*2*math.pi; vs.append(tuple(c+RO*(f*math.cos(a)+(rr*math.cos(b)+u*math.sin(b))*math.sin(a))))
    fs=[[i*N2+j,(i+1)*N2+j,(i+1)*N2+(j+1)%N2,i*N2+(j+1)%N2] for i in range(N1) for j in range(N2)]; add(vs,fs,'olho',lambda v,i:(.5+(V(v)-c).dot(rr)/RO*.5*s,.5+(V(v)-c).dot(u)/RO*.5),0.)
    def pal(a0,a1,n1,R,osso,esp,vira):
        vs=[]; n2=8
        for i in range(n1+1):
            a=math.radians(a0+(a1-a0)*i/n1); e=R*(1+esp*math.sin(math.pi*min(1,i/n1*1.2+.12)))
            for j in range(n2+1): b=math.radians(-84+j/n2*168); d=(f*math.cos(a)+u*math.sin(a))*math.cos(b)+rr*math.sin(b); vs.append(tuple(c+d*e))
        q=[[i*(n2+1)+j,i*(n2+1)+j+1,(i+1)*(n2+1)+j+1,(i+1)*(n2+1)+j] for i in range(n1) for j in range(n2)]; add(vs,[k[::-1] for k in q] if vira else q,'palp',lambda v,i:((i%(n2+1))/n2,(i//(n2+1))/n1),osso)
    pal(7,105,4,RO*1.10,2. if s>0 else 3.,.10,False); pal(-30,-100,2,RO*1.08,0.,.10,True)
eixo=[list(V((0,0,1)).cross(base(1)[0]).normalized()),list(V((0,0,1)).cross(base(-1)[0]).normalized())]
PV,PF,PU,PB=np.array(P['V']),np.array(P['F']),np.array(P['U']),np.array(P['B'],float); print('PECAS verts',len(PV),'tris',len(PF))
# ------------------------------------------------- esqueleto
B=[('Raiz',None,(0,0,0),(0,-2,0)),('Pelve','Raiz',(0,1.9,4.1),(0,-.4,4.2)),('Coluna1','Pelve',(0,-.4,4.2),(0,-2.2,4.2)),('Coluna2','Coluna1',(0,-2.2,4.2),(0,-4.2,4.2)),('Peito','Coluna2',(0,-4.2,4.2),(0,-6.5,4.35)),
 ('Pescoco1','Peito',(0,-6.5,4.35),(0,-7.6,4.4)),('Pescoco2','Pescoco1',(0,-7.6,4.4),(0,-8.45,4.3)),('Cabeca','Pescoco2',(0,-8.45,4.3),(0,-10.9,3.7)),('Mandibula','Cabeca',(0,-8.60,3.86),(0,-10.8,3.25))]
ty=[1.9,3.1,4.2,5.3,6.4,7.5,8.6,9.7,10.9]; tz=[3.8,3.2,2.74,2.52,2.46,2.56,2.84,3.38,4.38]
for i in range(8): B.append(('Cauda%d'%(i+1),'Cauda%d'%i if i else 'Pelve',(0,ty[i],tz[i]),(0,ty[i+1],tz[i+1])))
for s,l in ((1,'E'),(-1,'D')):
    B+=[('Braco'+l,'Peito',(2.05*s,-5.7,4.1),(3.0*s,-4.85,2.6)),('Antebraco'+l,'Braco'+l,(3.0*s,-4.85,2.6),(2.53*s,-5.9,1.05)),('Mao'+l,'Antebraco'+l,(2.53*s,-5.9,1.05),(2.62*s,-6.7,.40)),('Dedos'+l,'Mao'+l,(2.62*s,-6.7,.40),(2.70*s,-7.8,.14)),
        ('Coxa'+l,'Pelve',(1.85*s,.9,4.0),(2.78*s,.12,2.6)),('Canela'+l,'Coxa'+l,(2.78*s,.12,2.6),(2.35*s,1.15,1.15)),('Pe'+l,'Canela'+l,(2.35*s,1.15,1.15),(2.62*s,.42,.40)),('DedosPe'+l,'Pe'+l,(2.62*s,.42,.40),(2.80*s,-.42,.14)),
        ('Palpebra'+l,'Cabeca',(OL.x*s,OL.y,OL.z),(OL.x*s+.3*s,OL.y-.15,OL.z+.2))]
B+=[('CristaPescoco','Pescoco1',(0,-7.0,5.6),(0,-7.4,7.0)),('CristaPeito','Peito',(0,-4.8,6.0),(0,-4.8,7.6)),('CristaQuadril','Pelve',(0,1.6,4.9),(0,2.1,6.5))]
ad=bpy.data.armatures.new('Rig'); A=bpy.data.objects.new('Rig',ad); sc.collection.objects.link(A); [o.select_set(False) for o in sc.objects]; bpy.context.view_layer.objects.active=A; A.select_set(True); bpy.ops.object.mode_set(mode='EDIT'); NOD=('Raiz','Mandib','Palp','Crista')
for n,p,h,t in B:
    b=ad.edit_bones.new(n); b.head=h; b.tail=t; b.roll=0; b.parent=ad.edit_bones[p] if p else None; b.use_deform=not n.startswith(NOD); d=(b.tail-b.head).normalized(); b.align_roll(V((0,0,1)) if abs(d.z)<.9 else V((0,-1,0)))
bpy.ops.object.mode_set(mode='OBJECT'); RM=np.array([np.array(ad.bones[b[0]].matrix_local) for b in B])
m2=bpy.data.meshes.new('c'); m2.from_pydata(CO.tolist(),[],T.tolist()); C=bpy.data.objects.new('c',m2); sc.collection.objects.link(C); [o.select_set(False) for o in sc.objects]; C.select_set(True); A.select_set(True); bpy.context.view_layer.objects.active=A; bpy.ops.object.parent_set(type='ARMATURE_AUTO')
n=len(CO); nm=[g.name for g in C.vertex_groups]; ix={b[0]:i for i,b in enumerate(B)}; W=np.zeros((n,len(B)))
for v in m2.vertices:
    for g in v.groups: W[v.index,ix[nm[g.group]]]=g.weight
print('sem peso',(W.sum(1)<.01).sum()); D=np.zeros((n,len(B)))
for i,(nn,p,h,t) in enumerate(B): a,b=np.array(h,float),np.array(t,float); d=b-a; u=np.clip(((CO-a)@d)/(d@d),0,1); D[:,i]=np.linalg.norm(CO-(a+u[:,None]*d),axis=1)
de=[i for i,e in enumerate(B) if not e[0].startswith(NOD)]; z=W.sum(1)<.01
if z.any(): q=1/np.maximum(D[z][:,de],.05)**6; W[np.ix_(z,de)]=q/q.sum(1,keepdims=True)
sv=lambda t:(lambda t:t*t*(3-2*t))(np.clip(t,0,1)); x,y,zz=CO.T
for nn,i in ix.items():
    if nn[:-1] in('Braco','Antebraco','Mao','Dedos','Coxa','Canela','Pe','DedosPe'): W[(x*(1 if nn[-1]=='E' else -1))<.15,i]=0
k=sv((-8.15-y)/.9)*(zz>2.4); W*=(1-k)[:,None]; W[:,ix['Cabeca']]+=k; W/=np.maximum(W.sum(1,keepdims=True),1e-9)
ed=np.unique(np.sort(np.vstack([T[:,[0,1]],T[:,[1,2]],T[:,[2,0]]]),1),axis=0)
for _ in range(5):
    a=W.copy(); q=np.ones(n); np.add.at(a,ed[:,0],W[ed[:,1]]); np.add.at(a,ed[:,1],W[ed[:,0]]); np.add.at(q,ed[:,0],1); np.add.at(q,ed[:,1],1); S=a/q[:,None]; m=(1-k)[:,None]; W=W*(1-m)+S*m
kp=sv((1.10-zz)/.45)*(abs(x)>1.0)*(y<4)
for l in 'ED':
    for a_,b_ in (('Antebraco','Mao'),('Canela','Pe')): q=W[:,ix[a_+l]]*kp; W[:,ix[a_+l]]-=q; W[:,ix[b_+l]]+=q
W*=(1-MA)[:,None]; W[:,ix['Mandibula']]+=MA
s=np.argsort(-W,1)[:,:4]; M=np.zeros_like(W); np.put_along_axis(M,s,np.take_along_axis(W,s,1),1); M[M<.004]=0; M/=np.maximum(M.sum(1,keepdims=True),1e-9)
PW=np.zeros((len(PV),len(B))); q=PB<=1; PW[q,ix['Mandibula']]=PB[q]; PW[q,ix['Cabeca']]=1-PB[q]; PW[PB==2,ix['PalpebraE']]=1; PW[PB==3,ix['PalpebraD']]=1
np.savez_compressed('assado/corpo.npz',CO=CO,T=T,UV=UV,W=M,PV=PV,PF=PF,PU=PU,PW=PW,ossos=np.array([b[0] for b in B]),pais=np.array([b[1] or '' for b in B]),cab=np.array([b[2] for b in B],float),pon=np.array([b[3] for b in B],float),RM=RM,eixo=np.array(eixo),olho=np.array(OL)); print('OSSOS',len(B),'PRONTO')
