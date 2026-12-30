"""Motor dos movimentos do Leviata (numpy puro, fora do Blender). Frente = -Y, +X = lado E, Z para cima, 1 = 1 stud, barriga em z=0 no repouso.
Corpo inteiro: base=(rot,desloc) em torno de PIV; cada osso da coluna tem angulos ABSOLUTOS no corpo: inc (+ = nariz desce / cauda sobe), vira (+ = nariz para o lado E), rola (+ = lado E sobe).
Nadadeira (relativa ao osso de apoio): bate (+ = ponta sobe), var (+ = ponta para tras), tor (+ = borda da frente desce); mais a dobra dos 2 ossos de fora."""
import numpy as np, json, os, sys
AQ=os.path.dirname(os.path.dirname(os.path.abspath(__file__))); D_=np.load(AQ+'/assado/rig.npz'); OS=[str(x) for x in D_['ossos']]; IX={b:i for i,b in enumerate(OS)}; PAI={b:str(p) for b,p in zip(OS,D_['pais'])}; RM=D_['RM'].astype(float); CAB=D_['cab'].astype(float); PON=D_['pon'].astype(float); VV=D_['V'].astype(float); WI=D_['WI'].astype(int); WP=D_['WP'].astype(float); FPS=30
un=lambda v:v/(np.linalg.norm(v)+1e-12); rad=np.radians; ar=lambda *v:np.array(v,float); pi=np.pi
def Rx(a): c,s=np.cos(rad(a)),np.sin(rad(a)); return ar([1,0,0],[0,c,-s],[0,s,c])
def Ry(a): c,s=np.cos(rad(a)),np.sin(rad(a)); return ar([c,0,s],[0,1,0],[-s,0,c])
def Rz(a): c,s=np.cos(rad(a)),np.sin(rad(a)); return ar([c,-s,0],[s,c,0],[0,0,1])
def Rv(e,a): e=un(e); c,s=np.cos(rad(a)),np.sin(rad(a)); K=ar([0,-e[2],e[1]],[e[2],0,-e[0]],[-e[1],e[0],0]); return np.eye(3)+s*K+(1-c)*K@K
su=lambda t:(lambda t:t*t*(3-2*t))(np.clip(t,0.,1.)); sv=lambda t:(lambda t:t*t*t*(t*(6*t-15)+10))(np.clip(t,0.,1.))
def ch(t,pts,ease=su):
    if t<=pts[0][0]: return np.asarray(pts[0][1],float)
    for (a,x),(b,y) in zip(pts,pts[1:]):
        if t<=b: x,y=np.asarray(x,float),np.asarray(y,float); return x+(y-x)*ease((t-a)/(b-a))
    return np.asarray(pts[-1][1],float)
def spl(t,pts):
    """quadros-chave com curva suave monotona: passa sem parar em cada chave"""
    T=[p[0] for p in pts]; Y=[np.asarray(p[1],float) for p in pts]
    if t<=T[0]: return Y[0]
    if t>=T[-1]: return Y[-1]
    i=max(j for j in range(len(T)-1) if T[j]<=t); h=T[i+1]-T[i]
    def m(j):
        if j==0 or j==len(T)-1: return Y[0]*0
        d0=(Y[j]-Y[j-1])/(T[j]-T[j-1]); d1=(Y[j+1]-Y[j])/(T[j+1]-T[j]); s=d0+d1; return np.where(d0*d1>0,2*d0*d1/np.where(abs(s)<1e-9,1,s),0.)
    s=(t-T[i])/h; return Y[i]*(2*s**3-3*s**2+1)+m(i)*h*(s**3-2*s**2+s)+Y[i+1]*(-2*s**3+3*s**2)+m(i+1)*h*(s**3-s**2)
