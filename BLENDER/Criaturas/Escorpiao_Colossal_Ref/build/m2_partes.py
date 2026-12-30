"""Corta a malha alta do Meshy em pecas rigidas (metade E, uma perna so), tira a 5a perna fatiando o corpo, e monta a pose de repouso do jogo em studs.
O corte de cada junta e feito so no pescoco dela (barreira redonda no plano): as placas que passam por cima ficam inteiras com o dono delas.
blender -b --factory-startup -P build/m2_partes.py   -> Escorpiao_alta.blend + build/esqueleto.json"""
import bpy, bmesh, os, sys, json, math, numpy as np
from mathutils import Vector as V, Matrix as M
bpy.ops.wm.read_factory_settings(use_empty=True); SC=bpy.context.scene
D_=np.load('meshy/m1_geo.npz'); CO,TRI=D_['co'].astype(float),D_['tri']; CF=CO[TRI].mean(1)
n_=lambda *v:np.array(V(v).normalized())
class Peca:
    """recorte da malha crua, cortado pelos planos; guarda triangulos e barreiras"""
    def __init__(s,mn,mx,planos,meio=False):
        m=((CF>np.array(mn)-(.01 if meio else 0))&(CF<np.array(mx))).all(1); t=TRI[m]; u,i=np.unique(t,return_inverse=True); me=bpy.data.meshes.new('t'); me.from_pydata(CO[u].tolist(),[],i.reshape(-1,3).tolist()); b=bmesh.new(); b.from_mesh(me)
        if meio:
            bmesh.ops.bisect_plane(b,geom=b.verts[:]+b.edges[:]+b.faces[:],dist=1e-6,plane_co=(0,0,0),plane_no=(1,0,0),clear_inner=True)
            for v in b.verts:
                if abs(v.co.x)<2e-5: v.co.x=0
        for p,n in planos: bmesh.ops.bisect_plane(b,geom=b.verts[:]+b.edges[:]+b.faces[:],dist=1e-7,plane_co=V(p),plane_no=V(n))
        bmesh.ops.triangulate(b,faces=b.faces[:]); b.to_mesh(me); b.free(); n=len(me.vertices); s.co=np.empty(n*3); me.vertices.foreach_get('co',s.co); s.co=s.co.reshape(-1,3); s.t=np.empty(len(me.polygons)*3,int); me.polygons.foreach_get('vertices',s.t); s.t=s.t.reshape(-1,3); bpy.data.meshes.remove(me); s.cf=s.co[s.t].mean(1)
        e=np.sort(np.concatenate([s.t[:,[0,1]],s.t[:,[1,2]],s.t[:,[2,0]]]),1); f=np.tile(np.arange(len(s.t)),3); k=e[:,0].astype(np.int64)*n+e[:,1]; o=np.argsort(k,kind='stable'); k,f,e=k[o],f[o],e[o]; q=np.flatnonzero(k[1:]==k[:-1]); s.a,s.b=f[q],f[q+1]; s.em=(s.co[e[q,0]]+s.co[e[q,1]])/2
    def comps(s,barr,fora=None,classe=None):
        """barr: lista de (p,n,teste(raio relativo)->bool); fora: faces proibidas. devolve rotulo por face"""
        ok=np.ones(len(s.a),bool)
        for p,n,g in barr:
            d=s.em-np.array(p); h=d@np.array(n); ok&=~((abs(h)<3e-6)&g(d-h[:,None]*np.array(n)))
        if fora is not None: ok&=~(fora[s.a]|fora[s.b])
        if classe is not None: ok&=classe[s.a]==classe[s.b]
        a,b=s.a[ok],s.b[ok]; r=np.arange(len(s.t))
        while True:
            m=np.minimum(r[a],r[b]); q=r.copy(); np.minimum.at(q,a,m); np.minimum.at(q,b,m); q=q[q]
            if (q==r).all(): return r
            r=q
    def perto(s,x): return int(((s.cf-np.array(x))**2).sum(1).argmin())
def redondo(R): return lambda d:np.linalg.norm(d,axis=1)<R
def separa(P,plano,sementes,R0,R1,passo=.002,extra=(),fora=None):
    """menor raio de barreira que separa as sementes (uma por peca)"""
    R=R0
    while R<=R1+1e-9:
        r=P.comps([(plano[0],plano[1],redondo(R))]+list(extra),fora); L=[r[P.perto(x)] for x in sementes]
        if len(set(L))==len(L): return R,r,L
        R+=passo
    raise SystemExit('nao separou '+str(plano)+str([int((r==l).sum()) for l in L]))
