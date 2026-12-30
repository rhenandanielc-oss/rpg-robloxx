"""Malha de jogo: reduz as pecas unicas, cria chifre e junta (altas e baixas), escolhe onde ficam os chifres, faz a UV num atlas so.
blender -b Escorpiao_alta.blend -P build/m3_baixa.py  -> Escorpiao_baixa.blend (B_<peca> baixas com UV, A_<peca> altas com 'conv') + build/extras.json"""
import bpy, bmesh, sys, os, json, math, numpy as np; sys.path.insert(0,os.path.abspath('build')); from montar import *
from mathutils.bvhtree import BVHTree
sc=bpy.context.scene; E=esq(); alta={o.name:o for o in sc.objects if o.type=='MESH'}
META={'Corpo':1650,'Cauda1':250,'Cauda2':250,'Cauda3':230,'Cauda4':225,'Cauda5':225,'Ferrao':120,'Mao':1650,'Dedo':430,'Antebraco':380,'Braco':210,'Quelicera':110,'Quadril':90,'Coxa':150,'Canela':230,'Pe':150}
MEIO=('Corpo','Cauda1','Cauda2','Cauda3','Cauda4','Cauda5','Ferrao')
def ops(o): bpy.ops.object.select_all(action='DESELECT'); o.select_set(True); bpy.context.view_layer.objects.active=o
def nobj(nome,co,fs): m=bpy.data.meshes.new(nome); m.from_pydata([tuple(c) for c in co],[],fs); m.polygons.foreach_set('use_smooth',np.ones(len(fs),bool)); o=bpy.data.objects.new(nome,m); sc.collection.objects.link(o); return o
def limpa(o,meio):
    b=bmesh.new(); b.from_mesh(o.data); bmesh.ops.remove_doubles(b,verts=b.verts[:],dist=1e-5)
    # solda as duas bordas da fatia
    if o.name=='Corpo':
        y0=(.150-.060)*15.2; bv=[v for v in b.verts if v.is_boundary and abs(v.co.y-y0)<.03]; bmesh.ops.remove_doubles(b,verts=bv,dist=.05); print('solda',len(bv))
    # ilhas pequenas fora
    vis=set(); fora=[]
    for v in b.verts:
        if v in vis: continue
        g=[v]; vis.add(v); i=0
        while i<len(g):
            for e in g[i].link_edges:
                w=e.other_vert(g[i])
                if w not in vis: vis.add(w); g.append(w)
            i+=1
        if len(g)<400: fora+=g
    bmesh.ops.delete(b,geom=fora,context='VERTS'); print(o.name,'soltos fora',len(fora)); b.to_mesh(o.data); b.free()
# ---------------------------------------------------------------- pecas extras (altas e baixas)
def torno(seg,an,fr,fz,curva=lambda t:0):
    co=[]; fs=[]
    for i in range(an+1):
        t=i/an
        for j in range(seg): a=2*math.pi*j/seg; r=fr(t,a); co.append((r*math.cos(a),r*math.sin(a)+curva(t),fz(t)))
    for i in range(an):
        for j in range(seg): k=(j+1)%seg; fs.append((i*seg+j,i*seg+k,(i+1)*seg+k,(i+1)*seg+j))
    return co,fs
# chifre: altura 1 no +Z, raio .30, curva para +Y (para tras)
fh=lambda t,a:.30*(1-t)**.75*(1+.035*math.sin(t*46)*(1-t)+.05*math.cos(5*a+t*3))
co,fs=torno(40,48,fh,lambda t:-.12+1.12*t,lambda t:.34*t*t); ca=nobj('Chifre',co,fs)
co,fs=torno(5,2,lambda t,a:(.315,.215,.0)[round(t*2)],lambda t:(-.12,.42,1.0)[round(t*2)],lambda t:(0,.07,.34)[round(t*2)]); cb=nobj('B_Chifre',co,fs)
b=bmesh.new(); b.from_mesh(cb.data); bmesh.ops.remove_doubles(b,verts=b.verts[:],dist=1e-4); bmesh.ops.triangulate(b,faces=b.faces[:]); bmesh.ops.recalc_face_normals(b,faces=b.faces[:]); b.to_mesh(cb.data); b.free()
# junta: bola de raio 1 com dobras em volta do eixo Y (eixo do osso)
def bola(seg,an,rug):
    co=[]; fs=[]
    for i in range(an+1):
        p=math.pi*(i+.0)/an
        for j in range(seg): a=2*math.pi*j/seg; r=1+(rug*(.05*math.sin(p*15)+.018*math.sin(7*a+3*math.sin(4*p)))); co.append((r*math.sin(p)*math.cos(a),r*math.cos(p),r*math.sin(p)*math.sin(a)))
    for i in range(an):
        for j in range(seg): k=(j+1)%seg; fs.append((i*seg+j,(i+1)*seg+j,(i+1)*seg+k,i*seg+k))
    return co,fs
