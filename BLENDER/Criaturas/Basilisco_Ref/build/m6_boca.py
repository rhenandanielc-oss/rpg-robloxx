"""Corta a boca da LOW, faz ceu da boca, assoalho, lingua, dentes, olhos e palpebras. blender -b ../Basilisco_low.blend -P m6_boca.py -- <tex> <saida.blend>
Grava em cada vertice do corpo o atributo 'mand' (0..1 = quanto segue a mandibula)."""
import bpy, bmesh, sys, os, math, numpy as np
from mathutils import Vector as V, Matrix
from mathutils.bvhtree import BVHTree
A=sys.argv[sys.argv.index("--")+1:]; TEX,SAI=map(os.path.abspath,A[:2]); sc=bpy.context.scene; ob=bpy.data.objects["Basilisco_Corpo"]; me=ob.data
LY=[-16.4,-16,-15.5,-15,-14.5,-14,-13.5,-13,-12.7,-12.4,-12.1,-11.6]; LZ=[6.45,6.45,6.44,6.43,6.42,6.35,6.28,6.22,6.15,6.03,5.97,5.96]
lin=lambda y:float(np.interp(y,LY,LZ)); CANTO=-12.05
bm=bmesh.new(); bm.from_mesh(me)
for v in bm.verts: v.co.z-=lin(v.co.y)
reg=[f for f in bm.faces if any(v.co.y<CANTO for v in f.verts)]; ge=set(reg); [ge.update(f.edges) or ge.update(f.verts) for f in reg]
r=bmesh.ops.bisect_plane(bm,geom=list(ge),plane_co=(0,0,0),plane_no=(0,0,1),dist=0.004); 
ce=[e for e in r["geom_cut"] if isinstance(e,bmesh.types.BMEdge) and max(e.verts[0].co.y,e.verts[1].co.y)<=CANTO+0.25]
bmesh.ops.triangulate(bm,faces=[f for f in bm.faces if len(f.verts)>3])
ce=[e for e in bm.edges if abs(e.verts[0].co.z)<0.005 and abs(e.verts[1].co.z)<0.005 and max(e.verts[0].co.y,e.verts[1].co.y)<=CANTO+0.02 and e.is_valid]
up=bm.faces.layers.int.new("cima")
for f in bm.faces: f[up]=1 if f.calc_center_median().z>0 else 0
bmesh.ops.split_edges(bm,edges=ce)
borda=[v for v in bm.verts if abs(v.co.z)<0.005 and v.co.y<CANTO+0.02 and v.is_boundary]
print("CORTE arestas",len(ce),"borda",len(borda))
# contorno do labio: |x| maximo por y
pts=sorted({(round(v.co.y,3),round(abs(v.co.x),3)) for v in borda}); 
mand=bm.verts.layers.float.new("mand")
def su(t): t=min(1,max(0,t)); return t*t*(3-2*t)
for v in bm.verts:
    y,z=v.co.y,v.co.z; faces=v.link_faces; acima=all(f[up] for f in faces) if faces else z>0; w=0
    if y<-9.6:
        if y<=CANTO:
            if z<-0.004 or (abs(z)<=0.005 and not acima): w=0.45+0.55*su((CANTO-y)/0.9)
            else: w=0.45*(1-su((CANTO-y)/0.5))*(1-su(z/0.5))
        else:
            fz=1-su((z+0.25)/0.55); w=(0.45+0.0)*(1-su((y-CANTO)/2.0))*fz
            if z<-0.5: w=max(w,su((-9.8-y)/2.3)*0.85*su((-z-0.3)/0.6))
    v[mand]=w
for v in bm.verts: v.co.z+=lin(v.co.y)
bm.faces.layers.int.remove(up)
for v in borda: pass
bm.to_mesh(me); bm.free(); me.update()
for p in me.polygons: p.use_smooth=True
ys=np.array([p[0] for p in pts]); xs=np.array([p[1] for p in pts])
def xl(y):                                                       # meia largura do labio
    s=xs[np.abs(ys-y)<0.12]; return float(s.max()) if len(s) else 0.0
yy=np.linspace(ys.min(),CANTO,40); lx=np.array([xl(y) for y in yy]); lx=np.maximum.accumulate(np.convolve(np.pad(lx,2,mode="edge"),np.ones(5)/5,"valid")); lx[0]=max(lx[0],0.1)
XL=lambda y:float(np.interp(y,yy,lx)); print("LABIO",[(round(a,1),round(XL(a),2)) for a in (-15.9,-15.5,-15,-14,-13,-12.1)])
# --------- pecas da boca (uma malha 'Basilisco_Boca'): atlas 512 = carne / dente / palpebra / lingua em quadrantes
Vv,Ff,Uu,Mm=[],[],[],[]          # vertices, faces, uv por canto, mand por vertice
def add(vs,fs,q,uvf,m):
    b=len(Vv); Vv.extend(vs); Mm.extend(m if isinstance(m,list) else [m]*len(vs))
    for f in fs: Ff.append([b+i for i in f]); Uu.append([((q[0]+0.03+0.44*uvf(vs[i])[0]),(q[1]+0.03+0.44*uvf(vs[i])[1])) for i in f])