def objeto(P,mask,nome,fx):
    t=P.t[mask]; u,i=np.unique(t,return_inverse=True); co=fx(P.co[u]); m=bpy.data.meshes.new(nome); m.from_pydata(co.tolist(),[],i.reshape(-1,3).tolist()); a=m.attributes.new('cru','FLOAT_VECTOR','POINT'); a.data.foreach_set('vector',P.co[u].astype('f').ravel()); m.polygons.foreach_set('use_smooth',np.ones(len(t),bool)); m.update(); o=bpy.data.objects.new(nome,m); SC.collection.objects.link(o); print('PECA %-10s %7d'%(nome,len(t)),np.round(co.min(0),2),np.round(co.max(0),2),flush=True); return o
# ---------------------------------------------------------------- juntas na malha crua
J={'J0':(.213,.080,-.298),'J1':(.272,.080,-.268),'J2':(.407,.077,-.155),'J3':(.532,.052,-.220),'J4':(.618,.018,-.3725),
   'A0':(.152,-.172,-.300),'A2':(.262,-.270,-.238),'A3':(.345,-.390,-.250),'A4':(.190,-.948,-.282),'D0':(.262,-.462,-.252),'D1':(.212,-.763,-.262),'Q0':(.047,-.254,-.305),'Q1':(.028,-.322,-.360),
   'T1':(0,.590,-.255),'T2':(0,.775,-.118),'T3':(0,.842,.064),'T4':(0,.755,.224),'T5':(0,.530,.290),'T6':(0,.287,.228),'T7':(0,.155,-.038)}
NJ={'J0':n_(.89,0,.45),'J1':n_(.934,0,.357),'J2':n_(1,0,.08),'J3':n_(.788,-.05,-.62),'A0':n_(.74,-.67,.30),'A2':n_(.80,-.58,.12),'A3':n_(0,-1,0),'T1':n_(0,.66,.75),'T2':n_(0,.43,.9),'T3':n_(0,0,1),'T4':n_(0,-.69,.72),'T5':n_(0,-1,.05),'T6':n_(0,-.788,-.616)}
pl=lambda k:(J[k],NJ[k])
# ---------------------------------------------------------------- transformacoes para o jogo (studs)
YC=.060; SX,SY,SZ=14.6,15.2,17.8; Z0=1.30; F1,F2=float(os.environ.get('F1','.1500')),float(os.environ.get('F2','.2665'))
def corpoT(c): c=np.array(c,float).reshape(-1,3); y=np.where(c[:,1]>(F1+F2)/2,c[:,1]-(F2-F1),c[:,1]); return np.stack([c[:,0]*SX,(y-YC)*SY,(c[:,2]+.365)*SZ+Z0],1)
def base(a,n): a=V(a).normalized(); n=V(n); n=(n-a*n.dot(a)).normalized(); return np.array(M((n.cross(a),a,n)).transposed())
def leva(h,t,n,H,Tt,Nn,sT):
    h,t,H,Tt=map(V,(h,t,H,Tt)); sL=(Tt-H).length/(t-h).length; A=base(Tt-H,Nn)@np.diag([sT,sL,sT])@base(t-h,n).T; return (lambda c:(np.array(c)-np.array(h))@A.T+np.array(H)),sL
E={}; Hc=lambda k:V(corpoT(J[k])[0])
quad={'1':(-.033,34,.95),'2':(.080,10,.98),'3':(.315-.1165,-15,1.03),'4':(.430-.1165,-40,1.10)}; XR={'1':.184,'2':.213,'3':.211,'4':.178}
PERNA=[(1.05,28),(3.95,53),(3.05,-45),(3.5,-77)]; GROSSO=21.0
def perna(k):
    y,az,s=quad[k]; h=V((XR[k]*SX,(y-YC)*SY,(-.298+.365)*SZ+Z0)); a=math.radians(az); d=V((math.cos(a),-math.sin(a),0)); L=[l*s for l,_ in PERNA]; an=[x for _,x in PERNA]; lo,hi=-30,30
    def pts(dl):
        P=[h.copy()]
        for i,(l,g) in enumerate(zip(L,an)): g=math.radians(g+(dl if i in(1,2) else 0)); P.append(P[-1]+d*(l*math.cos(g))+V((0,0,l*math.sin(g))))
        return P
    for _ in range(40):
        m=(lo+hi)/2
        if pts(m)[-1].z>0: hi=m
        else: lo=m
    return pts((lo+hi)/2)