ba=nobj('Bola',*bola(64,64,1)); bb=nobj('B_Bola',*bola(10,6,0)); bap=nobj('BolaP',*bola(64,64,1)); bbp=nobj('B_BolaP',*bola(7,4,0))
for o in (ba,bb,ca,bap,bbp):
    b=bmesh.new(); b.from_mesh(o.data); bmesh.ops.remove_doubles(b,verts=b.verts[:],dist=1e-4); bmesh.ops.triangulate(b,faces=b.faces[:]); bmesh.ops.recalc_face_normals(b,faces=b.faces[:]); b.to_mesh(o.data); b.free()
alta['Chifre']=ca; alta['Bola']=ba; alta['BolaP']=bap
# ---------------------------------------------------------------- reducao
baixa={}
for n,alvo in META.items():
    o=alta[n]; limpa(o,n in MEIO); me=o.data.copy(); me.name='B_'+n; x=bpy.data.objects.new('B_'+n,me); sc.collection.objects.link(x)
    for q in range(2):
        nt=len(x.data.polygons); m=x.modifiers.new('d','DECIMATE'); m.ratio=(alvo*6/nt if q==0 else alvo/nt); m.use_collapse_triangulate=True; ops(x); bpy.ops.object.modifier_apply(modifier='d')
    b=bmesh.new(); b.from_mesh(x.data)
    if n in MEIO:
        for v in b.verts:
            if v.is_boundary and abs(v.co.x)<.06: v.co.x=0
    bmesh.ops.dissolve_degenerate(b,dist=.004,edges=b.edges[:]); bmesh.ops.triangulate(b,faces=b.faces[:]); b.to_mesh(x.data); b.free(); x.data.polygons.foreach_set('use_smooth',np.ones(len(x.data.polygons),bool)); baixa[n]=x; print('BAIXA',n,len(x.data.polygons),flush=True)
baixa['Chifre'],baixa['Bola'],baixa['BolaP']=cb,bb,bbp
# ---------------------------------------------------------------- curvatura na alta (para pintar quinas e sulcos)
for n,o in alta.items():
    me=o.data; nv=len(me.vertices); co=np.empty(nv*3); me.vertices.foreach_get('co',co); co=co.reshape(-1,3); ed=np.empty(len(me.edges)*2,int); me.edges.foreach_get('vertices',ed); ed=ed.reshape(-1,2); no=np.empty(nv*3); me.vertices.foreach_get('normal',no); no=no.reshape(-1,3); g=np.bincount(ed.ravel(),minlength=nv).astype(float); g[g==0]=1
    s=co.copy(); saida=[]
    for k in range(1,41):
        a=np.stack([np.bincount(ed[:,0],s[ed[:,1],c],nv)+np.bincount(ed[:,1],s[ed[:,0],c],nv) for c in range(3)],1)/g[:,None]; s=.35*s+.65*a
        if k in (6,40): saida.append(((co-s)*no).sum(1))
    for nm,v in zip(('conv1','conv2'),saida): at=me.attributes.new(nm,'FLOAT','POINT'); at.data.foreach_set('value',v.astype('f')); print(n,nm,np.percentile(v,[2,50,98]).round(4))