HUB='Corpo'; FRENTE=['Pescoco1','Pescoco2','Cabeca']; TRAS=['Dorso1','Dorso2','Quadril','Cauda1','Cauda2','Cauda3','Cauda4','Cauda5']; ESP=FRENTE[::-1]+[HUB]+TRAS   # da cabeca para a cauda
NE=len(ESP); YM=ar(*[(CAB[IX[b]][1]+PON[IX[b]][1])/2 for b in ESP]); IE={b:i for i,b in enumerate(ESP)}; PIV=ar(0,0,5.); MASSA=ar(*[{'Cabeca':3.2,'Pescoco2':2.4,'Pescoco1':2.4,'Corpo':3.2,'Dorso1':3.,'Dorso2':2.6,'Quadril':2.,'Cauda1':1.3,'Cauda2':.8,'Cauda3':.5,'Cauda4':.3,'Cauda5':.3}[b] for b in ESP]); MASSA/=MASSA.sum()
NAD={'F':'Corpo','T':'Quadril'}
def eul(inc=0,vira=0,rola=0): return Rz(vira)@Rx(inc)@Ry(-rola)
def pose(c):
    """c: base=(rx,ry,rz) , pos=(x,y,z), inc/vira/rola: lista NE (cabeca->cauda) ou numero ; cm=True trava o centro de massa em pos
    F/T: dict lado-> dict(bate,var,tor,d2,d3,t2,t3) ou um so dict p/ os dois ; boca=graus ; ling=(lev,ponta) ; leque=(E,D) ; palp=0..1"""
    X={}; X['Raiz']=(np.eye(3),np.zeros(3)); v=lambda k:np.broadcast_to(np.asarray(c.get(k,0.),float),(NE,)); I,V_,R_=v('inc'),v('vira'),v('rola'); br=c.get('base',(0,0,0)); B=Rz(br[2])@Ry(br[1])@Rx(br[0]); P=ar(*c.get('pos',(0,0,0)))
    RR={b:eul(I[i],V_[i],R_[i]) for i,b in enumerate(ESP)}; H={HUB:CAB[IX[HUB]].copy()}; h0=H[HUB]
    # HUB: cabeca do osso = ponta de tras; frente encadeia para -Y e tras para +Y
    J=lambda b,p:RR[b]@(p-CAB[IX[b]])+H[b]
    ant=HUB
    for b in FRENTE: H[b]=J(ant,CAB[IX[b]]); ant=b
    ant=HUB
    for b in TRAS: H[b]=J(ant,CAB[IX[b]]); ant=b
    if c.get('cm',True):
        m0=sum(MASSA[i]*(CAB[IX[b]]+PON[IX[b]])/2 for i,b in enumerate(ESP)); m1=sum(MASSA[i]*(H[b]+J(b,PON[IX[b]]))/2 for i,b in enumerate(ESP)); d=m0-m1; H={b:h+d for b,h in H.items()}
    pv=ar(*c.get('piv',PIV)); f=lambda p:B@(p-pv)+pv+P
    poe=lambda b,r,h:X.__setitem__(b,(r,h-r@CAB[IX[b]]))
    for b in ESP: poe(b,B@RR[b],f(H[b]))
    fil=lambda b,r:poe(b,X[PAI[b]][0]@r,X[PAI[b]][0]@CAB[IX[b]]+X[PAI[b]][1])
    fil('Mandibula',Rx(c.get('boca',0.))@Rz(c.get('bocal',0.))); la,lb=c.get('ling',(0,0)); fil('Lingua1',Rx(-la)); fil('Lingua2',Rx(-lb)); q=c.get('leque',(0,0))
    for l,s,a in (('E',1,q[0]),('D',-1,q[1])):
        if 'Leque'+l in IX: fil('Leque'+l,Ry(-a*s))
        if 'Palpebra'+l in IX: fil('Palpebra'+l,Rv(ar(*D_['eixo_palp'])*(1,s,s),c.get('palp',0.)*float(D_['ang_palp'])))
        for k in NAD:
            g=c.get(k,{}); g=g.get(l,g) if ('E' in g or 'D' in g) else g; g={x:float(y) for x,y in g.items()}; n=['Nad%s%d%s'%(k,j,l) for j in(1,2,3)]; e=un(PON[IX[n[1]]]-CAB[IX[n[0]]])
            fil(n[0],Ry(-g.get('bate',0)*s)@Rz(g.get('var',0)*s)@Rv(e,g.get('tor',0)*s))
            for j,(a,t) in enumerate((('d2','t2'),('d3','t3'))): e2=un(PON[IX[n[j+1]]]-CAB[IX[n[j+1]]]); fil(n[j+1],Ry(-g.get(a,0)*s)@Rz(g.get('v%d'%(j+2),0)*s)@Rv(e2,g.get(t,0)*s))
    return X
def pele(X,ix=None):
    v=VV if ix is None else VV[ix]; wi=WI if ix is None else WI[ix]; wp=WP if ix is None else WP[ix]; R=np.stack([X[b][0] for b in OS]); T=np.stack([X[b][1] for b in OS]); r=np.zeros_like(v)
    for k in range(wi.shape[1]): r+=wp[:,k:k+1]*(np.einsum('nij,nj->ni',R[wi[:,k]],v)+T[wi[:,k]])
    return r
def base_osso(X):
    o={}
    for b,i in IX.items():
        R1,t1=X[b]; p=PAI[b]
        if p: Rp,tp=X[p]; Ri=Rp.T; R2=Ri@R1; t2=Ri@(t1-tp)
        else: R2,t2=R1,t1
        Rr,tr=RM[i][:3,:3],RM[i][:3,3]; Rb=Rr.T@R2@Rr; tb=Rr.T@(R2@tr+t2-tr); o[b]=quat(Rb)+[float(x) for x in tb]
    return o
def quat(m):
    t=np.trace(m)
    if t>0: s=np.sqrt(t+1)*2; q=[(m[2,1]-m[1,2])/s,(m[0,2]-m[2,0])/s,(m[1,0]-m[0,1])/s,.25*s]
    else:
        i=int(np.argmax(np.diag(m))); j,k=(i+1)%3,(i+2)%3; s=np.sqrt(max(1e-12,m[i,i]-m[j,j]-m[k,k]+1))*2; q=[0,0,0,0]; q[i]=.25*s; q[3]=(m[k,j]-m[j,k])/s; q[j]=(m[j,i]+m[i,j])/s; q[k]=(m[k,i]+m[i,k])/s
    return [float(x) for x in q]