nperna=lambda k:V((math.sin(math.radians(quad[k][1])),math.cos(math.radians(quad[k][1])),0))
for k in quad:
    P=perna(k)
    for i,nm in enumerate(('Quadril','Coxa','Canela','Pe')): E[nm+k+'E']=(P[i],P[i+1],nperna(k))
# ---------------------------------------------------------------- PERNA (a segunda; serve para as oito)
S=Peca((.17,-.005,-9),(.7,.16,9),[pl(k) for k in('J0','J1','J2','J3')]); se=[(.185,.08,-.33),(.24,.08,-.25),(.34,.08,-.19),(.48,.065,-.17),(.6,.03,-.29)]
bar=[]
for i,k in enumerate(('J0','J1','J2','J3')): R,_,_=separa(S,pl(k),[se[i],se[i+1]],.026,.06,extra=[(J[q],NJ[q],redondo(.055)) for q in('J0','J1','J2','J3') if q!=k]); bar.append((J[k],NJ[k],redondo(R))); print('raio',k,round(R,3))
r=S.comps(bar); P=perna('2')
for i,(nm,a,z) in enumerate((('Quadril','J0','J1'),('Coxa','J1','J2'),('Canela','J2','J3'),('Pe','J3','J4'))):
    n=(V(J[z])-V(J[a])).cross(V((0,0,1))); n=n if n.y>0 else -n; f,sl=leva(J[a],J[z],n,P[i],P[i+1],nperna('2'),GROSSO); objeto(S,r==r[S.perto(se[i+1])],nm,f)
# ---------------------------------------------------------------- BRACO E PINCA
sh=Hc('A0'); d1=V((.76,-.50,.42)).normalized(); el=sh+d1*3.0; d2=V((.52,-.68,.46)).normalized(); wr=el+d2*2.7; d3=V((-.335,-.83,-.425)).normalized(); tip=wr+d3*10.4; N0=V((0,0,1)); nm3=M.Rotation(math.radians(24),3,d3)@N0; nmm=(N0+nm3).normalized()
elip=lambda R:(lambda d:((d[:,0]/.098)**2+(d[:,2]/.070)**2)<R*R)
S=Peca((.10,-9,-9),(.7,-.10,9),[pl('A0'),pl('A2'),pl('A3'),((.3,-.572,-.25),(0,1,0)),((.262,0,-.15),n_(.978,0,.206))]); perna1=(S.cf[:,0]>.33)&(S.cf[:,1]>-.215); perna1|=(S.cf[:,0]>.42)&(S.cf[:,1]>-.30)
sB,sF,sP,sM,sD=(.11,-.16,-.34),(.21,-.225,-.25),(.36,-.33,-.31),(.42,-.60,-.25),(.212,-.763,-.262)
R0_,_,_=separa(S,pl('A0'),[sB,sF],.03,.07,extra=[(J['A2'],NJ['A2'],redondo(.08))],fora=perna1); R2_,_,_=separa(S,pl('A2'),[sF,sP],.035,.085,extra=[(J['A0'],NJ['A0'],redondo(R0_))],fora=perna1); print('raio braco',round(R0_,3),round(R2_,3))
b0,b2=(J['A0'],NJ['A0'],redondo(R0_)),(J['A2'],NJ['A2'],redondo(R2_)); b3=(J['A3'],NJ['A3'],lambda d:np.zeros(len(d),bool))
# punho: a placa de cima da mao passa por cima do punho e se funde nele; o corte segue o contorno do punho por baixo da placa
topo=np.interp(S.cf[:,0],[.24,.25,.29,.34,.37,.40,.42,.437,.4425],[-.186,-.183,-.169,-.169,-.175,-.194,-.212,-.236,-.27]); cl=(S.cf[:,1]<-.390)|((S.cf[:,1]<-.338)&((S.cf[:,2]>topo)|(S.cf[:,0]>.4425)))
r=S.comps([b0,b2],perna1,cl); assert r[S.perto(sP)]!=r[S.perto(sM)]
# dedo: barreira no plano da base (so entre y -.436 e -.572) e no corte y=-.572 do lado do dedo
PB=((.262,0,-.15),n_(.978,0,.206)); ld=(S.cf-np.array(PB[0]))@PB[1]; yf=S.cf[:,1]; c2=cl.astype(int)+2*((yf<-.434)&(yf>-.572)&(ld<0))+4*(yf<-.572)
r2=S.comps([b0,b2],perna1,c2); dp,db,mp=(r2==r2[S.perto(x)] for x in (sD,(.232,-.50,-.25),sM)); assert not (dp&mp).any(); ded=dp|db; mao=(r==r[S.perto(sM)])&~ded; print('dedo',ded.sum(),'mao',mao.sum())
n=V((0,0,1)); f,s1=leva(J['A0'],J['A2'],n,sh,el,N0,19.5); objeto(S,r==r[S.perto(sF)],'Braco',f); f,s2=leva(J['A2'],J['A3'],n,el,wr,nmm,19.0); objeto(S,r==r[S.perto(sP)],'Antebraco',f)
fM,s3=leva(J['A3'],J['A4'],n,wr,tip,nm3,18.6); print('escalas',round(s1,1),round(s2,1),round(s3,1)); objeto(S,ded,'Dedo',fM); objeto(S,mao,'Mao',fM); fD=lambda k:V(fM(np.array([J[k]]))[0])
E['BracoE']=(sh,el,N0); E['AntebracoE']=(el,wr,nmm); E['MaoE']=(wr,tip,nm3); E['DedoE']=(fD('D0'),fD('D1'),nm3)
# ---------------------------------------------------------------- CORPO + QUELICERA (metade E)
HIP={'a':((.184,-.033,-.298),n_(.82,-.36,.45)),'b':((.213,.080,-.298),n_(.88,0,.45)),'d':((.211,.315,-.298),n_(.83,.33,.45)),'e':((.178,.430,-.298),n_(.70,.55,.45))}
S=Peca((0,-.33,-9),(.30,.80,-.05),[((0,F1,0),(0,1,0)),((0,F2,0),(0,1,0)),pl('A0'),pl('T1'),((0,-.2715,0),(0,1,0))],meio=True)
qb=((.049,-.2715,-.301),(0,1,0),lambda d:(((d[:,0])/.0285)**2+(d[:,2]/.031)**2)<1); semC=(.02,.0,-.12); extra=[(J['A0'],NJ['A0'],redondo(R0_)),qb,(J['T1'],NJ['T1'],redondo(.2))]
corte=(S.cf[:,1]>F1)&(S.cf[:,1]<F2); mx=np.zeros(len(S.a),bool); RH={}
def livre(h,a,R):                                                        # barreira pelos lados das faces (sem precisar cortar triangulo)
    h,a=np.array(h),np.array(a); d=(S.cf-h)@a; e=S.em-h; return (d[S.a]*d[S.b]<0)&(np.linalg.norm(e-(e@a)[:,None]*a,axis=1)<R)