CARNE,DENTE,PALP,LING=(0,0),(.5,0),(0,.5),(.5,.5); NY,NX=15,8
def chapa(sinal,m0):
    vs,m=[],[]; y0=ys.min()+0.05; 
    for i in range(NY+1):
        t=i/NY; y=y0+(-10.9-y0)*t; hx=XL(min(y,CANTO))*(0.965 if y<CANTO else 0.965-0.25*su((y-CANTO)/1.2))
        for j in range(NX+1):
            u=j/NX*2-1; ar=(1-u*u); f=su(t*5); z=lin(min(y,-11.7))+sinal*(0.02+ar*(0.42 if sinal>0 else 0.30)*f); 
            if y>CANTO: z+=sinal*(-0.05)
            vs.append((u*hx,y,z)); m.append(m0 if y<CANTO-0.9 else (m0*(0.45+0.55*su((CANTO-y)/0.9)) if y<CANTO else m0*0.45*(1-su((y-CANTO)/1.4))))
    fs=[]
    for i in range(NY):
        for j in range(NX):
            a=i*(NX+1)+j; q=[a,a+1,a+NX+2,a+NX+1]; fs.append(q if sinal<0 else q[::-1])
    add(vs,fs,CARNE,lambda v:((v[0]/3+.5)%1,((v[1]+16.2)/5.6)%1),m)
chapa(1,0.0); chapa(-1,1.0)
# lingua
vs,fs=[],[]; n=12
for i in range(n+1):
    t=i/n; y=-15.2+t*4.0; hw=0.34*(0.35+0.65*su(t*2.2))*(1.0+0.35*t); zc=lin(min(y,-11.7))-0.17+0.05*math.sin(t*3)
    for j in range(8): a=j/8*2*math.pi; vs.append((math.cos(a)*hw,y,zc+math.sin(a)*0.085))
for i in range(n):
    for j in range(8): a=i*8+j; b=i*8+(j+1)%8; fs.append([a,a+8,b+8,b])
fs.append(list(range(8))); fs.append([n*8+j for j in range(8)][::-1])
add(vs,fs,LING,lambda v:(v[0]*0.9+.5,(v[1]+15.3)/4.4),[1.0 if v[1]<CANTO-0.9 else 0.45+0.55*su((CANTO-v[1])/0.9) if v[1]<CANTO else 0.45*(1-su((v[1]-CANTO)/1.4)) for v in vs])
# dentes: cones curvos de 6 lados. (y, comprimento, raio); cima desce por fora do labio de baixo, baixo sobe por dentro
def dente(y,L,R,sx,cima,frente=False):
    k=XL(y); x=sx*(k*(0.955 if cima else 0.85)); y_=y
    if frente: x=sx; y_=ys.min()+(0.03 if cima else 0.14)+abs(sx)*0.35
    L*=0.86; z0=lin(y_)+(0.10 if cima else -0.09); d=-1 if cima else 1; vs=[]
    out=1 if x>0 else -1
    for i,(h,r) in enumerate(((0,1),(.35,.82),(.7,.48),(1,.05))):
        cv=h*h*0.10*L
        for j in range(6): a=j/6*2*math.pi; vs.append((x+math.cos(a)*R*r-out*cv*(0.6 if not frente else 0),y_+math.sin(a)*R*r*1.15+cv*0.8,z0+d*h*L))
    fs=[]
    for i in range(3):
        for j in range(6): a=i*6+j; b=i*6+(j+1)%6; q=[a,b,b+6,a+6]; fs.append(q if d>0 else q[::-1])
    fs.append([18+j for j in range(6)] if d>0 else [18+j for j in range(6)][::-1])
    zt=z0; add(vs,fs,DENTE,lambda v:((math.atan2(v[1]-y_,v[0]-x)/6.29+.5)*0.9,min(1,abs(v[2]-zt)/L)),[0.0 if cima else (1.0 if y_<CANTO-0.9 else 0.45+0.55*su((CANTO-y_)/0.9))]*len(vs))