# ---------------------------------------------------------------- lugares extras: juntas e chifres
X=[]                                                                      # (peca, osso, A 3x3, d)
def par(p,osso,A,d):                                                      # osso termina em E: espelha; osso central com x!=0: espelha no mesmo osso
    A=np.array(A,float); d=np.array(d,float); S=np.diag([-1.,1,1]); X.append((p,osso,A.tolist(),d.tolist(),False))
    if osso.endswith('E'): X.append((p,osso[:-1]+'D',(S@A).tolist(),(S@d).tolist(),True))
    elif abs(d[0])>.05: X.append((p,osso,(S@A).tolist(),(S@d).tolist(),True))
def junta(osso,r,achata=1.0,n=None): h,t,nn=E[osso]; par('Bola' if osso[:4] in('Brac','Ante','MaoE','Caud','Ferr') else 'BolaP',osso,base(t-h,nn)@np.diag([r,r*achata,r]),h)
for k in '1234':
    s=(E['Coxa'+k+'E'][1]-E['Coxa'+k+'E'][0]).length/(E['Coxa2E'][1]-E['Coxa2E'][0]).length
    for o_,r in (('Quadril',.93),('Coxa',.72),('Canela',.70),('Pe',.52)): junta(o_+k+'E',r*s,.8)
junta('BracoE',.80,.8); junta('AntebracoE',1.13,.8); junta('MaoE',1.42,.75)
for o_,r in (('Cauda1',1.45),('Cauda2',1.42),('Cauda3',1.36),('Cauda4',1.27),('Cauda5',1.18),('Ferrao',.98)): junta(o_,r,.8)
arv={}
def raio(p,o,d):
    if p not in arv: arv[p]=BVHTree.FromObject(alta[p],bpy.context.evaluated_depsgraph_get())
    h=arv[p].ray_cast(V(o),V(d).normalized()); return h
def chifre(p,osso,o,d,h,tomba,gros=1.0,T=None):
    q=raio(p,o,d); 
    if q[0] is None: print('chifre sem apoio',p,o); return
    P_,N_=q[0],q[1]; N_=N_ if N_.dot(V(d))<0 else -N_; tb=V(tomba).normalized(); z=(N_*1.0+tb*.25).normalized(); y=(tb-z*tb.dot(z)).normalized(); x=y.cross(z); A=np.array(M((x,y,z)).transposed())@np.diag([h*gros,h*gros,h]); d_=np.array(P_-N_*.03); 
    if T is not None: A=T[0]@A; d_=T[0]@d_+T[1]
    par('Chifre',osso,A,d_)
TR=(0,1,.12)
for y,h in ((-3.75,.42),(-3.15,.58),(2.15,.75),(3.0,.95),(3.85,1.05),(4.65,.95),(5.3,.7)): chifre('Corpo','Corpo',(0.0005,y,12),(0,0,-1),h,TR,.95)
for x,y,h in ((1.05,-3.3,.42),(1.35,2.1,.62),(1.35,3.0,.78),(1.25,3.9,.80),(1.05,4.7,.62)): chifre('Corpo','Corpo',(x,y,12),(0,0,-1),h,(.25,1,.1),.95)
for y,h in ((-2.9,.48),(-1.9,.58),(-.9,.62),(.1,.66),(1.1,.68),(2.1,.70),(3.1,.66),(4.0,.55)): chifre('Corpo','Corpo',(6,y,8.2),(-1,0,-.85),h,(.35,1,.2),.9)
for i in range(1,6):                                                      # cauda: um no meio e um par, na ponta de fora de cada segmento
    a,t,_=E['Cauda%d'%i]; ax=(t-a).normalized(); fora=V((0,ax.z,-ax.y)); hh=(.62,.60,.56,.52,.50)[i-1]
    for u,x,k in ((.70,.0005,1.0),(.36,.0005,.75),(.70,.85,.8)): chifre('Cauda%d'%i,'Cauda%d'%i,a.lerp(t,u)+V((x,0,0))+fora*6,-fora,hh*k,ax,.95)
h,t,n=E['MaoE']; ax=(t-h).normalized(); n=(n-ax*n.dot(ax)).normalized(); la=n.cross(ax)
if la.x<0: la=-la
for u,l,k in ((.12,.35,.85),(.24,.1,.80),(.36,.0,.70),(.48,-.05,.6),(.20,.85,.70),(.33,.75,.62),(.46,.65,.52)):
    di=(n*math.cos(l)+la*math.sin(l)); chifre('Mao','MaoE',h+ax*((t-h).length*u)+di*9,-di,k*1.05,-ax,.95)