a0,b0_,e0=S.a,S.b,S.em
for q_,(h,a) in HIP.items():
    melhor=None; az=math.atan2(a[1],a[0])
    for dz in (.15,.30,.45,.6):
        for daz in (-.2,0,.2):
            for dx in (-.006,0,.006):
                n=n_(math.cos(az+daz),math.sin(az+daz),dz); hh=np.array(h)+n*dx; alvo=np.array(h)+np.array(n_(a[0],a[1],.35))*.050; 
                for R in (.034,.038,.042,.046,.050):
                    if melhor and R>=melhor[0]: break
                    b=livre(hh,n,R); loc=(np.linalg.norm(S.cf-np.array(h),axis=1)<.085)
                    ok=~b&loc[S.a]&loc[S.b]; A_,B_=S.a[ok],S.b[ok]; r=np.arange(len(S.t))
                    while True:
                        m=np.minimum(r[A_],r[B_]); q=r.copy(); np.minimum.at(q,A_,m); np.minimum.at(q,B_,m); q=q[q]
                        if (q==r).all(): break
                        r=q
                    lo=np.where(loc)[0]; ia=lo[((S.cf[lo]-alvo)**2).sum(1).argmin()]; ib=lo[((S.cf[lo]-(np.array(h)-np.array(n_(a[0],a[1],.2))*.045+np.array((0,0,-.045))))**2).sum(1).argmin()]
                    if r[ia]!=r[ib]: melhor=(R,hh,n); break
    print('quadril',q_,melhor and (melhor[0],np.round(melhor[1],3).tolist(),np.round(melhor[2],2).tolist()),flush=True); assert melhor; mx|=livre(melhor[1],melhor[2],melhor[0]); RH[q_]=melhor[0]