for sx in (1,-1):
    for y,L,R in ((-15.55,.40,.085),(-15.25,.30,.07),(-14.98,.52,.10),(-14.70,.30,.07),(-14.42,.36,.075),(-14.15,.58,.11),(-13.86,.30,.07),(-13.58,.38,.08),(-13.3,.28,.065),(-13.05,.32,.07),(-12.8,.24,.06),(-12.58,.22,.055)): dente(y,L,R,sx,True)
    for y,L,R in ((-15.42,.34,.075),(-15.12,.28,.065),(-14.84,.42,.085),(-14.56,.28,.065),(-14.28,.32,.07),(-14.0,.30,.065),(-13.72,.34,.07),(-13.44,.26,.06),(-13.16,.26,.06),(-12.9,.22,.055)): dente(y,L,R,sx,False)
for x in (.13,.36): 
    for s in (1,-1): dente(0,.34 if x<.2 else .42,.075,s*x,True,True); dente(0,.26,.06,s*x*0.9,False,True)
# palpebras: calota que gira em torno do eixo do olho
bv=BVHTree.FromObject(ob,bpy.context.evaluated_depsgraph_get()); OY,OZ,R=-13.26,7.21,0.30
h=bv.ray_cast(V((8,OY,OZ)),V((-1,0,0)))[0]; dirO=V((0.90,-0.42,-0.02)).normalized(); OX=h.x-R*0.84; OL=V((OX,OY,OZ)); print("OLHO superficie x",round(h.x,3),"centro",tuple(round(q,3) for q in OL))
eixo=V((0,0,1)).cross(dirO).normalized()
olV,olF,olU=[],[],[]
def base(s):                                                 # frente do olho = +Z local
    f=V((dirO.x*s,dirO.y,dirO.z)); r=V((0,0,1)).cross(f).normalized(); u=f.cross(r).normalized(); return f,r,u
for s in (1,-1):
    c=V((OL.x*s,OL.y,OL.z)); f,rr,u=base(s); b0=len(olV); N1,N2=9,16
    for i in range(N1+1):
        a=i/N1*math.pi*0.62
        for j in range(N2): b=j/N2*2*math.pi; olV.append(c+R*(f*math.cos(a)+(rr*math.cos(b)+u*math.sin(b))*math.sin(a))); 
    for i in range(N1):
        for j in range(N2):
            q=[b0+i*N2+j,b0+(i+1)*N2+j,b0+(i+1)*N2+(j+1)%N2,b0+i*N2+(j+1)%N2]; olF.append(q)
            uv=[]; 
            for k in q: d=(olV[k]-c)/R; uv.append((0.5+d.dot(rr)*0.5*s,0.5+d.dot(u)*0.5))
            olU.append(uv)
    # palpebra de cima: faixa de 100 graus, repouso recuada para cima/tras
    vs=[]; P1,P2=6,10
    for i in range(P1+1):
        a=math.radians(17+i/P1*108)                          # angulo a partir da frente, para cima
        for j in range(P2+1):
            b=math.radians(-88+j/P2*176); d=(f*math.cos(a)+u*math.sin(a))*math.cos(b)+rr*math.sin(b); vs.append(tuple(c+d*R*1.07))
    fs=[]
    for i in range(P1):
        for j in range(P2): a=i*(P2+1)+j; q=[a,a+1,a+P2+2,a+P2+1]; fs.append(q)
    add(vs,fs,PALP,lambda v:((v[1]-OY)/R*0.4+.5,(v[2]-OZ)/R*0.4+.5),[-1.0 if s>0 else -2.0]*len(vs))   # -1/-2 = palpebra E/D
for s in (1,-1):                                             # palpebra de baixo (fixa)
    c=V((OL.x*s,OL.y,OL.z)); f,rr,u=base(s); vs=[]
    for i in range(4):
        a=math.radians(-(30+i/3*75))
        for j in range(11): b=math.radians(-88+j/10*176); d=(f*math.cos(a)+u*math.sin(a))*math.cos(b)+rr*math.sin(b); vs.append(tuple(c+d*R*1.045))
    fs=[]
    for i in range(3):
        for j in range(10): a=i*11+j; q=[a,a+1,a+12,a+11]; fs.append(q[::-1])
    add(vs,fs,PALP,lambda v:((v[1]-OY)/R*0.4+.5,(v[2]-OZ)/R*0.4+.5),[0.0]*len(vs))
def cria(nome,vs,fs,us,mat,att=None):
    m=bpy.data.meshes.new(nome); m.from_pydata([tuple(v) for v in vs],[],fs); u=m.uv_layers.new(name="UV"); k=0
    for f in us:
        for q in f: u.data[k].uv=q; k+=1
    if att: a=m.attributes.new("mand","FLOAT","POINT"); a.data.foreach_set("value",np.array(att,'f'))
    o=bpy.data.objects.new(nome,m); sc.collection.objects.link(o); m.materials.append(mat); [setattr(p,"use_smooth",True) for p in m.polygons]
    b=bmesh.new(); b.from_mesh(m); bmesh.ops.triangulate(b,faces=b.faces[:]); b.to_mesh(m); b.free(); return o