IN={os_:(np.array(A),np.array(d)) for p,os_,A,d,e in instancias(E)}
for k in '1234':
    h,t,n=E['Coxa2E']; ax=(t-h).normalized(); up=ax.cross(n); up=up if up.z>0 else -up; chifre('Coxa','Coxa'+k+'E',h.lerp(t,.80)+up*5,-up,.50,-ax,.95,T=IN['Coxa'+k+'E']); h,t,n=E['Canela2E']; ax=(t-h).normalized(); up=ax.cross(n); up=up if up.z>0 else -up; chifre('Canela','Canela'+k+'E',h.lerp(t,.30)+up*5,-up,.40,-ax,.95,T=IN['Canela'+k+'E'])
json.dump(X,open('build/extras.json','w')); print('extras',len(X))
# ---------------------------------------------------------------- UV num atlas
DENS={'Corpo':1.0,'Mao':1.0,'Dedo':1.05,'Quelicera':1.35,'Ferrao':1.25,'Chifre':.45,'Bola':.35,'Quadril':.95,'Coxa':1.0,'Canela':1.05,'Pe':1.1}
for n,o in baixa.items():
    ops(o); bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT'); 
    if n=='Chifre': bpy.ops.uv.smart_project(angle_limit=math.radians(89),island_margin=.01)
    else: bpy.ops.uv.smart_project(angle_limit=math.radians(70),island_margin=.005,area_weight=.3)
    bpy.ops.object.mode_set(mode='OBJECT')
    uv=o.data.uv_layers.active; uv.name='UVMap'; k=np.empty(len(uv.data)*2); uv.data.foreach_get('uv',k); k=k.reshape(-1,2); t=k.reshape(-1,3,2); au=abs(np.cross(np.c_[t[:,1]-t[:,0],np.zeros(len(t))],np.c_[t[:,2]-t[:,0],np.zeros(len(t))])[:,2]).sum()/2; a3=sum(p.area for p in o.data.polygons); f=math.sqrt(a3/au)*DENS.get(n,1.0); 
    if n in('Bola',): f*=.8
    uv.data.foreach_set('uv',(k*f*.02).ravel())
cop=[]
for n,o in baixa.items():
    x=o.copy(); x.data=o.data.copy(); sc.collection.objects.link(x); cop.append(x)
bpy.ops.object.select_all(action='DESELECT')
for x in cop: x.select_set(True)
bpy.context.view_layer.objects.active=cop[0]; bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT'); bpy.ops.uv.select_all(action='SELECT'); bpy.ops.uv.pack_islands(rotate=True,scale=True,margin_method='FRACTION',margin=.0035,shape_method='CONCAVE'); bpy.ops.object.mode_set(mode='OBJECT')
tot=0
for x,(n,o) in zip(cop,baixa.items()):
    k=np.empty(len(x.data.uv_layers.active.data)*2); x.data.uv_layers.active.data.foreach_get('uv',k); o.data.uv_layers.active.data.foreach_set('uv',k); t=k.reshape(-1,3,2); d1,d2=t[:,1]-t[:,0],t[:,2]-t[:,0]; au=abs(d1[:,0]*d2[:,1]-d1[:,1]*d2[:,0]).sum()/2; tot+=au; a3=sum(p.area for p in o.data.polygons); print('UV %-10s area %.3f  texels/stud(1024) %.0f'%(n,au,1024*math.sqrt(au/a3))); bpy.data.objects.remove(x)
print('ocupacao',round(tot,3)); nt=lambda n:len(baixa[n].data.polygons)
T=sum(nt(p) for p,*_ in instancias(E))+sum(nt(x[0]) for x in X); print('TRIANGULOS',T)
for n,o in alta.items(): o.name='A_'+n
bpy.ops.outliner.orphans_purge(do_recursive=True); bpy.ops.wm.save_as_mainfile(filepath=os.path.abspath('Escorpiao_baixa.blend'),compress=True); print('PRONTO')