S.a,S.b,S.em=S.a[~mx],S.b[~mx],S.em[~mx]; r=S.comps(extra,corte); c=r[S.perto(semC)]; tr=r==r[S.perto((.03,.45,-.15))]; R=RH
print('frente/tras ligados' if r[S.perto((.03,.45,-.15))]==c else 'frente e tras separados pela fatia'); rc=(r==c)|tr
print('raio quadril',R); corpo=rc&~corte
# casa o contorno das duas pontas da fatia (raio por angulo em volta do eixo do corpo), para nao ficar degrau nas costas
CZ=-.262; bv=lambda y0:S.co[np.unique(S.t[corpo])][abs(S.co[np.unique(S.t[corpo])][:,1]-y0)<2e-6]; th=np.linspace(-math.pi/2,math.pi/2,181)
def contorno(p): a=np.arctan2(p[:,2]-CZ,p[:,0]); r=np.hypot(p[:,2]-CZ,p[:,0]); return np.array([r[abs(a-t)<.02].max() if (abs(a-t)<.02).any() else np.nan for t in th])
rA,rB=contorno(bv(F1)),contorno(bv(F2)); rA=np.where(np.isnan(rA),rB,rA); rB=np.where(np.isnan(rB),rA,rB); sv=np.ones(7)/7; ga,gb=((rA+rB)/2/rA),((rA+rB)/2/rB); print('degrau da fatia (studs) max',round(float(np.nanmax(abs(rA-rB))*SZ),2)); W_=.075
def corpoT2(c):
    c=np.array(c,float).reshape(-1,3); a=np.arctan2(c[:,2]-CZ,c[:,0]); fr=c[:,1]<(F1+F2)/2; g=np.where(fr,np.interp(a,th,ga),np.interp(a,th,gb)); d=np.where(fr,F1-c[:,1],c[:,1]-F2); f=np.clip(1-d/W_,0,1); f=f*f*(3-2*f); k=1+(g-1)*f; q=c.copy(); q[:,0]*=k; q[:,2]=CZ+(c[:,2]-CZ)*k; return corpoT(q)
objeto(S,corpo,'Corpo',corpoT2)
q=r==r[S.perto((.03,-.32,-.35))]; print('quelicera',q.sum(),'colada' if r[S.perto((.03,-.32,-.35))]==c else 'ok'); h=Hc('Q0'); fQ=lambda c_:(np.array(c_)-np.array(J['Q0']))@np.diag([16.5,18.5,18.5])+np.array(h); objeto(S,q,'Quelicera',fQ); E['QueliceraE']=(h,V(fQ(np.array([J['Q1']]))[0]),V((1,0,0)))
E['Corpo']=(V((0,1.6,3.3)),V((0,-3.0,3.3)),V((0,0,1))); E['Raiz']=(V((0,0,0)),V((0,-2,0)),V((0,0,1)))
# ---------------------------------------------------------------- CAUDA (metade E)
ANG=[40,70,97,131,169,218]; ESC=[13.6,13.3,13.0,12.6,12.3,13.2]; p=Hc('T1'); S=Peca((0,-.10,-.42),(.3,9,9),[pl('T%d'%i) for i in range(1,7)],meio=True); fora=(S.cf[:,1]<.49)&(S.cf[:,2]<-.085)
bt=[(J['T%d'%i],NJ['T%d'%i],redondo(.17)) for i in range(1,7)]; r=S.comps(bt,fora); se=[(.1,.68,-.2),(.12,.82,-.03),(.12,.82,.15),(.1,.64,.27),(.1,.42,.28),(.03,.12,.05)]
for i in range(6):
    a,z='T%d'%(i+1),'T%d'%(i+2); L=(V(J[z])-V(J[a])).length*ESC[i]*(1.06 if i<5 else 1); g=math.radians(ANG[i]); q=p+V((0,math.cos(g),math.sin(g)))*L; f,_=leva(J[a],J[z],(1,0,0),p,q,(1,0,0),ESC[i]); nome='Cauda%d'%(i+1) if i<5 else 'Ferrao'; objeto(S,r==r[S.perto(se[i])],nome,f); E[nome]=(p.copy(),q.copy(),V((1,0,0))); p=q
json.dump({k:[[round(x,5) for x in v] for v in t] for k,t in E.items()},open('build/esqueleto.json','w'),indent=1)
bpy.ops.outliner.orphans_purge(do_recursive=True); bpy.ops.wm.save_as_mainfile(filepath=os.path.abspath('Escorpiao_alta.blend'),compress=True); print('PRONTO')