# texturas pequenas
rg=np.random.default_rng(4)
def ruido(n,e): 
    r=np.zeros((n,n)); 
    for o in range(5): k=2**(o+2); g=rg.random((k+1,k+1)); x=np.linspace(0,k,n,endpoint=False); i=x.astype(int); t=x-i; t=t*t*(3-2*t); a=g[i][:,i]; b=g[i][:,i+1]; c=g[i+1][:,i]; d=g[i+1][:,i+1]; r+=(a*(1-t)+b*t)*(1-t[:,None])/(o+1.0)**e+(c*(1-t)+d*t)*t[:,None]/(o+1.0)**e
    return (r-r.min())/np.ptp(r)
H=256; at=np.ones((512,512,4),'f'); Y,X=np.mgrid[0:H,0:H]/H; r1=ruido(H,.6)
q=np.stack([.30+.16*r1,.085+.06*r1,.075+.045*r1],-1)*(0.55+0.45*np.clip(1-Y,0,1))[...,None]; at[0:H,0:H,:3]=q*(0.8+0.25*np.abs(np.sin(Y*60))[...,None])
at[0:H,H:,:3]=(np.array([.70,.60,.42])*(0.70+.30*r1)[...,None])*(1-np.clip(1-Y*1.7,0,1)*.62)[...,None]
at[H:,0:H,:3]=np.array([.105,.10,.065])*(0.55+.9*r1)[...,None]
at[H:,H:,:3]=np.stack([.36+.12*r1,.13+.05*r1,.12+.05*r1],-1)*(1-np.clip(1-np.abs(X-.5)*14,0,1)*.4)[...,None]
pl=bpy.data.images.load(os.path.join(TEX,'proj_lado.png')); pw,ph=pl.size; pa=np.empty(pw*ph*4,'f'); pl.pixels.foreach_get(pa); pa=pa.reshape(ph,pw,4)      # pele_palp: escamas do lado da cabeca (y -12.6, z 7.0)
cx,cy=int((-12.55+17)*64),ph-int((11.5-7.0)*64); cr=pa[cy-32:cy+32,cx-32:cx+32,:3].copy(); cr=np.repeat(np.repeat(cr,4,0),4,1); lum=cr.mean(-1,keepdims=True); at[H:,0:H,:3]=np.clip(cr*(lum**.35)*0.9,0,1)
def img(n,a): i=bpy.data.images.new(n,a.shape[1],a.shape[0]); i.pixels.foreach_set(a.astype('f').ravel()); i.filepath_raw=os.path.join(TEX,n+".png"); i.file_format="PNG"; i.save(); i.pack(); return i
def mate(n,i,ro,em=0):
    m=bpy.data.materials.new(n); m.use_nodes=True; t=m.node_tree.nodes.new("ShaderNodeTexImage"); t.image=i; b=m.node_tree.nodes["Principled BSDF"]; m.node_tree.links.new(t.outputs[0],b.inputs["Base Color"]); b.inputs["Roughness"].default_value=ro
    if em: m.node_tree.links.new(t.outputs[0],b.inputs["Emission Color"]); b.inputs["Emission Strength"].default_value=em
    return m
S=256; yy_,xx_=np.mgrid[0:S,0:S]; u=(xx_+.5)/S*2-1; w=(yy_+.5)/S*2-1; rr_=np.sqrt(u*u+w*w); an=np.arctan2(w,u); fib=0.5+0.5*np.sin(an*46+5*np.sin(an*9)+rr_*8)
iris=np.stack([.93-.42*rr_,.70-.40*rr_,.05+0*rr_],-1)*(0.62+0.42*fib)[...,None]; iris*=(1-np.clip((rr_-.55)/.25,0,1)*.85)[...,None]
fenda=np.clip(1-(np.abs(u)-0.055*np.sqrt(np.clip(1-(w/.62)**2,0,1)))/0.025,0,1)*(np.abs(w)<.62); iris*= (1-fenda*.97)[...,None]
e4=np.ones((S,S,4),'f'); e4[...,:3]=np.clip(iris,0,1); 
IO=img("T_Basilisco_olho",e4); IB=img("T_Basilisco_boca",at)
boca=cria("Basilisco_Boca",Vv,Ff,Uu,mate("M_Boca",IB,.6),Mm); olhos=cria("Basilisco_Olhos",olV,olF,olU,mate("M_Olho",IO,.12,.25))
sc["olho"]=[OL.x,OL.y,OL.z]; sc["olho_eixo"]=list(eixo)
for o in (ob,boca,olhos): print(o.name,"tris",len(o.data.polygons))
bpy.ops.wm.save_as_mainfile(filepath=SAI); print("OK")