# ---------------------------------------------------------------- medidas e gravacao
_dom=WI[np.arange(len(WI)),WP.argmax(1)]; IXV={b:np.where(_dom==i)[0] for b,i in IX.items()}; _am=np.random.default_rng(1).permutation(len(VV))[:7000]
SELA=np.array(D_['assento'],float) if 'assento' in D_ else ar(0,-8.5,10.5)                # onde o cavaleiro senta (repouso), no osso Corpo
CAIXAS=[(1.1,-.75,.75,0.2,4.6),(1.0,-3.2,-.6,0.,2.2),(2.3,-2.2,.6,-1.,1.8)]                  # cavaleiro sentado: meia largura, y0,y1,z0,z1 em volta do assento
def folga_cavaleiro(X,q,ix):
    R,t=X[HUB]; m=np.isin(_dom[ix],[IX[b] for b in OS if b not in(HUB,'Raiz','Pescoco1','Dorso1')]); p=(q[m]-t)@R-SELA; w=_dom[ix][m]; f=9.; pior=''
    for hx,y0,y1,z0,z1 in CAIXAS:
        d=np.sqrt(np.maximum(abs(p[:,0])-hx,0)**2+np.maximum(np.maximum(y0-p[:,1],p[:,1]-y1),0)**2+np.maximum(np.maximum(z0-p[:,2],p[:,2]-z1),0)**2); i=int(d.argmin())
        if d[i]<f: f=float(d[i]); pior=OS[w[i]]
    return f,pior
REL=[]
def ponta(X,b): i=IX[b]; return X[b][0]@PON[i]+X[b][1]
def grava(nome,dur,fn,loop=False,vel=0.,eventos=None,meio='agua',extra=None,chao=None,parcial=None,giro=0.):
    """fn(t)->pose ; chao: funcao(X,q)->ajuste em z (deixa a barriga na areia)"""
    Q=int(round(dur*FPS))+(0 if loop else 1); OSS={b:[] for b in OS if b!='Raiz'}; mn=9e9; fc=(9,''); mxz=-9e9; pts={k:[] for k in('Cabeca','Cauda5','NadF3E','NadF3D','Corpo')}; mzs=[]
    for f in range(Q):
        t=f/FPS; c=fn(t); X=pose(c)
        if chao:
            q=pele(X); dz=-q[:,2].min()+chao; c['pos']=ar(*c.get('pos',(0,0,0)))+ar(0,0,dz); X=pose(c)
        q=pele(X,_am); z=q[:,2].min(); mzs.append(z); mn=min(mn,float(z)); mxz=max(mxz,float(q[:,2].max())); fo=folga_cavaleiro(X,q,_am)
        if fo[0]<fc[0]: fc=(fo[0],fo[1]+' t%.2f'%t)
        for k in pts: pts[k].append(ponta(X,k))
        o=base_osso(X)
        for b in OSS: OSS[b]+=o[b]
    vm=0.
    for b,a in OSS.items():
        for f in range(1,Q):
            if sum(a[f*7+k]*a[f*7-7+k] for k in range(4))<0:
                for k in range(4): a[f*7+k]*=-1
            d=min(1.,abs(sum(a[f*7+k]*a[f*7-7+k] for k in range(4)))); w=2*np.degrees(np.arccos(d))*FPS
            if w>vm: vm=w; ondev=b+' t%.2f'%(f/FPS)
        a[:]=[round(x,5) for x in a]
    P={k:np.array(v) for k,v in pts.items()}; salto=max(float(np.linalg.norm(P[k][0]-P[k][-1])) for k in P) if loop else 0
    json.dump(dict(nome=nome,fps=FPS,loop=loop,duracao=round(dur,4),quadros=Q,velocidade=vel,ossos=OSS,sincronizacao=dict(eventos=eventos or {}),extra=extra or {},meio=meio,parcial=parcial,giro=giro),open(AQ+'/anim/json/%s.json'%nome,'w'))
    r=dict(nome=nome,dur=round(dur,3),loop=loop,vel=vel,ev=eventos or {},minz=round(mn,2),maxz=round(mxz,2),cav=(round(fc[0],2),fc[1]),giro_max=(round(vm),ondev if vm else ''),cauda_z=(round(P['Cauda5'][:,2].min(),1),round(P['Cauda5'][:,2].max(),1)),focinho_z=(round(P['Cabeca'][:,2].min(),1),round(P['Cabeca'][:,2].max(),1)),focinho_y=(round(P['Cabeca'][:,1].min(),1),round(P['Cabeca'][:,1].max(),1)),hub_z=(round(P['Corpo'][:,2].min()-PON[IX['Corpo']][2],2),round(P['Corpo'][:,2].max()-PON[IX['Corpo']][2],2)),fecha=round(salto,2)); REL.append(r); print(r,flush=True); return r
